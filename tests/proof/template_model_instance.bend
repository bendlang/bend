# The model must identify the open and closed calls stuck on n. The
# generic proof also needs the open call at zero to compute.
import Base

def iter(~A: Data, ~f: A -> A, x: A, n: Nat) -> A:
  match n:
    case 0n: x
    case 1n+m: f(iter(~A, ~f, x, m))

law via:
  for ~A: Data
  for ~f: A -> A
  for ~ok: @x: A -> @n: Nat -> {iter(~A, ~f, x, n) == x : A}
  for x: A
  for n: Nat
  {iter(~A, ~f, x, n) == iter(~A, ~f, x, 0n) : A}

def via(A, f, ok, x, n):
  ok(x, n)

def same(x: Nat) -> Nat:
  x

def Target(x: Nat, n: Nat) -> Type:
  {iter(~Nat, ~same, x, n) == x : Nat}

def step(x: Nat, n: Nat) -> Target(x, n):
  match n:
    case 0n: {==}
    case 1n+m: step(x, m)

def ok(x: Nat, n: Nat) -> {iter(~Nat, ~same, x, n) == x : Nat}:
  step(x, n)

def use(x: Nat, n: Nat) -> {iter(~Nat, ~same, x, n) == x : Nat}:
  via(~Nat, ~same, ~ok, x, n)

#|ALL PROOFS CHECK
#|Use --verdict for mathematical validity.
