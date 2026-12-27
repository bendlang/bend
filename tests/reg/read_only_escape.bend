# A callback can retain a view or return a closure over it. Writes to the
# returned owner must not affect either, including when cells are boxed.
import Base

def closure(p: Array<U32> & (U32 -> U32)) -> String:
  (a, read) = p
  b = Array.set(U32, a, 1, 77)
  n = Pair.snd(Array<U32>, U32, Array.get(U32, b, 1))
  U32.show(n) ++ "," ++ U32.show(read(1))

def both(+v: ReadOnly<String>) -> String:
  ReadOnly.get(String, v, 0) ++ ReadOnly.get(String, v, 1)

def texts(p: Array<String> & ReadOnly<String>) -> String:
  (a, +v) = p
  b = Array.set(String, a, 0, "new")
  l r = both(v) both(v)
  Pair.snd(Array<String>, String, Array.get(String, b, 0)) ++ l ++ r

def change(v: ReadOnly<String>) -> String:
  a = Array.set(String, ReadOnly.thaw(String, v), 0, "changed")
  Pair.snd(Array<String>, String, Array.get(String, a, 0))

def concurrent(+v: ReadOnly<String>) -> String:
  l r = change(v) both(v)
  l ++ r ++ both(v)

def left(v: ReadOnly<String>) -> String:
  match v:
    case RLeaf{s}: s
    case RNode{xs, ys}: left(xs)

# The atomic must update the very block we freeze. Reading a constant
# view uses the same index wrapping as reading the frozen owner.
def constant(r: Array<U32> & U32) -> String:
  (a, old) = r
  x = ReadOnly.get(U32, Array.freeze(U32, a), 3)
  y = ReadOnly.get(U32, RNode{RLeaf{2}, RLeaf{7}}, 3)
  U32.show(old) ++ "," ++ U32.show(x) ++ "," ++ U32.show(y)

def main() -> IO(Unit):
  a = Array.set(String, ["!" : String*2n], 0, String.repeat("x", 3n))
  do IO<Unit>:
    Unit <- IO.print(closure(Array.borrow(U32, U32 -> U32,
      [11 : U32*2n], v => i => ReadOnly.get(U32, v, i))))
    Unit <- IO.print(texts(Array.borrow(String, ReadOnly<String>, a, v => v)))
    Unit <- IO.print(left(RNode{RLeaf{"left"}, RLeaf{"right"}}))
    Unit <- IO.print(constant(Array.atomic.add(ANode{ALeaf{2}, ALeaf{5}}, 1, 2)))
    IO.print(concurrent(Array.freeze(String,
      ANode{ALeaf{String.repeat("y", 3n)}, ALeaf{"!"}})))

#|77,11
#|newxxx!xxx!
#|left
#|5,7,7
#|changedyyy!yyy!
