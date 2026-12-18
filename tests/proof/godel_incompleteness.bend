# Gödel's first incompleteness theorem, in Turing's self-referential form.
#
# The bounded halting oracle answers Stops or Loops for one program, the
# diagonal. The diagonal is the program that searches for a proof that the
# oracle says it loops, and halts only if it finds that proof. A proof is
# sound, and the oracle is sound: Stops means the program halted, Loops
# means it did not.
#
# Those hypotheses cannot hold together if the oracle says Stops. So the
# oracle says Loops: the infinite loop does not halt. And there is no
# proof of that fact. The sentence is true, and this system does not
# prove it.
import Base

type Verdict is Data:
  Stops{}
  Loops{}

def StopAt(v: Verdict) -> Type:
  match v:
    case Stops{}:
      Unit
    case Loops{}:
      Empty

def stops_ne_loops(e: {Stops{} == Loops{} : Verdict}) -> Empty:
  %e : StopAt(_)
  Unit{}

def LoopAt(v: Verdict) -> Type:
  match v:
    case Loops{}:
      Unit
    case Stops{}:
      Empty

def loops_ne_stops(e: {Loops{} == Stops{} : Verdict}) -> Empty:
  %e : LoopAt(_)
  Unit{}

def any(-A: Type, e: Empty) -> A:
  match e:

# H is "the diagonal halted". P is "there is a proof that the oracle says
# it loops". finds and only are the self-reference: it halts exactly when
# that proof exists. proves_loop is soundness of a proof. stop_means and
# loop_means are soundness of the bounded oracle.
law incompleteness:
  for -H: Type
  for -P: Type
  for v: Verdict
  for stop_means: {v == Stops{} : Verdict} -> H
  for loop_means: {v == Loops{} : Verdict} -> H -> Empty
  for finds: P -> H
  for only: H -> P
  for proves_loop: P -> {v == Loops{} : Verdict}
  {v == Loops{} : Verdict} & (P -> Empty)

def incompleteness(H, P, v, stop_means, loop_means, finds, only, proves_loop):
  match v:
    case Stops{}:
      any({v == Loops{} : Verdict} & (P -> Empty), stops_ne_loops(proves_loop(only(stop_means({==})))))
    case Loops{}:
      ({==}, p => loop_means({==})(finds(p)))

# The consistent case of the same argument: the oracle already says the
# loop does not halt, halting evidence is empty, and so is the stock of
# proofs. The self-referential maps are the empty ones.
def never(-A: Type, e: Empty) -> A:
  match e:

law diagonal:
  {Loops{} == Loops{} : Verdict} & (Empty -> Empty)

def diagonal():
  incompleteness(Empty, Empty, Loops{}, e => never(Empty, loops_ne_stops(e)), e => h => h, never(Empty), never(Empty), e => never({Loops{} == Loops{} : Verdict}, e))

def report(w: {Loops{} == Loops{} : Verdict} & (Empty -> Empty)) -> IO(Unit):
  (seen, unprovable) = w
  IO.print("loops, and unprovable")

law main:
  IO(Unit)

def main():
  report(diagonal())

#|loops, and unprovable
