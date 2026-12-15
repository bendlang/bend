# The Linux microphone pump against an injected ALSA capture (ALSA's null
# device underneath, so no microphone): 1000 samples with an overrun after
# the first 200. The pump must start the recovered stream again, and
# Mic.read must hear every sample once, in order. Other systems run no case.
import Base

def MicTest.cases() -> IO(U32):
  import "./mic_linux_restart.c"
  import "./mic_linux_restart.js"

def MicTest.wait() -> IO(Unit):
  import "./mic_linux_restart.c"
  import "./mic_linux_restart.js"

def MicTest.check(samples: List<&2, F32>) -> IO(Unit):
  import "./mic_linux_restart.c"
  import "./mic_linux_restart.js"

def heard(pair: Mic & List<&2, F32>) -> IO(Unit):
  (mic, samples) = pair
  do IO<Unit>:
    Unit <- MicTest.check(samples)
    Mic.close(mic)

def cases(n: Nat) -> IO(Unit):
  match n:
    case 0n:
      IO.print("mic")
    case 1n+p:
      do IO<Unit>:
        m : Mic <- IO.try(Mic, Mic.open(16000))
        Unit <- MicTest.wait()
        pair : Mic & List<&2, F32> <- Mic.read(m)
        Unit <- heard(pair)
        cases(p)

def main() -> IO(Unit):
  do IO<Unit>:
    n : U32 <- MicTest.cases()
    cases(U32.to_nat(n))

#|mic
