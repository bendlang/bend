# The fork is already runnable when main evaluates. It sends first, even if
# main's result is ready immediately. Both evaluations own an array and
# capture the same computed string; the loop also runs a parallel call.
import Base

type Report is Type:
  Report{label: String, cells: Array<U32>}

def fold(+depth: Nat, +seed: U32) -> U32:
  match depth:
    case 0n:
      seed
    case 1n+p:
      a b = fold(p, seed) fold(p, (seed + 1 : U32))
      (a + b : U32)

def job(label: String, +seed: U32) -> IO(Report):
  cells = [seed : U32*8n]
  IO.eval(Report, u =>
    cells[3] <- fold(6n, (seed + u : U32))
    Report{label ++ U32.show(seed), cells})

def peer(c: Chan(U32), label: String) -> IO(Report):
  do IO<Report>:
    Result<&1, &1, U32, Unit> <- Chan.send(U32, c, 11)
    job(label, fold(2n, 1))

def show(r: Report) -> String:
  match r:
    case Report{label, cells}:
      label ++ ": " ++ U32.show(Pair.snd(Array<U32>, U32, cells[3]))

def main() -> IO(Unit):
  do IO<Unit>:
    +label : String <- IO.eval(String, u => "job " ++ U32.show(u))
    +c : Chan(U32) <- Chan.new(U32, 2)
    other : Chan(Report) <- IO.fork(Report, peer(c, label))
    first : Report <- job(label, 2)
    Result<&1, &1, U32, Unit> <- Chan.send(U32, c, 22)
    sent : U32 <- IO.join(U32, c)
    IO.sleep(0)
    second : Report <- IO.join(Report, other)
    IO.print(U32.show(sent))
    IO.print(show(first))
    IO.print(show(second))

#|11
#|job 02: 320
#|job 08: 704
