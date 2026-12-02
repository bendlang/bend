import Base
import ./effect_include_lib.bend as Local

def main() -> IO(Unit):
  do IO<Unit>:
    n : U32 <- Local.answer()
    IO.print(U32.show(n))

#|42
