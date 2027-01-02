# loops: what the laws are stated in

import Base
import ./main.bend as Main

# q * b + r, by adding b to r q times
def total(q: Nat, +b: Nat, r: Nat) -> Nat:
  match q:
    case 0n:
      r
    case 1n+p:
      total(p, b, Nat.add(b, r))

# the division's invariant: q * b + r == a
def Div_Ok(+s: Main.Div) -> Data:
  match s:
    case Main.Div{a, c, q, r}:
      {total(q, 1n+c, r) == a : Nat}

# the inputs a division still carries
def asked(s: Main.Div) -> Nat & Nat:
  match s:
    case Main.Div{a, c, q, r}:
      (a, c)

# 1 + 2 + .. + n
def tri(n: Nat) -> Nat:
  match n:
    case 0n:
      0n
    case 1n+(+k):
      Nat.add(1n+k, tri(k))
