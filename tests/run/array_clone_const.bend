# Array.clone of a constant array: the clone template uses its argument
# twice, so the argument must be built once
import Base

def val(r: Array<U32> & U32) -> U32:
  (a, +v) = r
  v

def sum2(r: Array<U32> & Array<U32>) -> U32:
  (a, b) = r
  (val(Array.get(U32, a, 1)) + val(Array.get(U32, b, 0)) : U32)

def main() -> IO(Unit):
  IO.print(U32.show(sum2(Array.clone(U32, ANode{ALeaf{1000000000}, ALeaf{7}}))))

#|1000000007
