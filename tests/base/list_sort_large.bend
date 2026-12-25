# List.sort on 32,768 descending items must not overflow the stack (#2246)
import Base

def check(xs: List<&2, Nat>, +i: Nat, ok: Bool) -> String:
  match xs:
    case Nil{}:
      Bool.show(ok) ++ "/" ++ Nat.show(i)
    case x <> t:
      check(t, 1n+i, Bool.and(ok, Nat.is_eq(x, i)))

def main() -> IO(Unit):
  xs = List.reverse(&2, Nat, List.range(32768n))
  IO.print(check(List.sort(~Nat, ~Nat.is_le, xs), 0n, True{}))

#|True/32768
