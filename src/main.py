import numpy as np
import time
import random
import futhark_server
import torch
import torch.nn as nn
import torch.special as sp
from torch.nn import functional as F
import pytorch.gpt_torch_lib as mt
import platform
import psutil

seed = 100
random.seed(seed)
torch.manual_seed(seed)
futhark = "futhark/gpt"

if torch.xpu.is_available():
    device = torch.device('xpu')
elif torch.cuda.is_available():
    device = torch.device('cuda')
else:
    device = torch.device('cpu')

print("Selected device:", device)

# -------------------------------------
# TOGGLE HYPERPARAMETERS
# To play around with
aot_compile = True # If true, torch model is compiled ahead of time
batch_size = 50 # number of sequences per batch
n_batch = 100 # number of batches

# Microgpt
n_embd = 16 # width of the network (embedding dimension)
seq_size = 16  # maximum context length of the attention window
forward_dim = 4 * n_embd
n_head = 4      # number of attention heads
vocab_size = 27 # vocabulary size including the padding token

# Tiny gpt2
# n_embd = 256 # width of the network (embedding dimension)
# seq_size = 256  # maximum context length of the attention window
# forward_dim = 4 * n_embd
# n_head = 8      # number of attention heads
# vocab_size = 74 # vocabulary size including the padding token

# # Small gpt2
# n_embd = 768 # width of the network (embedding dimension)
# seq_size = 1024  # maximum context length of the attention window
# forward_dim = 4 * n_embd
# n_head = 12      # number of attention heads
# vocab_size = 50257 # vocabulary size including the padding token

# -------------------------------------
# FIXED HYPERPARAMETERS
# These are static in Futhark
tdtype = torch.float64
fdtype = np.float64
head_dim = n_embd // n_head   # dimension of each head
n_layer = 1     # number of layers
n_seq = batch_size * n_batch # derived total number of processed sequences
elementwise_affine = True # learn the normalization weights and biases?
big_num = 1e+17 # for the attention mask
big_num = np.array(big_num, dtype=fdtype)
# Parameters for the adam optimizer
learning_rate = 0.01
betas = (0.85, 0.99)
eps = 1e-8

assert n_embd % n_head == 0

print("number of processed documents", n_seq)
print("batch size", batch_size)
print("number of batches", n_batch)

# -------------------------------------
# DATA AND TOKENIZATION
data = np.random.randint(0,vocab_size,(n_seq, seq_size))

# -------------------------------------
# DEFINE TORCH MODEL
# If cuda is available, use it. Otherwise use cpu.
device = torch.device('cuda' if torch.cuda.is_available() else 'cpu')

# Define the model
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

print("Model parameters:",
      sum(p.numel() for p in torch_model.parameters()))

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
          'wa'   : (n_embd)              , 'ba'   : (n_embd),      # attention normalization
          'wqry' : (n_embd, n_embd)      , 'bqry' : (n_embd),      # query weights
          'wkey' : (n_embd, n_embd)      , 'bkey' : (n_embd),      # key weights
          'wval' : (n_embd, n_embd)      , 'bval' : (n_embd),      # value weights
          'wo'   : (n_embd, n_embd)      , 'bo'   : (n_embd),      # attention projection weights
          'wm'   : (n_embd)              , 'bm'   : (n_embd),      # mlp normalization
          'wu'   : (forward_dim, n_embd) , 'bu'   : (forward_dim), # mlp up weights
          'wd'   : (n_embd, forward_dim) , 'bd'   : (n_embd),      # mlp down weights
          'wf'   : (n_embd)              , 'bf'   : (n_embd),      # final normalization
          'bc'   : (vocab_size)                                    # vocabulary projection bias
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

ones = np.ones((seq_size -1,seq_size -1), dtype=fdtype)
cau_mask = (ones - np.tril(ones))
ones = np.ones((batch_size ,seq_size -1), dtype=np.int64)
pos_batch = (ones * np.arange(0, seq_size - 1, 1)).astype(np.int64)

# # -------------------------------------
# # # TRAINING TORCH

# We use batch_offsets to avoid adding an extra loop that extracts the batches
batch_offsets = torch.arange(batch_size, device=device)

# Compile ahead of time?
if aot_compile:
    print("Compiling Torch")
    start = time.time()
    # Torch asks for example inputs to compile ahead of time
    example_batch = torch.randint(
        0, vocab_size, (batch_size, seq_size -1), dtype=torch.long, device=device
    )
    example_target = torch.randint(
        0, vocab_size, (batch_size, seq_size -1), dtype=torch.long, device=device
    )
    # Compiled forward pass
    compiled_fn = train_model.forward.aot_compile(
        ((example_batch, example_target), {})
    )
    end = time.time()
    print("torch compiling time", end - start)

print("Training Torch")

torch_model.train()
# Start timer
start = time.time()
# Each sequence is of length seq_size - 1.
# This is so the target does not go out of index bounds
n = seq_size - 1
# For each batch...
for step in range(n_batch):
    # Get a batch and a target
    seqs = torch.tensor(data[(batch_offsets + step * batch_size)], dtype=torch.long, device=device)
    batch = seqs[:, :n].contiguous()
    target = seqs[:, 1:n+1].contiguous()

    # Forward pass
    torch.compiler.cudagraph_mark_step_begin()
    if aot_compile:
        _, loss = compiled_fn(torch_model, batch, target)
    else:
        _, loss = torch_model(batch, target)

    # Backpropagation
    optimizer.zero_grad(set_to_none=True)
    loss.backward()
    # Optimization
    optimizer.step()
    scheduler.step()

if device.type == 'cuda':
    torch.cuda.synchronize()
# End timer
end = time.time()
print("torch training time", end - start)

# # -------------------------------------
# # TRAINING FUT
print("Training Futhark")

#Preprocessing
# All batches
token_batches = np.zeros((n_batch, batch_size, seq_size -1)).astype(np.int64, copy=False)
targets = np.zeros((n_batch, batch_size, seq_size -1)).astype(np.int64, copy=False)
# Attention mask
mask = -1*big_num*cau_mask

# We use batch_offsets to avoid adding an extra loop that extracts the batches
batch_offsets = np.arange(batch_size)

# Call server and put values
with futhark_server.Server(futhark) as server:
    for k , kdata in fwdic.items():
        server.put_value(k, kdata)
    server.put_value('sl', np.array(seq_size))
    server.put_value('ed', np.array(n_embd))
    server.put_value('fd', np.array(forward_dim))
    server.put_value('vo', np.array(vocab_size))
    server.put_value('ah', np.array(n_head))
    server.put_value('hd', np.array(head_dim))
    server.cmd_call('to_params', 'p', *fwdic.keys())
    server.cmd_call('zero_params', 'mp', 'sl', 'ed', 'fd', 'vo')
    server.cmd_call('zero_params', 'vp', 'sl', 'ed', 'fd', 'vo')
    server.put_value('mask', mask)

    for step in range(n_batch):
        seqs = data[(batch_offsets + step * batch_size)].astype(np.int64, copy=False)
        token_batches[step] = seqs[:,:seq_size - 1].astype(np.int64, copy=False)
        targets[step] = seqs[:, 1:seq_size].astype(np.int64, copy=False)

    server.put_value('tbatches', token_batches)
    server.put_value('targets', targets)
    server.put_value('pbatch', pos_batch)
    # Start timer
    start = time.time()
    server.cmd_call('train', 'p_mp_vp', 'ah', 'hd', 'p', 'mp', 'vp', 'tbatches', 'pbatch', 'targets', 'mask')
    # End timer
    end = time.time()
    p_mp_vp = server.get_value('p_mp_vp')

print("futhark training time", end - start)

for i , k in enumerate(fdimdic.keys()):
    fwdic[k] = p_mp_vp[i]
    fmdic[k] = p_mp_vp[i + 9]
    fmdic[k] = p_mp_vp[i + 18]

# #-------------------------------------
# PROBS
# Do a forward pass to check the results match

# sequence ids
seqs = np.random.randint(0,vocab_size,(batch_size, seq_size))
token_batch = seqs[:,:seq_size - 1]
ones = np.ones(shape=(batch_size, seq_size - 1), dtype=np.int64)
target = seqs[:, 1:seq_size]

#### Torch
with torch.no_grad():
    x = torch.tensor(token_batch, dtype=torch.long, device= device).contiguous()
    y = torch.tensor(target, dtype=torch.long, device= device).contiguous()
    torch_logits, torch_loss = torch_model(x , y)
torch_logits = torch_logits .cpu().numpy()
torch_loss = torch_loss .cpu().numpy()

# print(pad_mask)
# mask = np.where(cau_mask + pad_mask >= 1, 1, 0).astype(fdtype)
mask = -1*cau_mask*big_num

# Futhark
with futhark_server.Server(futhark) as server:
    server.put_value('tbatch', token_batch)
    server.put_value('pbatch', pos_batch)
    server.put_value('target', target)
    server.put_value('mask', mask)
    server.put_value('ah', np.array(n_head))
    server.put_value('hd', np.array(head_dim))
    for k , data in fwdic.items():
        server.put_value(k, data)
    server.cmd_call('to_params', 'fparams', *fwdic.keys())
    server.cmd_call('forward', 'flogits', 'ah', 'hd', 'fparams', 'tbatch', 'pbatch', 'mask')
    server.cmd_call('loss', 'floss', 'ah', 'hd', 'fparams', 'tbatch', 'pbatch', 'target', 'mask')
    futhark_logits = server.get_value('flogits')
    futhark_loss = server.get_value('floss')
# futhark_logits = futhark_logits[:,:-1]

# # -------------------------------------
# # TESTS
print("futhark loss", futhark_loss)
print("torch   loss", torch_loss)

# print(np.mean(futhark_logits[-1][-1]))
# print(np.mean(torch_logits[-1][-1]))