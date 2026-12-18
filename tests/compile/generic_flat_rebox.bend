# Duo and Maybe<U32> both take two u32s, but wrapping them in a list
# boxes different constructors. Their spins must not share a layout.
# Passing the list head to ignore must not consume the box score still needs.
import Base

type Duo is Data:
  PairOf{a: U32, b: U32}

def wrap(-A: Data, x: A) -> List<A>:
  [x]

def ignore(-A: Data, x: A) -> U32:
  0

def score(p: Duo) -> U32:
  PairOf{a, b} = p
  U32.add(a, b)

def right(xs: List<Maybe<&2, U32>>) -> U32:
  match xs:
    case []: 0
    case p <> t:
      Maybe.default(&2, U32, p, 9)

def go(xs: List<Duo>) -> U32:
  match xs:
    case []: 0
    case +p <> t:
      a = ignore(Duo, p)
      b = right(wrap(Maybe<&2, U32>, Some{U32.add(a, 10)}))
      U32.add(b, score(p))

def main() -> U32:
  go(wrap(Duo, PairOf{U32.add(5, 5), 7}))

#|27
