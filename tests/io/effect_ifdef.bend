# An effect imported from another module registers when its C file guards the
# registration with #ifdef CID_answer.
import Base
import ./effect_ifdef_lib.bend as L

def main() -> IO(Unit):
  do IO<Unit>:
    x : U32 <- L.answer()
    IO.print(U32.show(x))

#|42
