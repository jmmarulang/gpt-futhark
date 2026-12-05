{-# OPTIONS  --backtracking-instance-search #-}

-- {-# OPTIONS --warn=noUserWarning #-}
module _ where
module _ where
  open import Data.Nat using (ℕ; zero; suc)
  open import Data.List as L using (List; []; _∷_)
  open import Ar hiding (Ix ; sum; slide; backslide; imapb; selb)
  open import Relation.Binary.PropositionalEquality hiding ([_])
  open import Relation.Nullary
  open import Function
  infixl 15 _▹_

  cong₃ : {X Y Z W : Set} (f : X → Y → Z → W) → ∀ {x x₁ y y₁ z z₁}
        → x ≡ x₁ → y ≡ y₁ → z ≡ z₁ → f x y z ≡ f x₁ y₁ z₁
  cong₃ _ refl refl refl = refl

  data BT : Set where
    ℝ  : BT
    ℙ : S → BT

  data IS : Set where
    ar′ : S → BT → IS

  pattern ari s p = ar′ s (ℙ p)
  pattern ix s = ari [] s
  pattern ar s = ar′ s ℝ

  data Ctx : Set where
    ε    : Ctx
    _▹_  : Ctx → IS → Ctx

  variable
    Γ Δ Ξ Ψ : Ctx
    is ip iq ir : IS
    A B  C : BT

  data _∈_ : IS → Ctx → Set where
    here  : is ∈ (Γ ▹ is)
    there : is ∈ Γ → is ∈ (Γ ▹ ip)

  pattern v₀ = here
  pattern v₁ = there v₀
  pattern v₂ = there v₁
  pattern v₃ = there v₂
  pattern v₄ = there v₃
  pattern v₅ = there v₄
  pattern v₆ = there v₅
  pattern v₇ = there v₆
  pattern v₈ = there v₇
  pattern v₉ = there v₈
  pattern v₁₀ = there v₉
  pattern v₁₁ = there v₁₀
  pattern v₁₂ = there v₁₁
  pattern v₁₃ = there v₁₂

  v-inj : ∀ {ip} {x y : is ∈ Γ} → (there {ip = ip} x ≡ there y) → (x ≡ y)
  v-inj refl = refl

  -- We only use this for variable comparison.
  _/_ : (Γ : Ctx) → is ∈ Γ → Ctx
  (Γ ▹ x) / here = Γ
  (Γ ▹ x) / there v = (Γ / v) ▹ x

  wkv-/ : (v : is ∈ Γ) → ip ∈ (Γ / v) → ip ∈ Γ
  wkv-/ here w = there w
  wkv-/ (there v) here = here
  wkv-/ (there v) (there w) = there (wkv-/ v w)

  data Eq : is ∈ Γ → ip ∈ Γ → Set where
    veq : {x : is ∈ Γ} → Eq x x
    neq : (x : is ∈ Γ) → (y : ip ∈ (Γ / x)) → Eq x (wkv-/ x y)

  eq? : (x : is ∈ Γ) → (y : ip ∈ Γ) → Eq x y
  eq? v₀ v₀ = veq
  eq? v₀ (there y) = neq v₀ y
  eq? (there x) v₀ = neq (there x) v₀
  eq? (there x) (there y) with eq? x y
  ... | veq = veq
  ... | neq .x y = neq (there x) (there y)

  unthere : {x y : is ∈ Γ} → there {ip = ip} x ≡ there y → x ≡ y
  unthere refl = refl

  neq-wkv : (x : is ∈ Γ) (y : is ∈ (Γ / x)) → x ≢ wkv-/ x y
  neq-wkv v₀ y = λ ()
  neq-wkv (there x) v₀ = λ ()
  neq-wkv (there x) (there y) p = (neq-wkv x y) (unthere p)

  infixl 10 _⊞_
  infixl 10 _⊟_
  infixl 15 _⊠_
  -- infixl 15 _⊔_

  data Kop : Set where
    𝟘ₒ 𝟙ₒ πₒ : Kop

  -- Jairo made
  data Uop : Set where
    -- logistic
    ⊟ₒ
    -- Jairo made
      reluₒ
      √ₒ
      𝟙/ₒ
      𝕚+ₒ
      lnₒ
      𝕖^ₒ
      erfₒ
      softmaxₒ : Uop
    scₒ  : ℕ → Uop
  data Bop : Set where
    ⊞ₒ ⊠ₒ : Bop

  data Mop : BT → S → S → S → Set where
    imapsₒ : Mop B s [] s
    imapₒ  : q ≡ s ⊗ p → Mop B s p q
    imapbₒ : s * p ≈ q → Mop B s p q
    sumₒ   : ℝ ≡ B → Mop B s p p

  data Sop  : S → S → S → Set where
    selsₒ : Sop s s []
    selₒ  : s ≡ p ⊗ q → Sop s p q
    selbₒ : p * q ≈ s → Sop s p q

  data E : Ctx → IS → Set where
    var        : is ∈ Γ → E Γ is

    kop        : Kop → E Γ (ar s)
    uop        : Uop → E Γ (ar s) → E Γ (ar s)
    bop        : Bop → E Γ (ar s) → E Γ (ar s) → E Γ (ar s)

    mop        : Mop B s p q → E (Γ ▹ ix s) (ar′ p B) → E Γ (ar′ q B)
    sop        : Sop s p q → E Γ (ar′ s B) → E Γ (ix p) → E Γ (ar′ q B)

    zero-but   : E Γ (ix s) → E Γ (ix s) → E Γ (ar p) → E Γ (ar p)

    let′       : E Γ (ar s) → E (Γ ▹ ar s) (ar p) → E Γ (ar p)

  pattern 𝟙 {s = s} = kop {s = s} 𝟙ₒ
  pattern 𝟘 {s = s} = kop {s = s} 𝟘ₒ
  pattern π {s = s} = kop {s = s} πₒ

  pattern ⊟_    a = uop ⊟ₒ a
  pattern √     a = uop √ₒ a
  pattern 𝟙/    a = uop 𝟙/ₒ a
  pattern erf   a = uop erfₒ a
  pattern relu   a = uop reluₒ a
  pattern 𝕚+    a = uop 𝕚+ₒ a
  pattern 𝕖^     a = uop 𝕖^ₒ a
  pattern ln    a = uop lnₒ a
  pattern softmax {s} a = uop {s = s} softmaxₒ a
  pattern _/ₙ_ a n = uop (scₒ n) a

  pattern _⊞_ a b = bop ⊞ₒ a b
  pattern _⊠_ a b = bop ⊠ₒ a b

  pattern imaps {B = B} {s = s} {p = p} {q = q} a =
    mop {B = B} {s = s} {p = p} {q = q} imapsₒ a
  pattern imap′ {B = B} {s = s} {p = p} {q = q} b =
    mop {B = B} {s = s} {p = p} {q = q} (imapₒ refl) b
  pattern imapb {B = B} {s = s} {p = p} {q = q} a b =
    mop {B = B} {s = s} {p = p} {q = q} (imapbₒ a) b
  pattern sum′ {B = B} {s = s} {p = p} {q = q} b =
    mop {B = B} {s = s} {p = p} {q = q} (sumₒ refl) b

  pattern sels {Γ = Γ} {s = s} {p = p} {q = q} a b =
    sop {s = s} {p = p} {q = q} {Γ = Γ} selsₒ a b
  pattern sel′ {Γ = Γ} {s = s} {p = p} {q = q} b c =
    sop {s = s} {p = p} {q = q} {Γ = Γ} (selₒ refl) b c
  pattern selb {s = s} {p = p} {q = q} a b c =
    sop {s = s} {p = p} {q = q} (selbₒ a) b c

  imap : E (Γ ▹ ix s) (ar′ p B) → E Γ (ar′ (s ⊗ p) B)
  imap e = imap′ e

  sum : E (Γ ▹ ix s) (ar p) → E Γ (ar p)
  sum e = sum′ e

  sel : E Γ (ar′ (s ⊗ p) B) → E Γ (ix s) → E Γ (ar′ p B)
  sel e i = sel′ e i

  _⊟_ : ( a b : E Γ (ar s)) → E Γ (ar s)
  _⊟_ a b = a ⊞ ⊟ b

  _//_ : ( a b : E Γ (ar s)) → E Γ (ar s)
  _//_ a b = a ⊠ (𝟙/ b)

  scaledown : ℕ → ( a : E Γ (ar s)) → E Γ (ar s)
  scaledown n e = e /ₙ n

  𝟚 : E Γ (ar s)
  𝟚 = 𝟙 ⊞ 𝟙

  var-inj : ∀ {x y : is ∈ Γ} → (var x ≡ var y) → (x ≡ y)
  var-inj refl = refl

  scaledown-inj : ∀ {x y} → scₒ x ≡ scₒ y → (x ≡ y)
  scaledown-inj refl = refl

module WkSub where
  open import Data.Nat using (ℕ; zero; suc; _+_)
  open import Relation.Binary.PropositionalEquality hiding ([_])
  open import Function
  open import Ar hiding (sum; slide; backslide; map ; imapb; selb)

  data _⊆_ : Ctx → Ctx → Set where
    ε    : ε ⊆ ε
    skip : Γ ⊆ Δ → Γ ⊆ (Δ ▹ is)
    keep : Γ ⊆ Δ → (Γ ▹ is) ⊆ (Δ ▹ is)

  skip′ : Γ ⊆ Δ → Γ ⊆ (Δ ▹ ar′ s B)
  skip′ = skip

  keep′ : Γ ⊆ Δ → (Γ ▹ ar′ s B) ⊆ (Δ ▹ ar′ s B)
  keep′ = keep

  wkv : Γ ⊆ Δ → is ∈ Γ → is ∈ Δ
  wkv (skip s) v = there (wkv s v)
  wkv (keep s) v₀ = v₀
  wkv (keep s) (there v) = there (wkv s v)

  wk : Γ ⊆ Δ → E Γ is → E Δ is
  wk s (var x) = var (wkv s x)
  wk s (kop x) = (kop x)
  wk s (uop x e) = uop x (wk s e)
  wk s (bop x e e₁) = bop x (wk s e) (wk s e₁)
  wk s (mop x e) = mop x (wk (keep s) e)
  wk s (sop x e e₁) = sop x (wk s e) (wk s e₁)
  wk s (zero-but e e₁ e₂) = zero-but (wk s e) (wk s e₁) (wk s e₂)
  wk s (let′ e e₁) = let′(wk s e) (wk (keep s) e₁)

  _∙ʷ_ : Δ ⊆ Ψ → Γ ⊆ Δ → Γ ⊆ Ψ
  s ∙ʷ ε = s
  skip s ∙ʷ skip p = skip (s ∙ʷ skip p)
  keep s ∙ʷ skip p = skip s ∙ʷ p
  skip s ∙ʷ keep p = skip (s ∙ʷ keep p)
  keep s ∙ʷ keep p = keep (s ∙ʷ p)

  ⊆-eq : Γ ⊆ Γ
  ⊆-eq {ε} = ε
  ⊆-eq {Γ ▹ x} = keep ⊆-eq

  ⊆-ε : ε ⊆ Γ
  ⊆-ε {ε} = ε
  ⊆-ε {Γ ▹ x} = skip ⊆-ε

  ⊆-inj : (Γ ▹ is) ⊆ (Δ ▹ ip) → Γ ⊆ Δ
  ⊆-inj (skip s) = s ∙ʷ skip ⊆-eq
  ⊆-inj (keep s) = s ∙ʷ ⊆-eq

  open import Data.Empty

  _↑ : E Γ is → E (Γ ▹ ip) is
  _↑ = wk (skip ⊆-eq)

  wk-/ : (v : is ∈ Γ) → (Γ / v) ⊆ Γ
  wk-/ v₀ = skip ⊆-eq
  wk-/ (there v) = keep (wk-/ v)

  data Sub (Γ : Ctx) : Ctx → Set where
    ε   : Sub Γ ε
    _▹_ : Sub Γ Δ → E Γ is → Sub Γ (Δ ▹ is)

  wks : Sub Γ Δ → Γ ⊆ Ψ → Sub Ψ Δ
  wks ε p = ε
  wks (s ▹ x) p = (wks s p) ▹ wk p x

  sdrop : Sub Γ Δ → Sub (Γ ▹ is) Δ
  sdrop s = wks s (skip ⊆-eq)

  skeep : Sub Γ Δ → Sub (Γ ▹ is) (Δ ▹ is)
  skeep s = sdrop s ▹ var v₀

  subv : Sub Γ Δ → is ∈ Δ → E Γ is
  subv (s ▹ x) v₀ = x
  subv (s ▹ x) (there v) = subv s v

  sub-id : Sub Γ Γ
  sub-id {ε} = ε
  sub-id {Γ ▹ x} = skeep sub-id

  sub : E Δ is → Sub Γ Δ → E Γ is
  sub (var x) s = subv s x
  sub (kop x) s = kop x
  sub (uop x e) s = uop x (sub e s)
  sub (bop x e e₁) s = bop x (sub e s) (sub e₁ s)
  sub (mop x e) s = mop x (sub e (skeep s))
  sub (sop x e e₁) s = sop x (sub e s) (sub e₁ s)
  sub (zero-but e e₁ e₂) s = zero-but (sub e s) (sub e₁ s) (sub e₂ s)
  sub (let′ e e₁) s = let′ (sub e s) (sub e₁ (skeep s))

  _∙ˢ_ : Sub Δ Ψ → Sub Γ Δ → Sub Γ Ψ
  ε ∙ˢ t = ε
  (s ▹ x) ∙ˢ t = (s ∙ˢ t) ▹ sub x t

  -- All kinds of theorems
  wkv-at-eq : (v : is ∈ Γ) → wkv ⊆-eq v ≡ v
  wkv-at-eq v₀ = refl
  wkv-at-eq (there v) = cong there (wkv-at-eq v)

  subv-wks : (v : is ∈ Γ) (s : Sub Δ Γ) (w : Δ ⊆ Ψ) → subv (wks s w) v ≡ wk w (subv s v)
  subv-wks v₀ (s ▹ x) w = refl
  subv-wks (there v) (s ▹ x) w = subv-wks v s w

  subv-sdrop : (v : is ∈ Γ) (s : Sub Δ Γ) → subv (sdrop {is = ip} s) v ≡ (subv s v) ↑
  subv-sdrop v₀ (s ▹ x) = refl
  subv-sdrop (there v) (s ▹ x) = subv-wks v s _

  subv-at-id : (v : is ∈ Γ) → subv sub-id v ≡ var v
  subv-at-id v₀ = refl
  subv-at-id {is} {.(Γ ▹ ip)} (there {is = .is} {Γ = Γ} {ip = ip} v)
    rewrite subv-sdrop {ip = ip} v sub-id | subv-at-id v = cong (var ∘′ there) (wkv-at-eq v)

  sub-at-id : (e : E Γ is) → sub e sub-id ≡ e
  sub-at-id (var x) = subv-at-id x
  sub-at-id (kop x) = refl
  sub-at-id (uop x e) = cong (uop x) (sub-at-id e)
  sub-at-id (bop x e e₁) = cong₂ (bop x) (sub-at-id e) (sub-at-id e₁)
  sub-at-id (mop x e) = cong (mop x) (sub-at-id e)
  sub-at-id (sop x e e₁) = cong₂ (sop x) (sub-at-id e) (sub-at-id e₁)
  sub-at-id (zero-but e e₁ e₂) =
    cong₃ zero-but (sub-at-id e) (sub-at-id e₁) (sub-at-id e₂)
  sub-at-id (let′ e e₁) = cong₂ let′ (sub-at-id e) (sub-at-id e₁)

  sub-ε : (e : E ε is) → sub e ε ≡ e
  sub-ε e = sub-at-id e

  sub-swap : Sub (Γ ▹ is ▹ ip) (Γ ▹ ip ▹ is)
  sub-swap = (sdrop (sdrop sub-id) ▹ var v₀) ▹ var (there v₀)

  -- We are not really using this, but this is a useful function to have.
  open import Data.Maybe
  open import Data.Maybe.Properties
  open import Data.Product hiding (map)

  strenv-∃ : (x : is ∈ Γ) (y : ip ∈ Γ)
    → Maybe (∃ (λ (z : ip ∈ (Γ / x)) → y ≡ wkv (wk-/ x) z))
  strenv-∃ v₀ v₀ = nothing
  strenv-∃ v₀ (there y) = just (y , (cong there (sym (wkv-at-eq y))))
  strenv-∃ (there x) v₀ = just (v₀ , refl)
  strenv-∃ (there x) (there y) =
    map (λ (a , eq) → there a , (cong there eq)) (strenv-∃ x y)

  stren-∃ : (e : E Γ is) (v : ip ∈ Γ)
    → Maybe (∃ λ (z : E (Γ / v) is) → e ≡ wk (wk-/ v) z)
  stren-∃ (var x) v = map (λ (a , b) → _ , (cong var b)) (strenv-∃ v x)
  stren-∃ (kop x) v = just (kop x , refl)
  stren-∃ (uop x e) v = map (λ (a , b) → _ , (cong (uop x) b)) (stren-∃ e v)
  stren-∃ (bop x e e₁) v = do
    (a , b) ← stren-∃ e v
    (c , d) ← stren-∃ e₁ v
    just (_ , (cong₂ (bop x) b d))
  stren-∃ (mop x e) v =
    map (λ (a , b) → _ , (cong (mop x) b)) (stren-∃ e (there v))
  stren-∃ (sop x e e₁) v = do
    (a , b) ← stren-∃ e v
    (c , d) ← stren-∃ e₁ v
    just (_ , (cong₂ (sop x) b d))
  stren-∃ (zero-but e e₁ e₂) v = do
    (a , b) ← stren-∃ e v
    (c , d) ← stren-∃ e₁ v
    (e , f) ← stren-∃ e₂ v
    just (_ , cong₃ zero-but b d f)
  stren-∃ (let′ e e₁) v = do
    (a , b) ← stren-∃ e v
    (c , d) ← stren-∃ e₁ (there v)
    just (_ , (cong₂ let′ b d))

  stren : (e : E Γ is) (v : ip ∈ Γ)
    → Maybe (E (Γ / v) is)
  stren e v = do
    (a , _) ← (stren-∃ e v)
    just a

  norm-lets : E Γ is → E Γ is
  norm-lets (var x) = var x
  norm-lets (kop x) = kop x
  norm-lets (uop x e) = uop x (norm-lets e)
  norm-lets (bop x e e₁) = bop x (norm-lets e) (norm-lets e₁)
  norm-lets (mop x e) = mop x (norm-lets e)
  norm-lets (sop x e e₁) = sop x (norm-lets e) (norm-lets e₁)
  norm-lets (zero-but e e₁ e₂) =
    zero-but (norm-lets e) (norm-lets e₁) (norm-lets e₂)
  norm-lets (let′ e e₁) =
    maybe id (let′ (norm-lets e) (norm-lets e₁)) (stren (norm-lets e₁) v₀)

  count-uses : E Γ is → ip ∈ Γ → ℕ
  count-uses (var x) v with eq? x v
  ... | veq = 1
  ... | _ = 0
  count-uses (kop x) v = 0
  count-uses (uop x e) v = count-uses e v
  count-uses (bop x e e₁) v = (count-uses e v) + (count-uses e₁ v)
  count-uses (mop x e) v = count-uses e (there v)
  count-uses (sop x e e₁) v = count-uses e v + count-uses e₁ v
  count-uses (zero-but e e₁ e₂) v =
    count-uses e v + count-uses e₁ v + count-uses e₂ v
  count-uses (let′ e e₁) v = count-uses e v + count-uses e₁ (there v)

module Syntax where
  open import Data.List as L using (List; []; _∷_)
  open import Ar hiding (sum; imapb)

  -- Convenience functions when writing expressions in the DSL
  -- In some sense we are faking HOAS using instance resolution.
  data Prefix : (Γ Δ : Ctx) → Set where
    instance
      zero : Prefix Γ Γ
      suc  : ⦃ Prefix Γ Δ ⦄ → Prefix Γ (Δ ▹ is)

  -- A term that can be lifted into larger contexts
  GE : Ctx → IS → Set
  GE Γ is = ∀ {Δ} → ⦃ Prefix Γ Δ ⦄ → E Δ is

  -- A variable that can be lifted into larger contexts
  GVar : Ctx → IS → Set
  GVar Γ is = ∀ {Δ} → ⦃ p : Prefix Γ Δ ⦄ → is ∈ Δ

  -- Lift var
  V : is ∈ Γ → GVar Γ is
  V v ⦃ p = zero ⦄ = v
  V v ⦃ p = suc  ⦄ = there (V v)

  -- Use GE GVar and V to define HOAS-style imap, imaps, and impab
  Imap : ∀ {Γ}
       → (GE (Γ ▹ ix s) (ix s) → E (Γ ▹ ix s) (ar′ p B))
       → E Γ (ar′ (s ⊗ p) B)
  --Imap f = imap (f λ {Δ} ⦃ p ⦄ → var (V v₀))
  Imap f = imap (f (var (V v₀)))

  Sum : ∀ {Γ}
       → (GE (Γ ▹ ix s) (ix s) → E (Γ ▹ ix s) (ar p))
       → E Γ (ar p)
  Sum f = sum (f λ {Δ} ⦃ p ⦄ → var (V v₀))

  Imaps : ∀ {Γ}
        → (GE (Γ ▹ ix s) (ix s) → E (Γ ▹ ix s) (ar′ [] B))
        → E Γ (ar′ s B)
  Imaps f = imaps (f λ {Δ} ⦃ p ⦄ → var (V v₀))

  Imapb : ∀ {Γ}
        → s * p ≈ q
        → (GE (Γ ▹ ix s) (ix s) → E (Γ ▹ ix s) (ar′ p B))
        → E Γ (ar′ q B)
  Imapb p f = imapb p (f λ {Δ} ⦃ p ⦄ → var (V v₀))

  Let-syntax : ∀ {Γ}
      → (E Γ (ar s))
      → (GE (Γ ▹ (ar s)) (ar s) → E (Γ ▹ (ar s)) (ar p))
      → E Γ (ar p)
  Let-syntax x f = let′ x (f λ {Δ} ⦃ p ⦄ → var (V v₀))

  infixl 3 Let-syntax
  syntax Let-syntax e (λ x → e') = Let x := e In e'

  -- Extend context with a list of types
  -- (List is a context that grows to the left)
  ext : Ctx → List IS → Ctx
  ext Γ [] = Γ
  ext Γ (x ∷ l) = ext (Γ ▹ x) l

  -- Turn the list of IS into the following function:
  --   l = [a, b, c]
  --   X = X
  --   Γ = Γ
  --   ----------------------------
  --   GE Γ a → GE Γ b → GE Γ c → X
  lfunh : (l : List IS) (X : Set) (Γ : Ctx) → Set
  lfunh [] X Γ = X
  lfunh (a ∷ l) X Γ = GE Γ a → lfunh l X Γ

  -- Diagonalise lfunh:
  --   l = [a, b]
  --   Γ = Γ
  --   is = is
  --   ---------------------------------------------
  --   GE (ext Γ l) a → GE (ext Γ l) → E (ext Γ l) is
  lfun : (l : List IS)  (Γ : Ctx) (is : IS) → Set
  lfun l Γ τ = lfunh l (E (ext Γ l) τ) (ext Γ l)

  -- Compute GE from the variable in the non-extended context
  lvar : ∀ l → is ∈ Γ → GE (ext Γ l) is
  lvar [] v = var (V v)
  lvar (x ∷ l) v = lvar l (there v)

  -- Apply function to the corresponding variables of the context
  Lcon : ∀ l is Γ → (f : lfun l Γ is) → E (ext Γ l) is
  Lcon []      is Γ f = f
  Lcon (x ∷ l) is Γ f = Lcon l is (Γ ▹ x) (f (lvar l v₀))

module Primitives where

  open import Data.List as L using (List; []; _∷_)
  open import Data.Nat as ℕ using (ℕ; zero; suc)
  open import Function using (flip; _$_; it; _∋_)
  open import Relation.Binary.PropositionalEquality hiding ([_])
  open import Ar hiding (Ix; map; K; slide; selb; swap; sum)
  open Syntax
  open WkSub

  fromPrefix : Prefix Γ Δ → Γ ⊆ Δ
  fromPrefix zero = ⊆-eq
  fromPrefix (suc ⦃ p ⦄) = skip (fromPrefix p)

  wkp : Prefix Γ Δ → E Γ is → E Δ is
  wkp p = wk (fromPrefix p)

  ⟨_⟩ : E Γ is → GE Γ is
  ⟨_⟩ t {Δ} ⦃ p ⦄ = wkp p t

  module Microgpt where

    open import Data.Product as Prod hiding (map; _<*>_)
    open import Data.List.Properties

    variable
      ed ah hd sl ml vo pr fd bs : S

    Ks : ∀ {Γ} → E Γ $ ar [] → E Γ $ ar s
    Ks x = Imaps (λ _ → ⟨ x ⟩)

    K : ∀ {Γ s} → E Γ $ ar s → E Γ $ ar $ p ⊗ s
    K x = Imap (λ _ → ⟨ x ⟩)

    map : ∀ {Γ} → (E (Γ ▹ ix p) $ ar s → E (Γ ▹ ix p) $ ar q)
      → E Γ $ ar $ p ⊗ s → E Γ $ ar $ p ⊗ q
    map {p} f e = Imap {p} λ i → f (sel ⟨ e ⟩ i)

    -- zipwith : ∀ {Γ}
    --   → (E (Γ ▹ ix p) $ ar′ s A → E (Γ ▹ ix p) $ ar′ q B
    --     → E (Γ ▹ ix p) $ ar′ r C)
    --   → E Γ $ ar′ (p ⊗ s) A → E Γ $ ar′ (p ⊗ q) B → E Γ $ ar′ (p ⊗ r) C
    -- zipwith {p} f a b = Imap {p} λ i → f (sel ⟨ a ⟩ i) (sel ⟨ b ⟩ i)

    zipwith : ∀ {Γ}
      → (E (Γ ▹ ix p) $ ar′ s A → E (Γ ▹ ix p) $ ar′ q B
        → E (Γ ▹ ix p) $ ar′ r ℝ)
      → E Γ $ ar′ (p ⊗ s) A → E Γ $ ar′ (p ⊗ q) B → E Γ $ ar′ (p ⊗ r) ℝ
    zipwith {p} f a b = Imap {p} λ i → f (sel ⟨ a ⟩ i) (sel ⟨ b ⟩ i)

    zipwith₃ : ∀ {Γ}
      → (E (Γ ▹ ix p) $ ar s → E (Γ ▹ ix p) $ ar q
        → E (Γ ▹ ix p) $ ar r → E (Γ ▹ ix p) $ ar w)
      → E Γ $ ar $ p ⊗ s → E Γ $ ar $ p ⊗ q → E Γ $ ar $ p ⊗ r
      → E Γ $ ar $ p ⊗ w
    zipwith₃ {p} f a b c =
      Imap {p} λ i → f (sel ⟨ a ⟩ i) (sel ⟨ b ⟩ i) (sel ⟨ c ⟩ i)

    tr : ∀ {Γ} → E Γ $ ar $ (s ⊗ p) → E Γ $ ar $ (p ⊗ s)
    tr {s} {p} e = Imap {p} λ i → Imaps λ j → sels (sel ⟨ e ⟩ j) i

    trₗ : ∀ {Γ} → E Γ (ar (p ⊗ (s ⊗ u))) → E Γ (ar (s ⊗ (p ⊗ u)))
    trₗ {p} {s} {u} x = Imap {s} λ i → Imap {p} λ j → sel (sel ⟨ x ⟩ j) i

    linear : ∀ {Γ} → E Γ $ ar $ p ⊗ s → E Γ $ ar p → E Γ $ ar s → E Γ $ ar p
    linear {s = s} w b x =
      (Imaps λ i → Sum {s} λ j → sels (sel ⟨ w ⟩ i) j ⊠ (sels ⟨ x ⟩ j)) ⊞ b

    linear₃ : ∀ {Γ} → E Γ $ ar $ p ⊗ (s ⊗ q) → E Γ $ ar p → E Γ $ ar (s ⊗ q)
      → E Γ $ ar p
    linear₃ {s} {p} {q} w b x = (Imaps λ i → Sum {p} λ j → Sum {q} λ k →
      sels (sel (sel ⟨ w ⟩ i) j) k ⊠ sels (sel ⟨ x ⟩ j) k) ⊞ b

    matmul : ∀ {Γ} → E Γ (ar (u ⊗ s)) → E Γ (ar (s ⊗ r)) → E Γ (ar (u ⊗ r))
    matmul {u} {s} {r} w1 w2 =
      Imap {u} λ i → Imaps {r} λ j → Sum {s} λ k →
      sels (sel ⟨ w1 ⟩ i) k ⊠ sels (sel ⟨ w2 ⟩ k) j

    matmult : ∀ {Γ} → E Γ (ar (u ⊗ s)) → E Γ (ar (r ⊗ s)) → E Γ (ar (u ⊗ r))
    matmult {u} {s} {r} w1 w2 =
      Imap {u} λ i → Imaps {r} λ j → Sum {s} λ k →
      sels ((sel ⟨ w1 ⟩ i) ⊠ (sel ⟨ w2 ⟩ j)) k

    picks : ∀ {Γ} → E Γ (ar s) → E Γ (ari p s) → E Γ (ar p)
    picks {s} {p} w is = Imaps λ i → sels ⟨ w ⟩ (sels ⟨ is ⟩ i)

    pick : ∀ {Γ} → E Γ (ar (s ⊗ p)) → E Γ (ari q s) → E Γ (ar (q ⊗ p))
    pick {s} {p} {q} w is = Imap {q} λ i → sel ⟨ w ⟩ (sels ⟨ is ⟩ i)

    mean : ∀ {Γ} → E Γ (ar s) → E Γ (ar [])
    mean {s} x = scaledown (len s) (Sum λ i → sels ⟨ x ⟩ i)

    rmsnorm : ∀ {Γ} → E Γ (ar s) → E Γ (ar s) → E Γ (ar s) → E Γ (ar s)
    rmsnorm {s = s} w b x =
      Let m := Ks (mean x) In
      Let n := ⟨ x ⟩ ⊟ m In
      Let nn := n ⊠ n In
      Let ms := scaledown (len s) (Sum (λ i → sels nn i)) In
      Let scale := √ (ms ⊞ (scaledown 100000 𝟙)) In
      ((Imaps λ i → (sels n i) // scale) ⊠ ⟨ w ⟩) ⊞ ⟨ b ⟩

    m-rmsnorm : ∀ {Γ} → E Γ (ar p) → E Γ (ar p) → E Γ (ar (s ⊗ p))
      → E Γ (ar (s ⊗ p))
    m-rmsnorm {p} {s} {Γ} w b x = Imap {s} λ i →
      rmsnorm ⟨ w ⟩ ⟨ b ⟩ (sel ⟨ x ⟩ i)

    split : s * p ≈ r → E Γ $ ar $ r → E Γ $ ar $ s ⊗ p
    split {s} eq x = Imap {s} λ i → selb eq ⟨ x ⟩ i

    cat : s * p ≈ r → E Γ $ ar $ s ⊗ p → E Γ $ ar $ r
    cat eq x = Imapb eq λ i → sel ⟨ x ⟩ i

    attn : ∀ {Γ} → (sc : ℕ) →
                  (mask : E Γ (ar (sl ⊗ sl)))
                  (qs ks vs : E Γ (ar (sl ⊗ hd)))
                → E Γ (ar (sl ⊗ hd))
    attn {sl} {hd} {Γ} sc mask hq hk hv =
      Let scores :=
        map {sl} softmax (scaledown sc (matmult {sl} hq hk) ⊞ ⟨ mask ⟩) In
      matmul {sl} scores ⟨ hv ⟩

    gelu : E Γ (ar s) → E Γ (ar s)
    gelu e = (e /ₙ 2) ⊠ (𝟙 ⊞ erf (e // √ 𝟚))

    record GPTW (Γ : Ctx) (ml sl ed ah hd fd vo : S) : Set₁ where
      constructor gptw
      field
        -- the embedding dimension matches the number of heads
        att-eq : ah * hd ≈ ed
        -- token embedding table
        wt : E Γ $ ar $ vo ⊗ ed
        -- position embedding table
        wp : E Γ $ ar $ ml ⊗ ed
        -- attention normalization
        wa ba : E Γ $ ar $ ed
        -- weights for queries, keys, values and output projection
        wqry wkey wval wo : E Γ $ ar $ ed ⊗ ed
        bqry bkey bval bo : E Γ $ ar $ ed
        -- attn and padding mask
        mask : E Γ $ ar $ sl ⊗ sl
        -- mlp normalization
        wm bm : E Γ $ ar $ ed
        -- up projection
        wu : E Γ $ ar $ fd ⊗ ed
        bu : E Γ $ ar $ fd
        -- down projection
        wd : E Γ $ ar $ ed ⊗ fd
        bd : E Γ $ ar $ ed
        -- final normalization
        wf bf : E Γ $ ar $ ed
        -- output projection into vocabulary size
        wc : E Γ $ ar $ vo ⊗ ed
        bc : E Γ $ ar $ vo
    open GPTW

    wk-gptp : Prefix Γ Δ → GPTW Γ ml sl ed ah hd fd vo → GPTW Δ ml sl ed ah hd fd vo
    wk-gptp pr p = record
      {
        att-eq = p .att-eq
      ; wt     = wk (fromPrefix pr) (p .wt)
      ; wp     = wk (fromPrefix pr) (p .wp)
      ; wa     = wk (fromPrefix pr) (p .wa)
      ; ba     = wk (fromPrefix pr) (p .ba)
      ; wqry   = wk (fromPrefix pr) (p .wqry)
      ; wkey   = wk (fromPrefix pr) (p .wkey)
      ; wval   = wk (fromPrefix pr) (p .wval)
      ; bqry   = wk (fromPrefix pr) (p .bqry)
      ; bkey   = wk (fromPrefix pr) (p .bkey)
      ; bval   = wk (fromPrefix pr) (p .bval)
      ; bo     = wk (fromPrefix pr) (p .bo)
      ; wo     = wk (fromPrefix pr) (p .wo)
      ; mask   = wk (fromPrefix pr) (p .mask)
      ; wm     = wk (fromPrefix pr) (p .wm)
      ; bm     = wk (fromPrefix pr) (p .bm)
      ; wu     = wk (fromPrefix pr) (p .wu)
      ; wd     = wk (fromPrefix pr) (p .wd)
      ; bu     = wk (fromPrefix pr) (p .bu)
      ; bd     = wk (fromPrefix pr) (p .bd)
      ; wf     = wk (fromPrefix pr) (p .wf)
      ; bf     = wk (fromPrefix pr) (p .bf)
      ; wc     = wk (fromPrefix pr) (p .wc)
      ; bc     = wk (fromPrefix pr) (p .bc)
      }

    G-GPTW : Ctx → S → S → S → S → S → S → S → Set₁
    G-GPTW Γ ml sl ed ah hd fd vo =
      ∀ {Δ} → ⦃ Prefix Γ Δ ⦄ → GPTW Δ ml sl ed ah hd fd vo

    ⟨_⟩ʷ : GPTW Γ ml sl ed ah hd fd vo → G-GPTW Γ ml sl ed ah hd fd vo
    ⟨_⟩ʷ p {Δ} ⦃ pf ⦄  = wk-gptp pf p

    gpt-forwards : ∀ {Γ} (sc : ℕ)
                → GPTW Γ ml sl ed ah hd fd vo
                → E Γ (ari sl vo)
                → E Γ (ari sl ml)
                → E Γ $ ar $ (sl ⊗ vo)
    gpt-forwards {ml} {sl} {ed} {ah} {hd} {fd} {vo} sc θ tid pid =
      Let x₀ := pick (θ .wp) pid ⊞ pick (θ .wt) tid In
      Let x₁ := (m-rmsnorm {s = sl} ⟨ θ .wa ⟩ ⟨ θ .ba ⟩) x₀ In
      Let q  := (map {sl} (linear ⟨ θ .wqry ⟩ ⟨ θ .bqry ⟩)) x₁ In
      Let k  := (map {sl} (linear ⟨ θ .wkey ⟩ ⟨ θ .bkey ⟩)) x₁ In
      Let v  := (map {sl} (linear ⟨ θ .wval ⟩ ⟨ θ .bval ⟩)) x₁ In
      Let sattn := zipwith₃ {ah} (attn {sl} sc ⟨ θ .mask ⟩)
        ((trₗ {sl} {ah}) ((map {sl} (split (θ .att-eq))) q))
        ((trₗ {sl} {ah}) ((map {sl} (split (θ .att-eq))) k))
        ((trₗ {sl} {ah}) ((map {sl} (split (θ .att-eq))) v)) In
      Let attn := (map {sl} $ cat (θ .att-eq)) ((trₗ {ah} {sl}) sattn) In
      Let x₂ := x₀ ⊞ ((map {sl} (linear ⟨ θ .wo ⟩ ⟨ θ .bo ⟩)) attn) In
      Let x₃ := (m-rmsnorm {s = sl} ⟨ θ .wm ⟩ ⟨ θ .bm ⟩) x₂ In
      Let x₄ := (map {sl} (linear ⟨ θ .wu ⟩ ⟨ θ .bu ⟩)) x₃ In
      Let rl := gelu x₄ In
      Let x₅ := x₂ ⊞ ((map {sl} (linear ⟨ θ .wd ⟩ ⟨ θ .bd ⟩)) rl) In
      Let x₆ := (m-rmsnorm {s = sl} ⟨ θ .wf ⟩ ⟨ θ .bf ⟩) x₅ In
      (map {sl} (linear ⟨ θ .wc ⟩ ⟨ θ .bc ⟩)) x₆

    gpt-forward : ∀ {Γ} (sc : ℕ)
                → GPTW Γ ml sl ed ah hd fd vo
                → E Γ (ari (bs ⊗ sl) vo)
                → E Γ (ari (bs ⊗ sl) ml)
                → E Γ $ ar $ bs ⊗ (sl ⊗ vo)
    gpt-forward {bs = bs} sc θ tbatch pbatch =
      Imap {bs} λ i →
        gpt-forwards sc ⟨ θ ⟩ʷ (sel ⟨ tbatch ⟩ i) (sel ⟨ pbatch ⟩ i)

    surpisal : ∀ {Γ} → E Γ (ar $ s) → E Γ (ar $ s)
    surpisal {sl} logits = ⊟ (ln $ softmax logits)

    gpt-loss : ∀ {Γ} (sc : ℕ)
                → GPTW Γ ml sl ed ah hd fd vo
                → E Γ (ari (bs ⊗ sl) vo)
                → E Γ (ari (bs ⊗ sl) ml)
                → E Γ (ari (bs ⊗ sl) vo)
                → E Γ $ ar []
    gpt-loss {ml} {sl} {bs = bs} sc θ tbatch pbatch target =
      Let logits := gpt-forward {bs = bs} sc θ tbatch pbatch In
      Let sur := map {bs} (map {sl} surpisal) logits In
      Let l := zipwith {bs} (λ x y →
        Imaps λ i → picks (sel ⟨ x ⟩ i) (sels ⟨ y ⟩ i)) sur ⟨ target ⟩ In
      scaledown (len sl ℕ.* len bs) (Sum λ i → (sels l i))

    -- gpt-loss : ∀ {Γ} (sc : ℕ)
    --             → GPTW Γ ml sl ed ah hd fd vo
    --             → E Γ (ari (bs ⊗ sl) vo)
    --             → E Γ (ari (bs ⊗ sl) ml)
    --             → E Γ (ari (bs ⊗ sl) vo)
    --             → E Γ $ ar []
    -- gpt-loss {ml} {sl} {bs = bs} sc θ tbatch pbatch target =
    --   Let lo := gpt-forward sc θ tbatch pbatch In
    --   Let pk := (zipwith {bs} (λ x y → Imaps λ i →
    --     picks (sel ⟨ x ⟩ i) (sels ⟨ y ⟩ i)) lo ⟨ target ⟩) In
    --   Let sur := map {bs} surpisal pk In
    --   (mean $ sur)

      -- Let logits := gpt-forward sc θ tbatch pbatch In
      -- Let sur := map {bs} (map {sl} surpisal) logits In
      -- Let losses := zipwith {bs} (
      -- λ x y → Imaps λ i → picks (sel ⟨ x ⟩ i) (sels ⟨ y ⟩ i)) sur ⟨ target ⟩ In
      -- mean losses

      -- Let sur := map {bs} (map {sl} surpisal) logits In
      -- (mean $ zipwith {bs} (λ x y → Imaps λ i →
      --   picks (sel ⟨ x ⟩ i) (sels ⟨ y ⟩ i)) sur ⟨ target ⟩)

      --   zipwith {bs}
      --     (λ x y → Imaps λ i → picks (sel ⟨ x ⟩ i) (sels ⟨ y ⟩ i)) x₀ ⟨ target ⟩
      -- Let ce := cross-entropy sc θ tbatch pbatch target In mean ce

    -- gpt-loss : ∀ {Γ} (sc : ℕ)
    --             → GPTW Γ sl ed ah hd fd vo
    --             → E Γ (ari (bs ⊗ sl) vo)
    --             → E Γ $ ar $ bs ⊗ (sl ⊗ vo)
    --             → E Γ $ ar []
    -- gpt-loss {sl} {bs = bs} sc θ batch target =
    --   Let logits := gpt-forward {bs = bs} sc θ batch In
    --   Let l := ⟨ target ⟩ ⊠ map {bs} (map {sl} λ x → ⊟ (ln (softmax x))) logits In
    --   scaledown (len sl ℕ.* len bs) (Sum λ i → (sels l i))

    -- ML = [ 11100 ] ; SL = [ 22200 ]; AH = [ 33300 ]; HD = [ 44400 ]
    -- FD = [ 55500 ]; VO = [ 66600 ]; BS = [ 77700 ]; SC = 88800 -- sqrt hd
    -- ED = [ 1478520000 ]

    ML = [ 16 ] ; SL = [ 15 ]; AH = [ 4 ]; HD = [ 4 ]
    FD = [ 64 ]; VO = [ 27 ]; BS = [ 77700 ]; SC = 2 -- sqrt hd
    ED = [ 16 ]

    PR : AH * HD ≈ ED
    PR = cons

    gpt-forward-e : E _ _
    gpt-forward-e = Lcon (
                    ar (VO ⊗ ED) --wt
                  ∷ ar (ML ⊗ ED) --wp
                  ∷ ar ED --wa
                  ∷ ar ED --ba
                  ∷ ar (ED ⊗ ED) --wqry
                  ∷ ar (ED ⊗ ED) --wkey
                  ∷ ar (ED ⊗ ED) --wval
                  ∷ ar (ED ⊗ ED) --wo
                  ∷ ar ED --bqry
                  ∷ ar ED --bkey
                  ∷ ar ED --bval
                  ∷ ar ED --bo
                  ∷ ar (SL ⊗ SL) --mask
                  ∷ ar ED --wm
                  ∷ ar ED --bm
                  ∷ ar (FD ⊗ ED) --wu
                  ∷ ar (ED ⊗ FD) --wd
                  ∷ ar FD --bu
                  ∷ ar ED --bd
                  ∷ ar ED --wf
                  ∷ ar ED --bf
                  ∷ ar VO --bc
                  ∷ ari (BS ⊗ SL) VO --tids
                  ∷ ari (BS ⊗ SL) ML --pids
                  ∷ []) (ar (BS ⊗ (SL ⊗ VO))) ε
                  λ wt wp wa ba wqry wkey wval wo bqry bkey bval bo mask wm bm
                    wu wd bu bd wf bf bc tid pid
                  → let
                      θ = gptw PR wt wp wa ba wqry wkey wval wo bqry bkey bval
                            bo mask wm bm wu bu wd bd wf bf wt bc
                    in
                    gpt-forward {sl = SL} {vo = VO} {bs = BS} SC θ tid pid

    gpt-loss-e : E _ _
    gpt-loss-e = Lcon (
                    ar (VO ⊗ ED) --wt
                  ∷ ar (ML ⊗ ED) --wp
                  ∷ ar ED --wa
                  ∷ ar ED --ba
                  ∷ ar (ED ⊗ ED) --wqry
                  ∷ ar (ED ⊗ ED) --wkey
                  ∷ ar (ED ⊗ ED) --wval
                  ∷ ar (ED ⊗ ED) --wo
                  ∷ ar ED --bqry
                  ∷ ar ED --bkey
                  ∷ ar ED --bval
                  ∷ ar ED --bo
                  ∷ ar (SL ⊗ SL) --mask
                  ∷ ar ED --wm
                  ∷ ar ED --bm
                  ∷ ar (FD ⊗ ED) --wu
                  ∷ ar (ED ⊗ FD) --wd
                  ∷ ar FD --bu
                  ∷ ar ED --bd
                  ∷ ar ED --wf
                  ∷ ar ED --bf
                  ∷ ar VO --bc
                  ∷ ari (BS ⊗ SL) VO --tid
                  ∷ ari (BS ⊗ SL) ML --pid
                  ∷ ari (BS ⊗ SL) VO --target
                  ∷ []) (ar []) ε
                  λ wt wp wa ba wqry wkey wval wo bqry bkey bval bo mask wm bm
                    wu wd bu bd wf bf bc tid pid target
                  → let
                      θ = gptw PR wt wp wa ba wqry wkey wval wo bqry bkey bval
                            bo mask wm bm wu bu wd bd wf bf wt bc
                    in
                    gpt-loss {sl = SL} {vo = VO} {bs = BS} SC θ tid pid target

    -- gpt-forwards : ∀ {Γ} (sc : ℕ)
    --             → GPTW Γ sl ed ah hd fd vo
    --             → E Γ (ari sl vo)
    --             → E Γ $ ar $ (sl ⊗ vo)
    -- gpt-forwards {sl} {ed} {ah} {hd} {fd} {vo} sc θ ids =
    --   Let x₀ := (⟨ θ .wp ⟩ ⊞ (pick (θ .wt) ids)) In
    --   Let x₁ := (m-rmsnorm {s = sl} ⟨ θ .wa ⟩ ⟨ θ .ba ⟩) x₀ In
    --   Let q  := (map {sl} (linear ⟨ θ .wqry ⟩ ⟨ θ .bqry ⟩)) x₁ In
    --   Let k  := (map {sl} (linear ⟨ θ .wkey ⟩ ⟨ θ .bkey ⟩)) x₁ In
    --   Let v  := (map {sl} (linear ⟨ θ .wval ⟩ ⟨ θ .bval ⟩)) x₁ In
    --   Let sattn := (zipwith₃ {ah} (attn {sl} sc ⟨ θ .mask ⟩))
    --     ((trₗ {sl} {ah}) ((map {sl} (split (θ .att-eq))) q))
    --     ((trₗ {sl} {ah}) ((map {sl} (split (θ .att-eq))) k))
    --     ((trₗ {sl} {ah}) ((map {sl} (split (θ .att-eq))) v)) In
    --   Let attn := (map {sl} $ cat (θ .att-eq)) ((trₗ {ah} {sl}) sattn) In
    --   Let x₂ := x₀ ⊞ ((map {sl} (linear ⟨ θ .wo ⟩ ⟨ θ .bo ⟩)) attn) In
    --   Let x₃ := (m-rmsnorm {s = sl} ⟨ θ .wm ⟩ ⟨ θ .bm ⟩) x₂ In
    --   Let x₄ := (map {sl} (linear ⟨ θ .wu ⟩ ⟨ θ .bu ⟩)) x₃ In
    --   Let rl := gelu x₄ In
    --   Let x₅ := x₂ ⊞ ((map {sl} (linear ⟨ θ .wd ⟩ ⟨ θ .bd ⟩)) rl) In
    --   Let x₆ := (m-rmsnorm {s = sl} ⟨ θ .wf ⟩ ⟨ θ .bf ⟩) x₅ In
    --   (map {sl} (linear ⟨ θ .wc ⟩ ⟨ θ .bc ⟩)) x₆

    -- gpt-forward : ∀ {Γ} (sc : ℕ)
    --             → GPTW Γ sl ed ah hd fd vo
    --             → E Γ (ari (bs ⊗ sl) vo)
    --             → E Γ $ ar $ bs ⊗ (sl ⊗ vo)
    -- gpt-forward {bs = bs} sc θ batch =
    --   Imap {bs} λ i → gpt-forwards sc ⟨ θ ⟩ʷ (sel ⟨ batch ⟩ i)

    -- cross-entropy : ∀ {Γ} (sc : ℕ)
    --             → GPTW Γ sl ed ah hd fd vo
    --             → E Γ (ari (bs ⊗ sl) vo)
    --             → E Γ (ari (bs ⊗ sl) vo)
    --             → E Γ $ ar $ bs ⊗ sl
    -- cross-entropy {sl} {bs = bs} sc θ batch target =
    --   Let logits := gpt-forward sc θ batch In
    --   Let x₀ := map {bs} (map {sl} λ x → ⊟ (ln $ softmax x)) logits In
    --   zipwith {bs}
    --     (λ x y → Imaps λ i → picks (sel ⟨ x ⟩ i) (sels ⟨ y ⟩ i)) x₀ ⟨ target ⟩

    -- gpt-loss : ∀ {Γ} (sc : ℕ)
    --             → GPTW Γ sl ed ah hd fd vo
    --             → E Γ (ari (bs ⊗ sl) vo)
    --             → E Γ $ ar $ bs ⊗ (sl ⊗ vo)
    --             → E Γ $ ar []
    -- gpt-loss {sl} {bs = bs} sc θ batch target =
    --   Let logits := gpt-forward {bs = bs} sc θ batch In
    --   Let l := ⟨ target ⟩ ⊠ map {bs} (map {sl} λ x → ⊟ (ln (softmax x))) logits In
    --   scaledown (len sl ℕ.* len bs) (Sum λ i → (sels l i))

    --   -- Let logits := gpt-forward {bs = bs} sc θ batch In
    --   -- Let tm := (Imap {bs} λ i → Imap {sl} λ j → Imaps λ k → zero-but (sels (sel ⟨ target ⟩ i) j) k 𝟙) In
    --   -- Let l := tm ⊠ map {bs} (map {sl} λ x → ⊟ (ln (softmax x))) logits In
    --   -- scaledown (len sl ℕ.* len bs) (Sum λ i → (sels l i))

    --   -- Let losses := cross-entropy sc θ batch target In mean losses

    -- AH = [ 11100 ] ; HD = [ 22200 ] ; SL = [ 33300 ] ; FD = [ 44400 ] ; SC = 2
    -- VO = [ 55500 ] ; BS = [ 66600 ] ; ED = [ 246420000 ]

    -- PR : AH * HD ≈ ED
    -- PR = cons

    -- gpt-forward-e : E _ _
    -- gpt-forward-e = Lcon (
    --                 ar (VO ⊗ ED) --wt
    --               ∷ ar (SL ⊗ ED) --wp
    --               ∷ ar ED --wa
    --               ∷ ar ED --ba
    --               ∷ ar (ED ⊗ ED) --wqry
    --               ∷ ar (ED ⊗ ED) --wkey
    --               ∷ ar (ED ⊗ ED) --wval
    --               ∷ ar (ED ⊗ ED) --wo
    --               ∷ ar ED --bqry
    --               ∷ ar ED --bkey
    --               ∷ ar ED --bval
    --               ∷ ar ED --bo
    --               ∷ ar (SL ⊗ SL) --mask
    --               ∷ ar ED --wm
    --               ∷ ar ED --bm
    --               ∷ ar (FD ⊗ ED) --wu
    --               ∷ ar (ED ⊗ FD) --wd
    --               ∷ ar FD --bu
    --               ∷ ar ED --bd
    --               ∷ ar ED --wf
    --               ∷ ar ED --bf
    --               -- ∷ ar (VO ⊗ ED) --wc
    --               ∷ ar VO --bc
    --               ∷ ari (BS ⊗ SL) VO --ids
    --               ∷ []) (ar (BS ⊗ (SL ⊗ VO))) ε
    --               λ wt wp wa ba wqry wkey wval wo bqry bkey bval bo mask wm bm
    --                 wu wd bu bd wf bf bc ids
    --               → let
    --                   θ = gptw PR wt wp wa ba wqry wkey wval wo bqry bkey bval
    --                         bo mask wm bm wu bu wd bd wf bf wt bc
    --                 in
    --                 gpt-forward {sl = SL} {vo = VO} {bs = BS} SC θ ids

    -- gpt-loss-e : E _ _
    -- gpt-loss-e = Lcon (
    --                 ar (VO ⊗ ED) --wt
    --               ∷ ar (SL ⊗ ED) --wp
    --               ∷ ar ED --wa
    --               ∷ ar ED --ba
    --               ∷ ar (ED ⊗ ED) --wqry
    --               ∷ ar (ED ⊗ ED) --wkey
    --               ∷ ar (ED ⊗ ED) --wval
    --               ∷ ar (ED ⊗ ED) --wo
    --               ∷ ar ED --bqry
    --               ∷ ar ED --bkey
    --               ∷ ar ED --bval
    --               ∷ ar ED --bo
    --               ∷ ar (SL ⊗ SL) --mask
    --               ∷ ar ED --wm
    --               ∷ ar ED --bm
    --               ∷ ar (FD ⊗ ED) --wu
    --               ∷ ar (ED ⊗ FD) --wd
    --               ∷ ar FD --bu
    --               ∷ ar ED --bd
    --               ∷ ar ED --wf
    --               ∷ ar ED --bf
    --               -- ∷ ar (VO ⊗ ED) --wc
    --               ∷ ar VO --bc
    --               ∷ ari (BS ⊗ SL) VO --ids
    --               ∷ ar ((BS ⊗ SL) ⊗ VO) --target
    --               ∷ []) (ar []) ε
    --               λ wt wp wa ba wqry wkey wval wo bqry bkey bval bo mask wm bm
    --                 wu wd bu bd wf bf bc ids target
    --               → let
    --                   θ = gptw PR wt wp wa ba wqry wkey wval wo bqry bkey bval
    --                         bo mask wm bm wu bu wd bd wf bf wt bc
    --                 in
    --                 gpt-loss {sl = SL} {vo = VO} {bs = BS} SC θ ids target