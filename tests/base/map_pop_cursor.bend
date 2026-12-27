import Base

def value(r: Map<&2, U32> & U32) -> U32:
  (m, v) = r
  v

def result(r: Map<&2, U32> & Maybe<&2, U32>, other: String) -> String:
  (m, v) = r
  +left = m
  U32.show(Maybe.default(&2, U32, v, 99)) ++ "/" ++
    U32.show(value(Map.get(U32, 0, left, other))) ++ "/" ++ Nat.show(Map.size(&2, U32, left))

def sample(+prefix: String) -> Map<&2, U32>:
  m0 = Map.new(&2, U32)
  m1 = Map.set(&2, U32, m0, prefix ++ "a", 1)
  m2 = Map.set(&2, U32, m1, prefix ++ "ab", 2)
  m3 = Map.set(&2, U32, m2, prefix ++ "b", 3)
  m4 = Map.set(&2, U32, m3, prefix ++ "ba", 4)
  Map.set(&2, U32, m4, prefix ++ "c", 5)

def main() -> IO(Unit):
  +p = String.repeat("x\u{1f600}", 64n)
  +m = sample(p)
  # After the end of "a" at position 33, a raw node tests its first character.
  raw = {MNode{33n, MNode{0n, MLeaf{"", 1}, MLeaf{"a", 7}}, MLeaf{"ab", 2}} : Map<&2, U32>}
  do IO<Unit>:
    IO.print(result(Map.pop(&2, U32, m, p ++ "ab"), p ++ "a"))
    IO.print(result(Map.pop(&2, U32, m, p ++ "ba"), p ++ "b"))
    IO.print(result(Map.pop(&2, U32, m, p ++ "bax"), p ++ "ba"))
    IO.print(result(Map.pop(&2, U32, m, ""), p ++ "ab"))
    IO.print(result(Map.pop(&2, U32, raw, "a"), ""))
    IO.print(result(Map.pop(&2, U32, Map.del(&2, U32, m, p ++ "c"), p ++ "c"), p ++ "b"))

#|2/1/4
#|4/3/4
#|99/4/5
#|99/2/5
#|7/1/2
#|99/3/4
