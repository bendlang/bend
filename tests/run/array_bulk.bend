import Base

# 01 02 03 04 | FF 80 02 00 in byte order.
def words() -> Array<U32>:
  Array.set(U32, [67305985 : U32*2n], 1, 164095)

# The top bit is byte 3, not byte 0. Build these words as leaves so
# comparison against an initialized block checks both storage paths.
def high() -> Array<U32>:
  ANode{ALeaf{2147483648}, ALeaf{4294967295}}

def index(r: Array<U32> & U32) -> U32:
  (a, i) = r
  i

def equal(r: Array<U32> & Array<U32> & Bool) -> Bool:
  (a, b, ok) = r
  ok

law first:
  {index(Array.find_byte(words(), 0, 8, 2)) == 1 : U32}

def first():
  {==}

law mismatch:
  {equal(Array.eq_range(words(), [67305985 : U32*2n], 0, 2)) == False{} : Bool}

def mismatch():
  {==}

def find(i: U32, to: U32, b: U32) -> U32:
  index(Array.find_byte(words(), i, to, b))

def compare(i: U32, n: U32) -> Bool:
  equal(Array.eq_range(words(), ANode{ALeaf{0}, ALeaf{164095}}, i, n))

def main() -> List<U32> & List<Bool> & (Array<U32> & U32) & Array<U32> & Array<U32> & Bool:
  ([find(0, 8, 1), find(0, 8, 2), find(2, 8, 2), find(3, 5, 255), find(5, 6, 128),
    find(1, 6, 0), find(2, 6, 2), find(6, 6, 2), find(6, 3, 2),
    find(7, 15, 0), find(8, 15, 1), find(0, 8, 257), find(4294967295, 9, 1),
    index(Array.find_byte(high(), 0, 8, 128)), index(Array.find_byte(high(), 3, 8, 255))],
   [compare(1, 1), compare(0, 2), compare(1, 2), compare(2, 1),
    compare(4294967295, 0), compare(4294967295, 2), compare(1, 4294967295),
    equal(Array.eq_range(words(), ALeaf{67305985}, 0, 2)),
    equal(Array.eq_range(words(), words(), 0, 2)),
    equal(Array.eq_range(high(), Array.set(U32, [4294967295 : U32*2n], 0, 2147483648), 0, 2))],
   Array.find_byte(words(), 4, 4294967295, 1),
   Array.eq_range(words(), [67305985 : U32*2n], 0, 2))

#|([0, 1, 6, 4, 5, 6, 6, 6, 3, 7, 15, 8, 9, 3, 4], [True{}, False{}, False{}, False{}, True{}, False{}, False{}, False{}, True{}, True{}], ([67305985, 164095], 4294967295), [67305985, 164095], [67305985, 67305985], False{})
