# loops: the proofs. Each loop owes one fact per turn: keep, that the turn
# keeps the invariant, and for a while also less, that it makes the size
# smaller. loop.bend's theorems do the induction over the turns.
#
#   bend demos/loops/PROOF.bend

import Base
import ./loop.bend as Loop
import ./main.bend as Main
import ./SPEC.bend as Spec
import ./LAWS.bend as Laws

# Subtraction
# -----------

def IsTrue(b: Bool) -> Data:
  match b:
    case True{}:
      Unit
    case False{}:
      Empty

def is_true(b: Bool, e: {b == True{} : Bool}) -> IsTrue(b):
  %Equal.sym(Bool, b, True{}, e) : IsTrue(_)
  Unit{}

def le_up(a: Nat, b: Nat, p: Loop.LE(a, b)) -> Loop.LE(a, 1n+b):
  match a b:
    case 0n _:
      Unit{}
    case 1n+x 0n:
      match p:
    case 1n+x 1n+y:
      le_up(x, y, p)

# a - b <= a
def sub_le(+a: Nat, +b: Nat) -> Loop.LE(Nat.sub(a, b), a):
  match a b:
    case 0n _:
      Unit{}
    case 1n+x 0n:
      Loop.le_refl(x)
    case 1n+x 1n+y:
      le_up(Nat.sub(x, y), x, sub_le(x, y))

# b + (r - b) == r, when b <= r
def add_sub(+b: Nat, +r: Nat, t: IsTrue(Main.le(b, r))) -> {Nat.add(b, Nat.sub(r, b)) == r : Nat}:
  match b r:
    case 0n 0n:
      {==}
    case 0n 1n+y:
      {==}
    case 1n+x 0n:
      match t:
    case 1n+x 1n+y:
      Equal.cong(Nat, Nat, n => 1n+n, Nat.add(x, Nat.sub(y, x)), y, add_sub(x, y, t))

# Division
# --------

def div_keep(+s: Main.Div, e: {Main.div_go(s) == True{} : Bool}, h: Spec.Div_Ok(s)) -> Spec.Div_Ok(Main.div_body(s)):
  match s:
    case Main.Div{+a, +c, +q, +r}:
      %Equal.sym(Nat, Nat.add(1n+c, Nat.sub(r, 1n+c)), r, add_sub(1n+c, r, is_true(Main.le(1n+c, r), e)))
        : {Spec.total(q, 1n+c, _) == a : Nat}
      h

def div_less(+s: Main.Div, e: {Main.div_go(s) == True{} : Bool})
  -> Loop.LE(1n+Main.div_size(Main.div_body(s)), Main.div_size(s)):
  match s:
    case Main.Div{+a, +c, +q, 0n}:
      is_true(False{}, e)
    case Main.Div{+a, +c, +q, 1n+r}:
      sub_le(r, c)

def Laws.div_total(a, c):
  Loop.while_inv(~Main.Div, ~Main.div_go, ~Main.div_body, ~Main.div_size, ~Spec.Div_Ok, ~div_keep,
    Main.Div{a, c, 0n, a}, {==})

def Laws.div_done(a, c):
  Loop.while_end(~Main.Div, ~Main.div_go, ~Main.div_body, ~Main.div_size, ~div_less, Main.Div{a, c, 0n, a})

# a turn leaves a and c alone; asked is the same before and after it
def asked_turns(left: Nat, g: Bool, +s: Main.Div)
  -> {Spec.asked(Loop.run_while.go(~Main.Div, ~Main.div_go, ~Main.div_body, left, g, s)) == Spec.asked(s) : Nat & Nat}:
  match left g s:
    case 0n _ _:
      {==}
    case 1n+k False{} _:
      {==}
    case 1n+k True{} Main.Div{+a, +c, +q, +r}:
      asked_turns(k, Main.div_go(Main.div_body(Main.Div{a, c, q, r})), Main.div_body(Main.Div{a, c, q, r}))

def Laws.div_asked(a, c):
  asked_turns(a, Main.le(1n+c, a), Main.Div{a, c, 0n, a})

# Sum
# ---

def Sum_Ok(+i: Nat, +t: Nat) -> Data:
  {t == Spec.tri(i) : Nat}

def sum_keep(+i: Nat, +t: Nat, h: Sum_Ok(i, t)) -> Sum_Ok(1n+i, Main.sum_body(i, t)):
  Equal.cong(Nat, Nat, x => Nat.add(1n+i, x), t, Spec.tri(i), h)

def Laws.sum_tri(n):
  Loop.for_inv(~Nat, ~Main.sum_body, ~Sum_Ok, ~sum_keep, n, 0n, {==})
