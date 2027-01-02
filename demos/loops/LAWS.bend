# loops: the laws. The human states them; PROOF.bend must prove them.

import Base
import ./main.bend as Main
import ./SPEC.bend as Spec

# LAW: a division answers for the numbers it was asked about
law div_asked:
  for +a: Nat
  for +c: Nat
  {Spec.asked(Main.div(a, c)) == (a, c) : Nat & Nat}

# LAW: quotient times divisor plus remainder is the number divided
law div_total:
  for +a: Nat
  for +c: Nat
  Spec.Div_Ok(Main.div(a, c))

# LAW: the remainder is below the divisor: the loop ended by its condition
law div_done:
  for +a: Nat
  for +c: Nat
  {Main.div_go(Main.div(a, c)) == False{} : Bool}

# LAW: the sum loop computes 1 + 2 + .. + n
law sum_tri:
  for +n: Nat
  {Main.sum(n) == Spec.tri(n) : Nat}
