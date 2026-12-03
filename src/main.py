import numpy as np
import time
import random
import futhark_server
import torch
import torch.nn as nn
import torch.special as sp
from torch.nn import functional as F
import pytorch.gpt_torch_lib as mt

seed = 100
random.seed(seed)
torch.manual_seed(seed)

def npsoftmax(x, axis=-1):
    return np.exp(x) / np.sum(np.exp(x), axis=axis, keepdims=True)

def torch_erf(x):
    return sp.erf(torch.tensor(x, dtype=torch.float64)).numpy()

def torch_gelu(x):
    return F.gelu(torch.tensor(x, dtype=torch.float64)).numpy()

def my_gelu(x):
    return 0.5 * x * (1 + torch_erf(x / np.sqrt(2)))

# print("torch erf", torch_erf(.5))
# print("fut   erf", 0.5204998778130465)
# # fut_erf(x) = 0.5204998778130465
# print("my    gelu", my_gelu(.5))
# print("torch gelu", torch_gelu(.5))

futhark = "futhark/gpt"
device = torch.device('cuda' if torch.cuda.is_available() else 'cpu')

# -------------------------------------
# DATA
file = open('data/names.txt')
docs = [line.strip() for line in file if line.strip()]
random.shuffle(docs)

# -------------------------------------
# TOKENIZER
uchars = sorted(set(''.join(docs)))
bos = "_" # Padding
BOS = len(uchars) # Padding token
vocab = uchars + [bos] # vocabulary including the padding token
stoi = {ch: i for i, ch in reversed(list(enumerate(vocab)))} # tokenizer

# -------------------------------------
# TOGGLE HYPERPARAMETERS
# To play around with
aot_compile = True # If true, torch model is compiled ahead of time
batch_size = 50 # number of sequences per batch
n_batch = 1000 # number of batches
tdtype = torch.float64
fdtype = np.float64

# -------------------------------------
# FIXED HYPERPARAMETERS
# These are static in Futhark
n_embd = 16     # width of the network (embedding dimension)
seq_size = 16   # maximum context length of the attention window
forward_dim = 64
n_head = 4      # number of attention heads
n_layer = 1     # number of layers
vocab_size = len(uchars) + 1 # vocabulary size including the padding token
head_dim = n_embd // n_head # derived dimension of each head
n_seq = batch_size * n_batch # derived total number of processed sequences
elementwise_affine = True # learn the normalization weights and biases?
big_num = 1e+17 # for the attention mask
big_num = np.array(big_num, dtype=fdtype)
# Parameters for the adam optimizer
learning_rate = 0.01
betas = (0.85, 0.99)
eps = 1e-8

print("number of processed documents", n_seq)
print("batch size", batch_size)
print("number of batches", n_batch)

# -------------------------------------
# TOKENIZATION AND PADDING
# Each batch must contain names of the same length
# To deal with this, we add padding such that all names are of length seq_size
for i in range(len(docs)):
    doc = docs[i % len(docs)]
    doc = doc[:seq_size - 2]
    dl = len(doc) + 2
    doc = bos + doc + bos
    doc = doc + (bos * (seq_size - dl))
    docs[i] = doc
    assert len(docs[i]) == seq_size
data = [[stoi[ch] for ch in doc] for doc in docs]
torch_data = torch.tensor(data, dtype=torch.long, device=device)
futhark_data = np.array(data)

# -------------------------------------
# DEFINE TORCH MODEL
# If cuda is available, use it. Otherwise use cpu.
device = torch.device('cuda' if torch.cuda.is_available() else 'cpu')

# Define the model
# torch_model = mt.GPT(n_head, head_dim, seq_size, vocab_size, n_embd, n_layer)\
#     .to(device=device, dtype=tdtype)
config = mt.GPTConfig(n_embd, seq_size, forward_dim, n_head, n_layer, vocab_size, head_dim, elementwise_affine)

torch_model = mt.GPT(config)\
    .to(device=device, dtype=tdtype)

# Define optimizer and scheduler
optimizer = torch.optim.Adam(
    torch_model.parameters(), lr=learning_rate, betas=betas, eps=eps,
        fused=device.type == 'cuda')
scheduler = torch.optim.lr_scheduler.LinearLR(
    optimizer, start_factor=1.0, end_factor=0.0, total_iters=n_batch)

# Non-ahead of time compilation
train_model = torch.compile(torch_model,mode='reduce-overhead', fullgraph=True)

# -------------------------------------
# EXTRACT WEIGHTS
# When we define the torch model, random weights are instanciated.
# We extract them and use them for futhark as well

twdict = torch_model.state_dict().copy()
for k , t in twdict.items():
    # print(k)
    twdict[k] = t.cpu().numpy().astype(fdtype)

# Weight dimensions
fdimdic = {
          'wt'   : (vocab_size, n_embd)  ,                         # token embedding table
          'wp'   : (seq_size, n_embd)    ,                         # position embedding table
          'wa' : (n_embd)                , 'ba'   : (n_embd),      # attention normalization
          'wqry' : (n_embd, n_embd)      , 'bqry' : (n_embd),      # query weights
          'wkey' : (n_embd, n_embd)      , 'bkey' : (n_embd),      # key weights
          'wval' : (n_embd, n_embd)      , 'bval' : (n_embd),      # value weights
          'wo'   : (n_embd, n_embd)      , 'bo'   : (n_embd),      # attention projection weights
          'wm'   : (n_embd)              , 'bm'   : (n_embd),      # mlp normalization
          'wu'   : (forward_dim, n_embd) , 'bu'   : (forward_dim), # mlp up weights
          'wd'   : (n_embd, forward_dim) , 'bd'   : (n_embd),      # mlp down weights
          'wf'   : (n_embd)              , 'bf'   : (n_embd),      # final normalization
          'bc'   : (vocab_size)   # vocabulary projection weights
        #   'wc'   : (vocab_size, n_embd)  , 'bc'   : (vocab_size)   # vocabulary projection weights
          }

fwdic = {}
fmdic = {}
fvdic = {}

for k , dim in fdimdic.items():
    fwdic[k] = np.zeros(dim, dtype=fdtype)
    fmdic[k] = np.zeros(dim, dtype=fdtype)
    fvdic[k] = np.zeros(dim, dtype=fdtype)

wqkv = np.reshape(twdict['blocks.0.sa_heads.qkv.weight'], (3, n_embd, n_embd))
bqkv = np.reshape(twdict['blocks.0.sa_heads.qkv.bias'], (3, n_embd))

fwdic['wt'][:,:] = twdict['token_embedding_table.weight']
fwdic['wp'][:,:] = twdict['position_embedding_table.weight']
fwdic['wa'][:] = twdict['blocks.0.sa_norm.weight']
fwdic['ba'][:] = twdict['blocks.0.sa_norm.bias']
fwdic['wqry'][:,:] = wqkv[0]; fwdic['bqry'][:] = bqkv[0]
fwdic['wkey'][:,:] = wqkv[1]; fwdic['bkey'][:] = bqkv[1]
fwdic['wval'][:,:] = wqkv[2]; fwdic['bval'][:] = bqkv[2]
fwdic['wo'][:,:] = twdict['blocks.0.sa_heads.proj.weight']; fwdic['bo'][:] = twdict['blocks.0.sa_heads.proj.bias']
fwdic['wm'][:] = twdict['blocks.0.ffwd_norm.weight']
fwdic['bm'][:] = twdict['blocks.0.ffwd_norm.bias']
fwdic['wu'][:,:] = twdict['blocks.0.ffwd.net.0.weight']; fwdic['bu'][:] = twdict['blocks.0.ffwd.net.0.bias']
fwdic['wd'][:,:] = twdict['blocks.0.ffwd.net.2.weight']; fwdic['bd'][:] = twdict['blocks.0.ffwd.net.2.bias']
fwdic['wf'][:] = twdict['lm_norm.weight']
fwdic['bf'][:] = twdict['lm_norm.bias']
fwdic['bc'][:] = twdict['lm_head.bias']
# fwdic['wc'][:,:] = twdict['token_embedding_table.weight']; fwdic['bc'][:] = twdict['lm_head.bias']

ones = np.ones((seq_size,seq_size), dtype=fdtype)
cau_mask = (ones - np.tril(ones))

# # -------------------------------------
# # # TRAINING TORCH

# # We use batch_offsets to avoid adding an extra loop that extracts the batches
# batch_offsets = torch.arange(batch_size, device=device)

# # Compile ahead of time?
# if aot_compile:
#     print("Compiling Torch")
#     start = time.time()
#     # Torch asks for example inputs to compile ahead of time
#     example_batch = torch.randint(
#         0, vocab_size, (batch_size, seq_size -1), dtype=torch.long, device=device
#     )
#     example_target = torch.randint(
#         0, vocab_size, (batch_size, seq_size -1), dtype=torch.long, device=device
#     )
#     # Compiled forward pass
#     compiled_fn = train_model.forward.aot_compile(
#         ((example_batch, example_target), {})
#     )
#     end = time.time()
#     print("torch compiling time", end - start)

# print("Training Torch")

# torch_model.train()
# # Start timer
# start = time.time()
# # Each sequence is of length seq_size - 1.
# # This is so the target does not go out of index bounds
# n = seq_size - 1
# # For each batch...
# for step in range(n_batch):
#     # Get a batch and a target
#     seqs = torch_data[(batch_offsets + step * batch_size) % len(docs)]
#     batch = seqs[:, :n].contiguous()
#     target = seqs[:, 1:n+1].contiguous()

#     # Forward pass
#     torch.compiler.cudagraph_mark_step_begin()
#     if aot_compile:
#         _, loss = compiled_fn(torch_model, batch, target)
#     else:
#         _, loss = train_model(batch, target)

#     # Backpropagation
#     optimizer.zero_grad(set_to_none=True)
#     loss.backward()
#     # Optimization
#     optimizer.step()
#     scheduler.step()

# if device.type == 'cuda':
#     torch.cuda.synchronize()
# # End timer
# end = time.time()
# print("torch training time", end - start)

# # # -------------------------------------
# # # TRAINING FUT
# print("Training Futhark")

# #Preprocessing
# # All batches
# batches = np.zeros((n_batch, batch_size, seq_size)).astype(np.int64, copy=False)
# # Attention mask
# mask = -1*big_num*cau_mask

# # We use batch_offsets to avoid adding an extra loop that extracts the batches
# batch_offsets = np.arange(batch_size)

# # Call server and put values
# with futhark_server.Server(futhark) as server:
#     for k , data in fwdic.items():
#         server.put_value(k, data)
#     server.cmd_call('to_params', 'p', *fwdic.keys())
#     server.cmd_call('zero_params', 'mp')
#     server.cmd_call('zero_params', 'vp')
#     server.put_value('mask', mask)

#     for step in range(n_batch):
#         batches[step] = futhark_data[(batch_offsets + step * batch_size) % len(docs)]

#     server.put_value('batches', batches)
#     # Start timer
#     start = time.time()
#     server.cmd_call('train', 'p_mp_vp', 'p', 'mp', 'vp', 'mask', 'batches')
#     # End timer
#     end = time.time()
#     p_mp_vp = server.get_value('p_mp_vp')

# print("futhark training time", end - start)

# for i , k in enumerate(fdimdic.keys()):
#     fwdic[k] = p_mp_vp[i]
#     fmdic[k] = p_mp_vp[i + 9]
#     fmdic[k] = p_mp_vp[i + 18]

# #-------------------------------------
# PROBS
# Do a forward pass to check the results match

# input
doc = "marulanda"
doc = doc[:seq_size - 2]
dl = len(doc) + 2
doc = bos + doc + bos
doc = doc + (bos * (seq_size - dl))
dl = len(doc)
assert dl == n_embd
# sequence ids
python_tokens = [vocab.index(ch) for ch in doc]
torch_tokens = np.array([python_tokens for _ in range(batch_size)], dtype=np.int64)
torch_ids = torch_tokens[:,:seq_size - 1]
torch_target = torch_tokens[:,1:seq_size]
futhark_tokens = torch_tokens.copy()
futhark_ids = torch_ids.copy()
futhark_target = torch_target.copy()

#### Torch
with torch.no_grad():
    x = torch.tensor(torch_ids, dtype=torch.long, device= device)
    y = torch.tensor(torch_target, dtype=torch.long, device= device)
    torch_logits, torch_loss = torch_model(x , y)
torch_logits = torch_logits .cpu().numpy()
torch_loss = torch_loss .cpu().numpy()
torch_probatch_size =npsoftmax(torch_logits, 1)

pad_mask = np.ones((n_embd,n_embd))
for i in range(dl):
    pad_mask[i][ 0 : dl] = 0

# print(pad_mask)
mask = np.where(cau_mask + pad_mask >= 1, 1, 0).astype(fdtype)
mask = -1*mask*big_num

# Futhark
with futhark_server.Server(futhark) as server:
    server.put_value('batch', futhark_tokens)
    server.put_value('mask', mask)
    for k , data in fwdic.items():
        server.put_value(k, data)
    server.cmd_call('to_params', 'fparams', *fwdic.keys())
    server.cmd_call('forward', 'flogits', 'fparams', 'batch', 'mask')
    server.cmd_call('loss', 'floss', 'fparams', 'batch', 'mask')
    futhark_logits = server.get_value('flogits')
    futhark_loss = server.get_value('floss')
futhark_logits = futhark_logits[:,:-1]
futhark_probatch_size =npsoftmax(futhark_logits, 1)

# -------------------------------------
# TESTS

print("".join(doc))
print("futhark loss", futhark_loss)
print("torch   loss", torch_loss)

# print("futhark logit", futhark_logits[-1][-1])
# print("torch   logit", torch_logits[-1][-1])

# def _my_layer_norm(x, weight=1, bias=0, epsilon=1e-05,):
#     m = np.mean(x)
#     n = x - m
#     nn = n * n
#     ms = (np.sum(nn)/len(x))
#     scale = np.sqrt(ms + epsilon)
#     return (n/scale)*weight + bias

# def my_layer_norm(x, weight=1, bias=0, epsilon=1e-05,):
#     r = np.zeros(x.shape)
#     for i in range(x.shape[0]):
#         r[i] = _my_layer_norm(x[i], weight= weight, bias=bias, epsilon=epsilon)
#     return r

# def _my_rms_norm(x, weight=1, epsilon=1e-05,):
#     n = x
#     nn = n * n
#     ms = (np.sum(nn)/len(x))
#     scale = np.sqrt(ms + epsilon)
#     return (n/scale)*weight + bias

# def my_rms_norm(x, weight=1, epsilon=1e-05,):
#     r = np.zeros(x.shape)
#     for i in range(x.shape[0]):
#         r[i] = _my_rms_norm(x[i], weight= weight, epsilon=epsilon)
#     return r

# input =  [[1,2,3],[4,5,6]]
# weight = [1,2,3]
# bias =   [4,5,6]
# tinput = torch.tensor(input, dtype= tdtype)
# tweight = torch.tensor(weight, dtype=tdtype)
# tbias = torch.tensor(bias, dtype=tdtype)

# ninput = np.array(input)
# nweight = np.array(weight)
# nbias = np.array(bias)

# print('rms norm')
# tout = nn.functional.rms_norm(tinput, (3,), weight=tweight, eps=1e-05).cpu().numpy()

# nout = my_rms_norm(ninput, weight=nweight)

# print('mine vs torch')
# for i in range(len(nout)):
#     print(nout[i], tout[i])