# a goal whose normal form does not exist still prints: two unfolds to
# itself (the placeholder parallel provers write for a lemma proved in
# another file), and the goal's rewrite needs it in weak head normal
# form. the page stops unfolding at its budget and shows the rewrite as
# it stands, where the checker never came back (#1231)
import Base

law two:
  {Nat.add(1n,1n) == 2n : Nat}

@unsafe def two(): two

def moved(P: Nat -> Type, x: P(Nat.add(1n,1n))) -> P(2n):
  %two : P(_)
  x

def goal(P: Nat -> Type, x: P(Nat.add(1n,1n)), y: P(2n)) -> {moved(P,x) == y : P(2n)}:
  ?todo

#|SOME PROOFS FAIL
#|Error:
#|- expected : {(%two : P(_); x) == y : P(2n)}
#|- observed : ?todo
#|Context:
#|- P : @_:Nat -> Type
#|- x : P(2n)
#|- y : P(2n)
#|Location: goal
#|17 | def goal(P: Nat -> Type, x: P(Nat.add(1n,1n)), y: P(2n)) -> {moved(P,x) == y : P(2n)}:
#|18>|   ?todo
#|   |   ^^^^^
#|19 | 
#|exit 1
