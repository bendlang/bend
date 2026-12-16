# Most iterations return a pair directly through five pending calls. One
# takes the fork and must resume them all, including the outer loop. In
# pair the loops themselves return into different slots of another join.
import Base

def twice(+x: U32) -> U32:
  U32.add(x, x)

def add_left(p: U32 & U32, x: U32) -> U32 & U32:
  (a, b) = p
  (U32.add(a, x), b)

def both(p: U32 & U32) -> U32:
  (a, b) = p
  U32.add(a, b)

def step(d: Nat, +x: U32, phase: Cmp) -> U32 & U32:
  match d:
    case 0n:
      match phase:
        case EQ{}:
          a b = twice(x) twice(U32.add(x, 1))
          (a, b)
        case other:
          (x, x)
    case 1n+p:
      add_left(step(p, U32.add(x, 1), phase), x)

def go(k: Nat, +rare: Nat, acc: U32) -> U32:
  match k:
    case 0n:
      acc
    case 1n+(+r):
      v = step(5n, U32.from_nat(r), Nat.cmp(r, rare))
      go(r, rare, U32.add(acc, both(v)))

def pair() -> U32:
  a b = go(8n, 3n, 0) go(8n, 5n, 0)
  U32.add(U32.mul(a, 10), b)

def main() -> IO(Unit):
  do IO<Unit>:
    Unit <- IO.print(U32.show(go(8n, 9n, 0)))
    Unit <- IO.print(U32.show(go(8n, 3n, 0)))
    IO.print(U32.show(pair()))

#|356
#|374
#|4118
