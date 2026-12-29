open import Data.Product
open import Relation.Binary.PropositionalEquality

-- STLC
data Ty : Set where
  ι : Ty
  _⇒_ : Ty → Ty → Ty

data Ctx : Set where
  ε  : Ctx
  _▹_ : Ctx → Ty → Ctx

variable
  Γ Δ : Ctx
  τ σ : Ty

data _∈_ : Ty → Ctx → Set where
  here : τ ∈ (Γ ▹ τ)
  there : τ ∈ Γ → τ ∈ (Γ ▹ σ)

data L : Ctx → Ty → Set where
  var : τ ∈ Γ → L Γ τ
  app : L Γ (τ ⇒ σ) → L Γ τ → L Γ σ
  lam : L (Γ ▹ τ) σ → L Γ (τ ⇒ σ)

exp : L ε (τ ⇒ τ)
exp = lam (app (lam (var here)) (var here))

exp₁ : L ε (τ ⇒ τ)
exp₁ = (app (lam (var here)) (lam (var here)))

-- Displayed model, kind of
record Acts (X : Ctx → Ty → Set) : Set where
  constructor act
  field
    a-var : τ ∈ Γ → X Γ τ
    a-app : X Γ (τ ⇒ σ) → X Γ τ → X Γ σ
    a-lam : X (Γ ▹ τ) σ → X Γ (τ ⇒ σ)

open Acts

trav : ∀ {X} → Acts X → L Γ τ → X Γ τ
trav a (var x) = a .a-var x
trav a (app e e₁) = a .a-app (trav a e) (trav a e₁)
trav a (lam e) =  a .a-lam (trav a e)

defActs : Acts L
defActs .a-var = var
defActs .a-app = app
defActs .a-lam = lam

foo : L Γ (τ ⇒ σ) → L Γ τ → L Γ σ
foo (lam (var here)) b = b
foo f x = app f x

squeeze : Acts L
squeeze = record defActs { a-app = foo }

test : L ε (ι ⇒ ι)
test = trav squeeze (exp₁ {ι})

record Acts-Dep {X} (acts : Acts X) (F : ∀ {Γ} {σ} → X Γ σ → Set) : Set₁ where
    field
        d-var : (v : τ ∈ Γ) → F (a-var acts v)
        d-app : {a : X Γ (τ ⇒ σ)} {b : X Γ τ} → F a → F b → F (acts .a-app a b)
        d-lam : {a : X (Γ ▹ τ) σ} → F a → F (acts .a-lam a)

open Acts-Dep

defActs-Dep : Acts-Dep defActs λ x → ∃ (λ y → x ≡ y)
defActs-Dep .d-var v = defActs .a-var v , refl
defActs-Dep .d-app (a , aeq) (b , beq) rewrite aeq | beq =
    defActs .a-app a b , refl
defActs-Dep .d-lam (a , aeq) rewrite aeq = (defActs .a-lam a) , refl
