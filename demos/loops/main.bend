# loops: division by repeated subtraction, and a sum, with the loops in
# loop.bend. Bend's own check refuses the division as a recursion: r - b is
# not a part of r. LAWS.bend states what the two compute; PROOF.bend proves
# it. main prints 17 / 5 and 1 + 2 + .. + 10.
#
#   bend demos/loops/main.bend

import Base
import ./loop.bend as Loop

# Division
# --------
#
#   while b <= r:        invariant q * b + r == a
#     r = r - b          decreases r
#     q = q + 1

# the divisor is 1n+c, so it is never zero; a is kept for the invariant
type Div is Data:
  Div{a: Nat, c: Nat, q: Nat, r: Nat}

def le(a: Nat, b: Nat) -> Bool:
  match a b:
    case 0n _:
      True{}
    case 1n+x 0n:
      False{}
    case 1n+x 1n+y:
      le(x, y)

def div_go(+s: Div) -> Bool:
  match s:
    case Div{a, c, q, r}:
      le(1n+c, r)

def div_body(+s: Div) -> Div:
  match s:
    case Div{a, +c, q, r}:
      Div{a, c, 1n+q, Nat.sub(r, 1n+c)}

def div_size(+s: Div) -> Nat:
  match s:
    case Div{a, c, q, r}:
      r

# a divided by 1n+c
def div(+a: Nat, +c: Nat) -> Div:
  Loop.run_while(~Div, ~div_go, ~div_body, ~div_size, Div{a, c, 0n, a})

# Sum
# ---
#
#   for i in 0 .. n:     invariant t == 1 + 2 + .. + i
#     t = (i + 1) + t

def sum_body(+i: Nat, +t: Nat) -> Nat:
  Nat.add(1n+i, t)

def sum(+n: Nat) -> Nat:
  Loop.run_for(~Nat, ~sum_body, n, 0n)

def show(d: Div) -> String:
  match d:
    case Div{a, c, q, r}:
      String.append(Nat.show(q), String.append(" remainder ", Nat.show(r)))

def main() -> IO(Unit):
  do IO<Unit>:
    IO.print(show(div(17n, 4n)))
    IO.print(Nat.show(sum(10n)))
