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
in (let x10 = (imap2 16 64 (\i64 i65 -> ((((isum1 16 (\i66 -> (wu[i65][i66] F.* x9[i64][i66]))) F.+ bu[i65]) F./ fromi64 2) F.* (one F.+ (F.erf (((isum1 16 (\i67 -> (wu[i65][i67] F.* x9[i64][i67]))) F.+ bu[i65]) F.* (one F./ (F.sqrt (one F.+ one)))))))))
in (let x11 = (imap1 16 (\i68 -> (imap1 16 (\i69 -> (x8[i68][i69] F.+ ((isum1 64 (\i70 -> (wd[i69][i70] F.* x10[i68][i70]))) F.+ bd[i69]))))))
in (let x12 = (imap1 16 (\i71 -> (let x72 = (imap1 16 (\i78 -> ((isum1 16 (\i79 -> x11[i71][i79])) F./ fromi64 16)))
in (let x73 = (imap1 16 (\i80 -> (x11[i71][i80] F.+ (F.neg x72[i80]))))
in (let x74 = (imap1 16 (\i81 -> (x73[i81] F.* x73[i81])))
in (let x75 = ((isum1 16 (\i82 -> x74[i82])) F./ fromi64 16)
in (let x76 = (F.sqrt (x75 F.+ (one F./ fromi64 100000)))
in (imap1 16 (\i77 -> (((x73[i77] F.* (one F./ x76)) F.* wf[i77]) F.+ bf[i77]))))))))))
in (imap1 16 (\i13 -> (imap1 27 (\i83 -> ((isum1 16 (\i84 -> (wt[i83][i84] F.* x12[i13][i84]))) F.+ bc[i83])))))))))))))))))))

#[unsafe] --DANGER: Is this correct?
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
#[unsafe] --DANGER: Is this correct?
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
in (let x15 = (imap2 16 64 (\i69 i70 -> ((((isum1 16 (\i71 -> (wu[i70][i71] F.* x14[i69][i71]))) F.+ bu[i70]) F./ fromi64 2) F.* (one F.+ (F.erf (((isum1 16 (\i72 -> (wu[i70][i72] F.* x14[i69][i72]))) F.+ bu[i70]) F.* (one F./ (F.sqrt (one F.+ one)))))))))
in (let x16 = (imap1 16 (\i73 -> (imap1 16 (\i74 -> (x13[i73][i74] F.+ ((isum1 64 (\i75 -> (wd[i74][i75] F.* x15[i73][i75]))) F.+ bd[i74]))))))
in (let x17 = (imap1 16 (\i76 -> (let x77 = (imap1 16 (\i83 -> ((isum1 16 (\i84 -> x16[i76][i84])) F./ fromi64 16)))
in (let x78 = (imap1 16 (\i85 -> (x16[i76][i85] F.+ (F.neg x77[i85]))))
in (let x79 = (imap1 16 (\i86 -> (x78[i86] F.* x78[i86])))
in (let x80 = ((isum1 16 (\i87 -> x79[i87])) F./ fromi64 16)
in (let x81 = (F.sqrt (x80 F.+ (one F./ fromi64 100000)))
in (imap1 16 (\i82 -> (((x78[i82] F.* (one F./ x81)) F.* wf[i82]) F.+ bf[i82]))))))))))
in (imap1 16 (\i18 -> (imap1 27 (\i88 -> ((isum1 16 (\i89 -> (wt[i88][i89] F.* x17[i18][i89]))) F.+ bc[i88])))))))))))))))))))
in (let x1 = (imap3 bs 16 27 (\i90 i91 i92 -> (target[i90][i91][i92] F.* (F.neg (F.log (let x94 = (isoftmax1 27 (\i93 -> x0[i90][i91][i93]))
in x94[i92]))))))
in ((isum3 bs 16 27 (\i2 i3 i4 -> x1[i2][i3][i4])) F./ fromi64 (bs * 16))))

#[unsafe] --DANGER: Is this correct?
def grad [bs]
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
  (bc: [27]real)
  -- (wc: [27][16]real) (bc: [27]real)
  (ids: [bs][16][1]i64)
  (target: [bs][16][27]real) :
  (
  [27][16]real,            -- token embedding
  [16][16]real,            -- position embedding
  [16]real, [16]real,      -- att normalization
  [16][16]real, [16]real,  -- query weights
  [16][16]real, [16]real,  -- key weights
  [16][16]real, [16]real,  -- val weights
  [16][16]real, [16]real,  -- projection weights
  [16]real, [16]real,      -- mlp normalization
  [64][16]real, [64]real,  -- mpl up projection weights
  [16][64]real, [16]real,  -- mlp down projection weights
  [16]real, [16]real,      -- final normalization
  [27]real,  -- vocabulary projection weights
  -- [27][16]real, [27]real,  -- vocabulary projection weights
  ) =
#[unsafe] --DANGER: Is this correct?
let x0 = (imap1 bs (\i1 -> (let x2 = (imap1 16 (\i15 -> (imap1 16 (\i16 -> (wp[i15][i16] F.+ wt[ids[i1][i15][0]][i16])))))
in (let x3 = (imap1 16 (\i17 -> (let x18 = (imap1 16 (\i23 -> ((isum1 16 (\i24 -> x2[i17][i24])) F./ fromi64 16)))
in (let x19 = (imap1 16 (\i25 -> (x2[i17][i25] F.+ (F.neg x18[i25]))))
in (let x20 = ((isum1 16 (\i26 -> (x19[i26] F.* x19[i26]))) F./ fromi64 16)
in (let x21 = (F.sqrt (x20 F.+ (one F./ fromi64 100000)))
in (imap1 16 (\i22 -> (((x19[i22] F.* (one F./ x21)) F.* wa[i22]) F.+ ba[i22])))))))))
in (let x4 = (imap1 16 (\i27 -> (imap1 16 (\i28 -> ((isum1 16 (\i29 -> (wqry[i28][i29] F.* x3[i27][i29]))) F.+ bqry[i28])))))
in (let x5 = (imap1 16 (\i30 -> (imap1 16 (\i31 -> ((isum1 16 (\i32 -> (wkey[i31][i32] F.* x3[i30][i32]))) F.+ bkey[i31])))))
in (let x6 = (imap1 16 (\i33 -> (imap1 16 (\i34 -> ((isum1 16 (\i35 -> (wval[i34][i35] F.* x3[i33][i35]))) F.+ bval[i34])))))
in (let x7 = (imap1 4 (\i36 -> (let x37 = (imap1 16 (\i39 -> (let x41 = (isoftmax1 16 (\i40 -> (((isum1 4 (\i43 -> (x4[i39][((i36 * 4) + i43)] F.* x5[i40][((i36 * 4) + i43)]))) F./ fromi64 2) F.+ mask[i39][i40])))
in (imap1 16 (\i42 -> x41[i42])))))
in (imap1 16 (\i38 -> (imap1 4 (\i44 -> (isum1 16 (\i45 -> (x37[i38][i45] F.* x6[i45][((i36 * 4) + i44)]))))))))))
in (let x8 = (imap1 16 (\i46 -> (imap1 16 (\i47 -> x7[(i47 / 4)][i46][(i47 % 4)]))))
in (let x9 = (imap1 16 (\i48 -> (imap1 16 (\i49 -> (x2[i48][i49] F.+ ((isum1 16 (\i50 -> (wo[i49][i50] F.* x8[i48][i50]))) F.+ bo[i49]))))))
in (let x10 = (imap1 16 (\i51 -> (let x52 = (imap1 16 (\i57 -> ((isum1 16 (\i58 -> x9[i51][i58])) F./ fromi64 16)))
in (let x53 = (imap1 16 (\i59 -> (x9[i51][i59] F.+ (F.neg x52[i59]))))
in (let x54 = ((isum1 16 (\i60 -> (x53[i60] F.* x53[i60]))) F./ fromi64 16)
in (let x55 = (F.sqrt (x54 F.+ (one F./ fromi64 100000)))
in (imap1 16 (\i56 -> (((x53[i56] F.* (one F./ x55)) F.* wm[i56]) F.+ bm[i56])))))))))
in (let x11 = (imap2 16 64 (\i61 i62 -> ((((isum1 16 (\i63 -> (wu[i62][i63] F.* x10[i61][i63]))) F.+ bu[i62]) F./ fromi64 2) F.* (one F.+ (F.erf (((isum1 16 (\i64 -> (wu[i62][i64] F.* x10[i61][i64]))) F.+ bu[i62]) F.* (one F./ (F.sqrt (one F.+ one)))))))))
in (let x12 = (imap1 16 (\i65 -> (imap1 16 (\i66 -> (x9[i65][i66] F.+ ((isum1 64 (\i67 -> (wd[i66][i67] F.* x11[i65][i67]))) F.+ bd[i66]))))))
in (let x13 = (imap1 16 (\i68 -> (let x69 = (imap1 16 (\i74 -> ((isum1 16 (\i75 -> x12[i68][i75])) F./ fromi64 16)))
in (let x70 = (imap1 16 (\i76 -> (x12[i68][i76] F.+ (F.neg x69[i76]))))
in (let x71 = ((isum1 16 (\i77 -> (x70[i77] F.* x70[i77]))) F./ fromi64 16)
in (let x72 = (F.sqrt (x71 F.+ (one F./ fromi64 100000)))
in (imap1 16 (\i73 -> (((x70[i73] F.* (one F./ x72)) F.* wf[i73]) F.+ bf[i73])))))))))
in (imap1 16 (\i14 -> (imap1 27 (\i78 -> ((isum1 16 (\i79 -> (wt[i78][i79] F.* x13[i14][i79]))) F.+ bc[i78])))))))))))))))))))
let x80 = (imap3 bs 16 27 (\i81 i82 i83 -> (one F./ fromi64 (bs * 16))))
let x84 = (imap1 bs (\i85 -> (imap1 16 (\i86 -> (let x88 = (isoftmax1 27 (\i87 -> x0[i85][i86][i87]))
in (imap1 27 (\i89 -> x88[i89])))))))
let x90 = (imap1 bs (\i91 -> (imap1 16 (\i92 -> (imap1 27 (\i95 -> (F.neg ((target[i91][i92][i95] F.* x80[i91][i92][i95]) F.* (one F./ (let x94 = (isoftmax1 27 (\i93 -> x0[i91][i92][i93]))
in x94[i95]))))))))))
let x96 = (imap1 bs (\i97 -> (imap1 16 (\i98 -> (isum1 27 (\i99 -> (x90[i97][i98][i99] F.* x84[i97][i98][i99])))))))
let x100 = (imap1 bs (\i101 -> (imap1 16 (\i102 -> (imap1 27 (\i103 -> (x84[i101][i102][i103] F.* (x90[i101][i102][i103] F.+ (F.neg x96[i101][i102])))))))))
let x104 = (imap1 bs (\i105 -> (imap1 16 (\i106 -> (imap1 16 (\i107 -> (wp[i106][i107] F.+ wt[ids[i105][i106][0]][i107])))))))
let x108 = (imap1 bs (\i109 -> (imap1 16 (\i110 -> (let x111 = (imap1 16 (\i116 -> ((isum1 16 (\i117 -> x104[i109][i110][i117])) F./ fromi64 16)))
in (let x112 = (imap1 16 (\i118 -> (x104[i109][i110][i118] F.+ (F.neg x111[i118]))))
in (let x113 = ((isum1 16 (\i119 -> (x112[i119] F.* x112[i119]))) F./ fromi64 16)
in (let x114 = (F.sqrt (x113 F.+ (one F./ fromi64 100000)))
in (imap1 16 (\i115 -> (((x112[i115] F.* (one F./ x114)) F.* wa[i115]) F.+ ba[i115])))))))))))
let x120 = (imap1 bs (\i121 -> (imap1 16 (\i122 -> (imap1 16 (\i123 -> ((isum1 16 (\i124 -> (wqry[i123][i124] F.* x108[i121][i122][i124]))) F.+ bqry[i123])))))))
let x125 = (imap1 bs (\i126 -> (imap1 16 (\i127 -> (imap1 16 (\i128 -> ((isum1 16 (\i129 -> (wkey[i128][i129] F.* x108[i126][i127][i129]))) F.+ bkey[i128])))))))
let x130 = (imap1 bs (\i131 -> (imap1 16 (\i132 -> (imap1 16 (\i133 -> ((isum1 16 (\i134 -> (wval[i133][i134] F.* x108[i131][i132][i134]))) F.+ bval[i133])))))))
let x135 = (imap1 bs (\i136 -> (imap1 4 (\i137 -> (let x138 = (imap1 16 (\i140 -> (let x142 = (isoftmax1 16 (\i141 -> (((isum1 4 (\i144 -> (x120[i136][i140][((i137 * 4) + i144)] F.* x125[i136][i141][((i137 * 4) + i144)]))) F./ fromi64 2) F.+ mask[i140][i141])))
in (imap1 16 (\i143 -> x142[i143])))))
in (imap1 16 (\i139 -> (imap1 4 (\i145 -> (isum1 16 (\i146 -> (x138[i139][i146] F.* x130[i136][i146][((i137 * 4) + i145)]))))))))))))
let x147 = (imap1 bs (\i148 -> (imap1 16 (\i149 -> (imap1 16 (\i150 -> x135[i148][(i150 / 4)][i149][(i150 % 4)]))))))
let x151 = (imap1 bs (\i152 -> (imap1 16 (\i153 -> (imap1 16 (\i154 -> (x104[i152][i153][i154] F.+ ((isum1 16 (\i155 -> (wo[i154][i155] F.* x147[i152][i153][i155]))) F.+ bo[i154]))))))))
let x156 = (imap1 bs (\i157 -> (imap1 16 (\i158 -> (let x159 = (imap1 16 (\i164 -> ((isum1 16 (\i165 -> x151[i157][i158][i165])) F./ fromi64 16)))
in (let x160 = (imap1 16 (\i166 -> (x151[i157][i158][i166] F.+ (F.neg x159[i166]))))
in (let x161 = ((isum1 16 (\i167 -> (x160[i167] F.* x160[i167]))) F./ fromi64 16)
in (let x162 = (F.sqrt (x161 F.+ (one F./ fromi64 100000)))
in (imap1 16 (\i163 -> (((x160[i163] F.* (one F./ x162)) F.* wm[i163]) F.+ bm[i163])))))))))))
let x168 = (imap1 bs (\i169 -> (imap2 16 64 (\i170 i171 -> ((((isum1 16 (\i172 -> (wu[i171][i172] F.* x156[i169][i170][i172]))) F.+ bu[i171]) F./ fromi64 2) F.* (one F.+ (F.erf (((isum1 16 (\i173 -> (wu[i171][i173] F.* x156[i169][i170][i173]))) F.+ bu[i171]) F.* (one F./ (F.sqrt (one F.+ one)))))))))))
let x174 = (imap1 bs (\i175 -> (imap1 16 (\i176 -> (imap1 16 (\i177 -> (x151[i175][i176][i177] F.+ ((isum1 64 (\i178 -> (wd[i177][i178] F.* x168[i175][i176][i178]))) F.+ bd[i177]))))))))
let x179 = (imap1 bs (\i180 -> (imap1 16 (\i181 -> (let x182 = (imap1 16 (\i187 -> ((isum1 16 (\i188 -> x174[i180][i181][i188])) F./ fromi64 16)))
in (let x183 = (imap1 16 (\i189 -> (x174[i180][i181][i189] F.+ (F.neg x182[i189]))))
in (let x184 = ((isum1 16 (\i190 -> (x183[i190] F.* x183[i190]))) F./ fromi64 16)
in (let x185 = (F.sqrt (x184 F.+ (one F./ fromi64 100000)))
in (imap1 16 (\i186 -> (((x183[i186] F.* (one F./ x185)) F.* wf[i186]) F.+ bf[i186])))))))))))
let x191 = (imap1 bs (\i192 -> (imap1 16 (\i193 -> (imap1 16 (\i194 -> (isum1 27 (\i195 -> (wt[i195][i194] F.* x100[i192][i193][i195])))))))))
let x196 = (imap1 bs (\i197 -> (imap1 16 (\i198 -> (imap1 16 (\i199 -> ((isum1 16 (\i200 -> x174[i197][i198][i200])) F./ fromi64 16)))))))
let x201 = (imap1 bs (\i202 -> (imap1 16 (\i203 -> (imap1 16 (\i204 -> (x174[i202][i203][i204] F.+ (F.neg x196[i202][i203][i204]))))))))
let x205 = (imap1 bs (\i206 -> (imap1 16 (\i207 -> (imap1 16 (\i208 -> (x201[i206][i207][i208] F.* x201[i206][i207][i208])))))))
let x209 = (imap1 bs (\i210 -> (imap1 16 (\i211 -> ((isum1 16 (\i212 -> x205[i210][i211][i212])) F./ fromi64 16)))))
let x213 = (imap1 bs (\i214 -> (imap1 16 (\i215 -> (F.sqrt (x209[i214][i215] F.+ (one F./ fromi64 100000)))))))
let x216 = (imap1 bs (\i217 -> (imap1 16 (\i218 -> (F.neg ((one F./ x213[i217][i218]) F.* ((isum1 16 (\i219 -> (x201[i217][i218][i219] F.* (x191[i217][i218][i219] F.* wf[i219])))) F.* (one F./ x213[i217][i218]))))))))
let x220 = (imap1 bs (\i221 -> (imap1 16 (\i222 -> (x216[i221][i222] F.* (one F./ ((one F.+ one) F.* (F.sqrt (x209[i221][i222] F.+ (one F./ fromi64 100000))))))))))
let x223 = (imap1 bs (\i224 -> (imap1 16 (\i225 -> (imap1 16 (\i226 -> (x220[i224][i225] F./ fromi64 16)))))))
let x227 = (imap1 bs (\i228 -> (imap1 16 (\i229 -> (imap1 16 (\i230 -> ((((x191[i228][i229][i230] F.* wf[i230]) F.* (one F./ x213[i228][i229])) F.+ (x201[i228][i229][i230] F.* x223[i228][i229][i230])) F.+ (x223[i228][i229][i230] F.* x201[i228][i229][i230]))))))))
let x231 = (imap1 bs (\i232 -> (imap1 16 (\i233 -> (imap1 16 (\i234 -> (F.neg x227[i232][i233][i234])))))))
let x235 = (imap1 bs (\i236 -> (imap1 16 (\i237 -> (imap1 16 (\i238 -> (x227[i236][i237][i238] F.+ (isum1 16 (\i239 -> (x231[i236][i237][i239] F./ fromi64 16))))))))))
let x240 = (imap1 bs (\i241 -> (imap1 16 (\i242 -> (imap1 64 (\i243 -> (isum1 16 (\i244 -> (wd[i244][i243] F.* x235[i241][i242][i244])))))))))
let x245 = (imap1 bs (\i246 -> (imap1 16 (\i247 -> (imap1 16 (\i248 -> ((isum1 64 (\i249 -> (wu[i249][i248] F.* ((((one F.+ one) F.* (one F./ (F.sqrt F.pi))) F.* ((F.exp (F.neg ((((isum1 16 (\i250 -> (wu[i249][i250] F.* x156[i246][i247][i250]))) F.+ bu[i249]) F.* (one F./ (F.sqrt (one F.+ one)))) F.* (((isum1 16 (\i251 -> (wu[i249][i251] F.* x156[i246][i247][i251]))) F.+ bu[i249]) F.* (one F./ (F.sqrt (one F.+ one))))))) F.* ((((isum1 16 (\i252 -> (wu[i249][i252] F.* x156[i246][i247][i252]))) F.+ bu[i249]) F./ fromi64 2) F.* x240[i246][i247][i249]))) F.* (one F./ (F.sqrt (one F.+ one))))))) F.+ (isum1 64 (\i253 -> (wu[i253][i248] F.* ((x240[i246][i247][i253] F.* (one F.+ (F.erf (((isum1 16 (\i254 -> (wu[i253][i254] F.* x156[i246][i247][i254]))) F.+ bu[i253]) F.* (one F./ (F.sqrt (one F.+ one))))))) F./ fromi64 2)))))))))))
let x255 = (imap1 bs (\i256 -> (imap1 16 (\i257 -> (imap1 16 (\i258 -> ((isum1 16 (\i259 -> x151[i256][i257][i259])) F./ fromi64 16)))))))
let x260 = (imap1 bs (\i261 -> (imap1 16 (\i262 -> (imap1 16 (\i263 -> (x151[i261][i262][i263] F.+ (F.neg x255[i261][i262][i263]))))))))
let x264 = (imap1 bs (\i265 -> (imap1 16 (\i266 -> (imap1 16 (\i267 -> (x260[i265][i266][i267] F.* x260[i265][i266][i267])))))))
let x268 = (imap1 bs (\i269 -> (imap1 16 (\i270 -> ((isum1 16 (\i271 -> x264[i269][i270][i271])) F./ fromi64 16)))))
let x272 = (imap1 bs (\i273 -> (imap1 16 (\i274 -> (F.sqrt (x268[i273][i274] F.+ (one F./ fromi64 100000)))))))
let x275 = (imap1 bs (\i276 -> (imap1 16 (\i277 -> (F.neg ((one F./ x272[i276][i277]) F.* ((isum1 16 (\i278 -> (x260[i276][i277][i278] F.* (x245[i276][i277][i278] F.* wm[i278])))) F.* (one F./ x272[i276][i277]))))))))
let x279 = (imap1 bs (\i280 -> (imap1 16 (\i281 -> (x275[i280][i281] F.* (one F./ ((one F.+ one) F.* (F.sqrt (x268[i280][i281] F.+ (one F./ fromi64 100000))))))))))
let x282 = (imap1 bs (\i283 -> (imap1 16 (\i284 -> (imap1 16 (\i285 -> (x279[i283][i284] F./ fromi64 16)))))))
let x286 = (imap1 bs (\i287 -> (imap1 16 (\i288 -> (imap1 16 (\i289 -> ((((x245[i287][i288][i289] F.* wm[i289]) F.* (one F./ x272[i287][i288])) F.+ (x260[i287][i288][i289] F.* x282[i287][i288][i289])) F.+ (x282[i287][i288][i289] F.* x260[i287][i288][i289]))))))))
let x290 = (imap1 bs (\i291 -> (imap1 16 (\i292 -> (imap1 16 (\i293 -> (F.neg x286[i291][i292][i293])))))))
let x294 = (imap1 bs (\i295 -> (imap1 16 (\i296 -> (imap1 16 (\i297 -> (x235[i295][i296][i297] F.+ (x286[i295][i296][i297] F.+ (isum1 16 (\i298 -> (x290[i295][i296][i298] F./ fromi64 16)))))))))))
let x299 = (imap1 bs (\i300 -> (imap1 16 (\i301 -> (imap1 16 (\i302 -> (isum1 16 (\i303 -> (wo[i303][i302] F.* x294[i300][i301][i303])))))))))
let x304 = (imap1 bs (\i305 -> (imap1 4 (\i306 -> (imap1 16 (\i307 -> (imap1 4 (\i308 -> x299[i305][i307][((i306 * 4) + i308)]))))))))
let x309 = (imap1 bs (\i310 -> (imap1 4 (\i311 -> (imap1 16 (\i312 -> (let x314 = (isoftmax1 16 (\i313 -> (((isum1 4 (\i316 -> (x120[i310][i312][((i311 * 4) + i316)] F.* x125[i310][i313][((i311 * 4) + i316)]))) F./ fromi64 2) F.+ mask[i312][i313])))
in (imap1 16 (\i315 -> x314[i315])))))))))
let x317 = (imap1 bs (\i318 -> (imap1 4 (\i319 -> (imap1 16 (\i320 -> (imap1 16 (\i321 -> (isum1 4 (\i322 -> (x304[i318][i319][i320][i322] F.* x130[i318][i321][((i319 * 4) + i322)])))))))))))
let x323 = (imap1 bs (\i324 -> (imap1 4 (\i325 -> (imap1 16 (\i326 -> (imap1 16 (\i327 -> x317[i324][i325][i326][i327]))))))))
let x328 = (imap1 bs (\i329 -> (imap1 4 (\i330 -> (imap1 16 (\i331 -> (isum1 16 (\i332 -> (x323[i329][i330][i331][i332] F.* x309[i329][i330][i331][i332])))))))))
let x333 = (imap1 bs (\i334 -> (imap1 16 (\i335 -> (imap1 16 (\i336 -> (isum1 16 (\i337 -> (x309[i334][(i336 / 4)][i337][i335] F.* x304[i334][(i336 / 4)][i337][(i336 % 4)])))))))))
let x338 = (imap1 bs (\i339 -> (imap1 16 (\i340 -> (imap1 16 (\i341 -> (isum1 16 (\i342 -> (x120[i339][i342][(((i341 / 4) * 4) + (i341 % 4))] F.* ((x309[i339][(i341 / 4)][i342][i340] F.* (x323[i339][(i341 / 4)][i342][i340] F.+ (F.neg x328[i339][(i341 / 4)][i342]))) F./ fromi64 2))))))))))
let x343 = (imap1 bs (\i344 -> (imap1 16 (\i345 -> (imap1 16 (\i346 -> (isum1 16 (\i347 -> (((x309[i344][(i346 / 4)][i345][i347] F.* (x323[i344][(i346 / 4)][i345][i347] F.+ (F.neg x328[i344][(i346 / 4)][i345]))) F./ fromi64 2) F.* x125[i344][i347][(((i346 / 4) * 4) + (i346 % 4))])))))))))
let x348 = (imap1 bs (\i349 -> (imap1 16 (\i350 -> (imap1 16 (\i351 -> (((isum1 16 (\i352 -> (wval[i352][i351] F.* x333[i349][i350][i352]))) F.+ (isum1 16 (\i353 -> (wkey[i353][i351] F.* x338[i349][i350][i353])))) F.+ (isum1 16 (\i354 -> (wqry[i354][i351] F.* x343[i349][i350][i354]))))))))))
let x355 = (imap1 bs (\i356 -> (imap1 16 (\i357 -> (imap1 16 (\i358 -> ((isum1 16 (\i359 -> x104[i356][i357][i359])) F./ fromi64 16)))))))
let x360 = (imap1 bs (\i361 -> (imap1 16 (\i362 -> (imap1 16 (\i363 -> (x104[i361][i362][i363] F.+ (F.neg x355[i361][i362][i363]))))))))
let x364 = (imap1 bs (\i365 -> (imap1 16 (\i366 -> (imap1 16 (\i367 -> (x360[i365][i366][i367] F.* x360[i365][i366][i367])))))))
let x368 = (imap1 bs (\i369 -> (imap1 16 (\i370 -> ((isum1 16 (\i371 -> x364[i369][i370][i371])) F./ fromi64 16)))))
let x372 = (imap1 bs (\i373 -> (imap1 16 (\i374 -> (F.sqrt (x368[i373][i374] F.+ (one F./ fromi64 100000)))))))
let x375 = (imap1 bs (\i376 -> (imap1 16 (\i377 -> (F.neg ((one F./ x372[i376][i377]) F.* ((isum1 16 (\i378 -> (x360[i376][i377][i378] F.* (x348[i376][i377][i378] F.* wa[i378])))) F.* (one F./ x372[i376][i377]))))))))
let x379 = (imap1 bs (\i380 -> (imap1 16 (\i381 -> (x375[i380][i381] F.* (one F./ ((one F.+ one) F.* (F.sqrt (x368[i380][i381] F.+ (one F./ fromi64 100000))))))))))
let x382 = (imap1 bs (\i383 -> (imap1 16 (\i384 -> (imap1 16 (\i385 -> (x379[i383][i384] F./ fromi64 16)))))))
let x386 = (imap1 bs (\i387 -> (imap1 16 (\i388 -> (imap1 16 (\i389 -> ((((x348[i387][i388][i389] F.* wa[i389]) F.* (one F./ x372[i387][i388])) F.+ (x360[i387][i388][i389] F.* x382[i387][i388][i389])) F.+ (x382[i387][i388][i389] F.* x360[i387][i388][i389]))))))))
let x390 = (imap1 bs (\i391 -> (imap1 16 (\i392 -> (imap1 16 (\i393 -> (F.neg x386[i391][i392][i393])))))))
let x394 = (imap1 bs (\i395 -> (imap1 16 (\i396 -> (imap1 16 (\i397 -> (x294[i395][i396][i397] F.+ (x386[i395][i396][i397] F.+ (isum1 16 (\i398 -> (x390[i395][i396][i398] F./ fromi64 16)))))))))))

let dwt = (imap1 27 (\i399 -> (imap1 16 (\i400 -> (isum1 bs (\i401 -> ((isum1 16 (\i402 -> (x100[i401][i402][i399] F.* x179[i401][i402][i400]))) F.+ (isum1 16 (\i403 -> (if ((i399 == ids[i401][i403][0])) then x394[i401][i403][i400] else zero))))))))))
let dwp = (imap2 16 16 (\i405 i406 -> (isum1 bs (\i404 -> x394[i404][i405][i406]))))
let dwa = (imap1 16 (\i407 -> (isum1 bs (\i408 -> (isum1 16 (\i409 -> ((x360[i408][i409][i407] F.* (one F./ x372[i408][i409])) F.* x348[i408][i409][i407])))))))
let dba = (imap1 16 (\i412 -> (isum1 bs (\i410 -> (isum1 16 (\i411 -> x348[i410][i411][i412]))))))
let dwqry = (imap1 16 (\i413 -> (imap1 16 (\i414 -> (isum1 bs (\i415 -> (isum1 16 (\i416 -> (x343[i415][i416][i413] F.* x108[i415][i416][i414])))))))))
let dwkey = (imap1 16 (\i417 -> (imap1 16 (\i418 -> (isum1 bs (\i419 -> (isum1 16 (\i420 -> (x338[i419][i420][i417] F.* x108[i419][i420][i418])))))))))
let dwval = (imap1 16 (\i421 -> (imap1 16 (\i422 -> (isum1 bs (\i423 -> (isum1 16 (\i424 -> (x333[i423][i424][i421] F.* x108[i423][i424][i422])))))))))
let dwo = (imap1 16 (\i425 -> (imap1 16 (\i426 -> (isum1 bs (\i427 -> (isum1 16 (\i428 -> (x294[i427][i428][i425] F.* x147[i427][i428][i426])))))))))
let dbqry = (imap1 16 (\i431 -> (isum1 bs (\i429 -> (isum1 16 (\i430 -> x343[i429][i430][i431]))))))
let dbkey = (imap1 16 (\i434 -> (isum1 bs (\i432 -> (isum1 16 (\i433 -> x338[i432][i433][i434]))))))
let dbval = (imap1 16 (\i437 -> (isum1 bs (\i435 -> (isum1 16 (\i436 -> x333[i435][i436][i437]))))))
let dbo = (imap1 16 (\i440 -> (isum1 bs (\i438 -> (isum1 16 (\i439 -> x294[i438][i439][i440]))))))
let dmask = (imap1 16 (\i441 -> (imap1 16 (\i444 -> (isum1 bs (\i442 -> (isum1 4 (\i443 -> (x309[i442][i443][i441][i444] F.* (x323[i442][i443][i441][i444] F.+ (F.neg x328[i442][i443][i441])))))))))))
let dwm = (imap1 16 (\i445 -> (isum1 bs (\i446 -> (isum1 16 (\i447 -> ((x260[i446][i447][i445] F.* (one F./ x272[i446][i447])) F.* x245[i446][i447][i445])))))))
let dbm = (imap1 16 (\i450 -> (isum1 bs (\i448 -> (isum1 16 (\i449 -> x245[i448][i449][i450]))))))
let dwu = (imap1 64 (\i451 -> (imap1 16 (\i452 -> (isum1 bs (\i453 -> ((isum1 16 (\i454 -> (((((one F.+ one) F.* (one F./ (F.sqrt F.pi))) F.* ((F.exp (F.neg ((((isum1 16 (\i455 -> (wu[i451][i455] F.* x156[i453][i454][i455]))) F.+ bu[i451]) F.* (one F./ (F.sqrt (one F.+ one)))) F.* (((isum1 16 (\i456 -> (wu[i451][i456] F.* x156[i453][i454][i456]))) F.+ bu[i451]) F.* (one F./ (F.sqrt (one F.+ one))))))) F.* ((((isum1 16 (\i457 -> (wu[i451][i457] F.* x156[i453][i454][i457]))) F.+ bu[i451]) F./ fromi64 2) F.* x240[i453][i454][i451]))) F.* (one F./ (F.sqrt (one F.+ one)))) F.* x156[i453][i454][i452]))) F.+ (isum1 16 (\i458 -> (((x240[i453][i458][i451] F.* (one F.+ (F.erf (((isum1 16 (\i459 -> (wu[i451][i459] F.* x156[i453][i458][i459]))) F.+ bu[i451]) F.* (one F./ (F.sqrt (one F.+ one))))))) F./ fromi64 2) F.* x156[i453][i458][i452]))))))))))
let dwd = (imap1 16 (\i460 -> (imap1 64 (\i461 -> (isum1 bs (\i462 -> (isum1 16 (\i463 -> (x235[i462][i463][i460] F.* x168[i462][i463][i461])))))))))
let dbu = (imap1 64 (\i467 -> (isum1 bs (\i464 -> ((isum1 16 (\i465 -> ((((one F.+ one) F.* (one F./ (F.sqrt F.pi))) F.* ((F.exp (F.neg ((((isum1 16 (\i468 -> (wu[i467][i468] F.* x156[i464][i465][i468]))) F.+ bu[i467]) F.* (one F./ (F.sqrt (one F.+ one)))) F.* (((isum1 16 (\i469 -> (wu[i467][i469] F.* x156[i464][i465][i469]))) F.+ bu[i467]) F.* (one F./ (F.sqrt (one F.+ one))))))) F.* ((((isum1 16 (\i470 -> (wu[i467][i470] F.* x156[i464][i465][i470]))) F.+ bu[i467]) F./ fromi64 2) F.* x240[i464][i465][i467]))) F.* (one F./ (F.sqrt (one F.+ one)))))) F.+ (isum1 16 (\i466 -> ((x240[i464][i466][i467] F.* (one F.+ (F.erf (((isum1 16 (\i471 -> (wu[i467][i471] F.* x156[i464][i466][i471]))) F.+ bu[i467]) F.* (one F./ (F.sqrt (one F.+ one))))))) F./ fromi64 2))))))))
let dbd = (imap1 16 (\i474 -> (isum1 bs (\i472 -> (isum1 16 (\i473 -> x235[i472][i473][i474]))))))
let dwf = (imap1 16 (\i475 -> (isum1 bs (\i476 -> (isum1 16 (\i477 -> ((x201[i476][i477][i475] F.* (one F./ x213[i476][i477])) F.* x191[i476][i477][i475])))))))
let dbf = (imap1 16 (\i480 -> (isum1 bs (\i478 -> (isum1 16 (\i479 -> x191[i478][i479][i480]))))))
let dbc = (imap1 27 (\i483 -> (isum1 bs (\i481 -> (isum1 16 (\i482 -> x100[i481][i482][i483]))))))
let dtarget = (imap3 bs 16 27 (\i484 i485 i486 -> (x80[i484][i485][i486] F.* (F.neg (F.log (let x488 = (isoftmax1 27 (\i487 -> x0[i484][i485][i487]))
in x488[i486]))))))


in (dwt, dwp, dwa, dba, dwqry, dbqry, dwkey, dbkey, dwval, dbval, dwo, dbo, dwm, dbm, dwu, dbu, dwd, dbd, dwf, dbf, dbc)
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

#[unsafe] --DANGER: Is this correct?
def grad [bs] (p : params) (ids : [bs][sl]i64) (mask : [sl][sl]f64) =
   let {wt, wp, wa, ba, wqry, bqry, wkey, bkey, wval, bval, wo, bo, wm, bm, wu, bu, wd, bd, wf, bf, bc} = p
   let ids' = (imap3 bs sl 1 (\i j _ -> ids[i][j]))
   -- cal targets
   let target = cal_target_mask (cal_target ids)
   -- cal voc embedding
  --  let ws = (imap3 bs sl ed (\i j k -> wt[tokens[i][j]][k]))
   -- cal gradient
   let (dwt, dwp, dwa, dba, dwqry, dbqry, dwkey, dbkey, dwval, dbval, dwo, dbo, dwm, dbm, dwu, dbu, dwd, dbd, dwf, dbf, dbc) =
    #[unsafe] --DANGER: Is this correct?
    (nn64.grad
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
    (bc:> [27]f64)
    -- (wc:> [27][16]f64) (bc:> [27]f64)
    (ids' :> [bs][16][1]i64)
    (target :> [bs][16][27]f64)
                :>
    (
    [vo][ed]f64,
    [sl][ed]f64,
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
    -- [vo][ed]f64, [vo]f64,
    ))
  --  let dwt = (imap2 vo ed (\m n -> nn64.isum2 bs sl (\i k -> if (tokens[i][k] == m) then dws[i][k][n] else 0)))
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
def adam_opt (p : params) (mp : params) (vp : params)
  (dp : params) (step : i64) steps :
  (params,  params,  params) =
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
def cal_step [bs] (p : params) (mp : params) (vp : params)
  (batch : [bs][sl]i64) (mask : [sl][sl]f64)
  (step : i64) steps :
  (params,  params,  params) =
  -- cal gradient
  let (dwt, dwp, dwa, dba, dwqry, dbqry, dwkey, dbkey, dwval, dbval, dwo, dbo, dwm, dbm, dwu, dbu, dwd, dbd, dwf, dbf, dbc) =
    grad p batch mask
  let dp = to_params dwt dwp dwa dba dwqry dbqry dwkey dbkey dwval dbval dwo dbo dwm dbm dwu dbu dwd dbd dwf dbf dbc
  -- cal new model weights
  let (p', mp', vp') =
    adam_opt p mp vp dp step steps
  in (p', mp', vp')

entry train [bs] [steps] (p : params) (mp : params) (vp : params)
  (mask : [sl][sl]f64)
  (batches  : [steps][bs][sl]i64) =
  let (new_p, new_mp, new_vp) =
    loop (p', mp', vp') = (p, mp, vp)
    for step < steps do
      let batch = batches[step]
      let (p', mp', vp') = (cal_step p' mp' vp' batch mask step steps)
      in (p', mp', vp')
  in ((from_params new_p), (from_params new_mp), (from_params new_vp))

entry zero_params : params =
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
  -- let wc = imap2 vo ed (\_ _ -> 0)
  let bc = imap1 vo (\_ -> 0)
  in {wt, wp, wa, ba, wqry, bqry, wkey, bkey, wval, bval, wo, bo, wm, bm, wu, bu, wd, bd, wf, bf, bc}