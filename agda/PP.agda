-- Pretty printer for the DSL defined in Lang


module _ where
  open import Data.Bool
  open import Data.Nat.Show using () renaming (show to show-nat)
  open import Data.List as L using (List; []; _∷_)
  --open import Data.List.Relation.Unary.All as All using (All; []; _∷_)
  open import Relation.Binary.PropositionalEquality
  open import Relation.Nullary
  open import Data.String
  open import Text.Printf
  open import Data.Unit
  open import Data.Product as Prod hiding (_<*>_)
  open import Data.Nat -- using (ℕ; zero; suc)
  open import Ar hiding (_++_; Ix)
  open import Lang
  open import Function

  open import Effect.Monad.State
  open import Effect.Monad using (RawMonad)
  open RawMonadState {{...}} -- public
  open RawMonad {{...}} -- public

  instance
    _ = monad
    _ = applicative
    _ = monadState

  Sem : IS → Set
  Sem t = String
  --Sem (ar s) = (Ix s → State ℕ ((String → String) × String))
  --Sem (ix s) = Ix s

  FEnv : Ctx → Set
  FEnv ε = ⊤
  FEnv (Γ ▹ is) = FEnv Γ × Sem is

  lookup : is ∈ Γ → FEnv Γ → Sem is
  lookup v₀ (ρ , e) = e
  lookup (there x) (ρ , e) = lookup x ρ

  fresh-name : ℕ → String
  fresh-name n = "x" ++ show-nat n

  fresh-var : State ℕ String
  fresh-var = do
    c ← get
    modify suc
    return (fresh-name c)

  shape-args : S → String
  shape-args s = intersperse " " $ L.map show-nat s

  dim : S → ℕ
  dim s = L.length s

  -- bop : Bop -> String
  -- bop plus = "+"
  -- bop mul = "*"

  uopf : Uop → String
  uopf ⊟ₒ = "-"
  uopf reluₒ = "relu"
  uopf √ₒ = "sqrt"
  uopf 𝟙/ₒ = "inv"
  uopf 𝕚+ₒ = "ind-positive"
  uopf lnₒ = "ln"
  uopf softmaxₒ = "softmax"
  uopf 𝕖^ₒ = "exp"
  uopf erfₒ = "erf"
  uopf (scₒ x) = printf "scaledown %u" x

  pars : Bool → String → String
  pars true = printf "(%s)"
  pars false = id

  precImap = 1
  precLet = 2
  precAdd = 3
  precMul = 4
  --precUnary = 5
  precApp = 6

  ppx : (prec : ℕ) → E Γ is → FEnv Γ → State ℕ (Sem is)
  ppx p (var x) ρ = return (lookup x ρ)
  ppx p 𝟘 ρ = return "0"
  ppx p 𝟙 ρ = return "1"
  ppx p π ρ = return "pi"
  ppx p (imaps {s = s} e) ρ = do
    iv ← fresh-var
    a ← ppx 0 e (ρ , iv)
    return (pars (does (p >? precImap)) (printf "(imaps (%s) λ %s → %s)" (shape-args s) iv a))
  ppx p (sels {s = s} e e₁) ρ = do
    a ← ppx (1 + precApp) e ρ
    i ← ppx (1 + precApp) e₁ ρ
    return (pars (does (p >? precApp)) $ printf "(sels (%s) %s %s)" (shape-args s) a i)
  ppx p (imap′ e) ρ = do
    iv ← fresh-var
    a ← ppx 0 e (ρ , iv)
    return (pars (does (p >? precImap)) (printf "imap λ %s → %s" iv a))
  ppx pr (sel′ {s = s} {p = p} e e₁) ρ = do
    a ← ppx (1 + precApp) e ρ
    i ← ppx (1 + precApp) e₁ ρ
    return (pars (does (pr >? precApp)) $ printf "sel (%s) (%s) %s %s" (shape-args s) (shape-args p) a i)

  ppx p (Lang.imapb x e) ρ = do
    iv ← fresh-var
    a ← ppx 0 e (ρ , iv)
    return (pars (does (p >? precImap)) (printf "imapb λ %s → %s" iv a))

  ppx p (Lang.selb x e e₁) ρ = do
    a ← ppx (1 + precApp) e ρ
    i ← ppx (1 + precApp) e₁ ρ
    return (pars (does (p >? precApp)) $ printf "selb %s %s" a i)

  ppx p (sum′ e) ρ = do
    iv ← fresh-var
    a ← ppx 0 e (ρ , iv)
    return (pars (does (p >? precImap)) (printf "(sum λ %s → %s)" iv a))

  -- ppx p (zero-but e e₁ e₂) ρ = do
  --   a ← ppx (1 + precApp) e ρ
  --   b ← ppx (1 + precApp) e₁ ρ
  --   c ← ppx (1 + precApp) e₂ ρ
  --   return (pars (does (p >? precApp)) $ printf "(zero-but %s %s %s)" a b c)

  ppx p (if-else e e₁ e₂ e₃) ρ = do
    a ← ppx (1 + precApp) e ρ
    b ← ppx (1 + precApp) e₁ ρ
    c ← ppx (1 + precApp) e₂ ρ
    d ← ppx (1 + precApp) e₃ ρ
    return (pars (does (p >? precApp)) $ printf "(if-else %s %s %s %s)" a b c d)

  -- ppx p (Lang.slide e x e₁ x₁) ρ = do
  --   a ← ppx (1 + precApp) e ρ
  --   b ← ppx (1 + precApp) e₁ ρ
  --   return (pars (does (p >? precApp)) $ printf "slide %s %s" a b)

  -- ppx p (Lang.backslide e e₁ x x₁) ρ = do
  --   a ← ppx (1 + precApp) e ρ
  --   b ← ppx (1 + precApp) e₁ ρ
  --   return (pars (does (p >? precApp)) $ printf "backslide %s %s" a b)

  ppx p (e ⊞ e₁) ρ = do
    a ← ppx (precAdd) e ρ
    b ← ppx (precAdd) e₁ ρ
    return (pars (does (p >? precAdd)) $ printf "(%s + %s)" a b)

  ppx p (e ⊠ e₁) ρ = do
    a ← ppx (precMul) e ρ
    b ← ppx (precMul) e₁ ρ
    return (pars (does (p >? precMul)) $ printf "(%s * %s)" a b)

  ppx p (e /ₙ x) ρ = do
    a ← ppx (1 + precApp) e ρ
    return (pars (does (p >? precApp)) $ printf "scaledown %u %s" x a)

  ppx p (let′ e e₁) ρ = do
    x ← fresh-var
    a ← ppx (1 + precLet) e ρ
    b ← ppx precLet e₁ (ρ , x)
    return (pars (does (p >? precLet)) $ printf "let %s = %s in\n%s" x a b)

  ppx p (uop x e) ρ = do
    a ← ppx (1 + precApp) e ρ
    return (pars (does (p >? precApp)) $ printf "(%s %s)" (uopf x) a)

  pp : E Γ is → FEnv Γ → State ℕ (Sem is)
  pp = ppx 0

  -- test : Sem (ar s) → State ℕ String
  -- test a = {! a  !}

  -- to-str-pp : E Γ (ar s) → FEnv Γ → State ℕ String
  -- to-str-pp e ρ = pp e ρ >>= return