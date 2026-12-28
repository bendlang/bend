import Base

# A fork's last call returns two words, so its join's node has a slot after
# that call's, where a task of the same size keeps its continuation. A thread
# that deals the forks must not read it: once the last fork is dealt the join
# may run and its node be such a task's. What follows each join forks again,
# so nodes are reused at once.
def mix(+a: U32, +b: U32) -> U32:
  U32.xor((a * 1664525 + b : U32), (b / 7 + 1013904223 : U32))

def both(p: U32 & U32) -> U32:
  (a, b) = p
  mix(a, b)

def tree(+d: Nat, +x: U32, +a: U32, +b: U32, +c: U32) -> U32 & U32:
  match d:
    case 0n:
      ((x + a : U32), (b + c : U32))
    case 1n+(+p):
      l r = tree(p, (x * 3 : U32), b, a, c) tree(p, (x + 1000 : U32), a, (b + 1 : U32), c)
      +s = both(l)
      ((s + 3 : U32), both(tree(p, (both(r) * 2 : U32), s, b, 5)))

def main() -> IO(Unit):
  do IO<Unit>:
    Unit <- IO.print(U32.show(both(tree(9n, 6, 1, 2, 3))))
    Unit <- IO.print(U32.show(both(tree(10n, 7, 1, 2, 3))))
    IO.print(U32.show(both(tree(9n, 8, 1, 2, 3))))

#|4050539013
#|2312620239
#|3582901324
