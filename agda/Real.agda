open import Data.Nat using (ℕ)
open import Relation.Binary.PropositionalEquality
open import Data.Empty
open import Relation.Nullary

record Real : Set₁ where
  field
    R : Set
    fromℕ : ℕ → R
    ∞ᵣ πᵣ : R
    _+_ _*_ _÷_ _∨_ : R → R → R
    -_ e^_ √_ ln_ erf_ I+ : R → R

  infixl 10 _+_
  infixl 15 _*_
  infixl 15 _÷_

  0ᵣ : R
  0ᵣ = fromℕ 0

  -∞ᵣ : R
  -∞ᵣ = - ∞ᵣ

  1/_ : R → R
  1/_ = fromℕ 1 ÷_

record RealProp (r : Real) : Set where
  open Real r
  field
    +-neutˡ : ∀ {x} → fromℕ 0 + x ≡ x
    +-neutʳ : ∀ {x} → x + fromℕ 0 ≡ x
    *-neutˡ : ∀ {x} → fromℕ 1 * x ≡ x
    *-neutʳ : ∀ {x} → x * fromℕ 1 ≡ x
    *-nulˡ : ∀ {x} → fromℕ 0 * x ≡ fromℕ 0
    *-nulʳ : ∀ {x} → x * fromℕ 0 ≡ fromℕ 0
    minus-+-push  : ∀ {x y} → ((- x) + (- y)) ≡ - (x + y)
    minus-*-pushʳ : ∀ {x y} → (x * (- y)) ≡ - (x * y)
    minus-*-pushˡ : ∀ {x y} → ((- x) * y) ≡ - (x * y)
    minus-invʳ : ∀ {x} → (- (- x)) ≡ x
    minus-idʳ : - fromℕ 0 ≡ fromℕ 0
    ÷-nul : ∀ {x} → (x ≡ fromℕ 0 → ⊥) → fromℕ 0 ÷ x ≡ fromℕ 0
    fromℕ-inj : ∀ {x y} → (fromℕ x ≡ fromℕ y) → (x ≡ y)
    distˡ : ∀ {x y z} → x * (y + z) ≡ (x * y) + (x * z)
    distʳ : ∀ {x y z} → (y + z) * x ≡ (y * x) + (z * x)