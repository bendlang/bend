# Array.get hands back the array it was given, for every Data element type,
# tree and index (#1934). An array is affine in a proof too, so both walks of
# Array.get, the size and the descent, are proved in one induction over it.
import Base

# r hands back a, beside some y.
def Back(-T: Data, -U: Data, -a: Array<T>, -r: Array<T> & U) -> Type:
  &y: U -> {(a, y) == r : Array<T> & U}

# Array.size hands back a.
def Size(-T: Data, -a: Array<T>) -> Type:
  Back(T, U32, a, Array.size(T, a))

# Every descent of Array.get into a hands back a.
def Walk(-T: Data, -a: Array<T>) -> Type:
  @+n: U32 -> @+i: U32 -> @z: Bool -> Back(T, T, a, Array.get.go(T, a, n, i, z))

# If a half comes back, so does the node rebuilt around it.
def size_node(-T: Data, -xs: Array<T>, -ys: Array<T>, s: Size(T, xs)) ->
  Size(T, ANode{xs, ys}):
  (+n, e) = s
  (U32.shl(n), (
    %e : {(ANode{xs, ys}, U32.shl(n)) == Array.size.node(T, ys, _) : Array<T> & U32}
    {==}))

def lo_node(-T: Data, -xs: Array<T>, -ys: Array<T>, -r: Array<T> & T, p: Back(T, T, xs, r)) ->
  Back(T, T, ANode{xs, ys}, Array.swap.lo(T, ys, r)):
  (+y, e) = p
  (y, (
    %e : {(ANode{xs, ys}, y) == Array.swap.lo(T, ys, _) : Array<T> & T}
    {==}))

def hi_node(-T: Data, -xs: Array<T>, -ys: Array<T>, -r: Array<T> & T, p: Back(T, T, ys, r)) ->
  Back(T, T, ANode{xs, ys}, Array.swap.hi(T, xs, r)):
  (+y, e) = p
  (y, (
    %e : {(ANode{xs, ys}, y) == Array.swap.hi(T, xs, _) : Array<T> & T}
    {==}))

def walk_node(
  -T: Data, -xs: Array<T>, -ys: Array<T>, fx: Walk(T, xs), fy: Walk(T, ys),
  +n: U32, +i: U32, z: Bool
) -> Back(T, T, ANode{xs, ys}, Array.get.go(T, ANode{xs, ys}, n, i, z)):
  match z:
    case True{}:
      +h = U32.shr(n)
      +b = U32.is_lt(i, U32.shr(h))
      lo_node(T, xs, ys, Array.get.go(T, xs, h, i, b), fx(h, i, b))
    case False{}:
      +h = U32.shr(n)
      +j = U32.sub(i, h)
      +b = U32.is_lt(j, U32.shr(h))
      hi_node(T, xs, ys, Array.get.go(T, ys, h, j, b), fy(h, j, b))

def node(
  -T: Data, -xs: Array<T>, -ys: Array<T>,
  px: Size(T, xs) & Walk(T, xs), py: Size(T, ys) & Walk(T, ys)
) -> Size(T, ANode{xs, ys}) & Walk(T, ANode{xs, ys}):
  (sx, fx) = px
  (sy, fy) = py
  (size_node(T, xs, ys, sx), +n => +i => z => walk_node(T, xs, ys, fx, fy, n, i, z))

# One induction for both facts, since it uses up a.
def both(-T: Data, a: Array<T>) -> Size(T, a) & Walk(T, a):
  match a:
    case ALeaf{+x}:
      ((1, {==}), +n => +i => z => (x, {==}))
    case ANode{xs, ys}:
      node(T, xs, ys, both(T, xs), both(T, ys))

# From the two facts to Array.get itself.
def fst_back(-T: Data, -a: Array<T>, -r: Array<T> & T, p: Back(T, T, a, r)) ->
  {Pair.fst(Array<T>, T, r) == a : Array<T>}:
  (y, e) = p
  %e : {Pair.fst(Array<T>, T, _) == a : Array<T>}
  {==}

def get_back(-T: Data, -a: Array<T>, +i: U32, p: Size(T, a) & Walk(T, a)) ->
  {Pair.fst(Array<T>, T, Array.get(T, a, i)) == a : Array<T>}:
  ((+n, e), f) = p
  +j = U32.and(i, U32.sub(n, 1))
  +z = U32.is_lt(j, U32.shr(n))
  %e : {Pair.fst(Array<T>, T, Array.get.at(T, i, _)) == a : Array<T>}
  fst_back(T, a, Array.get.go(T, a, n, j, z), f(n, j, z))

law get_returns_array:
  for -T: Data
  for a: Array<T>
  for +i: U32
  {Pair.fst(Array<T>, T, Array.get(T, a, i)) == a : Array<T>}

def get_returns_array(T, a, i):
  get_back(T, a, i, both(T, a))

# Reading slot 2 of a 4-slot array hands back that array.
law main:
  {Pair.fst(Array<U32>, U32, Array.get(U32, [7 : U32*4n], 2)) == [7 : U32*4n] : Array<U32>}

def main():
  get_returns_array(U32, [7 : U32*4n], 2)

#|{==}
