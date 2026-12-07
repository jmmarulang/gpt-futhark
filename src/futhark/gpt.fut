--------- Generic Combinators ---------

def imap 'a : (n: i64) -> (i64 -> a) -> [n]a =
  \n f -> map f (iota n)

def imap1 = imap

def imap2 'a : (m: i64) -> (n: i64) -> (i64 -> i64 -> a) -> [m][n]a =
  \m n f -> imap m (\i -> imap n (f i))

def imap3 'a : (m: i64)
-> (n: i64)
-> (k: i64)
-> (i64 -> i64 -> i64 -> a) -> [m][n][k]a =
  \m n k f -> imap m (\i -> imap2 n k (f i))

def imap4 'a : (m: i64)
-> (n: i64)
-> (k: i64)
-> (l: i64)
-> (i64 -> i64 -> i64 -> i64 -> a) -> [m][n][k][l]a =
  \m n k l f -> imap m (\i -> imap3 n k l (f i))

def imap5 'a : (m: i64)
-> (n: i64)
-> (k: i64)
-> (l: i64)
-> (t: i64)
-> (i64 -> i64 -> i64 -> i64 -> i64 -> a) -> [m][n][k][l][t]a =
  \m n k l t f -> imap m (\i -> imap4 n k l t (f i))

def imap6 'a : (m: i64)
-> (n: i64)
-> (k: i64)
-> (l: i64)
-> (t: i64)
-> (p: i64)
-> (i64 -> i64 -> i64 -> i64 -> i64 -> i64 -> a) -> [m][n][k][l][t][p]a =
  \m n k l t p f -> imap m (\i -> imap5 n k l t p (f i))

def imap7 'a : (m: i64)
-> (n: i64)
-> (k: i64)
-> (l: i64)
-> (t: i64)
-> (p: i64)
-> (q: i64)
-> (i64 -> i64 -> i64 -> i64 -> i64 -> i64 -> i64 -> a) -> [m][n][k][l][t][p][q]a =
  \m n k l t p q f -> imap m (\i -> imap6 n k l t p q (f i))

def unzip7 [n] 'a 'b 'c 'd 'e 'f 'g : (a: [n](a, b, c, d, e, f, g)) -> ([n]a, [n]b, [n]c, [n]d, [n]e, [n]f, [n]g) =
  \a ->
    ( imap n (\i -> a[i].0)
    , imap n (\i -> a[i].1)
    , imap n (\i -> a[i].2)
    , imap n (\i -> a[i].3)
    , imap n (\i -> a[i].4)
    , imap n (\i -> a[i].5)
    , imap n (\i -> a[i].6)
    )

--==== MGPT Module ====--
module nn (F: real) = {
  type real = F.t

  def fromi64 (n: i64) = F.from_fraction n 1 -- why from fraction?
  def zero = fromi64 0
  def one = fromi64 1

  def isum1 : (m: i64) -> (i64 -> real) -> real =
    \m f -> loop r = zero for i < m do r F.+ f i

  def isum2 : (m: i64)
  -> (n: i64)
  -> (i64 -> i64 -> real) -> real =
    \m n f -> loop r = zero for i < m do r F.+ isum1 n (f i)

  def isum3 : (m: i64)
  -> (n: i64)
  -> (k: i64)
  -> (i64 -> i64 -> i64 -> real) -> real =
    \n m k f -> loop r = zero for i < n do r F.+ isum2 m k (f i)

  def isum4 : (m: i64)
  -> (n: i64)
  -> (k: i64)
  -> (l: i64)
  -> (i64 -> i64 -> i64 -> i64 -> real) -> real =
    \n m k l f -> loop r = zero for i < n do r F.+ isum3 m k l (f i)

  def isum5 : (m: i64)
  -> (n: i64)
  -> (k: i64)
  -> (l: i64)
  -> (t: i64)
  -> (i64 -> i64 -> i64 -> i64 -> i64 -> real) -> real =
    \n m k l t f -> loop r = zero for i < n do r F.+ isum4 m k l t (f i)

  def sum (a: []real) : real =
    reduce (F.+) zero a

  def imaximum1 : (m: i64) -> (i64 -> real) -> real =
    \m f -> F.maximum (imap1 m f)

  def imaximum2 : (m: i64)
  -> (n: i64)
  -> (i64 -> i64 -> real) -> real =
    \m n f -> F.maximum (imap1 m (\i -> imaximum1 n (f i)))

  def isoftmax1 (m: i64) (f : i64 -> real) : [m]real =
    #[inline]
    let max = imaximum1 m f
    let exps = imap1 m (\x -> F.exp((f x) F.+ F.neg max))
    let scale = isum1 m (\x -> exps[x])
    in imap1 m (\x -> exps[x] F./ scale)

  --==== 2d cases ====--
  def sum2d (a: [][]real) : real =
    sum (map sum a)

  --==== Logistics ====--
  def logistics : real -> real =
    \e -> one F./ (one F.+ F.exp (F.neg e))

  def sgnp : real -> real = \e -> F.sgn (F.max e zero)

  def indicatorp : real -> real = sgnp

  --==== This is the generated function. ====--

#[unsafe] --DANGER: Is this correct?
def forward_seq
  [bs] [ml] [sl] [ed] [fd] [vo]
  (ah : i64) (hd : i64)
  (wt: [vo][ed]real)
  (wp: [ml][ed]real)
  (wa: [ed]real) (ba: [ed]real)
  (wqry: [ed][ed]real) (bqry: [ed]real)
  (wkey: [ed][ed]real) (bkey: [ed]real)
  (wval: [ed][ed]real) (bval: [ed]real)
  (wo: [ed][ed]real) (bo: [ed]real)
  (mask: [sl][sl]real)
  (wm: [ed]real) (bm: [ed]real)
  (wu: [fd][ed]real) (bu: [fd]real)
  (wd: [ed][fd]real) (bd: [ed]real)
  (wf: [ed]real) (bf: [ed]real)
  (bc: [vo]real)
  (tid: [bs][sl][1]i64)
  (pid: [bs][sl][1]i64) =
#[unsafe] --DANGER: Is this correct?
(imap1 bs (\i0 -> (let x1 = (imap1 sl (\i15 -> (imap1 ed (\i16 -> (wp[pid[i0][i15][0]][i16] F.+ wt[tid[i0][i15][0]][i16])))))
in (let x2 = (imap1 sl (\i17 -> (let x18 = (imap1 ed (\i24 -> ((isum1 ed (\i25 -> x1[i17][i25])) F./ fromi64 ed)))
in (let x19 = (imap1 ed (\i26 -> (x1[i17][i26] F.+ (F.neg x18[i26]))))
in (let x20 = (imap1 ed (\i27 -> (x19[i27] F.* x19[i27])))
in (let x21 = ((isum1 ed (\i28 -> x20[i28])) F./ fromi64 ed)
in (let x22 = (F.sqrt (x21 F.+ (one F./ fromi64 100000)))
in (imap1 ed (\i23 -> (((x19[i23] F.* (one F./ x22)) F.* wa[i23]) F.+ ba[i23]))))))))))
in (let x3 = (imap1 sl (\i29 -> (imap1 ed (\i30 -> ((isum1 ed (\i31 -> (wqry[i30][i31] F.* x2[i29][i31]))) F.+ bqry[i30])))))
in (let x4 = (imap1 sl (\i32 -> (imap1 ed (\i33 -> ((isum1 ed (\i34 -> (wkey[i33][i34] F.* x2[i32][i34]))) F.+ bkey[i33])))))
in (let x5 = (imap1 sl (\i35 -> (imap1 ed (\i36 -> ((isum1 ed (\i37 -> (wval[i36][i37] F.* x2[i35][i37]))) F.+ bval[i36])))))
in (let x6 = (imap1 ah (\i38 -> (let x39 = (imap1 sl (\i41 -> (let x43 = (isoftmax1 sl (\i42 -> (((isum1 hd (\i45 -> (x3[i41][((i38 * hd) + i45)] F.* x4[i42][((i38 * hd) + i45)]))) F./ (F.sqrt(fromi64 hd))) F.+ mask[i41][i42])))
in (imap1 sl (\i44 -> x43[i44])))))
in (imap1 sl (\i40 -> (imap1 hd (\i46 -> (isum1 sl (\i47 -> (x39[i40][i47] F.* x5[i47][((i38 * hd) + i46)]))))))))))
in (let x7 = (imap1 sl (\i48 -> (imap1 ed (\i49 -> x6[(i49 / hd)][i48][(i49 % hd)]))))
in (let x8 = (imap1 sl (\i50 -> (imap1 ed (\i51 -> (x1[i50][i51] F.+ ((isum1 ed (\i52 -> (wo[i51][i52] F.* x7[i50][i52]))) F.+ bo[i51]))))))
in (let x9 = (imap1 sl (\i53 -> (let x54 = (imap1 ed (\i60 -> ((isum1 ed (\i61 -> x8[i53][i61])) F./ fromi64 ed)))
in (let x55 = (imap1 ed (\i62 -> (x8[i53][i62] F.+ (F.neg x54[i62]))))
in (let x56 = (imap1 ed (\i63 -> (x55[i63] F.* x55[i63])))
in (let x57 = ((isum1 ed (\i64 -> x56[i64])) F./ fromi64 ed)
in (let x58 = (F.sqrt (x57 F.+ (one F./ fromi64 100000)))
in (imap1 ed (\i59 -> (((x55[i59] F.* (one F./ x58)) F.* wm[i59]) F.+ bm[i59]))))))))))
in (let x10 = (imap1 sl (\i65 -> (imap1 fd (\i66 -> ((isum1 ed (\i67 -> (wu[i66][i67] F.* x9[i65][i67]))) F.+ bu[i66])))))
in (let x11 = (imap2 sl fd (\i68 i69 -> ((x10[i68][i69] F./ fromi64 2) F.* (one F.+ (F.erf (x10[i68][i69] F.* (one F./ (F.sqrt (one F.+ one)))))))))
in (let x12 = (imap1 sl (\i70 -> (imap1 ed (\i71 -> (x8[i70][i71] F.+ ((isum1 fd (\i72 -> (wd[i71][i72] F.* x11[i70][i72]))) F.+ bd[i71]))))))
in (let x13 = (imap1 sl (\i73 -> (let x74 = (imap1 ed (\i80 -> ((isum1 ed (\i81 -> x12[i73][i81])) F./ fromi64 ed)))
in (let x75 = (imap1 ed (\i82 -> (x12[i73][i82] F.+ (F.neg x74[i82]))))
in (let x76 = (imap1 ed (\i83 -> (x75[i83] F.* x75[i83])))
in (let x77 = ((isum1 ed (\i84 -> x76[i84])) F./ fromi64 ed)
in (let x78 = (F.sqrt (x77 F.+ (one F./ fromi64 100000)))
in (imap1 ed (\i79 -> (((x75[i79] F.* (one F./ x78)) F.* wf[i79]) F.+ bf[i79]))))))))))
in (imap1 sl (\i14 -> (imap1 vo (\i85 -> ((isum1 ed (\i86 -> (wt[i85][i86] F.* x13[i14][i86]))) F.+ bc[i85]))))))))))))))))))))


#[unsafe] --DANGER: Is this correct?
def cal_loss
  [bs] [ml] [sl] [ed] [fd] [vo]
  (ah : i64) (hd : i64)
  (wt: [vo][ed]real)
  (wp: [ml][ed]real)
  (wa: [ed]real) (ba: [ed]real)
  (wqry: [ed][ed]real) (bqry: [ed]real)
  (wkey: [ed][ed]real) (bkey: [ed]real)
  (wval: [ed][ed]real) (bval: [ed]real)
  (wo: [ed][ed]real) (bo: [ed]real)
  (mask: [sl][sl]real)
  (wm: [ed]real) (bm: [ed]real)
  (wu: [fd][ed]real) (bu: [fd]real)
  (wd: [ed][fd]real) (bd: [ed]real)
  (wf: [ed]real) (bf: [ed]real)
  (bc: [vo]real)
  (tid: [bs][sl][1]i64)
  (pid: [bs][sl][1]i64)
  (target: [bs][sl][1]i64) : real =
#[unsafe] --DANGER: Is this correct?
(let x0 = (imap1 bs (\i3 -> (let x4 = (imap1 sl (\i20 -> (imap1 ed (\i21 -> (wp[pid[i3][i20][0]][i21] F.+ wt[tid[i3][i20][0]][i21])))))
in (let x5 = (imap1 sl (\i22 -> (let x23 = (imap1 ed (\i29 -> ((isum1 ed (\i30 -> x4[i22][i30])) F./ fromi64 ed)))
in (let x24 = (imap1 ed (\i31 -> (x4[i22][i31] F.+ (F.neg x23[i31]))))
in (let x25 = (imap1 ed (\i32 -> (x24[i32] F.* x24[i32])))
in (let x26 = ((isum1 ed (\i33 -> x25[i33])) F./ fromi64 ed)
in (let x27 = (F.sqrt (x26 F.+ (one F./ fromi64 100000)))
in (imap1 ed (\i28 -> (((x24[i28] F.* (one F./ x27)) F.* wa[i28]) F.+ ba[i28]))))))))))
in (let x6 = (imap1 sl (\i34 -> (imap1 ed (\i35 -> ((isum1 ed (\i36 -> (wqry[i35][i36] F.* x5[i34][i36]))) F.+ bqry[i35])))))
in (let x7 = (imap1 sl (\i37 -> (imap1 ed (\i38 -> ((isum1 ed (\i39 -> (wkey[i38][i39] F.* x5[i37][i39]))) F.+ bkey[i38])))))
in (let x8 = (imap1 sl (\i40 -> (imap1 ed (\i41 -> ((isum1 ed (\i42 -> (wval[i41][i42] F.* x5[i40][i42]))) F.+ bval[i41])))))
in (let x9 = (imap1 ah (\i43 -> (let x44 = (imap1 sl (\i46 -> (let x48 = (isoftmax1 sl (\i47 -> (((isum1 hd (\i50 -> (x6[i46][((i43 * hd) + i50)] F.* x7[i47][((i43 * hd) + i50)]))) F./ (F.sqrt(fromi64 hd))) F.+ mask[i46][i47])))
in (imap1 sl (\i49 -> x48[i49])))))
in (imap1 sl (\i45 -> (imap1 hd (\i51 -> (isum1 sl (\i52 -> (x44[i45][i52] F.* x8[i52][((i43 * hd) + i51)]))))))))))
in (let x10 = (imap1 sl (\i53 -> (imap1 ed (\i54 -> x9[(i54 / hd)][i53][(i54 % hd)]))))
in (let x11 = (imap1 sl (\i55 -> (imap1 ed (\i56 -> (x4[i55][i56] F.+ ((isum1 ed (\i57 -> (wo[i56][i57] F.* x10[i55][i57]))) F.+ bo[i56]))))))
in (let x12 = (imap1 sl (\i58 -> (let x59 = (imap1 ed (\i65 -> ((isum1 ed (\i66 -> x11[i58][i66])) F./ fromi64 ed)))
in (let x60 = (imap1 ed (\i67 -> (x11[i58][i67] F.+ (F.neg x59[i67]))))
in (let x61 = (imap1 ed (\i68 -> (x60[i68] F.* x60[i68])))
in (let x62 = ((isum1 ed (\i69 -> x61[i69])) F./ fromi64 ed)
in (let x63 = (F.sqrt (x62 F.+ (one F./ fromi64 100000)))
in (imap1 ed (\i64 -> (((x60[i64] F.* (one F./ x63)) F.* wm[i64]) F.+ bm[i64]))))))))))
in (let x13 = (imap1 sl (\i70 -> (imap1 fd (\i71 -> ((isum1 ed (\i72 -> (wu[i71][i72] F.* x12[i70][i72]))) F.+ bu[i71])))))
in (let x14 = (imap2 sl fd (\i73 i74 -> ((x13[i73][i74] F./ fromi64 2) F.* (one F.+ (F.erf (x13[i73][i74] F.* (one F./ (F.sqrt (one F.+ one)))))))))
in (let x15 = (imap1 sl (\i75 -> (imap1 ed (\i76 -> (x11[i75][i76] F.+ ((isum1 fd (\i77 -> (wd[i76][i77] F.* x14[i75][i77]))) F.+ bd[i76]))))))
in (let x16 = (imap1 sl (\i78 -> (let x79 = (imap1 ed (\i85 -> ((isum1 ed (\i86 -> x15[i78][i86])) F./ fromi64 ed)))
in (let x80 = (imap1 ed (\i87 -> (x15[i78][i87] F.+ (F.neg x79[i87]))))
in (let x81 = (imap1 ed (\i88 -> (x80[i88] F.* x80[i88])))
in (let x82 = ((isum1 ed (\i89 -> x81[i89])) F./ fromi64 ed)
in (let x83 = (F.sqrt (x82 F.+ (one F./ fromi64 100000)))
in (imap1 ed (\i84 -> (((x80[i84] F.* (one F./ x83)) F.* wf[i84]) F.+ bf[i84]))))))))))
in (let x17 = (imap1 sl (\i90 -> (imap1 vo (\i91 -> ((isum1 ed (\i92 -> (wt[i91][i92] F.* x16[i90][i92]))) F.+ bc[i91])))))
in (let x18 = (imap1 sl (\i93 -> (imap1 vo (\i96 -> (F.neg (F.log (let x95 = (isoftmax1 vo (\i94 -> x17[i93][i94]))
in x95[i96])))))))
in (imap1 sl (\i19 -> x18[i19][target[i3][i19][0]])))))))))))))))))))
in ((isum1 bs (\i1 -> (isum1 sl (\i2 -> x0[i1][i2])))) F./ fromi64 (bs * sl)))

#[unsafe] --DANGER: Is this correct?
def grad
  [bs] [ml] [sl] [ed] [fd] [vo]
  (ah : i64) (hd : i64)
  (wt: [vo][ed]real)
  (wp: [ml][ed]real)
  (wa: [ed]real) (ba: [ed]real)
  (wqry: [ed][ed]real) (bqry: [ed]real)
  (wkey: [ed][ed]real) (bkey: [ed]real)
  (wval: [ed][ed]real) (bval: [ed]real)
  (wo: [ed][ed]real) (bo: [ed]real)
  (mask: [sl][sl]real)
  (wm: [ed]real) (bm: [ed]real)
  (wu: [fd][ed]real) (bu: [fd]real)
  (wd: [ed][fd]real) (bd: [ed]real)
  (wf: [ed]real) (bf: [ed]real)
  (bc: [vo]real)
  (tid: [bs][sl][1]i64)
  (pid: [bs][sl][1]i64)
  (target: [bs][sl][1]i64) =
#[unsafe] --DANGER: Is this correct?
let x0 = (imap1 bs (\i1 -> (imap1 sl (\i2 -> (one F./ fromi64 (bs * sl))))))
let x3 = (imap1 bs (\i4 -> (let x5 = (imap1 sl (\i19 -> (imap1 ed (\i20 -> (wp[pid[i4][i19][0]][i20] F.+ wt[tid[i4][i19][0]][i20])))))
in (let x6 = (imap1 sl (\i21 -> (let x22 = (imap1 ed (\i27 -> ((isum1 ed (\i28 -> x5[i21][i28])) F./ fromi64 ed)))
in (let x23 = (imap1 ed (\i29 -> (x5[i21][i29] F.+ (F.neg x22[i29]))))
in (let x24 = ((isum1 ed (\i30 -> (x23[i30] F.* x23[i30]))) F./ fromi64 ed)
in (let x25 = (F.sqrt (x24 F.+ (one F./ fromi64 100000)))
in (imap1 ed (\i26 -> (((x23[i26] F.* (one F./ x25)) F.* wa[i26]) F.+ ba[i26])))))))))
in (let x7 = (imap1 sl (\i31 -> (imap1 ed (\i32 -> ((isum1 ed (\i33 -> (wqry[i32][i33] F.* x6[i31][i33]))) F.+ bqry[i32])))))
in (let x8 = (imap1 sl (\i34 -> (imap1 ed (\i35 -> ((isum1 ed (\i36 -> (wkey[i35][i36] F.* x6[i34][i36]))) F.+ bkey[i35])))))
in (let x9 = (imap1 sl (\i37 -> (imap1 ed (\i38 -> ((isum1 ed (\i39 -> (wval[i38][i39] F.* x6[i37][i39]))) F.+ bval[i38])))))
in (let x10 = (imap1 ah (\i40 -> (let x41 = (imap1 sl (\i43 -> (let x45 = (isoftmax1 sl (\i44 -> (((isum1 hd (\i47 -> (x7[i43][((i40 * hd) + i47)] F.* x8[i44][((i40 * hd) + i47)]))) F./ (F.sqrt(fromi64 hd))) F.+ mask[i43][i44])))
in (imap1 sl (\i46 -> x45[i46])))))
in (imap1 sl (\i42 -> (imap1 hd (\i48 -> (isum1 sl (\i49 -> (x41[i42][i49] F.* x9[i49][((i40 * hd) + i48)]))))))))))
in (let x11 = (imap1 sl (\i50 -> (imap1 ed (\i51 -> x10[(i51 / hd)][i50][(i51 % hd)]))))
in (let x12 = (imap1 sl (\i52 -> (imap1 ed (\i53 -> (x5[i52][i53] F.+ ((isum1 ed (\i54 -> (wo[i53][i54] F.* x11[i52][i54]))) F.+ bo[i53]))))))
in (let x13 = (imap1 sl (\i55 -> (let x56 = (imap1 ed (\i61 -> ((isum1 ed (\i62 -> x12[i55][i62])) F./ fromi64 ed)))
in (let x57 = (imap1 ed (\i63 -> (x12[i55][i63] F.+ (F.neg x56[i63]))))
in (let x58 = ((isum1 ed (\i64 -> (x57[i64] F.* x57[i64]))) F./ fromi64 ed)
in (let x59 = (F.sqrt (x58 F.+ (one F./ fromi64 100000)))
in (imap1 ed (\i60 -> (((x57[i60] F.* (one F./ x59)) F.* wm[i60]) F.+ bm[i60])))))))))
in (let x14 = (imap1 sl (\i65 -> (imap1 fd (\i66 -> ((isum1 ed (\i67 -> (wu[i66][i67] F.* x13[i65][i67]))) F.+ bu[i66])))))
in (let x15 = (imap2 sl fd (\i68 i69 -> ((x14[i68][i69] F./ fromi64 2) F.* (one F.+ (F.erf (x14[i68][i69] F.* (one F./ (F.sqrt (one F.+ one)))))))))
in (let x16 = (imap1 sl (\i70 -> (imap1 ed (\i71 -> (x12[i70][i71] F.+ ((isum1 fd (\i72 -> (wd[i71][i72] F.* x15[i70][i72]))) F.+ bd[i71]))))))
in (let x17 = (imap1 sl (\i73 -> (let x74 = (imap1 ed (\i79 -> ((isum1 ed (\i80 -> x16[i73][i80])) F./ fromi64 ed)))
in (let x75 = (imap1 ed (\i81 -> (x16[i73][i81] F.+ (F.neg x74[i81]))))
in (let x76 = ((isum1 ed (\i82 -> (x75[i82] F.* x75[i82]))) F./ fromi64 ed)
in (let x77 = (F.sqrt (x76 F.+ (one F./ fromi64 100000)))
in (imap1 ed (\i78 -> (((x75[i78] F.* (one F./ x77)) F.* wf[i78]) F.+ bf[i78])))))))))
in (imap1 sl (\i18 -> (imap1 vo (\i83 -> ((isum1 ed (\i84 -> (wt[i83][i84] F.* x17[i18][i84]))) F.+ bc[i83]))))))))))))))))))))
let x85 = (imap1 bs (\i86 -> (imap1 sl (\i87 -> (imap1 vo (\i88 -> (if ((i88 == target[i86][i87][0])) then x0[i86][i87] else zero)))))))
let x89 = (imap1 bs (\i90 -> (imap1 sl (\i91 -> (let x93 = (isoftmax1 vo (\i92 -> x3[i90][i91][i92]))
in (imap1 vo (\i94 -> x93[i94])))))))
let x95 = (imap1 bs (\i96 -> (imap1 sl (\i97 -> (imap1 vo (\i100 -> (F.neg (x85[i96][i97][i100] F.* (one F./ (let x99 = (isoftmax1 vo (\i98 -> x3[i96][i97][i98]))
in x99[i100]))))))))))
let x101 = (imap1 bs (\i102 -> (imap1 sl (\i103 -> (isum1 vo (\i104 -> (x95[i102][i103][i104] F.* x89[i102][i103][i104])))))))
let x105 = (imap1 bs (\i106 -> (imap1 sl (\i107 -> (imap1 vo (\i108 -> (x89[i106][i107][i108] F.* (x95[i106][i107][i108] F.+ (F.neg x101[i106][i107])))))))))
let x109 = (imap1 bs (\i110 -> (imap1 sl (\i111 -> (imap1 ed (\i112 -> (wp[pid[i110][i111][0]][i112] F.+ wt[tid[i110][i111][0]][i112])))))))
let x113 = (imap1 bs (\i114 -> (imap1 sl (\i115 -> (let x116 = (imap1 ed (\i121 -> ((isum1 ed (\i122 -> x109[i114][i115][i122])) F./ fromi64 ed)))
in (let x117 = (imap1 ed (\i123 -> (x109[i114][i115][i123] F.+ (F.neg x116[i123]))))
in (let x118 = ((isum1 ed (\i124 -> (x117[i124] F.* x117[i124]))) F./ fromi64 ed)
in (let x119 = (F.sqrt (x118 F.+ (one F./ fromi64 100000)))
in (imap1 ed (\i120 -> (((x117[i120] F.* (one F./ x119)) F.* wa[i120]) F.+ ba[i120])))))))))))
let x125 = (imap1 bs (\i126 -> (imap1 sl (\i127 -> (imap1 ed (\i128 -> ((isum1 ed (\i129 -> (wqry[i128][i129] F.* x113[i126][i127][i129]))) F.+ bqry[i128])))))))
let x130 = (imap1 bs (\i131 -> (imap1 sl (\i132 -> (imap1 ed (\i133 -> ((isum1 ed (\i134 -> (wkey[i133][i134] F.* x113[i131][i132][i134]))) F.+ bkey[i133])))))))
let x135 = (imap1 bs (\i136 -> (imap1 sl (\i137 -> (imap1 ed (\i138 -> ((isum1 ed (\i139 -> (wval[i138][i139] F.* x113[i136][i137][i139]))) F.+ bval[i138])))))))
let x140 = (imap1 bs (\i141 -> (imap1 ah (\i142 -> (let x143 = (imap1 sl (\i145 -> (let x147 = (isoftmax1 sl (\i146 -> (((isum1 hd (\i149 -> (x125[i141][i145][((i142 * hd) + i149)] F.* x130[i141][i146][((i142 * hd) + i149)]))) F./ (F.sqrt(fromi64 hd))) F.+ mask[i145][i146])))
in (imap1 sl (\i148 -> x147[i148])))))
in (imap1 sl (\i144 -> (imap1 hd (\i150 -> (isum1 sl (\i151 -> (x143[i144][i151] F.* x135[i141][i151][((i142 * hd) + i150)]))))))))))))
let x152 = (imap1 bs (\i153 -> (imap1 sl (\i154 -> (imap1 ed (\i155 -> x140[i153][(i155 / hd)][i154][(i155 % hd)]))))))
let x156 = (imap1 bs (\i157 -> (imap1 sl (\i158 -> (imap1 ed (\i159 -> (x109[i157][i158][i159] F.+ ((isum1 ed (\i160 -> (wo[i159][i160] F.* x152[i157][i158][i160]))) F.+ bo[i159]))))))))
let x161 = (imap1 bs (\i162 -> (imap1 sl (\i163 -> (let x164 = (imap1 ed (\i169 -> ((isum1 ed (\i170 -> x156[i162][i163][i170])) F./ fromi64 ed)))
in (let x165 = (imap1 ed (\i171 -> (x156[i162][i163][i171] F.+ (F.neg x164[i171]))))
in (let x166 = ((isum1 ed (\i172 -> (x165[i172] F.* x165[i172]))) F./ fromi64 ed)
in (let x167 = (F.sqrt (x166 F.+ (one F./ fromi64 100000)))
in (imap1 ed (\i168 -> (((x165[i168] F.* (one F./ x167)) F.* wm[i168]) F.+ bm[i168])))))))))))
let x173 = (imap1 bs (\i174 -> (imap1 sl (\i175 -> (imap1 fd (\i176 -> ((isum1 ed (\i177 -> (wu[i176][i177] F.* x161[i174][i175][i177]))) F.+ bu[i176])))))))
let x178 = (imap1 bs (\i179 -> (imap2 sl fd (\i180 i181 -> ((x173[i179][i180][i181] F./ fromi64 2) F.* (one F.+ (F.erf (x173[i179][i180][i181] F.* (one F./ (F.sqrt (one F.+ one)))))))))))
let x182 = (imap1 bs (\i183 -> (imap1 sl (\i184 -> (imap1 ed (\i185 -> (x156[i183][i184][i185] F.+ ((isum1 fd (\i186 -> (wd[i185][i186] F.* x178[i183][i184][i186]))) F.+ bd[i185]))))))))
let x187 = (imap1 bs (\i188 -> (imap1 sl (\i189 -> (let x190 = (imap1 ed (\i195 -> ((isum1 ed (\i196 -> x182[i188][i189][i196])) F./ fromi64 ed)))
in (let x191 = (imap1 ed (\i197 -> (x182[i188][i189][i197] F.+ (F.neg x190[i197]))))
in (let x192 = ((isum1 ed (\i198 -> (x191[i198] F.* x191[i198]))) F./ fromi64 ed)
in (let x193 = (F.sqrt (x192 F.+ (one F./ fromi64 100000)))
in (imap1 ed (\i194 -> (((x191[i194] F.* (one F./ x193)) F.* wf[i194]) F.+ bf[i194])))))))))))
let x199 = (imap1 bs (\i200 -> (imap1 sl (\i201 -> (imap1 ed (\i202 -> (isum1 vo (\i203 -> (wt[i203][i202] F.* x105[i200][i201][i203])))))))))
let x204 = (imap1 bs (\i205 -> (imap1 sl (\i206 -> (imap1 ed (\i207 -> ((isum1 ed (\i208 -> x182[i205][i206][i208])) F./ fromi64 ed)))))))
let x209 = (imap1 bs (\i210 -> (imap1 sl (\i211 -> (imap1 ed (\i212 -> (x182[i210][i211][i212] F.+ (F.neg x204[i210][i211][i212]))))))))
let x213 = (imap1 bs (\i214 -> (imap1 sl (\i215 -> (imap1 ed (\i216 -> (x209[i214][i215][i216] F.* x209[i214][i215][i216])))))))
let x217 = (imap1 bs (\i218 -> (imap1 sl (\i219 -> ((isum1 ed (\i220 -> x213[i218][i219][i220])) F./ fromi64 ed)))))
let x221 = (imap1 bs (\i222 -> (imap1 sl (\i223 -> (F.sqrt (x217[i222][i223] F.+ (one F./ fromi64 100000)))))))
let x224 = (imap1 bs (\i225 -> (imap1 sl (\i226 -> (isum1 ed (\i227 -> (F.neg ((one F./ x221[i225][i226]) F.* ((x209[i225][i226][i227] F.* (x199[i225][i226][i227] F.* wf[i227])) F.* (one F./ x221[i225][i226]))))))))))
let x228 = (imap1 bs (\i229 -> (imap1 sl (\i230 -> (x224[i229][i230] F.* (one F./ ((one F.+ one) F.* (F.sqrt (x217[i229][i230] F.+ (one F./ fromi64 100000))))))))))
let x231 = (imap1 bs (\i232 -> (imap1 sl (\i233 -> (imap1 ed (\i234 -> (x228[i232][i233] F./ fromi64 ed)))))))
let x235 = (imap1 bs (\i236 -> (imap1 sl (\i237 -> (imap1 ed (\i238 -> ((((x199[i236][i237][i238] F.* wf[i238]) F.* (one F./ x221[i236][i237])) F.+ (x209[i236][i237][i238] F.* x231[i236][i237][i238])) F.+ (x231[i236][i237][i238] F.* x209[i236][i237][i238]))))))))
let x239 = (imap1 bs (\i240 -> (imap1 sl (\i241 -> (imap1 ed (\i242 -> (F.neg x235[i240][i241][i242])))))))
let x243 = (imap1 bs (\i244 -> (imap1 sl (\i245 -> (imap1 ed (\i246 -> (x235[i244][i245][i246] F.+ (isum1 ed (\i247 -> (x239[i244][i245][i247] F./ fromi64 ed))))))))))
let x248 = (imap1 bs (\i249 -> (imap1 sl (\i250 -> (imap1 fd (\i251 -> (isum1 ed (\i252 -> (wd[i252][i251] F.* x243[i249][i250][i252])))))))))
let x253 = (imap1 bs (\i254 -> (imap2 sl fd (\i255 i256 -> (((((one F.+ one) F.* (one F./ (F.sqrt F.pi))) F.* ((F.exp (F.neg ((x173[i254][i255][i256] F.* (one F./ (F.sqrt (one F.+ one)))) F.* (x173[i254][i255][i256] F.* (one F./ (F.sqrt (one F.+ one))))))) F.* ((x173[i254][i255][i256] F./ fromi64 2) F.* x248[i254][i255][i256]))) F.* (one F./ (F.sqrt (one F.+ one)))) F.+ ((x248[i254][i255][i256] F.* (one F.+ (F.erf (x173[i254][i255][i256] F.* (one F./ (F.sqrt (one F.+ one))))))) F./ fromi64 2))))))
let x257 = (imap1 bs (\i258 -> (imap1 sl (\i259 -> (imap1 ed (\i260 -> (isum1 fd (\i261 -> (wu[i261][i260] F.* x253[i258][i259][i261])))))))))
let x262 = (imap1 bs (\i263 -> (imap1 sl (\i264 -> (imap1 ed (\i265 -> ((isum1 ed (\i266 -> x156[i263][i264][i266])) F./ fromi64 ed)))))))
let x267 = (imap1 bs (\i268 -> (imap1 sl (\i269 -> (imap1 ed (\i270 -> (x156[i268][i269][i270] F.+ (F.neg x262[i268][i269][i270]))))))))
let x271 = (imap1 bs (\i272 -> (imap1 sl (\i273 -> (imap1 ed (\i274 -> (x267[i272][i273][i274] F.* x267[i272][i273][i274])))))))
let x275 = (imap1 bs (\i276 -> (imap1 sl (\i277 -> ((isum1 ed (\i278 -> x271[i276][i277][i278])) F./ fromi64 ed)))))
let x279 = (imap1 bs (\i280 -> (imap1 sl (\i281 -> (F.sqrt (x275[i280][i281] F.+ (one F./ fromi64 100000)))))))
let x282 = (imap1 bs (\i283 -> (imap1 sl (\i284 -> (isum1 ed (\i285 -> (F.neg ((one F./ x279[i283][i284]) F.* ((x267[i283][i284][i285] F.* (x257[i283][i284][i285] F.* wm[i285])) F.* (one F./ x279[i283][i284]))))))))))
let x286 = (imap1 bs (\i287 -> (imap1 sl (\i288 -> (x282[i287][i288] F.* (one F./ ((one F.+ one) F.* (F.sqrt (x275[i287][i288] F.+ (one F./ fromi64 100000))))))))))
let x289 = (imap1 bs (\i290 -> (imap1 sl (\i291 -> (imap1 ed (\i292 -> (x286[i290][i291] F./ fromi64 ed)))))))
let x293 = (imap1 bs (\i294 -> (imap1 sl (\i295 -> (imap1 ed (\i296 -> ((((x257[i294][i295][i296] F.* wm[i296]) F.* (one F./ x279[i294][i295])) F.+ (x267[i294][i295][i296] F.* x289[i294][i295][i296])) F.+ (x289[i294][i295][i296] F.* x267[i294][i295][i296]))))))))
let x297 = (imap1 bs (\i298 -> (imap1 sl (\i299 -> (imap1 ed (\i300 -> (F.neg x293[i298][i299][i300])))))))
let x301 = (imap1 bs (\i302 -> (imap1 sl (\i303 -> (imap1 ed (\i304 -> (x243[i302][i303][i304] F.+ (x293[i302][i303][i304] F.+ (isum1 ed (\i305 -> (x297[i302][i303][i305] F./ fromi64 ed)))))))))))
let x306 = (imap1 bs (\i307 -> (imap1 sl (\i308 -> (imap1 ed (\i309 -> (isum1 ed (\i310 -> (wo[i310][i309] F.* x301[i307][i308][i310])))))))))
let x311 = (imap1 bs (\i312 -> (imap1 ah (\i313 -> (imap1 sl (\i314 -> (imap1 hd (\i315 -> x306[i312][i314][((i313 * hd) + i315)]))))))))
let x316 = (imap1 bs (\i317 -> (imap1 ah (\i318 -> (imap1 sl (\i319 -> (let x321 = (isoftmax1 sl (\i320 -> (((isum1 hd (\i323 -> (x125[i317][i319][((i318 * hd) + i323)] F.* x130[i317][i320][((i318 * hd) + i323)]))) F./ (F.sqrt(fromi64 hd))) F.+ mask[i319][i320])))
in (imap1 sl (\i322 -> x321[i322])))))))))
let x324 = (imap1 bs (\i325 -> (imap1 ah (\i326 -> (imap1 sl (\i327 -> (imap1 sl (\i328 -> (isum1 hd (\i329 -> (x311[i325][i326][i327][i329] F.* x135[i325][i328][((i326 * hd) + i329)])))))))))))
let x330 = (imap1 bs (\i331 -> (imap1 ah (\i332 -> (imap1 sl (\i333 -> (imap1 sl (\i334 -> x324[i331][i332][i333][i334]))))))))
let x335 = (imap1 bs (\i336 -> (imap1 ah (\i337 -> (imap1 sl (\i338 -> (isum1 sl (\i339 -> (x330[i336][i337][i338][i339] F.* x316[i336][i337][i338][i339])))))))))
let x340 = (imap1 bs (\i341 -> (imap1 sl (\i342 -> (imap1 ed (\i343 -> (isum1 sl (\i344 -> (x316[i341][(i343 / hd)][i344][i342] F.* x311[i341][(i343 / hd)][i344][(i343 % hd)])))))))))
let x345 = (imap1 bs (\i346 -> (imap1 sl (\i347 -> (imap1 ed (\i348 -> (isum1 sl (\i349 -> (x125[i346][i349][(((i348 / hd) * hd) + (i348 % hd))] F.* ((x316[i346][(i348 / hd)][i349][i347] F.* (x330[i346][(i348 / hd)][i349][i347] F.+ (F.neg x335[i346][(i348 / hd)][i349]))) F./ (F.sqrt(fromi64 hd))))))))))))
let x350 = (imap1 bs (\i351 -> (imap1 sl (\i352 -> (imap1 ed (\i353 -> (isum1 sl (\i354 -> (((x316[i351][(i353 / hd)][i352][i354] F.* (x330[i351][(i353 / hd)][i352][i354] F.+ (F.neg x335[i351][(i353 / hd)][i352]))) F./ (F.sqrt(fromi64 hd))) F.* x130[i351][i354][(((i353 / hd) * hd) + (i353 % hd))])))))))))
let x355 = (imap1 bs (\i356 -> (imap1 sl (\i357 -> (imap1 ed (\i358 -> (((isum1 ed (\i359 -> (wval[i359][i358] F.* x340[i356][i357][i359]))) F.+ (isum1 ed (\i360 -> (wkey[i360][i358] F.* x345[i356][i357][i360])))) F.+ (isum1 ed (\i361 -> (wqry[i361][i358] F.* x350[i356][i357][i361]))))))))))
let x362 = (imap1 bs (\i363 -> (imap1 sl (\i364 -> (imap1 ed (\i365 -> ((isum1 ed (\i366 -> x109[i363][i364][i366])) F./ fromi64 ed)))))))
let x367 = (imap1 bs (\i368 -> (imap1 sl (\i369 -> (imap1 ed (\i370 -> (x109[i368][i369][i370] F.+ (F.neg x362[i368][i369][i370]))))))))
let x371 = (imap1 bs (\i372 -> (imap1 sl (\i373 -> (imap1 ed (\i374 -> (x367[i372][i373][i374] F.* x367[i372][i373][i374])))))))
let x375 = (imap1 bs (\i376 -> (imap1 sl (\i377 -> ((isum1 ed (\i378 -> x371[i376][i377][i378])) F./ fromi64 ed)))))
let x379 = (imap1 bs (\i380 -> (imap1 sl (\i381 -> (F.sqrt (x375[i380][i381] F.+ (one F./ fromi64 100000)))))))
let x382 = (imap1 bs (\i383 -> (imap1 sl (\i384 -> (isum1 ed (\i385 -> (F.neg ((one F./ x379[i383][i384]) F.* ((x367[i383][i384][i385] F.* (x355[i383][i384][i385] F.* wa[i385])) F.* (one F./ x379[i383][i384]))))))))))
let x386 = (imap1 bs (\i387 -> (imap1 sl (\i388 -> (x382[i387][i388] F.* (one F./ ((one F.+ one) F.* (F.sqrt (x375[i387][i388] F.+ (one F./ fromi64 100000))))))))))
let x389 = (imap1 bs (\i390 -> (imap1 sl (\i391 -> (imap1 ed (\i392 -> (x386[i390][i391] F./ fromi64 ed)))))))
let x393 = (imap1 bs (\i394 -> (imap1 sl (\i395 -> (imap1 ed (\i396 -> ((((x355[i394][i395][i396] F.* wa[i396]) F.* (one F./ x379[i394][i395])) F.+ (x367[i394][i395][i396] F.* x389[i394][i395][i396])) F.+ (x389[i394][i395][i396] F.* x367[i394][i395][i396]))))))))
let x397 = (imap1 bs (\i398 -> (imap1 sl (\i399 -> (imap1 ed (\i400 -> (F.neg x393[i398][i399][i400])))))))
let x401 = (imap1 bs (\i402 -> (imap1 sl (\i403 -> (imap1 ed (\i404 -> (x301[i402][i403][i404] F.+ (x393[i402][i403][i404] F.+ (isum1 ed (\i405 -> (x397[i402][i403][i405] F./ fromi64 ed)))))))))))

let dwt = (imap1 vo (\i406 -> (imap1 ed (\i407 -> (isum1 bs (\i408 -> ((isum1 sl (\i409 -> (x105[i408][i409][i406] F.* x187[i408][i409][i407]))) F.+ (isum1 sl (\i410 -> (if ((i406 == tid[i408][i410][0])) then x401[i408][i410][i407] else zero))))))))))
let dwp = (imap1 ml (\i411 -> (imap1 ed (\i414 -> (isum1 bs (\i412 -> (isum1 sl (\i413 -> (if ((i411 == pid[i412][i413][0])) then x401[i412][i413][i414] else zero)))))))))
let dwa = (imap1 ed (\i415 -> (isum1 bs (\i416 -> (isum1 sl (\i417 -> ((x367[i416][i417][i415] F.* (one F./ x379[i416][i417])) F.* x355[i416][i417][i415])))))))
let dba = (imap1 ed (\i420 -> (isum1 bs (\i418 -> (isum1 sl (\i419 -> x355[i418][i419][i420]))))))
let dwqry = (imap1 ed (\i421 -> (imap1 ed (\i422 -> (isum1 bs (\i423 -> (isum1 sl (\i424 -> (x350[i423][i424][i421] F.* x113[i423][i424][i422])))))))))
let dwkey = (imap1 ed (\i425 -> (imap1 ed (\i426 -> (isum1 bs (\i427 -> (isum1 sl (\i428 -> (x345[i427][i428][i425] F.* x113[i427][i428][i426])))))))))
let dwval = (imap1 ed (\i429 -> (imap1 ed (\i430 -> (isum1 bs (\i431 -> (isum1 sl (\i432 -> (x340[i431][i432][i429] F.* x113[i431][i432][i430])))))))))
let dwo = (imap1 ed (\i433 -> (imap1 ed (\i434 -> (isum1 bs (\i435 -> (isum1 sl (\i436 -> (x301[i435][i436][i433] F.* x152[i435][i436][i434])))))))))
let dbqry = (imap1 ed (\i439 -> (isum1 bs (\i437 -> (isum1 sl (\i438 -> x350[i437][i438][i439]))))))
let dbkey = (imap1 ed (\i442 -> (isum1 bs (\i440 -> (isum1 sl (\i441 -> x345[i440][i441][i442]))))))
let dbval = (imap1 ed (\i445 -> (isum1 bs (\i443 -> (isum1 sl (\i444 -> x340[i443][i444][i445]))))))
let dbo = (imap1 ed (\i448 -> (isum1 bs (\i446 -> (isum1 sl (\i447 -> x301[i446][i447][i448]))))))
let dmask = (imap1 sl (\i449 -> (imap1 sl (\i450 -> (isum1 bs (\i451 -> (isum1 ah (\i452 -> (x316[i451][i452][i449][i450] F.* (x330[i451][i452][i449][i450] F.+ (F.neg x335[i451][i452][i449])))))))))))
let dwm = (imap1 ed (\i453 -> (isum1 bs (\i454 -> (isum1 sl (\i455 -> ((x267[i454][i455][i453] F.* (one F./ x279[i454][i455])) F.* x257[i454][i455][i453])))))))
let dbm = (imap1 ed (\i458 -> (isum1 bs (\i456 -> (isum1 sl (\i457 -> x257[i456][i457][i458]))))))
let dwu = (imap1 fd (\i459 -> (imap1 ed (\i460 -> (isum1 bs (\i461 -> (isum1 sl (\i462 -> (x253[i461][i462][i459] F.* x161[i461][i462][i460])))))))))
let dwd = (imap1 ed (\i463 -> (imap1 fd (\i464 -> (isum1 bs (\i465 -> (isum1 sl (\i466 -> (x243[i465][i466][i463] F.* x178[i465][i466][i464])))))))))
let dbu = (imap1 fd (\i469 -> (isum1 bs (\i467 -> (isum1 sl (\i468 -> x253[i467][i468][i469]))))))
let dbd = (imap1 ed (\i472 -> (isum1 bs (\i470 -> (isum1 sl (\i471 -> x243[i470][i471][i472]))))))
let dwf = (imap1 ed (\i473 -> (isum1 bs (\i474 -> (isum1 sl (\i475 -> ((x209[i474][i475][i473] F.* (one F./ x221[i474][i475])) F.* x199[i474][i475][i473])))))))
let dbf = (imap1 ed (\i478 -> (isum1 bs (\i476 -> (isum1 sl (\i477 -> x199[i476][i477][i478]))))))
let dbc = (imap1 vo (\i481 -> (isum1 bs (\i479 -> (isum1 sl (\i480 -> x105[i479][i480][i481]))))))

in (dwt, dwp, dwa, dba, dwqry, dbqry, dwkey, dbkey, dwval, dbval, dwo, dbo, dwm, dbm, dwu, dbu, dwd, dbd, dwf, dbf, dbc)
}

module nn64 = nn f64

type params [ml] [ed] [fd] [vo] =
  {
  wt   : [vo][ed]f64,                    -- token embeddings
  wp   : [ml][ed]f64,                    -- position embeddings
  wa   : [ed]f64    , ba   : [ed]f64,    -- attention normalization
  wqry : [ed][ed]f64, bqry : [ed]f64,    -- query weights
  wkey : [ed][ed]f64, bkey : [ed]f64,    -- key weights
  wval : [ed][ed]f64, bval : [ed]f64,    -- value weights
  wo   : [ed][ed]f64, bo   : [ed]f64,    -- output weights
  wm   : [ed]f64    , bm   : [ed]f64,    -- MLP normalization
  wu   : [fd][ed]f64, bu   : [fd]f64,    -- MLP up-projection
  wd   : [ed][fd]f64, bd   : [ed]f64,    -- MLP down-projection
  wf   : [ed]f64    , bf   : [ed]f64,    -- final normalization
  bc   : [vo]f64                         -- output projection
  }

entry to_params
    [ml] [ed] [fd] [vo]
    (wt: [vo][ed]f64)
    (wp: [ml][ed]f64)
    (wa: [ed]f64) (ba: [ed]f64)
    (wqry: [ed][ed]f64) (bqry: [ed]f64)
    (wkey: [ed][ed]f64) (bkey: [ed]f64)
    (wval: [ed][ed]f64) (bval: [ed]f64)
    (wo: [ed][ed]f64) (bo: [ed]f64)
    (wm: [ed]f64) (bm: [ed]f64)
    (wu: [fd][ed]f64) (bu: [fd]f64)
    (wd: [ed][fd]f64) (bd: [ed]f64)
    (wf: [ed]f64) (bf: [ed]f64)
    (bc: [vo]f64) : params [ml] [ed] [fd] [vo] =
  {wt, wp, wa, ba, wqry, bqry, wkey, bkey, wval, bval, wo, bo, wm, bm, wu, bu, wd, bd, wf, bf, bc}

def from_params [ml] [ed] [fd] [vo] (p : params [ml] [ed] [fd] [vo]) :
  (
  [vo][ed]f64, -- token embeddings
  [ml][ed]f64, -- position embeddings
  [ed]f64, [ed]f64, -- attention normalization
  [ed][ed]f64, [ed]f64, -- query weights
  [ed][ed]f64, [ed]f64, -- key weights
  [ed][ed]f64, [ed]f64, -- value weights
  [ed][ed]f64, [ed]f64, -- output weights
  [ed]f64, [ed]f64, -- MLP normalization
  [fd][ed]f64, [fd]f64, -- MLP up-projection
  [ed][fd]f64, [ed]f64, -- MLP down-projection
  [ed]f64, [ed]f64, -- final normalization
  [vo]f64  -- output projection
  ) =
  let {wt, wp, wa, ba, wqry, bqry, wkey, bkey, wval, bval, wo, bo, wm, bm, wu, bu, wd, bd, wf, bf, bc} = p
  in (wt, wp, wa, ba, wqry, bqry, wkey, bkey, wval, bval, wo, bo, wm, bm, wu, bu, wd, bd, wf, bf, bc)

entry forward [bs] [ml] [sl] [ed] [fd] [vo] ah hd (p : params [ml] [ed] [fd] [vo]) (tid : [bs][sl]i64) (pid : [bs][sl]i64) (mask : [sl][sl]f64) =
  let {wt, wp, wa, ba, wqry, bqry, wkey, bkey, wval, bval, wo, bo, wm, bm, wu, bu, wd, bd, wf, bf, bc} = p
   let tid' = (imap3 bs sl 1 (\i j _ -> tid[i][j]))
   let pid' = (imap3 bs sl 1 (\i j _ -> pid[i][j]))
   in (nn64.forward_seq ah hd wt wp wa ba wqry bqry wkey bkey wval bval wo bo mask wm bm wu bu wd bd wf bf bc tid' pid')

entry loss [bs] [ml] [sl] [ed] [fd] [vo] ah hd (p : params [ml] [ed] [fd] [vo]) (tid : [bs][sl]i64) (pid : [bs][sl]i64) (target : [bs][sl]i64) (mask : [sl][sl]f64) =
   let {wt, wp, wa, ba, wqry, bqry, wkey, bkey, wval, bval, wo, bo, wm, bm, wu, bu, wd, bd, wf, bf, bc} = p
   let tid' = (imap3 bs sl 1 (\i j _ -> tid[i][j]))
   let pid' = (imap3 bs sl 1 (\i j _ -> pid[i][j]))
   let target' = (imap3 bs sl 1 (\i j _ -> target[i][j]))
   in (nn64.cal_loss ah hd wt wp wa ba wqry bqry wkey bkey wval bval wo bo mask wm bm wu bu wd bd wf bf bc tid' pid' target')

#[unsafe] --DANGER: Is this correct?
def grad [bs] [ml] [sl] [ed] [fd] [vo] ah hd (p : params [ml] [ed] [fd] [vo]) (tid : [bs][sl]i64) (pid : [bs][sl]i64) (target : [bs][sl]i64) (mask : [sl][sl]f64) =
   let {wt, wp, wa, ba, wqry, bqry, wkey, bkey, wval, bval, wo, bo, wm, bm, wu, bu, wd, bd, wf, bf, bc} = p
   let tid' = (imap3 bs sl 1 (\i j _ -> tid[i][j]))
   let pid' = (imap3 bs sl 1 (\i j _ -> pid[i][j]))
   let target' = (imap3 bs sl 1 (\i j _ -> target[i][j]))
   let (dwt, dwp, dwa, dba, dwqry, dbqry, dwkey, dbkey, dwval, dbval, dwo, dbo, dwm, dbm, dwu, dbu, dwd, dbd, dwf, dbf, dbc) =
    #[unsafe] --DANGER: Is this correct?
    (nn64.grad ah hd wt wp wa ba wqry bqry wkey bkey wval bval wo bo mask wm bm wu bu wd bd wf bf bc tid' pid' target') :>
    (
    [vo][ed]f64,
    [ml][ed]f64,
    [ed]f64, [ed]f64,
    [ed][ed]f64, [ed]f64,
    [ed][ed]f64, [ed]f64,
    [ed][ed]f64, [ed]f64,
    [ed][ed]f64, [ed]f64,
    [ed]f64, [ed]f64,
    [fd][ed]f64, [fd]f64,
    [ed][fd]f64, [ed]f64,
    [ed]f64, [ed]f64,
    [vo]f64
    )
   in  (dwt, dwp, dwa, dba, dwqry, dbqry, dwkey, dbkey, dwval, dbval, dwo, dbo,  dwm, dbm, dwu, dbu, dwd, dbd, dwf, dbf, dbc)

#[unsafe] --DANGER: Is this correct?
def adam_opt1 [n]  (w : [n]f64) (mw : [n]f64) (vw : [n]f64)
  (dw : [n]f64) (step : i64) (lt_r : f64):
  ([n]f64, [n]f64, [n]f64) =
  let new_mw = imap1 n (\i -> 0.85 * mw[i] + ((1 - 0.85) * dw[i]))
  let new_vw = imap1 n (\i ->
    0.99 * vw[i] + ((1 - 0.99) * dw[i] * dw[i]))
  let m_hat = imap1 n (\i ->
    new_mw[i] / (1 - 0.85 ** ((nn64.fromi64 step) + 1)))
  let v_hat = imap1 n (\i ->
    new_vw[i] / (1 - (0.99 ** ((nn64.fromi64 step) + 1))))
  let new_w = imap1 n (\i ->
    w[i] - (lt_r * m_hat[i] / ((v_hat[i] ** 0.5) + 0.00000001)))
  in (new_w, new_mw, new_vw)

#[unsafe] --DANGER: Is this correct?
def adam_opt2 [n] [m] (w : [n][m]f64) (mw : [n][m]f64) (vw : [n][m]f64)
  (dw : [n][m]f64) (step : i64) (lt_r : f64):
  ([n][m]f64, [n][m]f64, [n][m]f64) =
  let new_mw = imap2 n m (\i j ->
    0.85 * mw[i][j] + ((1 - 0.85) * dw[i][j]))
  let new_vw = imap2 n m (\i j ->
    0.99 * vw[i][j] + ((1 - 0.99) * dw[i][j] * dw[i][j]))
  let m_hat = imap2 n m (\i j ->
    new_mw[i][j] / (1 - 0.85 ** ((nn64.fromi64 step) + 1)))
  let v_hat = imap2 n m (\i j ->
    new_vw[i][j] / (1 - (0.99 ** ((nn64.fromi64 step) + 1))))
  let new_w = imap2 n m (\i j ->
    w[i][j] - (lt_r * m_hat[i][j] / ((v_hat[i][j] ** 0.5) + 0.00000001)))
  in (new_w, new_mw, new_vw)

#[unsafe] --DANGER: Is this correct?
def adam_opt [ml] [ed] [fd] [vo] (p : params [ml] [ed] [fd] [vo]) (mp : params [ml] [ed] [fd] [vo]) (vp : params [ml] [ed] [fd] [vo])
  (dp : params [ml] [ed] [fd] [vo]) (step : i64) steps :
  (params [ml] [ed] [fd] [vo],  params [ml] [ed] [fd] [vo],  params [ml] [ed] [fd] [vo]) =
  let lt_r = 0.01 * (1 - (nn64.fromi64 step) / (nn64.fromi64 steps))
  let (wt, mwt, vwt) =
    adam_opt2 p.wt mp.wt vp.wt dp.wt step lt_r
  let (wp, mwp, vwp) =
    adam_opt2 p.wp mp.wp vp.wp dp.wp step lt_r

  let (wa, mwa, vwa) =
    adam_opt1 p.wa mp.wa vp.wa dp.wa step lt_r
  let (ba, mba, vba) =
    adam_opt1 p.ba mp.ba vp.ba dp.ba step lt_r

  let (wqry, mwqry, vwqry) =
    adam_opt2 p.wqry mp.wqry vp.wqry dp.wqry step lt_r
  let (bqry, mbqry, vbqry) =
    adam_opt1 p.bqry mp.bqry vp.bqry dp.bqry step lt_r
  let (wkey, mwkey, vwkey) =
    adam_opt2 p.wkey mp.wkey vp.wkey dp.wkey step lt_r
  let (bkey, mbkey, vbkey) =
    adam_opt1 p.bkey mp.bkey vp.bkey dp.bkey step lt_r
  let (wval, mwval, vwval) =
    adam_opt2 p.wval mp.wval vp.wval dp.wval step lt_r
  let (bval, mbval, vbval) =
    adam_opt1 p.bval mp.bval vp.bval dp.bval step lt_r
  let (wo, mwo, vwo) =
    adam_opt2 p.wo mp.wo vp.wo dp.wo step lt_r
  let (bo, mbo, vbo) =
    adam_opt1 p.bo mp.bo vp.bo dp.bo step lt_r

  let (wm, mwm, vwm) =
    adam_opt1 p.wm mp.wm vp.wm dp.wm step lt_r
  let (bm, mbm, vbm) =
    adam_opt1 p.bm mp.bm vp.bm dp.bm step lt_r

  let (wu, mwu, vwu) =
    adam_opt2 p.wu mp.wu vp.wu dp.wu step lt_r
  let (bu, mbu, vbu) =
    adam_opt1 p.bu mp.bu vp.bu dp.bu step lt_r
  let (wd, mwd, vwd) =
    adam_opt2 p.wd mp.wd vp.wd dp.wd step lt_r
  let (bd, mbd, vbd) =
    adam_opt1 p.bd mp.bd vp.bd dp.bd step lt_r
  -- let (wc, mwc, vwc) =
  --   adam_opt2 p.wc mp.wc vp.wc dp.wc step lt_r

  let (wf, mwf, vwf) =
    adam_opt1 p.wf mp.wf vp.wf dp.wf step lt_r
  let (bf, mbf, vbf) =
    adam_opt1 p.bf mp.bf vp.bf dp.bf step lt_r

  let (bc, mbc, vbc) =
    adam_opt1 p.bc mp.bc vp.bc dp.bc step lt_r

  let p'  = to_params wt wp wa ba wqry bqry wkey bkey wval bval wo bo wm bm wu bu wd bd wf bf bc
  let mp' = to_params mwt mwp mwa mba mwqry mbqry mwkey mbkey mwval mbval mwo mbo mwm mbm mwu mbu mwd mbd mwf mbf mbc
  let vp' = to_params vwt vwp vwa vba vwqry vbqry vwkey vbkey vwval vbval vwo vbo vwm vbm vwu vbu vwd vbd vwf vbf vbc
  in (p', mp', vp')

#[unsafe] --DANGER: Is this correct?
def cal_step [bs] [ml] [sl] [ed] [fd] [vo] ah hd (p : params [ml] [ed] [fd] [vo]) (mp : params [ml] [ed] [fd] [vo]) (vp : params [ml] [ed] [fd] [vo])
  (tid : [bs][sl]i64) (pid : [bs][sl]i64) (target : [bs][sl]i64)
  (mask : [sl][sl]f64)
  (step : i64) steps :
  (params [ml] [ed] [fd] [vo],  params [ml] [ed] [fd] [vo],  params [ml] [ed] [fd] [vo]) =
  -- cal gradient
  let (dwt, dwp, dwa, dba, dwqry, dbqry, dwkey, dbkey, dwval, dbval, dwo, dbo, dwm, dbm, dwu, dbu, dwd, dbd, dwf, dbf, dbc) =
    grad ah hd p tid pid target mask
  let dp = to_params dwt dwp dwa dba dwqry dbqry dwkey dbkey dwval dbval dwo dbo dwm dbm dwu dbu dwd dbd dwf dbf dbc
  -- cal new model weights
  let (p', mp', vp') =
    adam_opt p mp vp dp step steps
  in (p', mp', vp')

entry train [bs] [ml] [sl] [ed] [fd] [vo] [steps] ah hd (p : params [ml] [ed] [fd] [vo]) (mp : params [ml] [ed] [fd] [vo]) (vp : params [ml] [ed] [fd] [vo])
  (batches : [steps][bs][sl]i64) (pid : [bs][sl]i64) (targets : [steps][bs][sl]i64)
  (mask : [sl][sl]f64) =
  let (new_p, new_mp, new_vp) =
    loop (p', mp', vp') = (p, mp, vp)
    for step < steps do
      let batch = batches[step]
      let target = targets[step]
      let (p', mp', vp') = (cal_step ah hd p' mp' vp' batch pid target mask step steps)
      in (p', mp', vp')
  in ((from_params new_p), (from_params new_mp), (from_params new_vp))

entry zero_params sl ed fd vo : params [sl] [ed] [fd] [vo] =
  let wt = imap2 vo ed (\_ _ -> 0)
  let wp = imap2 sl ed (\_ _ -> 0)
  let wa = imap1 ed (\_ -> 0)
  let ba = imap1 ed (\_ -> 0)
  let wqry = imap2 ed ed (\_ _ -> 0)
  let bqry = imap1 ed (\_ -> 0)
  let wkey = imap2 ed ed (\_ _ -> 0)
  let bkey = imap1 ed (\_ -> 0)
  let wval = imap2 ed ed (\_ _ -> 0)
  let bval = imap1 ed (\_ -> 0)
  let wo = imap2 ed ed (\_ _ -> 0)
  let bo = imap1 ed (\_ -> 0)
  let wm = imap1 ed (\_ -> 0)
  let bm = imap1 ed (\_ -> 0)
  let wu = imap2 fd ed (\_ _ -> 0)
  let bu = imap1 fd (\_ -> 0)
  let wd = imap2 ed fd (\_ _ -> 0)
  let bd = imap1 ed (\_ -> 0)
  let wf = imap1 ed (\_ -> 0)
  let bf = imap1 ed (\_ -> 0)
  let bc = imap1 vo (\_ -> 0)
  in {wt, wp, wa, ba, wqry, bqry, wkey, bkey, wval, bval, wo, bo, wm, bm, wu, bu, wd, bd, wf, bf, bc}