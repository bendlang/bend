#   bend demos/proof_cli/PROOF.bend --verdict
#   bend demos/proof_cli/main.bend -o pkg
#   ./pkg --help
#   ./pkg --frob 2>err
import Base
import ./command.bend as Cli

def terminals() -> IO(Bool & Bool):
  import "./terminal.c"
  import "./web/main.js"

def flags(pair: Bool & Bool, k: Bool -> Bool -> IO(Unit)) -> IO(Unit):
  (out, err) = pair
  k(out, err)

def variable(r: Result<&1, &1, U32 & String, String>) -> Maybe<&2, String>:
  match r:
    case Done{s}: Some{s}
    case Fail{_}: None{}

def run(s: Cli.Script) -> IO(Unit):
  match s:
    case Cli.End{}: IO.pure(Unit, Unit{})
    case Cli.Write{t, next}: IO.bind(Unit, Unit, IO.write(t), u => run(next))
    case Cli.Print{t, next}: IO.bind(Unit, Unit, IO.print(t), u => run(next))
    case Cli.PrintErr{t, next}: IO.bind(Unit, Unit, IO.print_err(t), u => run(next))
    case Cli.Stop{code, next}: IO.bind(Unit, Unit, IO.exit(code), u => run(next))
    case Cli.Die{code, t, next}: IO.bind(Unit, Unit, IO.die(Unit, code, t), u => run(next))

def main() -> IO(Unit):
  Cli.command(IO(Unit), k => IO.bind(List<String>, Unit, IO.args(), k),
    name => k => IO.bind(Result<&1, &1, U32 & String, String>, Unit,
      IO.get_env(name), r => k(variable(r))),
    k => IO.bind(Bool & Bool, Unit, terminals(), pair => flags(pair, k)), run)
