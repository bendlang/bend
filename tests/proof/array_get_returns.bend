# Array.get hands back the array it was given, for every Data element type,
# tree and index (#1934). An array is affine in a proof too, so both walks of
# Array.get, the size and the descent, are proved in one induction over it.
import Base

# Claims
# ------

# The size walk returns a, beside some size n.
def Size(-T: Data, -a: Array<T>) -> Type:
  &n: U32 -> {(a, n) == Array.size(T, a) : Array<T> & U32}

# One descent returns a, beside some element y.
def Go(-T: Data, -a: Array<T>, -n: U32, -i: U32, -z: Bool) -> Type:
  &y: T -> {(a, y) == Array.get.go(T, a, n, i, z) : Array<T> & T}

# Every descent into a returns a.
def Walk(-T: Data, -a: Array<T>) -> Type:
  @+n: U32 -> @+i: U32 -> @z: Bool -> Go(T, a, n, i, z)

# Node
# ----

def size_node(-T: Data, -xs: Array<T>, -ys: Array<T>, s: Size(T, xs)) ->
  Size(T, ANode{xs, ys}):
  (+n, e) = s
  (U32.shl(n), (
    %e : {(ANode{xs, ys}, U32.shl(n)) == Array.size.node(T, ys, _) : Array<T> & U32}
    {==}))

def go_lo(
  -T: Data, -xs: Array<T>, -ys: Array<T>, -n: U32, -i: U32,
  g: Go(T, xs, U32.shr(n), i, U32.is_lt(i, U32.shr(U32.shr(n))))
) -> Go(T, ANode{xs, ys}, n, i, True{}):
  (+y, e) = g
  (y, (
    %e : {(ANode{xs, ys}, y) == Array.swap.lo(T, ys, _) : Array<T> & T}
    {==}))

def go_hi(
  -T: Data, -xs: Array<T>, -ys: Array<T>, -n: U32, -i: U32,
  g: Go(T, ys, U32.shr(n), U32.sub(i, U32.shr(n)),
    U32.is_lt(U32.sub(i, U32.shr(n)), U32.shr(U32.shr(n))))
) -> Go(T, ANode{xs, ys}, n, i, False{}):
  (+y, e) = g
  (y, (
    %e : {(ANode{xs, ys}, y) == Array.swap.hi(T, xs, _) : Array<T> & T}
    {==}))

def walk_node(
  -T: Data, -xs: Array<T>, -ys: Array<T>, z: Bool, +n: U32, +i: U32,
  fx: Walk(T, xs), fy: Walk(T, ys)
) -> Go(T, ANode{xs, ys}, n, i, z):
  match z:
    case True{}:
      +h = U32.shr(n)
      go_lo(T, xs, ys, n, i, fx(h, i, U32.is_lt(i, U32.shr(h))))
    case False{}:
      +h = U32.shr(n)
      +j = U32.sub(i, h)
      go_hi(T, xs, ys, n, i, fy(h, j, U32.is_lt(j, U32.shr(h))))

def node(
  -T: Data, -xs: Array<T>, -ys: Array<T>,
  px: Size(T, xs) & Walk(T, xs), py: Size(T, ys) & Walk(T, ys)
) -> Size(T, ANode{xs, ys}) & Walk(T, ANode{xs, ys}):
  (sx, fx) = px
  (sy, fy) = py
  (size_node(T, xs, ys, sx), (+n => +i => z => walk_node(T, xs, ys, z, n, i, fx, fy)))

# Array
# -----

def both(-T: Data, a: Array<T>) -> Size(T, a) & Walk(T, a):
  match a:
    case ALeaf{+x}:
      ((1, {==}), (+n => +i => z => (x, {==})))
    case ANode{xs, ys}:
      node(T, xs, ys, both(T, xs), both(T, ys))

def close_go(
  -T: Data, -a: Array<T>, -i: U32, -n: U32,
  es: {(a, n) == Array.size(T, a) : Array<T> & U32},
  g: Go(T, a, n, U32.and(i, U32.sub(n, 1)),
    U32.is_lt(U32.and(i, U32.sub(n, 1)), U32.shr(n)))
) -> {Pair.fst(Array<T>, T, Array.get(T, a, i)) == a : Array<T>}:
  (y, e) = g
  %es : {Pair.fst(Array<T>, T, Array.get.at(T, i, _)) == a : Array<T>}
  %e : {Pair.fst(Array<T>, T, _) == a : Array<T>}
  {==}

def close(-T: Data, -a: Array<T>, +i: U32, p: Size(T, a) & Walk(T, a)) ->
  {Pair.fst(Array<T>, T, Array.get(T, a, i)) == a : Array<T>}:
  (s, f) = p
  (+n, es) = s
  +j = U32.and(i, U32.sub(n, 1))
  close_go(T, a, i, n, es, f(n, j, U32.is_lt(j, U32.shr(n))))

law get_returns_array:
  for -T: Data
  for a: Array<T>
  for +i: U32
  {Pair.fst(Array<T>, T, Array.get(T, a, i)) == a : Array<T>}

def get_returns_array(T, a, i):
  close(T, a, i, both(T, a))

# Reading slot 2 of a 4-slot array hands back that array.
law main:
  {Pair.fst(Array<U32>, U32, Array.get(U32, [7 : U32*4n], 2)) == [7 : U32*4n] : Array<U32>}

def main():
  get_returns_array(U32, [7 : U32*4n], 2)

#|{==}
