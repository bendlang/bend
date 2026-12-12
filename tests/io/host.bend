# Build the emitted C with tests/io/host.c as BEND_HOST, too. Each call
# parks the only computation, so both answers have to wake the loop.
import Base

def Flood.tick(n: U32) -> IO(U32):
  import "./help_flood.c"
  import "./help_flood.js"

def main() -> IO(Unit):
  do IO<Unit>:
    x : U32 <- Flood.tick(6)
    y : U32 <- Flood.tick((x * 7 : U32))
    IO.print("Hello, " ++ U32.show(y) ++ "!")

#|Hello, 42!
