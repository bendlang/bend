# a constructor that misses a field is printed as the observed term,
# normal form and all, so the same tree stood between the mistake and
# its error: 540 MB at these 20 levels, and at a few more the checker
# grew past any memory cap without reporting the field count. the page
# stops at its budget like every other
import Base

type T is Data:
  L{}
  N{l: T, r: T}

def grow(n: Nat, +t: T) -> T:
  match n:
    case 0n:
      t
    case 1n+p:
      grow(p, N{t, t})

def f(+t: T) -> T:
  N{grow(20n, t)}

#|SOME PROOFS FAIL
#|Error:
#|- expected : N with 2 fields
#|- observed : N{N{N{N{N{N{N{N{N{N{N{N{N{N{N{N{N{N{N{N{N{t, t}, N{t, t}}, N{N{t, t}, N{t, t}}}, N{N{N{t, t}, N{t, t}}, N{N{t, t}, N{t, t}}}}, N{N{N{N{t, t}, N{t, t}}, N{N{t, t}, N{t, t}}}, N{N{N{t, t}, N{t, t}}, N{N{t, t}, N{t, t}}}}}, N{N{N{N{N{t, t}, N{t, t}}, N{N{t, t}, N{t, t}}}, N{N{N{t, t}, N{t, t}}, N{N{t, t}, N{t, t}}}}, N{N{N{N{t, t}, N{t, t}}, N{N{t, t}, N{t, t}}}, N{N{N{t, t}, N{t, t}}, N{N{t, t}, N{t, t}}}}}}, N{N{N{N{N{N{t, t}, N{t, t}}, N{N{t, t}, N{t, t}}}, N{N{N{t, t}, N{t, t}}, N{N{t, t}, N{t, t}}}}, N{N{N{N{t, t}, N{t, t}}, N{N{t, t}, N{t, t}}}, N{N{N{t, t}, N{t, t}}, N{N{t, t}, N{t, t}}}}}, N{N{N{N{N{t, t}, N{t, t}}, N{N{t, t}, N{t, t}}}, N{N{N{t, t}, N{t, t}}, N{N{t, t}, N{t, t}}}}, N{N{N{N{t, t}, N{t, t}}, N{N{t, t}, N{t, t}}}, N{N{N{t, t}, N{t, t}}, N{N{t, t}, N{t, t}}}}}}}, N{N{N{N{N{N{N{t, t}, N{t, t}}, N{N{t, t}, N{t, t}}}, N{N{N{t, t}, N{t, t}}, N{N{t, t}, N{t, t}}}}, N{N{N{N{t, t}, N{t, t}}, N{N{t, t}, N{t, t}}}, N{N{N{t, t}, N{t, t}}, N{N{t, t}, N{t, t}}}}}, N{N{N{N{N{t, t}, N{t, t}}, N{N{t, t}, ...
#|Context:
#|- t : T
#|Location: f
#|19 | def f(+t: T) -> T:
#|20>|   N{grow(20n, t)}
#|   |   ^^^^^^^^^^^^^^^
#|21 | 
#|exit 1
