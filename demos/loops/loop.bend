# loops: while and for, as ordinary Bend. Bend repeats work by recursion on
# a smaller part of an input; these defs recurse on a Nat that counts turns,
# so the body may do anything to the state. An invariant and a decreasing
# size are proven per loop, and the theorems here turn them into facts about
# the loop's result. No change to the checker: this file is checked as any
# other.
#
#   import ../loops/loop.bend as Loop

import Base

# Order
# -----

# a <= b, by evidence
def LE(a: Nat, b: Nat) -> Data:
  match a b:
    case 0n _:
      Unit
    case 1n+x 0n:
      Empty
    case 1n+x 1n+y:
      LE(x, y)

def le_refl(a: Nat) -> LE(a, a):
  match a:
    case 0n:
      Unit{}
    case 1n+x:
      le_refl(x)

def le_trans(a: Nat, b: Nat, c: Nat, p: LE(a, b), q: LE(b, c)) -> LE(a, c):
  match a b c:
    case 0n _ _:
      Unit{}
    case 1n+x 0n _:
      match p:
    case 1n+x 1n+y 0n:
      match q:
    case 1n+x 1n+y 1n+z:
      le_trans(x, y, z, p, q)

# While
# -----
#
#   while go(s):        invariant Inv(s)
#     s = body(s)       decreases size(s)

# at most left turns; g is go(s)
def run_while.go(~S: Data, ~go: @+s: S -> Bool, ~body: @+s: S -> S, left: Nat, g: Bool, +s: S) -> S:
  match left g:
    case 0n _:
      s
    case 1n+k False{}:
      s
    case 1n+k True{}:
      +t = body(s)
      run_while.go(~S, ~go, ~body, k, go(t), t)

def run_while(~S: Data, ~go: @+s: S -> Bool, ~body: @+s: S -> S, ~size: @+s: S -> Nat, +s: S) -> S:
  run_while.go(~S, ~go, ~body, size(s), go(s), s)

def while_inv.go(~S: Data, ~go: @+s: S -> Bool, ~body: @+s: S -> S, ~Inv: @+s: S -> Data,
  ~keep: @+s: S -> @e: {go(s) == True{} : Bool} -> @h: Inv(s) -> Inv(body(s)),
  left: Nat, g: Bool, +s: S, e: {go(s) == g : Bool}, h: Inv(s))
  -> Inv(run_while.go(~S, ~go, ~body, left, g, s)):
  match left g:
    case 0n _:
      h
    case 1n+k False{}:
      h
    case 1n+k True{}:
      while_inv.go(~S, ~go, ~body, ~Inv, ~keep, k, go(body(s)), body(s), {==}, keep(s, e, h))

# INVARIANT: if every turn keeps Inv, and it holds before the loop, it holds after
def while_inv(~S: Data, ~go: @+s: S -> Bool, ~body: @+s: S -> S, ~size: @+s: S -> Nat, ~Inv: @+s: S -> Data,
  ~keep: @+s: S -> @e: {go(s) == True{} : Bool} -> @h: Inv(s) -> Inv(body(s)), +s: S, h: Inv(s))
  -> Inv(run_while(~S, ~go, ~body, ~size, s)):
  while_inv.go(~S, ~go, ~body, ~Inv, ~keep, size(s), go(s), s, {==}, h)

def while_end.go(~S: Data, ~go: @+s: S -> Bool, ~body: @+s: S -> S, ~size: @+s: S -> Nat,
  ~less: @+s: S -> @e: {go(s) == True{} : Bool} -> LE(1n+size(body(s)), size(s)),
  +left: Nat, g: Bool, +s: S, e: {go(s) == g : Bool}, fits: LE(size(s), left))
  -> {go(run_while.go(~S, ~go, ~body, left, g, s)) == False{} : Bool}:
  match left g:
    case 0n False{}:
      e
    case 0n True{}:
      Empty.absurd({go(s) == False{} : Bool}, le_trans(1n+size(body(s)), size(s), 0n, less(s, e), fits))
    case 1n+k False{}:
      e
    case 1n+k True{}:
      while_end.go(~S, ~go, ~body, ~size, ~less, k, go(body(s)), body(s), {==},
        le_trans(1n+size(body(s)), size(s), 1n+k, less(s, e), fits))

# DECREASES: if every turn makes size smaller, the loop ends because go is
# False, never because it ran out of turns
def while_end(~S: Data, ~go: @+s: S -> Bool, ~body: @+s: S -> S, ~size: @+s: S -> Nat,
  ~less: @+s: S -> @e: {go(s) == True{} : Bool} -> LE(1n+size(body(s)), size(s)), +s: S)
  -> {go(run_while(~S, ~go, ~body, ~size, s)) == False{} : Bool}:
  while_end.go(~S, ~go, ~body, ~size, ~less, size(s), go(s), s, {==}, le_refl(size(s)))

# For
# ---
#
#   for i in 0 .. n:    invariant Inv(i, s)
#     s = body(i, s)

# left more turns, from i
def run_for.go(~S: Data, ~body: @+i: Nat -> @+s: S -> S, left: Nat, +i: Nat, +s: S) -> S:
  match left:
    case 0n:
      s
    case 1n+k:
      run_for.go(~S, ~body, k, 1n+i, body(i, s))

def run_for(~S: Data, ~body: @+i: Nat -> @+s: S -> S, n: Nat, +s: S) -> S:
  run_for.go(~S, ~body, n, 0n, s)

# where the index stops
def stop(left: Nat, i: Nat) -> Nat:
  match left:
    case 0n:
      i
    case 1n+k:
      stop(k, 1n+i)

def stop_succ(left: Nat, +i: Nat) -> {stop(left, 1n+i) == 1n+stop(left, i) : Nat}:
  match left:
    case 0n:
      {==}
    case 1n+k:
      stop_succ(k, 1n+i)

def stop_zero(+n: Nat) -> {stop(n, 0n) == n : Nat}:
  match n:
    case 0n:
      {==}
    case 1n+k:
      Equal.trans(Nat, stop(k, 1n), 1n+stop(k, 0n), 1n+k, stop_succ(k, 0n),
        Equal.cong(Nat, Nat, x => 1n+x, stop(k, 0n), k, stop_zero(k)))

def for_inv.go(~S: Data, ~body: @+i: Nat -> @+s: S -> S, ~Inv: @+i: Nat -> @+s: S -> Data,
  ~keep: @+i: Nat -> @+s: S -> @h: Inv(i, s) -> Inv(1n+i, body(i, s)), left: Nat, +i: Nat, +s: S, h: Inv(i, s))
  -> Inv(stop(left, i), run_for.go(~S, ~body, left, i, s)):
  match left:
    case 0n:
      h
    case 1n+k:
      for_inv.go(~S, ~body, ~Inv, ~keep, k, 1n+i, body(i, s), keep(i, s, h))

# INVARIANT: if turn i takes Inv(i) to Inv(1n+i), and Inv(0n) holds before
# the loop, Inv(n) holds after. A for always ends, so it has no size
def for_inv(~S: Data, ~body: @+i: Nat -> @+s: S -> S, ~Inv: @+i: Nat -> @+s: S -> Data,
  ~keep: @+i: Nat -> @+s: S -> @h: Inv(i, s) -> Inv(1n+i, body(i, s)), +n: Nat, +s: S, h: Inv(0n, s))
  -> Inv(n, run_for(~S, ~body, n, s)):
  %stop_zero(n) : Inv(_, run_for(~S, ~body, n, s))
  for_inv.go(~S, ~body, ~Inv, ~keep, n, 0n, s, h)
