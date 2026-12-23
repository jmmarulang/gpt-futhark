-- -- {-# OPTIONS --warn=noUserWarning #-}
module _ where
  open import Ar hiding (sum; slide; backslide; imapb; selb)
  open import Relation.Binary.PropositionalEquality
  open import Data.Product
  open import Data.Nat using (ℕ; zero; suc; _≟_)
  open import Data.List as L
  open import Data.List.Properties as L
  open import Relation.Nullary
  open import Function
  open import Lang
  open import Ar
  open import Data.Maybe

  -- Equality of types
  _≟ⁱ_ : (a b : IS) → Dec (a ≡ b)
  ar′ s A ≟ⁱ ar′ p B with s ≟ˢ p | A | B
  ... | yes refl | ℝ | ℝ = yes refl
  ... | yes refl | ℝ | ℙ x = no λ ()
  ... | yes refl | ℙ x | ℝ = no λ ()
  ... | no ¬p | _ | _ = no λ { refl → ¬p refl }
  ... | yes refl | ℙ r | ℙ q with r ≟ˢ q
  ... | yes refl = yes refl
  ... | no ¬p = no λ { refl → ¬p refl }

  _≟ᵏ_ : (a b : Kop) → Dec (a ≡ b)
  𝟘ₒ ≟ᵏ 𝟘ₒ = yes refl
  𝟘ₒ ≟ᵏ 𝟙ₒ = no λ ()
  𝟘ₒ ≟ᵏ πₒ = no λ ()
  𝟙ₒ ≟ᵏ 𝟘ₒ = no λ ()
  𝟙ₒ ≟ᵏ 𝟙ₒ = yes refl
  𝟙ₒ ≟ᵏ πₒ = no λ ()
  πₒ ≟ᵏ 𝟘ₒ = no λ ()
  πₒ ≟ᵏ 𝟙ₒ = no λ ()
  πₒ ≟ᵏ πₒ = yes refl

  _≟ᵒ_ : (a b : Bop) → Dec (a ≡ b)
  ⊞ₒ ≟ᵒ ⊞ₒ = yes refl
  ⊞ₒ ≟ᵒ ⊠ₒ = no λ ()
  ⊠ₒ ≟ᵒ ⊞ₒ = no λ ()
  ⊠ₒ ≟ᵒ ⊠ₒ = yes refl

  _≟ᵘ_ : (a b : Uop) → Dec (a ≡ b)
  ⊟ₒ ≟ᵘ ⊟ₒ = yes refl
  ⊟ₒ ≟ᵘ erfₒ = no λ ()
  ⊟ₒ ≟ᵘ √ₒ = no λ ()
  ⊟ₒ ≟ᵘ 𝟙/ₒ = no λ ()
  ⊟ₒ ≟ᵘ 𝕖^ₒ = no λ ()
  ⊟ₒ ≟ᵘ lnₒ = no λ ()
  reluₒ ≟ᵘ ⊟ₒ = no λ ()
  reluₒ ≟ᵘ reluₒ = yes refl
  reluₒ ≟ᵘ √ₒ = no λ ()
  reluₒ ≟ᵘ 𝟙/ₒ = no λ ()
  reluₒ ≟ᵘ 𝕚+ₒ = no λ ()
  reluₒ ≟ᵘ lnₒ = no λ ()
  𝕚+ₒ ≟ᵘ ⊟ₒ = no λ ()
  𝕚+ₒ ≟ᵘ reluₒ = no λ ()
  𝕚+ₒ ≟ᵘ √ₒ = no λ ()
  𝕚+ₒ ≟ᵘ 𝟙/ₒ = no λ ()
  𝕚+ₒ ≟ᵘ 𝕚+ₒ = yes refl
  𝕚+ₒ ≟ᵘ lnₒ = no λ ()
  erfₒ ≟ᵘ ⊟ₒ = no λ ()
  erfₒ ≟ᵘ erfₒ = yes refl
  erfₒ ≟ᵘ √ₒ = no λ ()
  erfₒ ≟ᵘ 𝟙/ₒ = no λ ()
  erfₒ ≟ᵘ 𝕖^ₒ = no λ ()
  erfₒ ≟ᵘ lnₒ = no λ ()
  √ₒ ≟ᵘ ⊟ₒ = no λ ()
  √ₒ ≟ᵘ erfₒ = no λ ()
  √ₒ ≟ᵘ √ₒ = yes refl
  √ₒ ≟ᵘ 𝟙/ₒ = no λ ()
  √ₒ ≟ᵘ 𝕖^ₒ = no λ ()
  √ₒ ≟ᵘ lnₒ = no λ ()
  𝟙/ₒ ≟ᵘ ⊟ₒ = no λ ()
  𝟙/ₒ ≟ᵘ erfₒ = no λ ()
  𝟙/ₒ ≟ᵘ √ₒ = no λ ()
  𝟙/ₒ ≟ᵘ 𝟙/ₒ = yes refl
  𝟙/ₒ ≟ᵘ 𝕖^ₒ = no λ ()
  𝟙/ₒ ≟ᵘ lnₒ = no λ ()
  𝕖^ₒ ≟ᵘ ⊟ₒ = no λ ()
  𝕖^ₒ ≟ᵘ erfₒ = no λ ()
  𝕖^ₒ ≟ᵘ √ₒ = no λ ()
  𝕖^ₒ ≟ᵘ 𝟙/ₒ = no λ ()
  𝕖^ₒ ≟ᵘ 𝕖^ₒ = yes refl
  𝕖^ₒ ≟ᵘ lnₒ = no λ ()
  lnₒ ≟ᵘ ⊟ₒ = no λ ()
  lnₒ ≟ᵘ erfₒ = no λ ()
  lnₒ ≟ᵘ √ₒ = no λ ()
  lnₒ ≟ᵘ 𝟙/ₒ = no λ ()
  lnₒ ≟ᵘ 𝕖^ₒ = no λ ()
  lnₒ ≟ᵘ lnₒ = yes refl
  softmaxₒ ≟ᵘ ⊟ₒ = no λ ()
  softmaxₒ ≟ᵘ erfₒ = no λ ()
  softmaxₒ ≟ᵘ √ₒ = no λ ()
  softmaxₒ ≟ᵘ 𝟙/ₒ = no λ ()
  softmaxₒ ≟ᵘ 𝕖^ₒ = no λ ()
  softmaxₒ ≟ᵘ lnₒ = no λ ()
  ⊟ₒ ≟ᵘ softmaxₒ = no λ ()
  erfₒ ≟ᵘ softmaxₒ = no λ ()
  √ₒ ≟ᵘ softmaxₒ = no λ ()
  𝟙/ₒ ≟ᵘ softmaxₒ = no λ ()
  𝕖^ₒ ≟ᵘ softmaxₒ = no λ ()
  lnₒ ≟ᵘ softmaxₒ = no λ ()
  softmaxₒ ≟ᵘ softmaxₒ = yes refl
  ⊟ₒ ≟ᵘ scₒ x = no λ ()
  erfₒ ≟ᵘ scₒ x = no λ ()
  √ₒ ≟ᵘ scₒ x = no λ ()
  𝟙/ₒ ≟ᵘ scₒ x = no λ ()
  𝕖^ₒ ≟ᵘ scₒ x = no λ ()
  lnₒ ≟ᵘ scₒ x = no λ ()
  softmaxₒ ≟ᵘ scₒ x = no λ ()
  scₒ x ≟ᵘ ⊟ₒ = no λ ()
  scₒ x ≟ᵘ erfₒ = no λ ()
  scₒ x ≟ᵘ √ₒ = no λ ()
  scₒ x ≟ᵘ 𝟙/ₒ = no λ ()
  scₒ x ≟ᵘ 𝕖^ₒ = no λ ()
  scₒ x ≟ᵘ lnₒ = no λ ()
  scₒ x ≟ᵘ softmaxₒ = no λ ()
  scₒ x ≟ᵘ scₒ y with x ≟ y
  ... | no a = no λ b → a (scaledown-inj b)
  ... | yes refl = yes refl
  ⊟ₒ ≟ᵘ reluₒ = no λ ()
  ⊟ₒ ≟ᵘ 𝕚+ₒ = no λ ()
  reluₒ ≟ᵘ 𝕖^ₒ = no λ ()
  reluₒ ≟ᵘ erfₒ = no λ ()
  reluₒ ≟ᵘ softmaxₒ = no λ ()
  reluₒ ≟ᵘ scₒ x = no λ ()
  √ₒ ≟ᵘ reluₒ = no λ ()
  √ₒ ≟ᵘ 𝕚+ₒ = no λ ()
  𝟙/ₒ ≟ᵘ reluₒ = no λ ()
  𝟙/ₒ ≟ᵘ 𝕚+ₒ = no λ ()
  𝕚+ₒ ≟ᵘ 𝕖^ₒ = no λ ()
  𝕚+ₒ ≟ᵘ erfₒ = no λ ()
  𝕚+ₒ ≟ᵘ softmaxₒ = no λ ()
  𝕚+ₒ ≟ᵘ scₒ x = no λ ()
  lnₒ ≟ᵘ reluₒ = no λ ()
  lnₒ ≟ᵘ 𝕚+ₒ = no λ ()
  𝕖^ₒ ≟ᵘ reluₒ = no λ ()
  𝕖^ₒ ≟ᵘ 𝕚+ₒ = no λ ()
  erfₒ ≟ᵘ reluₒ = no λ ()
  erfₒ ≟ᵘ 𝕚+ₒ = no λ ()
  softmaxₒ ≟ᵘ reluₒ = no λ ()
  softmaxₒ ≟ᵘ 𝕚+ₒ = no λ ()
  scₒ x ≟ᵘ reluₒ = no λ ()
  scₒ x ≟ᵘ 𝕚+ₒ = no λ ()

  -- Hail UIP
  *≈-uopiq : (a b : s * p ≈ q) → a ≡ b
  *≈-uopiq {[]} {[]} {[]} [] [] = refl
  *≈-uopiq {x ∷ s} {x₁ ∷ p} {x₂ ∷ q} (cons ⦃ refl ⦄ ⦃ a ⦄) (cons ⦃ refl ⦄ ⦃ b ⦄)
    = cong₂ (λ t u → cons ⦃ t ⦄ ⦃ u ⦄) refl (*≈-uopiq a b)

  +≈-uopiq : (a b : s + p ≈ q) → a ≡ b
  +≈-uopiq {[]} {[]} {[]} [] [] = refl
  +≈-uopiq {x ∷ s} {x₁ ∷ p} {x₂ ∷ q} (cons ⦃ refl ⦄ ⦃ a ⦄) (cons ⦃ refl ⦄ ⦃ b ⦄)
    = cong₂ (λ t u → cons ⦃ t ⦄ ⦃ u ⦄) refl (+≈-uopiq a b)

  suc≈-uopiq : (a b : suc s ≈ p) → a ≡ b
  suc≈-uopiq [] [] = refl
  suc≈-uopiq (cons ⦃ refl ⦄ ⦃ a ⦄) (cons ⦃ refl ⦄ ⦃ b ⦄) = cong₂ (λ t u → cons ⦃ t ⦄ ⦃ u ⦄) refl (suc≈-uopiq a b)

  uopiq : {a b : s ≡ p} → a ≡ b
  uopiq {a = refl} {b = refl} = refl

  _≟ᵐ_ : ∀ {s p q} (a : Mop B s p q) → (b : Mop B s p q) → Dec (a ≡ b)
  imapsₒ ≟ᵐ imapsₒ = yes refl
  imapsₒ ≟ᵐ imapₒ x = no λ ()
  imapsₒ ≟ᵐ imapbₒ x = no λ ()
  imapsₒ ≟ᵐ sumₒ refl = no λ ()
  imapₒ x ≟ᵐ imapsₒ = no λ ()
  imapₒ x ≟ᵐ imapₒ x₁ = yes (cong imapₒ uopiq)
  imapₒ x ≟ᵐ imapbₒ x₁ = no λ ()
  imapₒ x ≟ᵐ sumₒ refl = no λ ()
  imapbₒ x ≟ᵐ imapsₒ = no λ ()
  imapbₒ x ≟ᵐ imapₒ x₁ = no λ ()
  imapbₒ x ≟ᵐ imapbₒ x₁ = yes (cong imapbₒ (*≈-uopiq _ _))
  imapbₒ x ≟ᵐ sumₒ refl = no λ ()
  sumₒ refl ≟ᵐ imapsₒ = no λ ()
  sumₒ refl ≟ᵐ imapₒ x = no λ ()
  sumₒ refl ≟ᵐ imapbₒ x = no λ ()
  sumₒ refl ≟ᵐ sumₒ refl = yes refl

  _≟ᶜ_ : ∀ {s p q} (a : Sop s p q) → (b : Sop s p q) → Dec (a ≡ b)
  selsₒ ≟ᶜ selsₒ = yes refl
  selsₒ ≟ᶜ selₒ x = no λ ()
  selsₒ ≟ᶜ selbₒ x = no λ ()
  selₒ x ≟ᶜ selsₒ = no λ ()
  selₒ x ≟ᶜ selₒ x₁ = yes (cong selₒ uopiq)
  selₒ x ≟ᶜ selbₒ x₁ = no λ ()
  selbₒ x ≟ᶜ selsₒ = no λ ()
  selbₒ x ≟ᶜ selₒ x₁ = no λ ()
  selbₒ x ≟ᶜ selbₒ x₁ = yes (cong selbₒ (*≈-uopiq _ _))

  _≟ᵉ_ : (a b : E Γ is) → Maybe (a ≡ b)
  -- var
  var x ≟ᵉ var y with eq? x y
  ... | veq      = just refl
  ... | neq ._ _ = nothing
  var x ≟ᵉ _     = nothing

  -- kop
  𝟘 ≟ᵉ 𝟘     = just refl
  𝟙 ≟ᵉ 𝟙     = just refl
  kop x ≟ᵉ _ = nothing

  -- uop
  uop x e ≟ᵉ uop y u with x ≟ᵘ y
  ... | yes refl = (e ≟ᵉ u) >>= just ∘ (cong (uop y))
  ... | _   = nothing
  uop x e ≟ᵉ _    = nothing

  -- bop
  bop x e e₁ ≟ᵉ bop y u u₁ with x ≟ᵒ y
  ... | yes refl = do
    eq1 ← e ≟ᵉ u ; eq2 ← e₁ ≟ᵉ u₁ ; just (cong₂ (bop _) eq1 eq2)
  ... | _  = nothing
  bop x e e₁ ≟ᵉ _ = nothing

  -- mop
  mop {A} {s} {p} {q} x e ≟ᵉ mop {.A} {s′} {p′} {.q} y u with s ≟ˢ s′ | p ≟ˢ p′
  ... | no _ | _ = nothing
  ... | _ | no _ = nothing
  ... | yes refl | yes refl with x ≟ᵐ y
  ... | no _ = nothing
  ... | yes refl = (e ≟ᵉ u) >>= just ∘ (cong (mop _))
  mop x e ≟ᵉ _ = nothing

  -- sop
  sop {s} {p} {q} x e i ≟ᵉ sop {s′} {p′} {.q} y u j with s ≟ˢ s′ | p ≟ˢ p′
  ... | no _ | _ = nothing
  ... | _ | no _ = nothing
  ... | yes refl | yes refl with x ≟ᶜ y
  ... | no _ = nothing
  ... | yes refl = do
    a ← e ≟ᵉ u
    b ← i ≟ᵉ j
    just (cong₂ (sop _) a b)
  sop x e e₁ ≟ᵉ _ = nothing

  -- zero-but
  -- zero-but {s = s} i j e ≟ᵉ zero-but {s = s′} k w u with s ≟ˢ s′
  -- ... | no ¬p = nothing
  -- ... | yes refl = do
  --   ik ← i ≟ᵉ k
  --   jw ← j ≟ᵉ w
  --   eu ← e ≟ᵉ u
  --   just (cong₃ zero-but ik jw eu)
  -- zero-but e i j ≟ᵉ _ = nothing

  if-else {s = s} i j e e₁ ≟ᵉ if-else {s = s′} k w u u₁ with s ≟ˢ s′
  ... | no ¬p = nothing
  ... | yes refl = do
    ik ← i ≟ᵉ k
    jw ← j ≟ᵉ w
    eu ← e ≟ᵉ u
    eu₁ ← e₁ ≟ᵉ u₁
    just (cong₄ if-else ik jw eu eu₁)
  if-else i j e e₁ ≟ᵉ _ = nothing

  -- let
  let′ {s = s} e e₁ ≟ᵉ let′ {s = s′} u u₁ with s ≟ˢ s′
  ... | no ¬p = nothing
  ... | yes refl = do
    eu ← e ≟ᵉ u
    e₁u₁ ← e₁ ≟ᵉ u₁
    just (cong₂ let′ eu e₁u₁)
  let′ e e₁ ≟ᵉ _ = nothing

  e-eq? : (a : E Γ is) (b : E Γ ip) → Maybe (Σ (is ≡ ip) λ pp → subst (E Γ) pp a ≡ b)
  e-eq? {is = is}{ip} a b with is ≟ⁱ ip
  ... | no ¬p = nothing
  ... | yes refl = a ≟ᵉ b >>= just ∘ (refl ,_)

  open import Data.Unit
  open import Data.Empty
  open import Data.Maybe renaming (map to mmap)
  open import Data.Maybe.Properties
  open import Data.Nat using (ℕ; zero; suc; _+_)
  open WkSub hiding (_∙ˢ_)

  count-uses : E Γ is → ip ∈ Γ → ℕ
  count-uses (var x) v with eq? x v
  ... | veq = 1
  ... | _ = 0
  count-uses (kop x) v = 0
  count-uses (uop x e) v = count-uses e v
  count-uses (bop x e e₁) v = (count-uses e v) + (count-uses e₁ v)
  count-uses (mop x e) v = count-uses e (there v)
  count-uses (sop x e e₁) v = count-uses e v + count-uses e₁ v
  count-uses (if-else e e₁ e₂ e₃) v =
    count-uses e v + count-uses e₁ v + count-uses e₂ v + count-uses e₃ v
  count-uses (let′ e e₁) v = count-uses e v + count-uses e₁ (there v)

  count-sels : E Γ is → ip ∈ Γ → ℕ
  count-sels (sels (var w) e₁) v with eq? w v
  ... | veq = 1
  ... | neq .w y = 0
  count-sels (sop x e e₁) v = count-sels e v + count-sels e₁ v
  count-sels (var x) v = 0
  count-sels (kop x) v = 0
  count-sels (uop x e) v = count-sels e v
  count-sels (bop x e e₁) v = count-sels e v + count-sels e₁ v
  count-sels (mop x e) v = count-sels e (there v)
  count-sels (if-else e e₁ e₂ e₃) v = count-sels e₂ v + count-sels e₁ v
  count-sels (let′ e e₁) v = count-sels e v + count-sels e₁ (there v)

  count-if : E Γ is → ℕ
  count-if (var x) = 0
  count-if (kop x) = 0
  count-if (uop x e) = count-if e
  count-if (bop x e e₁) = (count-if e) + (count-if e₁)
  count-if (mop x e) = count-if e
  count-if (sop x e e₁) = (count-if e) + (count-if e₁)
  count-if (if-else e e₁ e₂ e₃) = 1 + (count-if e) + (count-if e₁) + (count-if e₂) + (count-if e₃)
  count-if (let′ e e₁) = (count-if e) + (count-if e₁)

  inline : E Γ is → E Γ is
  inline e = norm-lets (inline' e) where
    inline' : E Γ is → E Γ is
    inline' (var x) = var x
    inline' (kop x) = kop x
    inline' (uop x e) = uop x (inline' e)
    inline' (bop x e e₁) = bop x (inline' e) (inline' e₁)
    inline' (mop x e) = mop x (inline' e)
    inline' (sop x e e₁) = sop x (inline' e) (inline' e₁)
    inline' (if-else e e₁ e₂ e₃) = if-else (inline' e) (inline' e₁) (inline' e₂) (inline' e₃)
    inline' (let′ e e₁) with a ← (inline' e₁) | count-uses a v₀ | count-sels a v₀ | e
    ... | 0 | _ | _ = sub a (sub-id ▹ (inline' e))
    ... | _ | _ | var v = sub a (sub-id ▹ (var v))
    ... | _ | _ | 𝟘 = sub a (sub-id ▹ 𝟘)
    ... | _ | _ | 𝟙 = sub a (sub-id ▹ 𝟙)
    ... | 1 | 1 | _ = sub a (sub-id ▹ inline' e)
    ... | _ | _ | _ = let′ (inline' e) a