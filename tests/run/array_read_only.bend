# A proved read wraps its index. A fork tree shares one vector, and the
# original owner can be written after the readers finish.
import Base

# The conversion back to an owner preserves every cell.
def restored(-T: Data, a: Array<T>) -> Array<T>:
  ReadOnly.thaw(T, Array.freeze(T, a))

def intact(-T: Data, a: Array<T>) -> {restored(T, a) == a : Array<T>}:
  match a:
    case ALeaf{x}: {==}
    case ANode{xs, ys}:
      %intact(T, xs) : {restored(T, ANode{xs, ys}) == ANode{_, ys} : Array<T>}
      %intact(T, ys) : {restored(T, ANode{xs, ys}) == ANode{restored(T, xs), _} : Array<T>}
      {==}

law wrap:
  {ReadOnly.get(U32, Array.freeze(U32, ANode{ALeaf{3}, ALeaf{9}}), 3) == 9 : U32}

def wrap():
  {==}

def sum(+d: Nat, +v: ReadOnly<F32>, +i: U32) -> F32:
  match d:
    case 0n:
      ReadOnly.get(F32, v, i)
    case 1n+p:
      l r = sum(p, v, i) sum(p, v, U32.add(i, U32.shln(1, p)))
      F32.add(l, r)

def rows(+v: ReadOnly<F32>) -> F32:
  F32.div(sum(5n, v, 0), U32.to_f32(ReadOnly.size(F32, v)))

def finish(p: Array<F32> & F32) -> String:
  (a, s) = p
  x = Pair.snd(Array<F32>, F32, Array.get(F32, Array.set(F32, a, 1, 7.0), 1))
  F32.show(s) ++ "," ++ F32.show(x)

def main() -> IO(Unit):
  a = Array.set(F32, [2.0 : F32*4n], 1, 3.0)
  IO.print(finish(Array.borrow(F32, F32, a, v => rows(v))))

#|18,7
