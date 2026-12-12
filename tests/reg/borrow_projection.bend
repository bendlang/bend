# A field returned through a def can be lent for a read (#2392). The C
# loop keeps neither half of its state, and sum peeks at each link. A
# projection that escapes the call still owns the field it returns.
import Base

type Chain is Data:
  End{}
  Link{x: U32, rest: Chain}

type Both is Data:
  Both{left: Chain, right: Chain}

type State is Data:
  State{other: Chain, pair: Both}

def build(n: Nat, +x: U32) -> Chain:
  match n:
    case 0n:
      End{}
    case 1n+p:
      Link{x, build(p, U32.add(x, 1))}

def pair(s: State) -> Both:
  match s:
    case State{other, p}:
      p

def right(p: Both) -> Chain:
  match p:
    case Both{a, b}:
      b

def left(s: State) -> Chain:
  match s:
    case State{other, Both{a, b}}:
      a

def sum(xs: Chain, acc: U32) -> U32:
  match xs:
    case End{}:
      acc
    case Link{x, t}:
      sum(t, U32.add(acc, x))

def read(s: State) -> U32:
  sum(right(pair(s)), 0)

def loop(n: Nat, +s: State, acc: U32) -> U32:
  match n:
    case 0n:
      sum(left(s), acc)
    case 1n+p:
      loop(p, s, U32.add(read(s), acc))

def main() -> IO(Unit):
  +xs = build(4n, 1)
  +s = {State{build(2n, 100), Both{xs, xs}} : State}
  kept = right(pair(s))
  a = loop(3n, s, 0)
  b = sum(right(pair(s)), a)
  c = loop(2n, State{build(1n, 99), Both{build(3n, 2), build(4n, 5)}}, b)
  IO.print(U32.show(sum(kept, c)))

#|121
