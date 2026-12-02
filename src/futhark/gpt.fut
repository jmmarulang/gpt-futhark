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

def forward_seq [bs]
  (wt: [27][16]real)
  (wp: [16][16]real)
  (wa: [16]real) (ba: [16]real)
  (wqry: [16][16]real) (bqry: [16]real)
  (wkey: [16][16]real) (bkey: [16]real)
  (wval: [16][16]real) (bval: [16]real)
  (wo: [16][16]real) (bo: [16]real)
  (mask: [16][16]real)
  (wm: [16]real) (bm: [16]real)
  (wu: [64][16]real) (bu: [64]real)
  (wd: [16][64]real) (bd: [16]real)
  (wf: [16]real) (bf: [16]real)
  (bc: [27]real) -- (wc: [27][16]real) (bc: [27]real)
  (ids: [bs][16][1]i64)
  : [bs][16][27]real =
#[unsafe] --DANGER: Is this correct?
(imap1 bs (\i0 -> (let x1 = (imap1 16 (\i14 -> (imap1 16 (\i15 -> (wp[i14][i15] F.+ wt[ids[i0][i14][0]][i15])))))
in (let x2 = (imap1 16 (\i16 -> (let x17 = (imap1 16 (\i23 -> ((isum1 16 (\i24 -> x1[i16][i24])) F./ fromi64 16)))
in (let x18 = (imap1 16 (\i25 -> (x1[i16][i25] F.+ (F.neg x17[i25]))))
in (let x19 = (imap1 16 (\i26 -> (x18[i26] F.* x18[i26])))
in (let x20 = ((isum1 16 (\i27 -> x19[i27])) F./ fromi64 16)
in (let x21 = (F.sqrt (x20 F.+ (one F./ fromi64 100000)))
in (imap1 16 (\i22 -> (((x18[i22] F.* (one F./ x21)) F.* wa[i22]) F.+ ba[i22]))))))))))
in (let x3 = (imap1 16 (\i28 -> (imap1 16 (\i29 -> ((isum1 16 (\i30 -> (wqry[i29][i30] F.* x2[i28][i30]))) F.+ bqry[i29])))))
in (let x4 = (imap1 16 (\i31 -> (imap1 16 (\i32 -> ((isum1 16 (\i33 -> (wkey[i32][i33] F.* x2[i31][i33]))) F.+ bkey[i32])))))
in (let x5 = (imap1 16 (\i34 -> (imap1 16 (\i35 -> ((isum1 16 (\i36 -> (wval[i35][i36] F.* x2[i34][i36]))) F.+ bval[i35])))))
in (let x6 = (imap1 4 (\i37 -> (let x38 = (imap1 16 (\i40 -> (let x42 = (isoftmax1 16 (\i41 -> (((isum1 4 (\i44 -> (x3[i40][((i37 * 4) + i44)] F.* x4[i41][((i37 * 4) + i44)]))) F./ fromi64 2) F.+ mask[i40][i41])))
in (imap1 16 (\i43 -> x42[i43])))))
in (imap1 16 (\i39 -> (imap1 4 (\i45 -> (isum1 16 (\i46 -> (x38[i39][i46] F.* x5[i46][((i37 * 4) + i45)]))))))))))
in (let x7 = (imap1 16 (\i47 -> (imap1 16 (\i48 -> x6[(i48 / 4)][i47][(i48 % 4)]))))
in (let x8 = (imap1 16 (\i49 -> (imap1 16 (\i50 -> (x1[i49][i50] F.+ ((isum1 16 (\i51 -> (wo[i50][i51] F.* x7[i49][i51]))) F.+ bo[i50]))))))
in (let x9 = (imap1 16 (\i52 -> (let x53 = (imap1 16 (\i59 -> ((isum1 16 (\i60 -> x8[i52][i60])) F./ fromi64 16)))
in (let x54 = (imap1 16 (\i61 -> (x8[i52][i61] F.+ (F.neg x53[i61]))))
in (let x55 = (imap1 16 (\i62 -> (x54[i62] F.* x54[i62])))
in (let x56 = ((isum1 16 (\i63 -> x55[i63])) F./ fromi64 16)
in (let x57 = (F.sqrt (x56 F.+ (one F./ fromi64 100000)))
in (imap1 16 (\i58 -> (((x54[i58] F.* (one F./ x57)) F.* wm[i58]) F.+ bm[i58]))))))))))
in (let x10 = (imap2 16 64 (\i64 i65 -> (F.max ((isum1 16 (\i66 -> (wu[i65][i66] F.* x9[i64][i66]))) F.+ bu[i65]) zero)))
in (let x11 = (imap1 16 (\i67 -> (imap1 16 (\i68 -> (x8[i67][i68] F.+ ((isum1 64 (\i69 -> (wd[i68][i69] F.* x10[i67][i69]))) F.+ bd[i68]))))))
in (let x12 = (imap1 16 (\i70 -> (let x71 = (imap1 16 (\i77 -> ((isum1 16 (\i78 -> x11[i70][i78])) F./ fromi64 16)))
in (let x72 = (imap1 16 (\i79 -> (x11[i70][i79] F.+ (F.neg x71[i79]))))
in (let x73 = (imap1 16 (\i80 -> (x72[i80] F.* x72[i80])))
in (let x74 = ((isum1 16 (\i81 -> x73[i81])) F./ fromi64 16)
in (let x75 = (F.sqrt (x74 F.+ (one F./ fromi64 100000)))
in (imap1 16 (\i76 -> (((x72[i76] F.* (one F./ x75)) F.* wf[i76]) F.+ bf[i76]))))))))))
in (imap1 16 (\i13 -> (imap1 27 (\i82 -> ((isum1 16 (\i83 -> (wt[i82][i83] F.* x12[i13][i83]))) F.+ bc[i82])))))))))))))))))))

def cal_loss [bs]
  (wt: [27][16]real)
  (wp: [16][16]real)
  (wa: [16]real) (ba: [16]real)
  (wqry: [16][16]real) (bqry: [16]real)
  (wkey: [16][16]real) (bkey: [16]real)
  (wval: [16][16]real) (bval: [16]real)
  (wo: [16][16]real) (bo: [16]real)
  (mask: [16][16]real)
  (wm: [16]real) (bm: [16]real)
  (wu: [64][16]real) (bu: [64]real)
  (wd: [16][64]real) (bd: [16]real)
  (wf: [16]real) (bf: [16]real)
  (bc: [27]real) -- (wc: [27][16]real) (bc: [27]real)
  (ids: [bs][16][1]i64)
  (target: [bs][16][27]real)
  : real =
(let x0 = (imap1 bs (\i5 -> (let x6 = (imap1 16 (\i19 -> (imap1 16 (\i20 -> (wp[i19][i20] F.+ wt[ids[i5][i19][0]][i20])))))
in (let x7 = (imap1 16 (\i21 -> (let x22 = (imap1 16 (\i28 -> ((isum1 16 (\i29 -> x6[i21][i29])) F./ fromi64 16)))
in (let x23 = (imap1 16 (\i30 -> (x6[i21][i30] F.+ (F.neg x22[i30]))))
in (let x24 = (imap1 16 (\i31 -> (x23[i31] F.* x23[i31])))
in (let x25 = ((isum1 16 (\i32 -> x24[i32])) F./ fromi64 16)
in (let x26 = (F.sqrt (x25 F.+ (one F./ fromi64 100000)))
in (imap1 16 (\i27 -> (((x23[i27] F.* (one F./ x26)) F.* wa[i27]) F.+ ba[i27]))))))))))
in (let x8 = (imap1 16 (\i33 -> (imap1 16 (\i34 -> ((isum1 16 (\i35 -> (wqry[i34][i35] F.* x7[i33][i35]))) F.+ bqry[i34])))))
in (let x9 = (imap1 16 (\i36 -> (imap1 16 (\i37 -> ((isum1 16 (\i38 -> (wkey[i37][i38] F.* x7[i36][i38]))) F.+ bkey[i37])))))
in (let x10 = (imap1 16 (\i39 -> (imap1 16 (\i40 -> ((isum1 16 (\i41 -> (wval[i40][i41] F.* x7[i39][i41]))) F.+ bval[i40])))))
in (let x11 = (imap1 4 (\i42 -> (let x43 = (imap1 16 (\i45 -> (let x47 = (isoftmax1 16 (\i46 -> (((isum1 4 (\i49 -> (x8[i45][((i42 * 4) + i49)] F.* x9[i46][((i42 * 4) + i49)]))) F./ fromi64 2) F.+ mask[i45][i46])))
in (imap1 16 (\i48 -> x47[i48])))))
in (imap1 16 (\i44 -> (imap1 4 (\i50 -> (isum1 16 (\i51 -> (x43[i44][i51] F.* x10[i51][((i42 * 4) + i50)]))))))))))
in (let x12 = (imap1 16 (\i52 -> (imap1 16 (\i53 -> x11[(i53 / 4)][i52][(i53 % 4)]))))
in (let x13 = (imap1 16 (\i54 -> (imap1 16 (\i55 -> (x6[i54][i55] F.+ ((isum1 16 (\i56 -> (wo[i55][i56] F.* x12[i54][i56]))) F.+ bo[i55]))))))
in (let x14 = (imap1 16 (\i57 -> (let x58 = (imap1 16 (\i64 -> ((isum1 16 (\i65 -> x13[i57][i65])) F./ fromi64 16)))
in (let x59 = (imap1 16 (\i66 -> (x13[i57][i66] F.+ (F.neg x58[i66]))))
in (let x60 = (imap1 16 (\i67 -> (x59[i67] F.* x59[i67])))
in (let x61 = ((isum1 16 (\i68 -> x60[i68])) F./ fromi64 16)
in (let x62 = (F.sqrt (x61 F.+ (one F./ fromi64 100000)))
in (imap1 16 (\i63 -> (((x59[i63] F.* (one F./ x62)) F.* wm[i63]) F.+ bm[i63]))))))))))
in (let x15 = (imap2 16 64 (\i69 i70 -> (F.max ((isum1 16 (\i71 -> (wu[i70][i71] F.* x14[i69][i71]))) F.+ bu[i70]) zero)))
in (let x16 = (imap1 16 (\i72 -> (imap1 16 (\i73 -> (x13[i72][i73] F.+ ((isum1 64 (\i74 -> (wd[i73][i74] F.* x15[i72][i74]))) F.+ bd[i73]))))))
in (let x17 = (imap1 16 (\i75 -> (let x76 = (imap1 16 (\i82 -> ((isum1 16 (\i83 -> x16[i75][i83])) F./ fromi64 16)))
in (let x77 = (imap1 16 (\i84 -> (x16[i75][i84] F.+ (F.neg x76[i84]))))
in (let x78 = (imap1 16 (\i85 -> (x77[i85] F.* x77[i85])))
in (let x79 = ((isum1 16 (\i86 -> x78[i86])) F./ fromi64 16)
in (let x80 = (F.sqrt (x79 F.+ (one F./ fromi64 100000)))
in (imap1 16 (\i81 -> (((x77[i81] F.* (one F./ x80)) F.* wf[i81]) F.+ bf[i81]))))))))))
in (imap1 16 (\i18 -> (imap1 27 (\i87 -> ((isum1 16 (\i88 -> (wt[i87][i88] F.* x17[i18][i88]))) F.+ bc[i87])))))))))))))))))))
in (let x1 = (imap3 bs 16 27 (\i89 i90 i91 -> (target[i89][i90][i91] F.* (F.neg (F.log (let x93 = (isoftmax1 27 (\i92 -> x0[i89][i90][i92]))
in x93[i91]))))))
in ((isum3 bs 16 27 (\i2 i3 i4 -> x1[i2][i3][i4])) F./ fromi64 (bs * 16))))


-- def grad [bs]
--   (wt: [27][16]real)
--   (wp: [16][16]real)
--   (wa: [16]real) (ba: [16]real)
--   (wqry: [16][16]real) (bqry: [16]real)
--   (wkey: [16][16]real) (bkey: [16]real)
--   (wval: [16][16]real) (bval: [16]real)
--   (wo: [16][16]real) (bo: [16]real)
--   (mask: [16][16]real)
--   (wm: [16]real) (bm: [16]real)
--   (wu: [64][16]real) (bu: [64]real)
--   (wd: [16][64]real) (bd: [16]real)
--   (wf: [16]real) (bf: [16]real)
--   (wc: [27][16]real) (bc: [27]real)
--   (ids: [bs][16][1]i64)
--   (target: [bs][16][27]real) :
--   (
--   [27][16]real,            -- token embedding
--   [16][16]real,            -- position embedding
--   [16]real, [16]real,      -- att normalization
--   [16][16]real, [16]real,  -- query weights
--   [16][16]real, [16]real,  -- key weights
--   [16][16]real, [16]real,  -- val weights
--   [16][16]real, [16]real,  -- projection weights
--   [16]real, [16]real,      -- mlp normalization
--   [64][16]real, [64]real,  -- mpl up projection weights
--   [16][64]real, [16]real,  -- mlp down projection weights
--   [16]real, [16]real,      -- final normalization
--   [27][16]real, [27]real,  -- vocabulary projection weights
--   ) =
-- let x0 = (imap1 bs (\i1 -> (let x2 = (imap1 16 (\i16 -> (imap1 16 (\i17 -> wt[ids[i1][i16][0]][i17]))))
-- in (let x3 = (imap2 16 16 (\i18 i19 -> (wp[i18][i19] F.+ x2[i18][i19])))
-- in (let x4 = (imap1 16 (\i20 -> (let x21 = (imap1 16 (\i26 -> ((isum1 16 (\i27 -> x3[i20][i27])) F./ fromi64 16)))
-- in (let x22 = (imap1 16 (\i28 -> (x3[i20][i28] F.+ (F.neg x21[i28]))))
-- in (let x23 = ((isum1 16 (\i29 -> (x22[i29] F.* x22[i29]))) F./ fromi64 16)
-- in (let x24 = (F.sqrt (x23 F.+ (one F./ fromi64 100000)))
-- in (imap1 16 (\i25 -> (((x22[i25] F.* (one F./ x24)) F.* wa[i25]) F.+ ba[i25])))))))))
-- in (let x5 = (imap1 16 (\i30 -> (imap1 16 (\i31 -> ((isum1 16 (\i32 -> (wqry[i31][i32] F.* x4[i30][i32]))) F.+ bqry[i31])))))
-- in (let x6 = (imap1 16 (\i33 -> (imap1 16 (\i34 -> ((isum1 16 (\i35 -> (wkey[i34][i35] F.* x4[i33][i35]))) F.+ bkey[i34])))))
-- in (let x7 = (imap1 16 (\i36 -> (imap1 16 (\i37 -> ((isum1 16 (\i38 -> (wval[i37][i38] F.* x4[i36][i38]))) F.+ bval[i37])))))
-- in (let x8 = (imap1 4 (\i39 -> (let x40 = (imap1 16 (\i42 -> (let x44 = (isoftmax1 16 (\i43 -> (((isum1 4 (\i46 -> (x5[i42][((i39 * 4) + i46)] F.* x6[i43][((i39 * 4) + i46)]))) F./ fromi64 2) F.+ mask[i42][i43])))
-- in (imap1 16 (\i45 -> x44[i45])))))
-- in (imap1 16 (\i41 -> (imap1 4 (\i47 -> (isum1 16 (\i48 -> (x40[i41][i48] F.* x7[i48][((i39 * 4) + i47)]))))))))))
-- in (let x9 = (imap1 16 (\i49 -> (imap1 16 (\i50 -> x8[(i50 / 4)][i49][(i50 % 4)]))))
-- in (let x10 = (imap1 16 (\i51 -> (imap1 16 (\i52 -> (x3[i51][i52] F.+ ((isum1 16 (\i53 -> (wo[i52][i53] F.* x9[i51][i53]))) F.+ bo[i52]))))))
-- in (let x11 = (imap1 16 (\i54 -> (let x55 = (imap1 16 (\i60 -> ((isum1 16 (\i61 -> x10[i54][i61])) F./ fromi64 16)))
-- in (let x56 = (imap1 16 (\i62 -> (x10[i54][i62] F.+ (F.neg x55[i62]))))
-- in (let x57 = ((isum1 16 (\i63 -> (x56[i63] F.* x56[i63]))) F./ fromi64 16)
-- in (let x58 = (F.sqrt (x57 F.+ (one F./ fromi64 100000)))
-- in (imap1 16 (\i59 -> (((x56[i59] F.* (one F./ x58)) F.* wm[i59]) F.+ bm[i59])))))))))
-- in (let x12 = (imap2 16 64 (\i64 i65 -> (F.max ((isum1 16 (\i66 -> (wu[i65][i66] F.* x11[i64][i66]))) F.+ bu[i65]) zero)))
-- in (let x13 = (imap1 16 (\i67 -> (imap1 16 (\i68 -> (x10[i67][i68] F.+ ((isum1 64 (\i69 -> (wd[i68][i69] F.* x12[i67][i69]))) F.+ bd[i68]))))))
-- in (let x14 = (imap1 16 (\i70 -> (let x71 = (imap1 16 (\i76 -> ((isum1 16 (\i77 -> x13[i70][i77])) F./ fromi64 16)))
-- in (let x72 = (imap1 16 (\i78 -> (x13[i70][i78] F.+ (F.neg x71[i78]))))
-- in (let x73 = ((isum1 16 (\i79 -> (x72[i79] F.* x72[i79]))) F./ fromi64 16)
-- in (let x74 = (F.sqrt (x73 F.+ (one F./ fromi64 100000)))
-- in (imap1 16 (\i75 -> (((x72[i75] F.* (one F./ x74)) F.* wf[i75]) F.+ bf[i75])))))))))
-- in (imap1 16 (\i15 -> (imap1 27 (\i80 -> ((isum1 16 (\i81 -> (wc[i80][i81] F.* x14[i15][i81]))) F.+ bc[i80]))))))))))))))))))))
-- let x82 = (imap3 bs 16 27 (\i83 i84 i85 -> (one F./ fromi64 (bs * 16))))
-- let x86 = (imap1 bs (\i87 -> (imap1 16 (\i88 -> (let x90 = (isoftmax1 27 (\i89 -> x0[i87][i88][i89]))
-- in (imap1 27 (\i91 -> x90[i91])))))))
-- let x92 = (imap1 bs (\i93 -> (imap1 16 (\i94 -> (imap1 27 (\i97 -> (F.neg ((target[i93][i94][i97] F.* x82[i93][i94][i97]) F.* (one F./ (let x96 = (isoftmax1 27 (\i95 -> x0[i93][i94][i95]))
-- in x96[i97]))))))))))
-- let x98 = (imap1 bs (\i99 -> (imap1 16 (\i100 -> (isum1 27 (\i101 -> (x92[i99][i100][i101] F.* x86[i99][i100][i101])))))))
-- let x102 = (imap1 bs (\i103 -> (imap1 16 (\i104 -> (imap1 27 (\i105 -> (x86[i103][i104][i105] F.* (x92[i103][i104][i105] F.+ (F.neg x98[i103][i104])))))))))
-- let x106 = (imap1 bs (\i107 -> (imap1 16 (\i108 -> (imap1 16 (\i109 -> wt[ids[i107][i108][0]][i109]))))))
-- let x110 = (imap1 bs (\i111 -> (imap2 16 16 (\i112 i113 -> (wp[i112][i113] F.+ x106[i111][i112][i113])))))
-- let x114 = (imap1 bs (\i115 -> (imap1 16 (\i116 -> (let x117 = (imap1 16 (\i122 -> ((isum1 16 (\i123 -> x110[i115][i116][i123])) F./ fromi64 16)))
-- in (let x118 = (imap1 16 (\i124 -> (x110[i115][i116][i124] F.+ (F.neg x117[i124]))))
-- in (let x119 = ((isum1 16 (\i125 -> (x118[i125] F.* x118[i125]))) F./ fromi64 16)
-- in (let x120 = (F.sqrt (x119 F.+ (one F./ fromi64 100000)))
-- in (imap1 16 (\i121 -> (((x118[i121] F.* (one F./ x120)) F.* wa[i121]) F.+ ba[i121])))))))))))
-- let x126 = (imap1 bs (\i127 -> (imap1 16 (\i128 -> (imap1 16 (\i129 -> ((isum1 16 (\i130 -> (wqry[i129][i130] F.* x114[i127][i128][i130]))) F.+ bqry[i129])))))))
-- let x131 = (imap1 bs (\i132 -> (imap1 16 (\i133 -> (imap1 16 (\i134 -> ((isum1 16 (\i135 -> (wkey[i134][i135] F.* x114[i132][i133][i135]))) F.+ bkey[i134])))))))
-- let x136 = (imap1 bs (\i137 -> (imap1 16 (\i138 -> (imap1 16 (\i139 -> ((isum1 16 (\i140 -> (wval[i139][i140] F.* x114[i137][i138][i140]))) F.+ bval[i139])))))))
-- let x141 = (imap1 bs (\i142 -> (imap1 4 (\i143 -> (let x144 = (imap1 16 (\i146 -> (let x148 = (isoftmax1 16 (\i147 -> (((isum1 4 (\i150 -> (x126[i142][i146][((i143 * 4) + i150)] F.* x131[i142][i147][((i143 * 4) + i150)]))) F./ fromi64 2) F.+ mask[i146][i147])))
-- in (imap1 16 (\i149 -> x148[i149])))))
-- in (imap1 16 (\i145 -> (imap1 4 (\i151 -> (isum1 16 (\i152 -> (x144[i145][i152] F.* x136[i142][i152][((i143 * 4) + i151)]))))))))))))
-- let x153 = (imap1 bs (\i154 -> (imap1 16 (\i155 -> (imap1 16 (\i156 -> x141[i154][(i156 / 4)][i155][(i156 % 4)]))))))
-- let x157 = (imap1 bs (\i158 -> (imap1 16 (\i159 -> (imap1 16 (\i160 -> (x110[i158][i159][i160] F.+ ((isum1 16 (\i161 -> (wo[i160][i161] F.* x153[i158][i159][i161]))) F.+ bo[i160]))))))))
-- let x162 = (imap1 bs (\i163 -> (imap1 16 (\i164 -> (let x165 = (imap1 16 (\i170 -> ((isum1 16 (\i171 -> x157[i163][i164][i171])) F./ fromi64 16)))
-- in (let x166 = (imap1 16 (\i172 -> (x157[i163][i164][i172] F.+ (F.neg x165[i172]))))
-- in (let x167 = ((isum1 16 (\i173 -> (x166[i173] F.* x166[i173]))) F./ fromi64 16)
-- in (let x168 = (F.sqrt (x167 F.+ (one F./ fromi64 100000)))
-- in (imap1 16 (\i169 -> (((x166[i169] F.* (one F./ x168)) F.* wm[i169]) F.+ bm[i169])))))))))))
-- let x174 = (imap1 bs (\i175 -> (imap2 16 64 (\i176 i177 -> (F.max ((isum1 16 (\i178 -> (wu[i177][i178] F.* x162[i175][i176][i178]))) F.+ bu[i177]) zero)))))
-- let x179 = (imap1 bs (\i180 -> (imap1 16 (\i181 -> (imap1 16 (\i182 -> (x157[i180][i181][i182] F.+ ((isum1 64 (\i183 -> (wd[i182][i183] F.* x174[i180][i181][i183]))) F.+ bd[i182]))))))))
-- let x184 = (imap1 bs (\i185 -> (imap1 16 (\i186 -> (let x187 = (imap1 16 (\i192 -> ((isum1 16 (\i193 -> x179[i185][i186][i193])) F./ fromi64 16)))
-- in (let x188 = (imap1 16 (\i194 -> (x179[i185][i186][i194] F.+ (F.neg x187[i194]))))
-- in (let x189 = ((isum1 16 (\i195 -> (x188[i195] F.* x188[i195]))) F./ fromi64 16)
-- in (let x190 = (F.sqrt (x189 F.+ (one F./ fromi64 100000)))
-- in (imap1 16 (\i191 -> (((x188[i191] F.* (one F./ x190)) F.* wf[i191]) F.+ bf[i191])))))))))))
-- let x196 = (imap1 bs (\i197 -> (imap1 16 (\i198 -> (imap1 16 (\i199 -> (isum1 27 (\i200 -> (wc[i200][i199] F.* x102[i197][i198][i200])))))))))
-- let x201 = (imap1 bs (\i202 -> (imap1 16 (\i203 -> (imap1 16 (\i204 -> ((isum1 16 (\i205 -> x179[i202][i203][i205])) F./ fromi64 16)))))))
-- let x206 = (imap1 bs (\i207 -> (imap1 16 (\i208 -> (imap1 16 (\i209 -> (x179[i207][i208][i209] F.+ (F.neg x201[i207][i208][i209]))))))))
-- let x210 = (imap1 bs (\i211 -> (imap1 16 (\i212 -> (imap1 16 (\i213 -> (x206[i211][i212][i213] F.* x206[i211][i212][i213])))))))
-- let x214 = (imap1 bs (\i215 -> (imap1 16 (\i216 -> ((isum1 16 (\i217 -> x210[i215][i216][i217])) F./ fromi64 16)))))
-- let x218 = (imap1 bs (\i219 -> (imap1 16 (\i220 -> (F.sqrt (x214[i219][i220] F.+ (one F./ fromi64 100000)))))))
-- let x221 = (imap1 bs (\i222 -> (imap1 16 (\i223 -> (F.neg ((one F./ x218[i222][i223]) F.* ((isum1 16 (\i224 -> (x206[i222][i223][i224] F.* (x196[i222][i223][i224] F.* wf[i224])))) F.* (one F./ x218[i222][i223]))))))))
-- let x225 = (imap1 bs (\i226 -> (imap1 16 (\i227 -> (x221[i226][i227] F.* (one F./ ((one F.+ one) F.* (F.sqrt (x214[i226][i227] F.+ (one F./ fromi64 100000))))))))))
-- let x228 = (imap1 bs (\i229 -> (imap1 16 (\i230 -> (imap1 16 (\i231 -> (x225[i229][i230] F./ fromi64 16)))))))
-- let x232 = (imap1 bs (\i233 -> (imap1 16 (\i234 -> (imap1 16 (\i235 -> ((((x196[i233][i234][i235] F.* wf[i235]) F.* (one F./ x218[i233][i234])) F.+ (x206[i233][i234][i235] F.* x228[i233][i234][i235])) F.+ (x228[i233][i234][i235] F.* x206[i233][i234][i235]))))))))
-- let x236 = (imap1 bs (\i237 -> (imap1 16 (\i238 -> (imap1 16 (\i239 -> (F.neg x232[i237][i238][i239])))))))
-- let x240 = (imap1 bs (\i241 -> (imap1 16 (\i242 -> (imap1 16 (\i243 -> (x232[i241][i242][i243] F.+ (isum1 16 (\i244 -> (x236[i241][i242][i244] F./ fromi64 16))))))))))
-- let x245 = (imap1 bs (\i246 -> (imap1 16 (\i247 -> (imap1 64 (\i248 -> (isum1 16 (\i249 -> (wd[i249][i248] F.* x240[i246][i247][i249])))))))))
-- let x250 = (imap1 bs (\i251 -> (imap1 16 (\i252 -> (imap1 16 (\i253 -> (isum1 64 (\i254 -> (wu[i254][i253] F.* ((indicatorp ((isum1 16 (\i255 -> (wu[i254][i255] F.* x162[i251][i252][i255]))) F.+ bu[i254])) F.* x245[i251][i252][i254]))))))))))
-- let x256 = (imap1 bs (\i257 -> (imap1 16 (\i258 -> (imap1 16 (\i259 -> ((isum1 16 (\i260 -> x157[i257][i258][i260])) F./ fromi64 16)))))))
-- let x261 = (imap1 bs (\i262 -> (imap1 16 (\i263 -> (imap1 16 (\i264 -> (x157[i262][i263][i264] F.+ (F.neg x256[i262][i263][i264]))))))))
-- let x265 = (imap1 bs (\i266 -> (imap1 16 (\i267 -> (imap1 16 (\i268 -> (x261[i266][i267][i268] F.* x261[i266][i267][i268])))))))
-- let x269 = (imap1 bs (\i270 -> (imap1 16 (\i271 -> ((isum1 16 (\i272 -> x265[i270][i271][i272])) F./ fromi64 16)))))
-- let x273 = (imap1 bs (\i274 -> (imap1 16 (\i275 -> (F.sqrt (x269[i274][i275] F.+ (one F./ fromi64 100000)))))))
-- let x276 = (imap1 bs (\i277 -> (imap1 16 (\i278 -> (F.neg ((one F./ x273[i277][i278]) F.* ((isum1 16 (\i279 -> (x261[i277][i278][i279] F.* (x250[i277][i278][i279] F.* wm[i279])))) F.* (one F./ x273[i277][i278]))))))))
-- let x280 = (imap1 bs (\i281 -> (imap1 16 (\i282 -> (x276[i281][i282] F.* (one F./ ((one F.+ one) F.* (F.sqrt (x269[i281][i282] F.+ (one F./ fromi64 100000))))))))))
-- let x283 = (imap1 bs (\i284 -> (imap1 16 (\i285 -> (imap1 16 (\i286 -> (x280[i284][i285] F./ fromi64 16)))))))
-- let x287 = (imap1 bs (\i288 -> (imap1 16 (\i289 -> (imap1 16 (\i290 -> ((((x250[i288][i289][i290] F.* wm[i290]) F.* (one F./ x273[i288][i289])) F.+ (x261[i288][i289][i290] F.* x283[i288][i289][i290])) F.+ (x283[i288][i289][i290] F.* x261[i288][i289][i290]))))))))
-- let x291 = (imap1 bs (\i292 -> (imap1 16 (\i293 -> (imap1 16 (\i294 -> (F.neg x287[i292][i293][i294])))))))
-- let x295 = (imap1 bs (\i296 -> (imap1 16 (\i297 -> (imap1 16 (\i298 -> (x240[i296][i297][i298] F.+ (x287[i296][i297][i298] F.+ (isum1 16 (\i299 -> (x291[i296][i297][i299] F./ fromi64 16)))))))))))
-- let x300 = (imap1 bs (\i301 -> (imap1 16 (\i302 -> (imap1 16 (\i303 -> (isum1 16 (\i304 -> (wo[i304][i303] F.* x295[i301][i302][i304])))))))))
-- let x305 = (imap1 bs (\i306 -> (imap1 4 (\i307 -> (imap1 16 (\i308 -> (imap1 4 (\i309 -> x300[i306][i308][((i307 * 4) + i309)]))))))))
-- let x310 = (imap1 bs (\i311 -> (imap1 4 (\i312 -> (imap1 16 (\i313 -> (let x315 = (isoftmax1 16 (\i314 -> (((isum1 4 (\i317 -> (x126[i311][i313][((i312 * 4) + i317)] F.* x131[i311][i314][((i312 * 4) + i317)]))) F./ fromi64 2) F.+ mask[i313][i314])))
-- in (imap1 16 (\i316 -> x315[i316])))))))))
-- let x318 = (imap1 bs (\i319 -> (imap1 4 (\i320 -> (imap1 16 (\i321 -> (imap1 16 (\i322 -> (isum1 4 (\i323 -> (x305[i319][i320][i321][i323] F.* x136[i319][i322][((i320 * 4) + i323)])))))))))))
-- let x324 = (imap1 bs (\i325 -> (imap1 4 (\i326 -> (imap1 16 (\i327 -> (imap1 16 (\i328 -> x318[i325][i326][i327][i328]))))))))
-- let x329 = (imap1 bs (\i330 -> (imap1 4 (\i331 -> (imap1 16 (\i332 -> (isum1 16 (\i333 -> (x324[i330][i331][i332][i333] F.* x310[i330][i331][i332][i333])))))))))
-- let x334 = (imap1 bs (\i335 -> (imap1 16 (\i336 -> (imap1 16 (\i337 -> (isum1 16 (\i338 -> (x310[i335][(i337 / 4)][i338][i336] F.* x305[i335][(i337 / 4)][i338][(i337 % 4)])))))))))
-- let x339 = (imap1 bs (\i340 -> (imap1 16 (\i341 -> (imap1 16 (\i342 -> (isum1 16 (\i343 -> (x126[i340][i343][(((i342 / 4) * 4) + (i342 % 4))] F.* ((x310[i340][(i342 / 4)][i343][i341] F.* (x324[i340][(i342 / 4)][i343][i341] F.+ (F.neg x329[i340][(i342 / 4)][i343]))) F./ fromi64 2))))))))))
-- let x344 = (imap1 bs (\i345 -> (imap1 16 (\i346 -> (imap1 16 (\i347 -> (isum1 16 (\i348 -> (((x310[i345][(i347 / 4)][i346][i348] F.* (x324[i345][(i347 / 4)][i346][i348] F.+ (F.neg x329[i345][(i347 / 4)][i346]))) F./ fromi64 2) F.* x131[i345][i348][(((i347 / 4) * 4) + (i347 % 4))])))))))))
-- let x349 = (imap1 bs (\i350 -> (imap1 16 (\i351 -> (imap1 16 (\i352 -> (((isum1 16 (\i353 -> (wval[i353][i352] F.* x334[i350][i351][i353]))) F.+ (isum1 16 (\i354 -> (wkey[i354][i352] F.* x339[i350][i351][i354])))) F.+ (isum1 16 (\i355 -> (wqry[i355][i352] F.* x344[i350][i351][i355]))))))))))
-- let x356 = (imap1 bs (\i357 -> (imap1 16 (\i358 -> (imap1 16 (\i359 -> ((isum1 16 (\i360 -> x110[i357][i358][i360])) F./ fromi64 16)))))))
-- let x361 = (imap1 bs (\i362 -> (imap1 16 (\i363 -> (imap1 16 (\i364 -> (x110[i362][i363][i364] F.+ (F.neg x356[i362][i363][i364]))))))))
-- let x365 = (imap1 bs (\i366 -> (imap1 16 (\i367 -> (imap1 16 (\i368 -> (x361[i366][i367][i368] F.* x361[i366][i367][i368])))))))
-- let x369 = (imap1 bs (\i370 -> (imap1 16 (\i371 -> ((isum1 16 (\i372 -> x365[i370][i371][i372])) F./ fromi64 16)))))
-- let x373 = (imap1 bs (\i374 -> (imap1 16 (\i375 -> (F.sqrt (x369[i374][i375] F.+ (one F./ fromi64 100000)))))))
-- let x376 = (imap1 bs (\i377 -> (imap1 16 (\i378 -> (F.neg ((one F./ x373[i377][i378]) F.* ((isum1 16 (\i379 -> (x361[i377][i378][i379] F.* (x349[i377][i378][i379] F.* wa[i379])))) F.* (one F./ x373[i377][i378]))))))))
-- let x380 = (imap1 bs (\i381 -> (imap1 16 (\i382 -> (x376[i381][i382] F.* (one F./ ((one F.+ one) F.* (F.sqrt (x369[i381][i382] F.+ (one F./ fromi64 100000))))))))))
-- let x383 = (imap1 bs (\i384 -> (imap1 16 (\i385 -> (imap1 16 (\i386 -> (x380[i384][i385] F./ fromi64 16)))))))
-- let x387 = (imap1 bs (\i388 -> (imap1 16 (\i389 -> (imap1 16 (\i390 -> ((((x349[i388][i389][i390] F.* wa[i390]) F.* (one F./ x373[i388][i389])) F.+ (x361[i388][i389][i390] F.* x383[i388][i389][i390])) F.+ (x383[i388][i389][i390] F.* x361[i388][i389][i390]))))))))
-- let x391 = (imap1 bs (\i392 -> (imap1 16 (\i393 -> (imap1 16 (\i394 -> (F.neg x387[i392][i393][i394])))))))
-- let x395 = (imap1 bs (\i396 -> (imap1 16 (\i397 -> (imap1 16 (\i398 -> (x295[i396][i397][i398] F.+ (x387[i396][i397][i398] F.+ (isum1 16 (\i399 -> (x391[i396][i397][i399] F./ fromi64 16)))))))))))
-- let x400 = (imap1 bs (\i401 -> (imap2 16 16 (\i402 i403 -> x395[i401][i402][i403]))))

-- let dwt = (imap1 27 (\i404 -> (imap1 16 (\i407 -> (isum1 bs (\i405 -> (isum1 16 (\i406 -> (if ((i404 == ids[i405][i406][0])) then x400[i405][i406][i407] else zero)))))))))
-- let dwp = (imap2 16 16 (\i409 i410 -> (isum1 bs (\i408 -> x395[i408][i409][i410]))))
-- let dwa = (imap1 16 (\i411 -> (isum1 bs (\i412 -> (isum1 16 (\i413 -> ((x361[i412][i413][i411] F.* (one F./ x373[i412][i413])) F.* x349[i412][i413][i411])))))))
-- let dba = (imap1 16 (\i416 -> (isum1 bs (\i414 -> (isum1 16 (\i415 -> x349[i414][i415][i416]))))))
-- let dwqry = (imap1 16 (\i417 -> (imap1 16 (\i418 -> (isum1 bs (\i419 -> (isum1 16 (\i420 -> (x344[i419][i420][i417] F.* x114[i419][i420][i418])))))))))
-- let dwkey = (imap1 16 (\i421 -> (imap1 16 (\i422 -> (isum1 bs (\i423 -> (isum1 16 (\i424 -> (x339[i423][i424][i421] F.* x114[i423][i424][i422])))))))))
-- let dwval = (imap1 16 (\i425 -> (imap1 16 (\i426 -> (isum1 bs (\i427 -> (isum1 16 (\i428 -> (x334[i427][i428][i425] F.* x114[i427][i428][i426])))))))))
-- let dwo = (imap1 16 (\i429 -> (imap1 16 (\i430 -> (isum1 bs (\i431 -> (isum1 16 (\i432 -> (x295[i431][i432][i429] F.* x153[i431][i432][i430])))))))))
-- let dbqry = (imap1 16 (\i435 -> (isum1 bs (\i433 -> (isum1 16 (\i434 -> x344[i433][i434][i435]))))))
-- let dbkey = (imap1 16 (\i438 -> (isum1 bs (\i436 -> (isum1 16 (\i437 -> x339[i436][i437][i438]))))))
-- let dbval = (imap1 16 (\i441 -> (isum1 bs (\i439 -> (isum1 16 (\i440 -> x334[i439][i440][i441]))))))
-- let dbo = (imap1 16 (\i444 -> (isum1 bs (\i442 -> (isum1 16 (\i443 -> x295[i442][i443][i444]))))))
-- -- let dmask = (imap1 16 (\i445 -> (imap1 16 (\i448 -> (isum1 bs (\i446 -> (isum1 4 (\i447 -> (x310[i446][i447][i445][i448] F.* (x324[i446][i447][i445][i448] F.+ (F.neg x329[i446][i447][i445])))))))))))
-- let dwm = (imap1 16 (\i449 -> (isum1 bs (\i450 -> (isum1 16 (\i451 -> ((x261[i450][i451][i449] F.* (one F./ x273[i450][i451])) F.* x250[i450][i451][i449])))))))
-- let dbm = (imap1 16 (\i454 -> (isum1 bs (\i452 -> (isum1 16 (\i453 -> x250[i452][i453][i454]))))))
-- let dwu = (imap1 64 (\i455 -> (imap1 16 (\i456 -> (isum1 bs (\i457 -> (isum1 16 (\i458 -> (((indicatorp ((isum1 16 (\i459 -> (wu[i455][i459] F.* x162[i457][i458][i459]))) F.+ bu[i455])) F.* x245[i457][i458][i455]) F.* x162[i457][i458][i456])))))))))
-- let dwd = (imap1 16 (\i460 -> (imap1 64 (\i461 -> (isum1 bs (\i462 -> (isum1 16 (\i463 -> (x240[i462][i463][i460] F.* x174[i462][i463][i461])))))))))
-- let dbu = (imap1 64 (\i466 -> (isum1 bs (\i464 -> (isum1 16 (\i465 -> ((indicatorp ((isum1 16 (\i467 -> (wu[i466][i467] F.* x162[i464][i465][i467]))) F.+ bu[i466])) F.* x245[i464][i465][i466])))))))
-- let dbd = (imap1 16 (\i470 -> (isum1 bs (\i468 -> (isum1 16 (\i469 -> x240[i468][i469][i470]))))))
-- let dwf = (imap1 16 (\i471 -> (isum1 bs (\i472 -> (isum1 16 (\i473 -> ((x206[i472][i473][i471] F.* (one F./ x218[i472][i473])) F.* x196[i472][i473][i471])))))))
-- let dbf = (imap1 16 (\i476 -> (isum1 bs (\i474 -> (isum1 16 (\i475 -> x196[i474][i475][i476]))))))
-- let dwc = (imap1 27 (\i477 -> (imap1 16 (\i478 -> (isum1 bs (\i479 -> (isum1 16 (\i480 -> (x102[i479][i480][i477] F.* x184[i479][i480][i478])))))))))
-- let dbc = (imap1 27 (\i483 -> (isum1 bs (\i481 -> (isum1 16 (\i482 -> x102[i481][i482][i483]))))))
-- -- let dtarget = (imap3 bs 16 27 (\i484 i485 i486 -> (x82[i484][i485][i486] F.* (F.neg (F.log (let x488 = (isoftmax1 27 (\i487 -> x0[i484][i485][i487]))
-- -- in x488[i486]))))))

-- in (dwt, dwp, dwa, dba, dwqry, dbqry, dwkey, dbkey, dwval, dbval, dwo, dbo, dwm, dbm, dwu, dbu, dwd, dbd, dwf, dbf, dwc, dbc)
}

module nn64 = nn f64

let sl : i64 = 16
let ed : i64 = 16
let ah : i64 = 4
let hd : i64 = 4
let fd : i64 = 64
let vo : i64 = 27

type params =
  {
  wt   : [vo][ed]f64,                    -- token embeddings
  wp   : [sl][ed]f64,                    -- position embeddings
  wa   : [ed]f64    , ba   : [ed]f64,    -- attention normalization
  wqry : [ed][ed]f64, bqry : [ed]f64,    -- query weights
  wkey : [ed][ed]f64, bkey : [ed]f64,    -- key weights
  wval : [ed][ed]f64, bval : [ed]f64,    -- value weights
  wo   : [ed][ed]f64, bo   : [ed]f64,    -- output weights
  wm   : [ed]f64    , bm   : [ed]f64,    -- MLP normalization
  wu   : [fd][ed]f64, bu   : [fd]f64,    -- MLP up-projection
  wd   : [ed][fd]f64, bd   : [ed]f64,    -- MLP down-projection
  wf   : [ed]f64    , bf   : [ed]f64,    -- final normalization
  -- wc   : [vo][ed]f64,
  bc   : [vo]f64     -- output projection
  }

entry to_params
    (wt: [vo][ed]f64)
    (wp: [sl][ed]f64)
    (wa: [ed]f64) (ba: [ed]f64)
    (wqry: [ed][ed]f64) (bqry: [ed]f64)
    (wkey: [ed][ed]f64) (bkey: [ed]f64)
    (wval: [ed][ed]f64) (bval: [ed]f64)
    (wo: [ed][ed]f64) (bo: [ed]f64)
    (wm: [ed]f64) (bm: [ed]f64)
    (wu: [fd][ed]f64) (bu: [fd]f64)
    (wd: [ed][fd]f64) (bd: [ed]f64)
    (wf: [ed]f64) (bf: [ed]f64)
    (bc: [vo]f64) : params =
    -- (wc: [vo][ed]f64) (bc: [vo]f64) : params =
  -- {wt, wp, wa, ba, wqry, bqry, wkey, bkey, wval, bval, wo, bo, wm, bm, wu, bu, wd, bd, wf, bf, wc, bc}
  {wt, wp, wa, ba, wqry, bqry, wkey, bkey, wval, bval, wo, bo, wm, bm, wu, bu, wd, bd, wf, bf, bc}

def from_params (p : params) :
  (
  [vo][ed]f64, -- token embeddings
  [sl][ed]f64, -- position embeddings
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
  -- [vo][ed]f64, [vo]f64  -- output projection
  ) =
  let {wt, wp, wa, ba, wqry, bqry, wkey, bkey, wval, bval, wo, bo, wm, bm, wu, bu, wd, bd, wf, bf, bc} = p
  -- let {wt, wp, wa, ba, wqry, bqry, wkey, bkey, wval, bval, wo, bo, wm, bm, wu, bu, wd, bd, wf, bf, wc, bc} = p
  in (wt, wp, wa, ba, wqry, bqry, wkey, bkey, wval, bval, wo, bo, wm, bm, wu, bu, wd, bd, wf, bf, bc)

entry forward [bs] (p : params) (ids : [bs][sl]i64) (mask : [sl][sl]f64) : [bs][sl][vo]f64 =
  --  let {wt, wp, wa, ba, wqry, bqry, wkey, bkey, wval, bval, wo, bo, wm, bm, wu, bu, wd, bd, wf, bf, wc, bc} = p
  let {wt, wp, wa, ba, wqry, bqry, wkey, bkey, wval, bval, wo, bo, wm, bm, wu, bu, wd, bd, wf, bf, bc} = p
   let ids' = (imap3 bs sl 1 (\i j _ -> ids[i][j]))
   in (nn64.forward_seq
    (wt:> [27][16]f64)
    (wp:> [16][16]f64)
    (wa:> [16]f64) (ba:> [16]f64)
    (wqry:> [16][16]f64) (bqry:> [16]f64)
    (wkey:> [16][16]f64) (bkey:> [16]f64)
    (wval:> [16][16]f64) (bval:> [16]f64)
    (wo:> [16][16]f64) (bo:> [16]f64)
    (mask :> [16][16]f64)
    (wm:> [16]f64) (bm:> [16]f64)
    (wu:> [64][16]f64) (bu:> [64]f64)
    (wd:> [16][64]f64) (bd:> [16]f64)
    (wf:> [16]f64) (bf:> [16]f64)
    (bc:> [27]f64)-- (wc:> [27][16]f64) (bc:> [27]f64)
    (ids' :> [bs][16][1]i64)
      :> [bs][sl][vo]f64)

entry cal_target [bs] (ids : [bs][sl]i64) : [bs][sl]i64 =
  imap2 bs sl (\i j -> if (j < sl - 1) then ids[i][j + 1] else 666)

entry cal_target_mask [bs] (target : [bs][sl]i64) : [bs][sl][vo]f64 =
  imap3 bs sl vo (\i j k -> (if ((target[i][j] == k)) then 1 else 0))

entry loss [bs] (p : params) (ids : [bs][sl]i64) (mask : [sl][sl]f64) =
   let {wt, wp, wa, ba, wqry, bqry, wkey, bkey, wval, bval, wo, bo, wm, bm, wu, bu, wd, bd, wf, bf, bc} = p
  --  let {wt, wp, wa, ba, wqry, bqry, wkey, bkey, wval, bval, wo, bo, wm, bm, wu, bu, wd, bd, wf, bf, wc, bc} = p
   let ids' = (imap3 bs sl 1 (\i j _ -> ids[i][j]))
   let target = cal_target_mask (cal_target ids)
  --  let target' = (imap3 bs sl 1 (\i j _ -> target[i][j]))
   in
   (nn64.cal_loss
    (wt:> [27][16]f64)
    (wp:> [16][16]f64)
    (wa:> [16]f64) (ba:> [16]f64)
    (wqry:> [16][16]f64) (bqry:> [16]f64)
    (wkey:> [16][16]f64) (bkey:> [16]f64)
    (wval:> [16][16]f64) (bval:> [16]f64)
    (wo:> [16][16]f64) (bo:> [16]f64)
    (mask :> [16][16]f64)
    (wm:> [16]f64) (bm:> [16]f64)
    (wu:> [64][16]f64) (bu:> [64]f64)
    (wd:> [16][64]f64) (bd:> [16]f64)
    (wf:> [16]f64) (bf:> [16]f64)
    (bc:> [27]f64) -- (wc:> [27][16]f64) (bc:> [27]f64)
    (ids' :> [bs][16][1]i64)
    (target :> [bs][16][27]f64)
              :> f64)

-- def grad [bs] (p : params) (ids : [bs][sl]i64) (mask : [sl][sl]f64) :
--         (
--         [vo][ed]f64,
--         [sl][ed]f64,
--         [ed]f64, [ed]f64,
--         [ed][ed]f64, [ed]f64,
--         [ed][ed]f64, [ed]f64,
--         [ed][ed]f64, [ed]f64,
--         [ed][ed]f64, [ed]f64,
--         [ed]f64, [ed]f64,
--         [fd][ed]f64, [fd]f64,
--         [ed][fd]f64, [ed]f64,
--         [ed]f64, [ed]f64,
--         [vo][ed]f64, [vo]f64
--         ) =
--    let {wt, wp, wa, ba, wqry, bqry, wkey, bkey, wval, bval, wo, bo, wm, bm, wu, bu, wd, bd, wf, bf, wc, bc} = p
--    let ids' = (imap3 bs sl 1 (\i j _ -> ids[i][j]))
--    -- cal targets
--    let target = cal_target_mask (cal_target ids)
--    -- cal voc embedding
--   --  let ws = (imap3 bs sl ed (\i j k -> wt[tokens[i][j]][k]))
--    -- cal gradient
--    let (dwt, dwp, dwa, dba, dwqry, dbqry, dwkey, dbkey, dwval, dbval, dwo, dbo, dwm, dbm, dwu, dbu, dwd, dbd, dwf, dbf, dwc, dbc) =
--     (nn64.grad
--     (wt:> [27][16]f64)
--     (wp:> [16][16]f64)
--     (wa:> [16]f64) (ba:> [16]f64)
--     (wqry:> [16][16]f64) (bqry:> [16]f64)
--     (wkey:> [16][16]f64) (bkey:> [16]f64)
--     (wval:> [16][16]f64) (bval:> [16]f64)
--     (wo:> [16][16]f64) (bo:> [16]f64)
--     (mask :> [16][16]f64)
--     (wm:> [16]f64) (bm:> [16]f64)
--     (wu:> [64][16]f64) (bu:> [64]f64)
--     (wd:> [16][64]f64) (bd:> [16]f64)
--     (wf:> [16]f64) (bf:> [16]f64)
--     (wc:> [27][16]f64) (bc:> [27]f64)
--     (ids' :> [bs][16][1]i64)
--     (target :> [bs][16][27]f64)
--                 :>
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
--     [vo][ed]f64, [vo]f64,
--     ))
--   --  let dwt = (imap2 vo ed (\m n -> nn64.isum2 bs sl (\i k -> if (tokens[i][k] == m) then dws[i][k][n] else 0)))
--    in  (dwt, dwp, dwa, dba, dwqry, dbqry, dwkey, dbkey, dwval, dbval, dwo, dbo,  dwm, dbm, dwu, dbu, dwd, dbd, dwf, dbf, dwc, dbc)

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

-- def adam_opt (p : params) (mp : params) (vp : params)
--   (dp : params) (step : i64) steps :
--   (params,  params,  params) =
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
--   let (wc, mwc, vwc) =
--     adam_opt2 p.wc mp.wc vp.wc dp.wc step lt_r

--   let (wf, mwf, vwf) =
--     adam_opt1 p.wf mp.wf vp.wf dp.wf step lt_r
--   let (bf, mbf, vbf) =
--     adam_opt1 p.bf mp.bf vp.bf dp.bf step lt_r

--   let (bc, mbc, vbc) =
--     adam_opt1 p.bc mp.bc vp.bc dp.bc step lt_r

--   let p'  = to_params wt wp wa ba wqry bqry wkey bkey wval bval wo bo wm bm wu bu wd bd wf bf wc bc
--   let mp' = to_params mwt mwp mwa mba mwqry mbqry mwkey mbkey mwval mbval mwo mbo mwm mbm mwu mbu mwd mbd mwf mbf mwc mbc
--   let vp' = to_params vwt vwp vwa vba vwqry vbqry vwkey vbkey vwval vbval vwo vbo vwm vbm vwu vbu vwd vbd vwf vbf vwc vbc
--   in (p', mp', vp')

-- def cal_step [bs] (p : params) (mp : params) (vp : params)
--   (batch : [bs][sl]i64) (mask : [sl][sl]f64)
--   (step : i64) steps :
--   (params,  params,  params) =
--   -- cal gradient
--   let (dwt, dwp, dwa, dba, dwqry, dbqry, dwkey, dbkey, dwval, dbval, dwo, dbo, dwm, dbm, dwu, dbu, dwd, dbd, dwf, dbf, dwc, dbc) =
--     grad p batch mask
--   let dp = to_params dwt dwp dwa dba dwqry dbqry dwkey dbkey dwval dbval dwo dbo dwm dbm dwu dbu dwd dbd dwf dbf dwc dbc
--   -- cal new model weights
--   let (p', mp', vp') =
--     adam_opt p mp vp dp step steps
--   in (p', mp', vp')

-- entry train [bs] [steps] (p : params) (mp : params) (vp : params)
--   (mask : [sl][sl]f64)
--   (batches  : [steps][bs][sl]i64) =
--   let (new_p, new_mp, new_vp) =
--     loop (p', mp', vp') = (p, mp, vp)
--     for step < steps do
--       let batch = batches[step]
--       let (p', mp', vp') = (cal_step p' mp' vp' batch mask step steps)
--       in (p', mp', vp')
--   in ((from_params new_p), (from_params new_mp), (from_params new_vp))

-- entry zero_params : params =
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
--   let wc = imap2 vo ed (\_ _ -> 0)
--   let bc = imap1 vo (\_ -> 0)
--   in {wt, wp, wa, ba, wqry, bqry, wkey, bkey, wval, bval, wo, bo, wm, bm, wu, bu, wd, bd, wf, bf, wc, bc}