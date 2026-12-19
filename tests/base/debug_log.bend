# Debug.log(A, text, x) is x, and says text on the error stream as it is
# reached: a line a call, in the program's order, before what is printed
# next. The lanes agree: a constant is not folded away, the same call twice
# says two lines, and a value of any type goes through untouched. A result
# nobody uses says nothing: it is dead code.
import Base

type Point is Data:
  Point{x: F32, y: F32}

# LAW: Debug.log is its value, whatever the text.
law the_value_is_kept:
  for t: String
  for n: U32
  {Debug.log(U32, t, n) == n : U32}

def the_value_is_kept(t, n):
  {==}

def five() -> U32:
  Debug.log(U32, "five", 5)

def both(+x: U32) -> U32:
  (Debug.log(U32, "left", x) + Debug.log(U32, "right", x) : U32)

def unused(+x: U32) -> U32:
  y : U32 = Debug.log(U32, "unused", x)
  x

def half(+x: F32) -> F32:
  Debug.log(F32, "half of " ++ F32.show(x), (x / 2.0 : F32))

def flag(b: Bool) -> Bool:
  Debug.log(Bool, "a flag", b)

def nat(n: Nat) -> Nat:
  Debug.log(Nat, "a nat", n)

def pair(p: U32 & U32) -> U32 & U32:
  Debug.log(U32 & U32, "a pair", p)

def sum(p: U32 & U32) -> U32:
  (a, b) = p
  (a + b : U32)

def point(p: Point) -> Point:
  Debug.log(Point, "a point", p)

def px(p: Point) -> F32:
  Point{x, _} = p
  x

# the text is the value too: said, then given back
def twice(+t: String) -> String:
  Debug.log(String, t, t)

def step(f: U32 -> U32) -> U32 -> U32:
  Debug.log(U32 -> U32, "a function", f)

def inc(x: U32) -> U32:
  (x + 1 : U32)

def count(n: Nat) -> U32:
  match n:
    case 0n:
      0
    case 1n+p:
      (1 + Debug.log(U32, "step", count(p)) : U32)

def main() -> IO(Unit):
  do IO<Unit>:
    IO.print(U32.show(five()))
    IO.print(U32.show(both(2)))
    IO.print(U32.show(unused(7)))
    IO.print(F32.show(half(9.0)))
    IO.print(Bool.show(flag(True{})))
    IO.print(Nat.show(nat(12n)))
    IO.print(U32.show(sum(pair((3, 4)))))
    IO.print(F32.show(px(point(Point{1.5, 2.5}))))
    IO.print(twice("again"))
    IO.print(U32.show(step(inc)(41)))
    IO.print(U32.show(count(3n)))

#|five
#|5
#|left
#|right
#|4
#|7
#|half of 9
#|4.5
#|a flag
#|True
#|a nat
#|12
#|a pair
#|7
#|a point
#|1.5
#|again
#|again
#|a function
#|42
#|step
#|step
#|step
#|3
