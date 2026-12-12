# Array.get hands back the array it was given, for every Data element type,
# index and tree the type allows (#1934). An array is affine in a proof too:
# rather than copy it, one induction proves both walks of Array.get, the size and
# the descent. Then a loop uses the law to prove each read's index in bounds.
import Base

# r hands back a, beside some y.
def Back(-T: Data, -U: Data, -a: Array<T>, -r: Array<T> & U) -> Type:
  &y: U -> {(a, y) == r : Array<T> & U}

# Array.size hands back a.
def Size(-T: Data, -a: Array<T>) -> Type:
  Back(T, U32, a, Array.size(T, a))

# Every descent of Array.get into a hands back a.
def Walk(-T: Data, -a: Array<T>) -> Type:
  @n: U32 -> @i: U32 -> @z: Bool -> Back(T, T, a, Array.get.go(T, a, n, i, z))

# To prove P(r) when r hands back a, prove P((a, y)) for every y.
def open(
  -T: Data, -U: Data, -a: Array<T>, -r: Array<T> & U, -P: Array<T> & U -> Type,
  p: Back(T, U, a, r), h: @y: U -> P((a, y))
) -> P(r):
  (y, e) = p
  %e : P(_)
  h(y)

def walk_node(
  -T: Data, -xs: Array<T>, -ys: Array<T>, fx: Walk(T, xs), fy: Walk(T, ys),
  +n: U32, +i: U32, z: Bool
) -> Back(T, T, ANode{xs, ys}, Array.get.go(T, ANode{xs, ys}, n, i, z)):
  match z:
    case True{}:
      +h = U32.shr(n)
      b = U32.is_lt(i, U32.shr(h))
      open(T, T, xs, Array.get.go(T, xs, h, i, b),
        r => Back(T, T, ANode{xs, ys}, Array.swap.lo(T, ys, r)), fx(h, i, b), y => (y, {==}))
    case False{}:
      +h = U32.shr(n)
      +j = U32.sub(i, h)
      b = U32.is_lt(j, U32.shr(h))
      open(T, T, ys, Array.get.go(T, ys, h, j, b),
        r => Back(T, T, ANode{xs, ys}, Array.swap.hi(T, xs, r)), fy(h, j, b), y => (y, {==}))

def node(
  -T: Data, -xs: Array<T>, -ys: Array<T>,
  px: Size(T, xs) & Walk(T, xs), py: Size(T, ys) & Walk(T, ys)
) -> Size(T, ANode{xs, ys}) & Walk(T, ANode{xs, ys}):
  (sx, fx) = px
  (_, fy) = py
  (open(T, U32, xs, Array.size(T, xs),
    r => Back(T, U32, ANode{xs, ys}, Array.size.node(T, ys, r)), sx, n => (U32.shl(n), {==})),
    n => i => z => walk_node(T, xs, ys, fx, fy, n, i, z))

# One induction for both facts, since it uses up a.
def both(-T: Data, a: Array<T>) -> Size(T, a) & Walk(T, a):
  match a:
    case ALeaf{+x}:
      ((1, {==}), n => i => z => (x, {==}))
    case ANode{xs, ys}:
      node(T, xs, ys, both(T, xs), both(T, ys))

# Array.get is the size walk, then one descent.
def get_back(-T: Data, -a: Array<T>, i: U32, p: Size(T, a) & Walk(T, a)) ->
  {Pair.fst(Array<T>, T, Array.get(T, a, i)) == a : Array<T>}:
  ((+n, e), f) = p
  +j = U32.and(i, U32.sub(n, 1))
  z = U32.is_lt(j, U32.shr(n))
  %e : {Pair.fst(Array<T>, T, Array.get.at(T, i, _)) == a : Array<T>}
  open(T, T, a, Array.get.go(T, a, n, j, z),
    r => {Pair.fst(Array<T>, T, r) == a : Array<T>}, f(n, j, z), y => {==})

law get_returns_array:
  for -T: Data
  for a: Array<T>
  for +i: U32
  {Pair.fst(Array<T>, T, Array.get(T, a, i)) == a : Array<T>}

def get_returns_array(T, a, i):
  get_back(T, a, i, both(T, a))

def cap(a: Array<U32>) -> U32:
  Pair.snd(Array<U32>, U32, Array.size(U32, a))

# Array.get, masking as ever, for a caller that proves its index in bounds.
def get_in(a: Array<U32>, +i: U32, -h: {U32.is_lt(i, cap(a)) == True{} : Bool}) ->
  Array<U32> & U32:
  Array.get(U32, a, i)

# A read keeps the capacity, since it hands back a.
def cap_get(a: Array<U32>, +i: U32, -n: U32, c: {n == cap(a) : U32}) ->
  {n == cap(Pair.fst(Array<U32>, U32, Array.get(U32, a, i))) : U32}:
  %Equal.sym(Array<U32>, Pair.fst(Array<U32>, U32, Array.get(U32, a, i)), a,
    get_returns_array(U32, a, i)) : {n == cap(_) : U32}
  c

# The test i < n is a bound on i in a.
def bound(-a: Array<U32>, -i: U32, -n: U32, c: {n == cap(a) : U32},
  h: {U32.is_lt(i, n) == True{} : Bool}) -> {U32.is_lt(i, cap(a)) == True{} : Bool}:
  %c : {U32.is_lt(i, _) == True{} : Bool}
  h

# Reads slots i, i + 1, .. below n, at most k of them, after the last read r, as
# decimal digits after acc, so the order shows. n is the capacity of r's array
# (c), and b is the test i < n (h).
def digits(
  k: Nat, +i: U32, +n: U32, acc: U32, b: Bool, r: Array<U32> & U32,
  -c: {n == cap(Pair.fst(Array<U32>, U32, r)) : U32}, -h: {U32.is_lt(i, n) == b : Bool}
) -> U32:
  match k b r:
    case 1n+p True{} Tuple{a, x}:
      +j = U32.inc(i)
      digits(p, j, n, U32.add(U32.mul(acc, 10), x), U32.is_lt(j, n),
        get_in(a, i, bound(a, i, n, c, h)), cap_get(a, i, n, c), {==})
    case _ _ Tuple{a, x}:
      U32.add(U32.mul(acc, 10), x)

def main() -> U32:
  digits(9n, 0, 4, 0, True{},
    (ANode{ANode{ALeaf{1}, ALeaf{2}}, ANode{ALeaf{3}, ALeaf{4}}}, 0), {==}, {==})

#|1234
