# --verdict must refute the False arms even if the body uses h.
# At True the kernel must still check an ordinary instance (#1544).
import Base

law only_true:
  for ~b: Bool
  for ~h: {b == True{} : Bool}
  Nat

def only_true(b, h):
  1n

def witness(~b: Bool, ~h: {b == True{} : Bool}, ~q: Quant) -> {b == True{} : Bool}:
  h

# No finite column precedes h. The first constructor agrees, so the
# separating predicate has to inspect the predecessor.
def impossible(~h: {1n == 2n : Nat}) -> {1n == 2n : Nat}:
  h

def reachable() -> {True{} == True{} : Bool}:
  witness(~True{}, ~{==}, ~&2)

# Both arms are reachable: in particular, False == False has a model.
def either(~b: Bool, ~h: {b == b : Bool}) -> {b == b : Bool}:
  h

#|ALL PROOFS CHECK
#|Use --verdict for mathematical validity.
