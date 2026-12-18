# Sums start from +0, not the accumulator. At 2^24 adding one rounds
# back down. A reassociated sum or a fused product changes the answer.
import Base

def expect(a: Array<F32>, same: Bool, got: U32, want: U32) -> IO(Array<F32>):
  match same:
    case True{}: IO.pure(Array<F32>, a)
    case False{}:
      IO.die(Array<F32>, 1, "got " ++ U32.show(got) ++ ", wanted " ++ U32.show(want))

def cell(r: Array<F32> & F32, want: F32) -> IO(Array<F32>):
  (a, x) = r
  +got = F32.bits(x)
  +bits = F32.bits(want)
  expect(a, U32.is_eq(got, bits), got, bits)

def check(r: Array<F32> & Array<F32> & Array<F32>, +first: F32, last: F32) -> IO(Unit):
  (a, (b, acc)) = r
  do IO<Unit>:
    a : Array<F32> <- cell(Array.get(F32, a, 1), 16777216.0)
    b : Array<F32> <- cell(Array.get(F32, b, 51), 3.0)
    acc : Array<F32> <- cell(Array.get(F32, acc, 0), first)
    acc : Array<F32> <- cell(Array.get(F32, acc, 7), first)
    acc : Array<F32> <- cell(Array.get(F32, acc, 8), last)
    acc : Array<F32> <- cell(Array.get(F32, acc, 9), 1.0)
    IO.print("row and stride")

def rows(k: U32, m: U32, first: F32, last: F32) -> IO(Unit):
  a = Array.set(F32, Array.new(F32, 3n, 2.0), 1, 16777216.0)
  a = Array.set(F32, a, 2, 1.0)
  a = Array.set(F32, a, 3, F32.neg(16777216.0))
  a = Array.set(F32, a, 4, 3.0)
  b = Array.set(F32, Array.new(F32, 6n, 1.0), 51, 3.0)
  check(Array.row_products(a, b, 1, k, m, 6, Array.new(F32, 4n, 1.0)), first, last)

def pair(r: Array<F32> & Array<F32> & Array<F32>, x: F32, y: F32) -> IO(Unit):
  (a, (b, acc)) = r
  do IO<Unit>:
    acc : Array<F32> <- cell(Array.get(F32, acc, 0), x)
    acc : Array<F32> <- cell(Array.get(F32, acc, 1), y)
    return Unit{}

def wrap() -> IO(Unit):
  a = Array.set(F32, Array.new(F32, 1n, 2.0), 1, 3.0)
  b = Array.set(F32, Array.new(F32, 1n, 4.0), 1, 5.0)
  pair(Array.row_products(a, b, 4294967295, 3, 3, 4294967295,
    Array.new(F32, 1n, 1.0)), 69.0, 39.0)

def fused() -> IO(Unit):
  a = Array.set(F32, Array.new(F32, 1n, F32.neg(1.0)), 1, 1.0000001192092896)
  b = Array.set(F32, Array.new(F32, 1n, 1.0), 1, 0.9999998807907104)
  pair(Array.row_products(a, b, 0, 2, 1, 2, Array.new(F32, 1n, 0.0)), 0.0, 0.0)

def empty(k: U32, m: U32, x: F32) -> IO(Unit):
  pair(Array.row_products(ALeaf{1.0}, ALeaf{1.0}, 0, k, m, 1,
    Array.new(F32, 1n, F32.neg(0.0))), x, F32.neg(0.0))

def main() -> IO(Unit):
  do IO<Unit>:
    rows(1, 9, 16777216.0, 16777216.0)
    rows(2, 9, 16777216.0, 16777216.0)
    rows(3, 9, 1.0, 1.0)
    rows(4, 9, 4.0, 10.0)
    rows(4, 8, 4.0, 1.0)
    wrap()
    fused()
    empty(0, 1, 0.0)
    u : Unit <- empty(1, 0, F32.neg(0.0))
    IO.print("wrap, rounding and empty ranges")

#|row and stride
#|row and stride
#|row and stride
#|row and stride
#|row and stride
#|wrap, rounding and empty ranges
