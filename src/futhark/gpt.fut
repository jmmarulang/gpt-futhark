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
in (let x6 = (imap1 ah (\i38 -> (let x39 = (imap1 sl (\i41 -> (let x43 = (isoftmax1 sl (\i42 -> (((isum1 hd (\i45 -> (x3[i41][((i38 * hd) + i45)] F.* x4[i42][((i38 * hd) + i45)]))) F./ (F.sqrt (fromi64 hd))) F.+ mask[i41][i42])))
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
(let x0 = (imap1 bs (\i5 -> (let x6 = (imap1 15 (\i20 -> (imap1 16 (\i21 -> (wp[pid[i5][i20][0]][i21] F.+ wt[tid[i5][i20][0]][i21])))))
in (let x7 = (imap1 15 (\i22 -> (let x23 = (imap1 16 (\i29 -> ((isum1 16 (\i30 -> x6[i22][i30])) F./ fromi64 16)))
in (let x24 = (imap1 16 (\i31 -> (x6[i22][i31] F.+ (F.neg x23[i31]))))
in (let x25 = (imap1 16 (\i32 -> (x24[i32] F.* x24[i32])))
in (let x26 = ((isum1 16 (\i33 -> x25[i33])) F./ fromi64 16)
in (let x27 = (F.sqrt (x26 F.+ (one F./ fromi64 100000)))
in (imap1 16 (\i28 -> (((x24[i28] F.* (one F./ x27)) F.* wa[i28]) F.+ ba[i28]))))))))))
in (let x8 = (imap1 15 (\i34 -> (imap1 16 (\i35 -> ((isum1 16 (\i36 -> (wqry[i35][i36] F.* x7[i34][i36]))) F.+ bqry[i35])))))
in (let x9 = (imap1 15 (\i37 -> (imap1 16 (\i38 -> ((isum1 16 (\i39 -> (wkey[i38][i39] F.* x7[i37][i39]))) F.+ bkey[i38])))))
in (let x10 = (imap1 15 (\i40 -> (imap1 16 (\i41 -> ((isum1 16 (\i42 -> (wval[i41][i42] F.* x7[i40][i42]))) F.+ bval[i41])))))
in (let x11 = (imap1 4 (\i43 -> (let x44 = (imap1 15 (\i46 -> (let x48 = (isoftmax1 15 (\i47 -> (((isum1 4 (\i50 -> (x8[i46][((i43 * 4) + i50)] F.* x9[i47][((i43 * 4) + i50)]))) F./ fromi64 2) F.+ mask[i46][i47])))
in (imap1 15 (\i49 -> x48[i49])))))
in (imap1 15 (\i45 -> (imap1 4 (\i51 -> (isum1 15 (\i52 -> (x44[i45][i52] F.* x10[i52][((i43 * 4) + i51)]))))))))))
in (let x12 = (imap1 15 (\i53 -> (imap1 16 (\i54 -> x11[(i54 / 4)][i53][(i54 % 4)]))))
in (let x13 = (imap1 15 (\i55 -> (imap1 16 (\i56 -> (x6[i55][i56] F.+ ((isum1 16 (\i57 -> (wo[i56][i57] F.* x12[i55][i57]))) F.+ bo[i56]))))))
in (let x14 = (imap1 15 (\i58 -> (let x59 = (imap1 16 (\i65 -> ((isum1 16 (\i66 -> x13[i58][i66])) F./ fromi64 16)))
in (let x60 = (imap1 16 (\i67 -> (x13[i58][i67] F.+ (F.neg x59[i67]))))
in (let x61 = (imap1 16 (\i68 -> (x60[i68] F.* x60[i68])))
in (let x62 = ((isum1 16 (\i69 -> x61[i69])) F./ fromi64 16)
in (let x63 = (F.sqrt (x62 F.+ (one F./ fromi64 100000)))
in (imap1 16 (\i64 -> (((x60[i64] F.* (one F./ x63)) F.* wm[i64]) F.+ bm[i64]))))))))))
in (let x15 = (imap1 15 (\i70 -> (imap1 64 (\i71 -> ((isum1 16 (\i72 -> (wu[i71][i72] F.* x14[i70][i72]))) F.+ bu[i71])))))
in (let x16 = (imap2 15 64 (\i73 i74 -> ((x15[i73][i74] F./ fromi64 2) F.* (one F.+ (F.erf (x15[i73][i74] F.* (one F./ (F.sqrt (one F.+ one)))))))))
in (let x17 = (imap1 15 (\i75 -> (imap1 16 (\i76 -> (x13[i75][i76] F.+ ((isum1 64 (\i77 -> (wd[i76][i77] F.* x16[i75][i77]))) F.+ bd[i76]))))))
in (let x18 = (imap1 15 (\i78 -> (let x79 = (imap1 16 (\i85 -> ((isum1 16 (\i86 -> x17[i78][i86])) F./ fromi64 16)))
in (let x80 = (imap1 16 (\i87 -> (x17[i78][i87] F.+ (F.neg x79[i87]))))
in (let x81 = (imap1 16 (\i88 -> (x80[i88] F.* x80[i88])))
in (let x82 = ((isum1 16 (\i89 -> x81[i89])) F./ fromi64 16)
in (let x83 = (F.sqrt (x82 F.+ (one F./ fromi64 100000)))
in (imap1 16 (\i84 -> (((x80[i84] F.* (one F./ x83)) F.* wf[i84]) F.+ bf[i84]))))))))))
in (imap1 15 (\i19 -> (imap1 27 (\i90 -> ((isum1 16 (\i91 -> (wt[i90][i91] F.* x18[i19][i91]))) F.+ bc[i90]))))))))))))))))))))
in (let x1 = (imap1 bs (\i92 -> (imap1 15 (\i93 -> (imap1 27 (\i96 -> (F.neg (F.log (let x95 = (isoftmax1 27 (\i94 -> x0[i92][i93][i94]))
in x95[i96])))))))))
in (let x2 = (imap1 bs (\i97 -> (imap1 15 (\i98 -> x1[i97][i98][target[i97][i98][0]]))))
in ((isum2 bs 15 (\i3 i4 -> x2[i3][i4])) F./ fromi64 (bs * sl)))))

-- #[unsafe] --DANGER: Is this correct?
-- def grad
--   [bs] [sl] [ed] [fd] [vo]
--   (ah) (hd)
--   (wt: [vo][ed]real)
--   (wp: [sl][ed]real)
--   (wa: [ed]real) (ba: [ed]real)
--   (wqry: [ed][ed]real) (bqry: [ed]real)
--   (wkey: [ed][ed]real) (bkey: [ed]real)
--   (wval: [ed][ed]real) (bval: [ed]real)
--   (wo: [ed][ed]real) (bo: [ed]real)
--   (mask: [sl][sl]real)
--   (wm: [ed]real) (bm: [ed]real)
--   (wu: [fd][ed]real) (bu: [fd]real)
--   (wd: [ed][fd]real) (bd: [ed]real)
--   (wf: [ed]real) (bf: [ed]real)
--   (bc: [vo]real)
--   (ids: [bs][sl][1]i64)
--   (target: [bs][sl][vo]real) =
-- #[unsafe] --DANGER: Is this correct?
-- let x0 = (imap1 bs (\i1 -> (let x2 = (imap1 sl (\i16 -> (imap1 ed (\i17 -> (wp[i16][i17] F.+ wt[ids[i1][i16][0]][i17])))))
-- in (let x3 = (imap1 sl (\i18 -> (let x19 = (imap1 ed (\i24 -> ((isum1 ed (\i25 -> x2[i18][i25])) F./ fromi64 ed)))
-- in (let x20 = (imap1 ed (\i26 -> (x2[i18][i26] F.+ (F.neg x19[i26]))))
-- in (let x21 = ((isum1 ed (\i27 -> (x20[i27] F.* x20[i27]))) F./ fromi64 ed)
-- in (let x22 = (F.sqrt (x21 F.+ (one F./ fromi64 100000)))
-- in (imap1 ed (\i23 -> (((x20[i23] F.* (one F./ x22)) F.* wa[i23]) F.+ ba[i23])))))))))
-- in (let x4 = (imap1 sl (\i28 -> (imap1 ed (\i29 -> ((isum1 ed (\i30 -> (wqry[i29][i30] F.* x3[i28][i30]))) F.+ bqry[i29])))))
-- in (let x5 = (imap1 sl (\i31 -> (imap1 ed (\i32 -> ((isum1 ed (\i33 -> (wkey[i32][i33] F.* x3[i31][i33]))) F.+ bkey[i32])))))
-- in (let x6 = (imap1 sl (\i34 -> (imap1 ed (\i35 -> ((isum1 ed (\i36 -> (wval[i35][i36] F.* x3[i34][i36]))) F.+ bval[i35])))))
-- in (let x7 = (imap1 ah (\i37 -> (let x38 = (imap1 sl (\i40 -> (let x42 = (isoftmax1 sl (\i41 -> (((isum1 hd (\i44 -> (x4[i40][((i37 * hd) + i44)] F.* x5[i41][((i37 * hd) + i44)]))) F./ (F.sqrt (fromi64 hd))) F.+ mask[i40][i41])))
-- in (imap1 sl (\i43 -> x42[i43])))))
-- in (imap1 sl (\i39 -> (imap1 hd (\i45 -> (isum1 sl (\i46 -> (x38[i39][i46] F.* x6[i46][((i37 * hd) + i45)]))))))))))
-- in (let x8 = (imap1 sl (\i47 -> (imap1 ed (\i48 -> x7[(i48 / hd)][i47][(i48 % hd)]))))
-- in (let x9 = (imap1 sl (\i49 -> (imap1 ed (\i50 -> (x2[i49][i50] F.+ ((isum1 ed (\i51 -> (wo[i50][i51] F.* x8[i49][i51]))) F.+ bo[i50]))))))
-- in (let x10 = (imap1 sl (\i52 -> (let x53 = (imap1 ed (\i58 -> ((isum1 ed (\i59 -> x9[i52][i59])) F./ fromi64 ed)))
-- in (let x54 = (imap1 ed (\i60 -> (x9[i52][i60] F.+ (F.neg x53[i60]))))
-- in (let x55 = ((isum1 ed (\i61 -> (x54[i61] F.* x54[i61]))) F./ fromi64 ed)
-- in (let x56 = (F.sqrt (x55 F.+ (one F./ fromi64 100000)))
-- in (imap1 ed (\i57 -> (((x54[i57] F.* (one F./ x56)) F.* wm[i57]) F.+ bm[i57])))))))))
-- in (let x11 = (imap1 sl (\i62 -> (imap1 fd (\i63 -> ((isum1 ed (\i64 -> (wu[i63][i64] F.* x10[i62][i64]))) F.+ bu[i63])))))
-- in (let x12 = (imap2 sl fd (\i65 i66 -> ((x11[i65][i66] F./ fromi64 2) F.* (one F.+ (F.erf (x11[i65][i66] F.* (one F./ (F.sqrt (one F.+ one)))))))))
-- in (let x13 = (imap1 sl (\i67 -> (imap1 ed (\i68 -> (x9[i67][i68] F.+ ((isum1 fd (\i69 -> (wd[i68][i69] F.* x12[i67][i69]))) F.+ bd[i68]))))))
-- in (let x14 = (imap1 sl (\i70 -> (let x71 = (imap1 ed (\i76 -> ((isum1 ed (\i77 -> x13[i70][i77])) F./ fromi64 ed)))
-- in (let x72 = (imap1 ed (\i78 -> (x13[i70][i78] F.+ (F.neg x71[i78]))))
-- in (let x73 = ((isum1 ed (\i79 -> (x72[i79] F.* x72[i79]))) F./ fromi64 ed)
-- in (let x74 = (F.sqrt (x73 F.+ (one F./ fromi64 100000)))
-- in (imap1 ed (\i75 -> (((x72[i75] F.* (one F./ x74)) F.* wf[i75]) F.+ bf[i75])))))))))
-- in (imap1 sl (\i15 -> (imap1 vo (\i80 -> ((isum1 ed (\i81 -> (wt[i80][i81] F.* x14[i15][i81]))) F.+ bc[i80]))))))))))))))))))))
-- let x82 = (imap3 bs sl vo (\i83 i84 i85 -> (one F./ fromi64 (bs * sl))))
-- let x86 = (imap1 bs (\i87 -> (imap1 sl (\i88 -> (let x90 = (isoftmax1 vo (\i89 -> x0[i87][i88][i89]))
-- in (imap1 vo (\i91 -> x90[i91])))))))
-- let x92 = (imap1 bs (\i93 -> (imap1 sl (\i94 -> (imap1 vo (\i97 -> (F.neg ((target[i93][i94][i97] F.* x82[i93][i94][i97]) F.* (one F./ (let x96 = (isoftmax1 vo (\i95 -> x0[i93][i94][i95]))
-- in x96[i97]))))))))))
-- let x98 = (imap1 bs (\i99 -> (imap1 sl (\i100 -> (isum1 vo (\i101 -> (x92[i99][i100][i101] F.* x86[i99][i100][i101])))))))
-- let x102 = (imap1 bs (\i103 -> (imap1 sl (\i104 -> (imap1 vo (\i105 -> (x86[i103][i104][i105] F.* (x92[i103][i104][i105] F.+ (F.neg x98[i103][i104])))))))))
-- let x106 = (imap1 bs (\i107 -> (imap1 sl (\i108 -> (imap1 ed (\i109 -> (wp[i108][i109] F.+ wt[ids[i107][i108][0]][i109])))))))
-- let x110 = (imap1 bs (\i111 -> (imap1 sl (\i112 -> (let x113 = (imap1 ed (\i118 -> ((isum1 ed (\i119 -> x106[i111][i112][i119])) F./ fromi64 ed)))
-- in (let x114 = (imap1 ed (\i120 -> (x106[i111][i112][i120] F.+ (F.neg x113[i120]))))
-- in (let x115 = ((isum1 ed (\i121 -> (x114[i121] F.* x114[i121]))) F./ fromi64 ed)
-- in (let x116 = (F.sqrt (x115 F.+ (one F./ fromi64 100000)))
-- in (imap1 ed (\i117 -> (((x114[i117] F.* (one F./ x116)) F.* wa[i117]) F.+ ba[i117])))))))))))
-- let x122 = (imap1 bs (\i123 -> (imap1 sl (\i124 -> (imap1 ed (\i125 -> ((isum1 ed (\i126 -> (wqry[i125][i126] F.* x110[i123][i124][i126]))) F.+ bqry[i125])))))))
-- let x127 = (imap1 bs (\i128 -> (imap1 sl (\i129 -> (imap1 ed (\i130 -> ((isum1 ed (\i131 -> (wkey[i130][i131] F.* x110[i128][i129][i131]))) F.+ bkey[i130])))))))
-- let x132 = (imap1 bs (\i133 -> (imap1 sl (\i134 -> (imap1 ed (\i135 -> ((isum1 ed (\i136 -> (wval[i135][i136] F.* x110[i133][i134][i136]))) F.+ bval[i135])))))))
-- let x137 = (imap1 bs (\i138 -> (imap1 ah (\i139 -> (let x140 = (imap1 sl (\i142 -> (let x144 = (isoftmax1 sl (\i143 -> (((isum1 hd (\i146 -> (x122[i138][i142][((i139 * hd) + i146)] F.* x127[i138][i143][((i139 * hd) + i146)]))) F./ F.sqrt (fromi64 hd)) F.+ mask[i142][i143])))
-- in (imap1 sl (\i145 -> x144[i145])))))
-- in (imap1 sl (\i141 -> (imap1 hd (\i147 -> (isum1 sl (\i148 -> (x140[i141][i148] F.* x132[i138][i148][((i139 * hd) + i147)]))))))))))))
-- let x149 = (imap1 bs (\i150 -> (imap1 sl (\i151 -> (imap1 ed (\i152 -> x137[i150][(i152 / hd)][i151][(i152 % hd)]))))))
-- let x153 = (imap1 bs (\i154 -> (imap1 sl (\i155 -> (imap1 ed (\i156 -> (x106[i154][i155][i156] F.+ ((isum1 ed (\i157 -> (wo[i156][i157] F.* x149[i154][i155][i157]))) F.+ bo[i156]))))))))
-- let x158 = (imap1 bs (\i159 -> (imap1 sl (\i160 -> (let x161 = (imap1 ed (\i166 -> ((isum1 ed (\i167 -> x153[i159][i160][i167])) F./ fromi64 ed)))
-- in (let x162 = (imap1 ed (\i168 -> (x153[i159][i160][i168] F.+ (F.neg x161[i168]))))
-- in (let x163 = ((isum1 ed (\i169 -> (x162[i169] F.* x162[i169]))) F./ fromi64 ed)
-- in (let x164 = (F.sqrt (x163 F.+ (one F./ fromi64 100000)))
-- in (imap1 ed (\i165 -> (((x162[i165] F.* (one F./ x164)) F.* wm[i165]) F.+ bm[i165])))))))))))
-- let x170 = (imap1 bs (\i171 -> (imap1 sl (\i172 -> (imap1 fd (\i173 -> ((isum1 ed (\i174 -> (wu[i173][i174] F.* x158[i171][i172][i174]))) F.+ bu[i173])))))))
-- let x175 = (imap1 bs (\i176 -> (imap2 sl fd (\i177 i178 -> ((x170[i176][i177][i178] F./ fromi64 2) F.* (one F.+ (F.erf (x170[i176][i177][i178] F.* (one F./ (F.sqrt (one F.+ one)))))))))))
-- let x179 = (imap1 bs (\i180 -> (imap1 sl (\i181 -> (imap1 ed (\i182 -> (x153[i180][i181][i182] F.+ ((isum1 fd (\i183 -> (wd[i182][i183] F.* x175[i180][i181][i183]))) F.+ bd[i182]))))))))
-- let x184 = (imap1 bs (\i185 -> (imap1 sl (\i186 -> (let x187 = (imap1 ed (\i192 -> ((isum1 ed (\i193 -> x179[i185][i186][i193])) F./ fromi64 ed)))
-- in (let x188 = (imap1 ed (\i194 -> (x179[i185][i186][i194] F.+ (F.neg x187[i194]))))
-- in (let x189 = ((isum1 ed (\i195 -> (x188[i195] F.* x188[i195]))) F./ fromi64 ed)
-- in (let x190 = (F.sqrt (x189 F.+ (one F./ fromi64 100000)))
-- in (imap1 ed (\i191 -> (((x188[i191] F.* (one F./ x190)) F.* wf[i191]) F.+ bf[i191])))))))))))
-- let x196 = (imap1 bs (\i197 -> (imap1 sl (\i198 -> (imap1 ed (\i199 -> (isum1 vo (\i200 -> (wt[i200][i199] F.* x102[i197][i198][i200])))))))))
-- let x201 = (imap1 bs (\i202 -> (imap1 sl (\i203 -> (imap1 ed (\i204 -> ((isum1 ed (\i205 -> x179[i202][i203][i205])) F./ fromi64 ed)))))))
-- let x206 = (imap1 bs (\i207 -> (imap1 sl (\i208 -> (imap1 ed (\i209 -> (x179[i207][i208][i209] F.+ (F.neg x201[i207][i208][i209]))))))))
-- let x210 = (imap1 bs (\i211 -> (imap1 sl (\i212 -> (imap1 ed (\i213 -> (x206[i211][i212][i213] F.* x206[i211][i212][i213])))))))
-- let x214 = (imap1 bs (\i215 -> (imap1 sl (\i216 -> ((isum1 ed (\i217 -> x210[i215][i216][i217])) F./ fromi64 ed)))))
-- let x218 = (imap1 bs (\i219 -> (imap1 sl (\i220 -> (F.sqrt (x214[i219][i220] F.+ (one F./ fromi64 100000)))))))
-- let x221 = (imap1 bs (\i222 -> (imap1 sl (\i223 -> (F.neg ((one F./ x218[i222][i223]) F.* ((isum1 ed (\i224 -> (x206[i222][i223][i224] F.* (x196[i222][i223][i224] F.* wf[i224])))) F.* (one F./ x218[i222][i223]))))))))
-- let x225 = (imap1 bs (\i226 -> (imap1 sl (\i227 -> (x221[i226][i227] F.* (one F./ ((one F.+ one) F.* (F.sqrt (x214[i226][i227] F.+ (one F./ fromi64 100000))))))))))
-- let x228 = (imap1 bs (\i229 -> (imap1 sl (\i230 -> (imap1 ed (\i231 -> (x225[i229][i230] F./ fromi64 ed)))))))
-- let x232 = (imap1 bs (\i233 -> (imap1 sl (\i234 -> (imap1 ed (\i235 -> ((((x196[i233][i234][i235] F.* wf[i235]) F.* (one F./ x218[i233][i234])) F.+ (x206[i233][i234][i235] F.* x228[i233][i234][i235])) F.+ (x228[i233][i234][i235] F.* x206[i233][i234][i235]))))))))
-- let x236 = (imap1 bs (\i237 -> (imap1 sl (\i238 -> (imap1 ed (\i239 -> (F.neg x232[i237][i238][i239])))))))
-- let x240 = (imap1 bs (\i241 -> (imap1 sl (\i242 -> (imap1 ed (\i243 -> (x232[i241][i242][i243] F.+ (isum1 ed (\i244 -> (x236[i241][i242][i244] F./ fromi64 ed))))))))))
-- let x245 = (imap1 bs (\i246 -> (imap1 sl (\i247 -> (imap1 fd (\i248 -> (isum1 ed (\i249 -> (wd[i249][i248] F.* x240[i246][i247][i249])))))))))
-- let x250 = (imap1 bs (\i251 -> (imap2 sl fd (\i252 i253 -> (((((one F.+ one) F.* (one F./ (F.sqrt F.pi))) F.* ((F.exp (F.neg ((x170[i251][i252][i253] F.* (one F./ (F.sqrt (one F.+ one)))) F.* (x170[i251][i252][i253] F.* (one F./ (F.sqrt (one F.+ one))))))) F.* ((x170[i251][i252][i253] F./ fromi64 2) F.* x245[i251][i252][i253]))) F.* (one F./ (F.sqrt (one F.+ one)))) F.+ ((x245[i251][i252][i253] F.* (one F.+ (F.erf (x170[i251][i252][i253] F.* (one F./ (F.sqrt (one F.+ one))))))) F./ fromi64 2))))))
-- let x254 = (imap1 bs (\i255 -> (imap1 sl (\i256 -> (imap1 ed (\i257 -> (isum1 fd (\i258 -> (wu[i258][i257] F.* x250[i255][i256][i258])))))))))
-- let x259 = (imap1 bs (\i260 -> (imap1 sl (\i261 -> (imap1 ed (\i262 -> ((isum1 ed (\i263 -> x153[i260][i261][i263])) F./ fromi64 ed)))))))
-- let x264 = (imap1 bs (\i265 -> (imap1 sl (\i266 -> (imap1 ed (\i267 -> (x153[i265][i266][i267] F.+ (F.neg x259[i265][i266][i267]))))))))
-- let x268 = (imap1 bs (\i269 -> (imap1 sl (\i270 -> (imap1 ed (\i271 -> (x264[i269][i270][i271] F.* x264[i269][i270][i271])))))))
-- let x272 = (imap1 bs (\i273 -> (imap1 sl (\i274 -> ((isum1 ed (\i275 -> x268[i273][i274][i275])) F./ fromi64 ed)))))
-- let x276 = (imap1 bs (\i277 -> (imap1 sl (\i278 -> (F.sqrt (x272[i277][i278] F.+ (one F./ fromi64 100000)))))))
-- let x279 = (imap1 bs (\i280 -> (imap1 sl (\i281 -> (F.neg ((one F./ x276[i280][i281]) F.* ((isum1 ed (\i282 -> (x264[i280][i281][i282] F.* (x254[i280][i281][i282] F.* wm[i282])))) F.* (one F./ x276[i280][i281]))))))))
-- let x283 = (imap1 bs (\i284 -> (imap1 sl (\i285 -> (x279[i284][i285] F.* (one F./ ((one F.+ one) F.* (F.sqrt (x272[i284][i285] F.+ (one F./ fromi64 100000))))))))))
-- let x286 = (imap1 bs (\i287 -> (imap1 sl (\i288 -> (imap1 ed (\i289 -> (x283[i287][i288] F./ fromi64 ed)))))))
-- let x290 = (imap1 bs (\i291 -> (imap1 sl (\i292 -> (imap1 ed (\i293 -> ((((x254[i291][i292][i293] F.* wm[i293]) F.* (one F./ x276[i291][i292])) F.+ (x264[i291][i292][i293] F.* x286[i291][i292][i293])) F.+ (x286[i291][i292][i293] F.* x264[i291][i292][i293]))))))))
-- let x294 = (imap1 bs (\i295 -> (imap1 sl (\i296 -> (imap1 ed (\i297 -> (F.neg x290[i295][i296][i297])))))))
-- let x298 = (imap1 bs (\i299 -> (imap1 sl (\i300 -> (imap1 ed (\i301 -> (x240[i299][i300][i301] F.+ (x290[i299][i300][i301] F.+ (isum1 ed (\i302 -> (x294[i299][i300][i302] F./ fromi64 ed)))))))))))
-- let x303 = (imap1 bs (\i304 -> (imap1 sl (\i305 -> (imap1 ed (\i306 -> (isum1 ed (\i307 -> (wo[i307][i306] F.* x298[i304][i305][i307])))))))))
-- let x308 = (imap1 bs (\i309 -> (imap1 ah (\i310 -> (imap1 sl (\i311 -> (imap1 hd (\i312 -> x303[i309][i311][((i310 * hd) + i312)]))))))))
-- let x313 = (imap1 bs (\i314 -> (imap1 ah (\i315 -> (imap1 sl (\i316 -> (let x318 = (isoftmax1 sl (\i317 -> (((isum1 hd (\i320 -> (x122[i314][i316][((i315 * hd) + i320)] F.* x127[i314][i317][((i315 * hd) + i320)]))) F./ F.sqrt (fromi64 hd)) F.+ mask[i316][i317])))
-- in (imap1 sl (\i319 -> x318[i319])))))))))
-- let x321 = (imap1 bs (\i322 -> (imap1 ah (\i323 -> (imap1 sl (\i324 -> (imap1 sl (\i325 -> (isum1 hd (\i326 -> (x308[i322][i323][i324][i326] F.* x132[i322][i325][((i323 * hd) + i326)])))))))))))
-- let x327 = (imap1 bs (\i328 -> (imap1 ah (\i329 -> (imap1 sl (\i330 -> (imap1 sl (\i331 -> x321[i328][i329][i330][i331]))))))))
-- let x332 = (imap1 bs (\i333 -> (imap1 ah (\i334 -> (imap1 sl (\i335 -> (isum1 sl (\i336 -> (x327[i333][i334][i335][i336] F.* x313[i333][i334][i335][i336])))))))))
-- let x337 = (imap1 bs (\i338 -> (imap1 sl (\i339 -> (imap1 ed (\i340 -> (isum1 sl (\i341 -> (x313[i338][(i340 / hd)][i341][i339] F.* x308[i338][(i340 / hd)][i341][(i340 % hd)])))))))))
-- let x342 = (imap1 bs (\i343 -> (imap1 sl (\i344 -> (imap1 ed (\i345 -> (isum1 sl (\i346 -> (x122[i343][i346][(((i345 / hd) * hd) + (i345 % hd))] F.* ((x313[i343][(i345 / hd)][i346][i344] F.* (x327[i343][(i345 / hd)][i346][i344] F.+ (F.neg x332[i343][(i345 / hd)][i346]))) F./ F.sqrt (fromi64 hd)))))))))))
-- let x347 = (imap1 bs (\i348 -> (imap1 sl (\i349 -> (imap1 ed (\i350 -> (isum1 sl (\i351 -> (((x313[i348][(i350 / hd)][i349][i351] F.* (x327[i348][(i350 / hd)][i349][i351] F.+ (F.neg x332[i348][(i350 / hd)][i349]))) F./ F.sqrt (fromi64 hd)) F.* x127[i348][i351][(((i350 / hd) * hd) + (i350 % hd))])))))))))
-- let x352 = (imap1 bs (\i353 -> (imap1 sl (\i354 -> (imap1 ed (\i355 -> (((isum1 ed (\i356 -> (wval[i356][i355] F.* x337[i353][i354][i356]))) F.+ (isum1 ed (\i357 -> (wkey[i357][i355] F.* x342[i353][i354][i357])))) F.+ (isum1 ed (\i358 -> (wqry[i358][i355] F.* x347[i353][i354][i358]))))))))))
-- let x359 = (imap1 bs (\i360 -> (imap1 sl (\i361 -> (imap1 ed (\i362 -> ((isum1 ed (\i363 -> x106[i360][i361][i363])) F./ fromi64 ed)))))))
-- let x364 = (imap1 bs (\i365 -> (imap1 sl (\i366 -> (imap1 ed (\i367 -> (x106[i365][i366][i367] F.+ (F.neg x359[i365][i366][i367]))))))))
-- let x368 = (imap1 bs (\i369 -> (imap1 sl (\i370 -> (imap1 ed (\i371 -> (x364[i369][i370][i371] F.* x364[i369][i370][i371])))))))
-- let x372 = (imap1 bs (\i373 -> (imap1 sl (\i374 -> ((isum1 ed (\i375 -> x368[i373][i374][i375])) F./ fromi64 ed)))))
-- let x376 = (imap1 bs (\i377 -> (imap1 sl (\i378 -> (F.sqrt (x372[i377][i378] F.+ (one F./ fromi64 100000)))))))
-- let x379 = (imap1 bs (\i380 -> (imap1 sl (\i381 -> (F.neg ((one F./ x376[i380][i381]) F.* ((isum1 ed (\i382 -> (x364[i380][i381][i382] F.* (x352[i380][i381][i382] F.* wa[i382])))) F.* (one F./ x376[i380][i381]))))))))
-- let x383 = (imap1 bs (\i384 -> (imap1 sl (\i385 -> (x379[i384][i385] F.* (one F./ ((one F.+ one) F.* (F.sqrt (x372[i384][i385] F.+ (one F./ fromi64 100000))))))))))
-- let x386 = (imap1 bs (\i387 -> (imap1 sl (\i388 -> (imap1 ed (\i389 -> (x383[i387][i388] F./ fromi64 ed)))))))
-- let x390 = (imap1 bs (\i391 -> (imap1 sl (\i392 -> (imap1 ed (\i393 -> ((((x352[i391][i392][i393] F.* wa[i393]) F.* (one F./ x376[i391][i392])) F.+ (x364[i391][i392][i393] F.* x386[i391][i392][i393])) F.+ (x386[i391][i392][i393] F.* x364[i391][i392][i393]))))))))
-- let x394 = (imap1 bs (\i395 -> (imap1 sl (\i396 -> (imap1 ed (\i397 -> (F.neg x390[i395][i396][i397])))))))
-- let x398 = (imap1 bs (\i399 -> (imap1 sl (\i400 -> (imap1 ed (\i401 -> (x298[i399][i400][i401] F.+ (x390[i399][i400][i401] F.+ (isum1 ed (\i402 -> (x394[i399][i400][i402] F./ fromi64 ed)))))))))))

-- let dwt = (imap1 vo (\i403 -> (imap1 ed (\i404 -> (isum1 bs (\i405 -> ((isum1 sl (\i406 -> (x102[i405][i406][i403] F.* x184[i405][i406][i404]))) F.+ (isum1 sl (\i407 -> (if ((i403 == ids[i405][i407][0])) then x398[i405][i407][i404] else zero))))))))))
-- let dwp = (imap2 sl ed (\i409 i410 -> (isum1 bs (\i408 -> x398[i408][i409][i410]))))
-- let dwa = (imap1 ed (\i411 -> (isum1 bs (\i412 -> (isum1 sl (\i413 -> ((x364[i412][i413][i411] F.* (one F./ x376[i412][i413])) F.* x352[i412][i413][i411])))))))
-- let dba = (imap1 ed (\i416 -> (isum1 bs (\i414 -> (isum1 sl (\i415 -> x352[i414][i415][i416]))))))
-- let dwqry = (imap1 ed (\i417 -> (imap1 ed (\i418 -> (isum1 bs (\i419 -> (isum1 sl (\i420 -> (x347[i419][i420][i417] F.* x110[i419][i420][i418])))))))))
-- let dwkey = (imap1 ed (\i421 -> (imap1 ed (\i422 -> (isum1 bs (\i423 -> (isum1 sl (\i424 -> (x342[i423][i424][i421] F.* x110[i423][i424][i422])))))))))
-- let dwval = (imap1 ed (\i425 -> (imap1 ed (\i426 -> (isum1 bs (\i427 -> (isum1 sl (\i428 -> (x337[i427][i428][i425] F.* x110[i427][i428][i426])))))))))
-- let dwo = (imap1 ed (\i429 -> (imap1 ed (\i430 -> (isum1 bs (\i431 -> (isum1 sl (\i432 -> (x298[i431][i432][i429] F.* x149[i431][i432][i430])))))))))
-- let dbqry = (imap1 ed (\i435 -> (isum1 bs (\i433 -> (isum1 sl (\i434 -> x347[i433][i434][i435]))))))
-- let dbkey = (imap1 ed (\i438 -> (isum1 bs (\i436 -> (isum1 sl (\i437 -> x342[i436][i437][i438]))))))
-- let dbval = (imap1 ed (\i441 -> (isum1 bs (\i439 -> (isum1 sl (\i440 -> x337[i439][i440][i441]))))))
-- let dbo = (imap1 ed (\i444 -> (isum1 bs (\i442 -> (isum1 sl (\i443 -> x298[i442][i443][i444]))))))
-- let dmask = (imap1 sl (\i445 -> (imap1 sl (\i448 -> (isum1 bs (\i446 -> (isum1 ah (\i447 -> (x313[i446][i447][i445][i448] F.* (x327[i446][i447][i445][i448] F.+ (F.neg x332[i446][i447][i445])))))))))))
-- let dwm = (imap1 ed (\i449 -> (isum1 bs (\i450 -> (isum1 sl (\i451 -> ((x264[i450][i451][i449] F.* (one F./ x276[i450][i451])) F.* x254[i450][i451][i449])))))))
-- let dbm = (imap1 ed (\i454 -> (isum1 bs (\i452 -> (isum1 sl (\i453 -> x254[i452][i453][i454]))))))
-- let dwu = (imap1 fd (\i455 -> (imap1 ed (\i456 -> (isum1 bs (\i457 -> (isum1 sl (\i458 -> (x250[i457][i458][i455] F.* x158[i457][i458][i456])))))))))
-- let dwd = (imap1 ed (\i459 -> (imap1 fd (\i460 -> (isum1 bs (\i461 -> (isum1 sl (\i462 -> (x240[i461][i462][i459] F.* x175[i461][i462][i460])))))))))
-- let dbu = (imap1 fd (\i465 -> (isum1 bs (\i463 -> (isum1 sl (\i464 -> x250[i463][i464][i465]))))))
-- let dbd = (imap1 ed (\i468 -> (isum1 bs (\i466 -> (isum1 sl (\i467 -> x240[i466][i467][i468]))))))
-- let dwf = (imap1 ed (\i469 -> (isum1 bs (\i470 -> (isum1 sl (\i471 -> ((x206[i470][i471][i469] F.* (one F./ x218[i470][i471])) F.* x196[i470][i471][i469])))))))
-- let dbf = (imap1 ed (\i474 -> (isum1 bs (\i472 -> (isum1 sl (\i473 -> x196[i472][i473][i474]))))))
-- let dbc = (imap1 vo (\i477 -> (isum1 bs (\i475 -> (isum1 sl (\i476 -> x102[i475][i476][i477]))))))
-- let dtarget = (imap3 bs sl vo (\i478 i479 i480 -> (x82[i478][i479][i480] F.* (F.neg (F.log (let x482 = (isoftmax1 vo (\i481 -> x0[i478][i479][i481]))
-- in x482[i480]))))))

-- in (dwt, dwp, dwa, dba, dwqry, dbqry, dwkey, dbkey, dwval, dbval, dwo, dbo, dwm, dbm, dwu, dbu, dwd, dbd, dwf, dbf, dbc)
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

-- entry cal_target [bs] [sl] (tid : [bs][sl]i64) : [bs][sl]i64 =
--   imap2 bs sl (\i j -> if (j < sl - 1) then tid[i][j + 1] else 666)

-- entry cal_target_mask [bs] [sl] (vo : i64) (target : [bs][sl]i64) : [bs][sl][vo]f64 =
--   imap3 bs sl vo (\i j k -> (if ((target[i][j] == k)) then 1 else 0))

entry loss [bs] [ml] [sl] [ed] [fd] [vo] ah hd (p : params [ml] [ed] [fd] [vo]) (tid : [bs][sl]i64) (pid : [bs][sl]i64) (target : [bs][sl]i64) (mask : [sl][sl]f64) =
   let {wt, wp, wa, ba, wqry, bqry, wkey, bkey, wval, bval, wo, bo, wm, bm, wu, bu, wd, bd, wf, bf, bc} = p
   let tid' = (imap3 bs sl 1 (\i j _ -> tid[i][j]))
   let pid' = (imap3 bs sl 1 (\i j _ -> pid[i][j]))
   let target' = (imap3 bs sl 1 (\i j _ -> target[i][j]))
   in (nn64.cal_loss ah hd wt wp wa ba wqry bqry wkey bkey wval bval wo bo mask wm bm wu bu wd bd wf bf bc tid' pid' target')

-- #[unsafe] --DANGER: Is this correct?
-- def grad [bs] [sl] [ed] [fd] [vo] ah hd (p : params [sl] [ed] [fd] [vo]) (ids : [bs][sl]i64) (mask : [sl][sl]f64) =
--    let {wt, wp, wa, ba, wqry, bqry, wkey, bkey, wval, bval, wo, bo, wm, bm, wu, bu, wd, bd, wf, bf, bc} = p
--    let ids' = (imap3 bs sl 1 (\i j _ -> ids[i][j]))
--    let target = cal_target_mask vo (cal_target ids)
--    let (dwt, dwp, dwa, dba, dwqry, dbqry, dwkey, dbkey, dwval, dbval, dwo, dbo, dwm, dbm, dwu, dbu, dwd, dbd, dwf, dbf, dbc) =
--     #[unsafe] --DANGER: Is this correct?
--     (nn64.grad ah hd wt wp wa ba wqry bqry wkey bkey wval bval wo bo mask wm bm wu bu wd bd wf bf bc ids' target) :>
--     (
--     [vo][ed]f64,
--     [sl][ed]f64,
--     [ed]f64, [ed]f64,
--     [ed][ed]f64, [ed]f64,
--     [ed][ed]f64, [ed]f64,
--     [ed][ed]f64, [ed]f64,
--     [ed][ed]f64, [ed]f64,
--     [ed]f64, [ed]f64,
--     [fd][ed]f64, [fd]f64,
--     [ed][fd]f64, [ed]f64,
--     [ed]f64, [ed]f64,
--     [vo]f64
--     )
--    in  (dwt, dwp, dwa, dba, dwqry, dbqry, dwkey, dbkey, dwval, dbval, dwo, dbo,  dwm, dbm, dwu, dbu, dwd, dbd, dwf, dbf, dbc)

-- #[unsafe] --DANGER: Is this correct?
-- def adam_opt1 [n]  (w : [n]f64) (mw : [n]f64) (vw : [n]f64)
--   (dw : [n]f64) (step : i64) (lt_r : f64):
--   ([n]f64, [n]f64, [n]f64) =
--   let new_mw = imap1 n (\i -> 0.85 * mw[i] + ((1 - 0.85) * dw[i]))
--   let new_vw = imap1 n (\i ->
--     0.99 * vw[i] + ((1 - 0.99) * dw[i] * dw[i]))
--   let m_hat = imap1 n (\i ->
--     new_mw[i] / (1 - 0.85 ** ((nn64.fromi64 step) + 1)))
--   let v_hat = imap1 n (\i ->
--     new_vw[i] / (1 - (0.99 ** ((nn64.fromi64 step) + 1))))
--   let new_w = imap1 n (\i ->
--     w[i] - (lt_r * m_hat[i] / ((v_hat[i] ** 0.5) + 0.00000001)))
--   in (new_w, new_mw, new_vw)

-- #[unsafe] --DANGER: Is this correct?
-- def adam_opt2 [n] [m] (w : [n][m]f64) (mw : [n][m]f64) (vw : [n][m]f64)
--   (dw : [n][m]f64) (step : i64) (lt_r : f64):
--   ([n][m]f64, [n][m]f64, [n][m]f64) =
--   let new_mw = imap2 n m (\i j ->
--     0.85 * mw[i][j] + ((1 - 0.85) * dw[i][j]))
--   let new_vw = imap2 n m (\i j ->
--     0.99 * vw[i][j] + ((1 - 0.99) * dw[i][j] * dw[i][j]))
--   let m_hat = imap2 n m (\i j ->
--     new_mw[i][j] / (1 - 0.85 ** ((nn64.fromi64 step) + 1)))
--   let v_hat = imap2 n m (\i j ->
--     new_vw[i][j] / (1 - (0.99 ** ((nn64.fromi64 step) + 1))))
--   let new_w = imap2 n m (\i j ->
--     w[i][j] - (lt_r * m_hat[i][j] / ((v_hat[i][j] ** 0.5) + 0.00000001)))
--   in (new_w, new_mw, new_vw)

-- #[unsafe] --DANGER: Is this correct?
-- def adam_opt [sl] [ed] [fd] [vo] (p : params [sl] [ed] [fd] [vo]) (mp : params [sl] [ed] [fd] [vo]) (vp : params [sl] [ed] [fd] [vo])
--   (dp : params [sl] [ed] [fd] [vo]) (step : i64) steps :
--   (params [sl] [ed] [fd] [vo],  params [sl] [ed] [fd] [vo],  params [sl] [ed] [fd] [vo]) =
--   let lt_r = 0.01 * (1 - (nn64.fromi64 step) / (nn64.fromi64 steps))
--   let (wt, mwt, vwt) =
--     adam_opt2 p.wt mp.wt vp.wt dp.wt step lt_r
--   let (wp, mwp, vwp) =
--     adam_opt2 p.wp mp.wp vp.wp dp.wp step lt_r

--   let (wa, mwa, vwa) =
--     adam_opt1 p.wa mp.wa vp.wa dp.wa step lt_r
--   let (ba, mba, vba) =
--     adam_opt1 p.ba mp.ba vp.ba dp.ba step lt_r

--   let (wqry, mwqry, vwqry) =
--     adam_opt2 p.wqry mp.wqry vp.wqry dp.wqry step lt_r
--   let (bqry, mbqry, vbqry) =
--     adam_opt1 p.bqry mp.bqry vp.bqry dp.bqry step lt_r
--   let (wkey, mwkey, vwkey) =
--     adam_opt2 p.wkey mp.wkey vp.wkey dp.wkey step lt_r
--   let (bkey, mbkey, vbkey) =
--     adam_opt1 p.bkey mp.bkey vp.bkey dp.bkey step lt_r
--   let (wval, mwval, vwval) =
--     adam_opt2 p.wval mp.wval vp.wval dp.wval step lt_r
--   let (bval, mbval, vbval) =
--     adam_opt1 p.bval mp.bval vp.bval dp.bval step lt_r
--   let (wo, mwo, vwo) =
--     adam_opt2 p.wo mp.wo vp.wo dp.wo step lt_r
--   let (bo, mbo, vbo) =
--     adam_opt1 p.bo mp.bo vp.bo dp.bo step lt_r

--   let (wm, mwm, vwm) =
--     adam_opt1 p.wm mp.wm vp.wm dp.wm step lt_r
--   let (bm, mbm, vbm) =
--     adam_opt1 p.bm mp.bm vp.bm dp.bm step lt_r

--   let (wu, mwu, vwu) =
--     adam_opt2 p.wu mp.wu vp.wu dp.wu step lt_r
--   let (bu, mbu, vbu) =
--     adam_opt1 p.bu mp.bu vp.bu dp.bu step lt_r
--   let (wd, mwd, vwd) =
--     adam_opt2 p.wd mp.wd vp.wd dp.wd step lt_r
--   let (bd, mbd, vbd) =
--     adam_opt1 p.bd mp.bd vp.bd dp.bd step lt_r
--   -- let (wc, mwc, vwc) =
--   --   adam_opt2 p.wc mp.wc vp.wc dp.wc step lt_r

--   let (wf, mwf, vwf) =
--     adam_opt1 p.wf mp.wf vp.wf dp.wf step lt_r
--   let (bf, mbf, vbf) =
--     adam_opt1 p.bf mp.bf vp.bf dp.bf step lt_r

--   let (bc, mbc, vbc) =
--     adam_opt1 p.bc mp.bc vp.bc dp.bc step lt_r

--   let p'  = to_params wt wp wa ba wqry bqry wkey bkey wval bval wo bo wm bm wu bu wd bd wf bf bc
--   let mp' = to_params mwt mwp mwa mba mwqry mbqry mwkey mbkey mwval mbval mwo mbo mwm mbm mwu mbu mwd mbd mwf mbf mbc
--   let vp' = to_params vwt vwp vwa vba vwqry vbqry vwkey vbkey vwval vbval vwo vbo vwm vbm vwu vbu vwd vbd vwf vbf vbc
--   in (p', mp', vp')

-- #[unsafe] --DANGER: Is this correct?
-- def cal_step [bs] [sl] [ed] [fd] [vo] ah hd (p : params [sl] [ed] [fd] [vo]) (mp : params [sl] [ed] [fd] [vo]) (vp : params [sl] [ed] [fd] [vo])
--   (batch : [bs][sl]i64) (mask : [sl][sl]f64)
--   (step : i64) steps :
--   (params [sl] [ed] [fd] [vo],  params [sl] [ed] [fd] [vo],  params [sl] [ed] [fd] [vo]) =
--   -- cal gradient
--   let (dwt, dwp, dwa, dba, dwqry, dbqry, dwkey, dbkey, dwval, dbval, dwo, dbo, dwm, dbm, dwu, dbu, dwd, dbd, dwf, dbf, dbc) =
--     grad ah hd p batch mask
--   let dp = to_params dwt dwp dwa dba dwqry dbqry dwkey dbkey dwval dbval dwo dbo dwm dbm dwu dbu dwd dbd dwf dbf dbc
--   -- cal new model weights
--   let (p', mp', vp') =
--     adam_opt p mp vp dp step steps
--   in (p', mp', vp')

-- entry train [bs] [sl] [ed] [fd] [vo] [steps] ah hd (p : params [sl] [ed] [fd] [vo]) (mp : params [sl] [ed] [fd] [vo]) (vp : params [sl] [ed] [fd] [vo])
--   (mask : [sl][sl]f64)
--   (batches  : [steps][bs][sl]i64) =
--   let (new_p, new_mp, new_vp) =
--     loop (p', mp', vp') = (p, mp, vp)
--     for step < steps do
--       let batch = batches[step]
--       let (p', mp', vp') = (cal_step ah hd p' mp' vp' batch mask step steps)
--       in (p', mp', vp')
--   in ((from_params new_p), (from_params new_mp), (from_params new_vp))

-- entry zero_params sl ed fd vo : params [sl] [ed] [fd] [vo] =
--   let wt = imap2 vo ed (\_ _ -> 0)
--   let wp = imap2 sl ed (\_ _ -> 0)
--   let wa = imap1 ed (\_ -> 0)
--   let ba = imap1 ed (\_ -> 0)
--   let wqry = imap2 ed ed (\_ _ -> 0)
--   let bqry = imap1 ed (\_ -> 0)
--   let wkey = imap2 ed ed (\_ _ -> 0)
--   let bkey = imap1 ed (\_ -> 0)
--   let wval = imap2 ed ed (\_ _ -> 0)
--   let bval = imap1 ed (\_ -> 0)
--   let wo = imap2 ed ed (\_ _ -> 0)
--   let bo = imap1 ed (\_ -> 0)
--   let wm = imap1 ed (\_ -> 0)
--   let bm = imap1 ed (\_ -> 0)
--   let wu = imap2 fd ed (\_ _ -> 0)
--   let bu = imap1 fd (\_ -> 0)
--   let wd = imap2 ed fd (\_ _ -> 0)
--   let bd = imap1 ed (\_ -> 0)
--   let wf = imap1 ed (\_ -> 0)
--   let bf = imap1 ed (\_ -> 0)
--   let bc = imap1 vo (\_ -> 0)
--   in {wt, wp, wa, ba, wqry, bqry, wkey, bkey, wval, bval, wo, bo, wm, bm, wu, bu, wd, bd, wf, bf, bc}