open import Ar
open import Lang as La
open import Data.Product

record Alg (L : Ctx → IS → Set) : Set where
    field
        a-var      : is ∈ Γ → L Γ is
        a-kop      : Kop → L Γ (ar s)
        a-uop      : Uop → L Γ (ar s) → L Γ (ar s)
        a-bop      : Bop → L Γ (ar s) → L Γ (ar s) → L Γ (ar s)
        a-mop      : Mop B s p q → L (Γ ▹ ix s) (ar′ p B) → L Γ (ar′ q B)
        a-sop      : Sop s p q → L Γ (ar′ s B) → L Γ (ix p) → L Γ (ar′ q B)
        a-zero-but : L Γ (ix s) → L Γ (ix s) → L Γ (ar p) → L Γ (ar p)
        a-let′     : L Γ (ar s) → L (Γ ▹ ar s) (ar p) → L Γ (ar p)

record Alg-Dep {L} (alg : Alg L) (D : ∀ {Γ} {is} → L Γ is → Set) : Set₁ where
    open Alg alg
    field
        d-var      : (v : is ∈ Γ) → D (a-var v)
        d-kop      : (x : Kop) → D {Γ} {ar s} (a-kop x)
        d-uop      : {e : L Γ (ar s)} (x : Uop)
            → D e → D (a-uop x e)
        d-bop      : {e e₁ : L Γ (ar s)}
            (x : Bop) → D e → D e₁ → D (a-bop x e e₁)
        d-mop      : {e : L (Γ ▹ ix s) (ar′ p B)}
            (x : Mop B s p q) → D e → D (a-mop x e)
        d-sop      : {e : L Γ (ar′ s B)} {i : L Γ (ix p)}
            (x : Sop s p q) → D e → D i → D (a-sop x e i)
        d-zero-but : {i j : L Γ (ix s)} {e :  L Γ (ar p)}
            → D i → D j → D e → D (a-zero-but i j e)
        d-let′     : {e : L Γ (ar s)} {e₁ : L (Γ ▹ ar s) (ar p)}
            → D e → D e₁ → D (a-let′ e e₁)
open Alg
open Alg-Dep

trav : ∀ {L} → Alg L → E Γ is → L Γ is
trav a (var x) = a .a-var x
trav a (kop x) = a .a-kop x
trav a (uop x x₁) = a .a-uop x (trav a x₁)
trav a (bop x x₁ x₂) = a .a-bop x (trav a x₁) (trav a x₂)
trav a (mop x x₁) = a .a-mop x (trav a x₁)
trav a (sop x x₁ x₂) = a .a-sop x (trav a x₁) (trav a x₂)
trav a (zero-but x x₁ x₂) = a .a-zero-but (trav a x) (trav a x₁) (trav a x₂)
trav a (let′ x x₁) = a .a-let′ (trav a x) (trav a x₁)

module _ {L} {alg : Alg L} {D : ∀ {Γ} {is} → L Γ is → Set} where
    trav-dep : Alg-Dep alg D → (e : E Γ is) → D (trav alg e)
    trav-dep d (var x) = d .d-var x
    trav-dep d (kop x) = d .d-kop x
    trav-dep d (uop x e) = d .d-uop x (trav-dep d e)
    trav-dep d (bop x e e₁) = d .d-bop x (trav-dep d e) (trav-dep d e₁)
    trav-dep d (mop x e) = d .d-mop x (trav-dep d e)
    trav-dep d (sop x e e₁) = d .d-sop x (trav-dep d e) (trav-dep d e₁)
    trav-dep d (zero-but e e₁ e₂) =
        d .d-zero-but (trav-dep d e) (trav-dep d e₁) (trav-dep d e₂)
    trav-dep d (let′ e e₁) = d .d-let′ (trav-dep d e) (trav-dep d e₁)

alg-ini : Alg E
alg-ini .a-var = var
alg-ini .a-kop = kop
alg-ini .a-uop = uop
alg-ini .a-bop = bop
alg-ini .a-mop = mop
alg-ini .a-sop = sop
alg-ini .a-zero-but = zero-but
alg-ini .a-let′ = let′

E-Dep = Alg-Dep alg-ini