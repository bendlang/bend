import Base
import ./command.bend as Cli

type World is Type:
  World{args: List<String>, env: List<(String & String)>, stdout_tty: Bool, stderr_tty: Bool}

type Ran is Data:
  Ran{code: U32, out: String, err: String}

# First binding wins. An absent variable differs from one set to "".
def lookup(env: List<(String & String)>, +key: String) -> Maybe<&2, String>:
  match env:
    case Nil{}: None{}
    case (name, value) <> rest:
      Bool.pick(Maybe<&2, String>, String.eq(name, key), Some{value}, lookup(rest, key))

def exit(valid: Bool, code: U32, out: String, err: String) -> Ran:
  match valid:
    case True{}: Ran{code, out, err}
    case False{}: Ran{1, out, err ++ "bend: exit code must be in 0..255\n"}

def observe(s: Cli.Script, out: String, err: String) -> Ran:
  match s:
    case Cli.End{}: Ran{0, out, err}
    case Cli.Write{t, next}: observe(next, out ++ t, err)
    case Cli.Print{t, next}: observe(next, out ++ t ++ "\n", err)
    case Cli.PrintErr{t, next}: observe(next, out, err ++ t ++ "\n")
    case Cli.Stop{+code, _}: exit(U32.is_le(code, 255), code, out, err)
    case Cli.Die{+code, t, _}: exit(U32.is_le(code, 255), code, out, err ++ t ++ "\n")

def model(w: World) -> Ran:
  World{xs, env, out, err} = w
  Cli.command(Ran, k => k(xs), name => k => k(lookup(env, name)),
    k => k(out, err), s => observe(s, "", ""))
