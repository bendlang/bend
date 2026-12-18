# a page prints a term's normal form, and that form can be exponentially
# larger than the term: grow(20n, t) is a tree of 2^20 leaves. the page
# stops at its budget and keeps the form's first 1024 characters, where
# it built all of it first: 550 MB and a 6 MB page at these 20 levels,
# 4x that for every 2 more, until an unannotated let took down the
# machine (#1041)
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
  b = N{grow(20n, t), L{}}
  b

#|SOME PROOFS FAIL
#|Error:
#|- expected : an annotated term (cannot infer)
#|- observed : N{N{N{N{N{N{N{N{N{N{N{N{N{N{N{N{N{N{N{N{N{t, t}, N{t, t}}, N{N{t, t}, N{t, t}}}, N{N{N{t, t}, N{t, t}}, N{N{t, t}, N{t, t}}}}, N{N{N{N{t, t}, N{t, t}}, N{N{t, t}, N{t, t}}}, N{N{N{t, t}, N{t, t}}, N{N{t, t}, N{t, t}}}}}, N{N{N{N{N{t, t}, N{t, t}}, N{N{t, t}, N{t, t}}}, N{N{N{t, t}, N{t, t}}, N{N{t, t}, N{t, t}}}}, N{N{N{N{t, t}, N{t, t}}, N{N{t, t}, N{t, t}}}, N{N{N{t, t}, N{t, t}}, N{N{t, t}, N{t, t}}}}}}, N{N{N{N{N{N{t, t}, N{t, t}}, N{N{t, t}, N{t, t}}}, N{N{N{t, t}, N{t, t}}, N{N{t, t}, N{t, t}}}}, N{N{N{N{t, t}, N{t, t}}, N{N{t, t}, N{t, t}}}, N{N{N{t, t}, N{t, t}}, N{N{t, t}, N{t, t}}}}}, N{N{N{N{N{t, t}, N{t, t}}, N{N{t, t}, N{t, t}}}, N{N{N{t, t}, N{t, t}}, N{N{t, t}, N{t, t}}}}, N{N{N{N{t, t}, N{t, t}}, N{N{t, t}, N{t, t}}}, N{N{N{t, t}, N{t, t}}, N{N{t, t}, N{t, t}}}}}}}, N{N{N{N{N{N{N{t, t}, N{t, t}}, N{N{t, t}, N{t, t}}}, N{N{N{t, t}, N{t, t}}, N{N{t, t}, N{t, t}}}}, N{N{N{N{t, t}, N{t, t}}, N{N{t, t}, N{t, t}}}, N{N{N{t, t}, N{t, t}}, N{N{t, t}, N{t, t}}}}}, N{N{N{N{N{t, t}, N{t, t}}, N{N{t, t}, ...
#|Context:
#|- t : T
#|Location: f
#|20 | def f(+t: T) -> T:
#|21>|   b = N{grow(20n, t), L{}}
#|   |       ^^^^^^^^^^^^^^^^^^^^
#|22 |   b
#|exit 1
