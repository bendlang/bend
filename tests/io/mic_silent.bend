# The JS lane's microphone opens at any valid rate and hears nothing.
# JS only: the C lane would open the machine's own microphone.
import Base

def MicTest.lane() -> IO(Unit):
  import "./mic_silent.js"

def heard(pair: Mic & List<&2, F32>) -> IO(Unit):
  (mic, samples) = pair
  do IO<Unit>:
    IO.print(Nat.show(List.length(&2, F32, samples)))
    Mic.close(mic)

def main() -> IO(Unit):
  do IO<Unit>:
    MicTest.lane()
    m : Mic <- IO.try(Mic, Mic.open(16000))
    pair : Mic & List<&2, F32> <- Mic.read(m)
    heard(pair)

#|0
