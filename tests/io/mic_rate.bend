# A rate outside 8000 to 192000 answers Fail(EINVAL) in every lane before
# any device is opened. Only Mic.open is reachable: its shared source must
# not register read or close.
import Base

law opened:
  for r: Result<&1, &1, U32 & String, Mic>
  IO(Unit)

def opened(r):
  match r:
    case Done{value}:
      IO.print("opened")
    case Fail{error}:
      (code, message) = error
      IO.print(U32.show(code))

def main() -> IO(Unit):
  do IO<Unit>:
    a : Result<&1, &1, U32 & String, Mic> <- Mic.open(0)
    opened(a)
    b : Result<&1, &1, U32 & String, Mic> <- Mic.open(7999)
    opened(b)
    c : Result<&1, &1, U32 & String, Mic> <- Mic.open(192001)
    opened(c)

#|22
#|22
#|22
