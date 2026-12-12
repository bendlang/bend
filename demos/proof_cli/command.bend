# A CLI that can ask for arguments, an environment variable and the two
# terminal flags. The caller supplies these queries and runs the resulting
# script. No host effect (not even the terminal query) enters the laws.
import Base

type Script is Data:
  End{}
  Write{text: String, next: Script}
  Print{text: String, next: Script}
  PrintErr{text: String, next: Script}
  Stop{code: U32, next: Script}
  Die{code: U32, message: String, next: Script}

def enabled(tty: Bool, no_color: Maybe<&2, String>) -> Bool:
  match no_color:
    case None{}: tty
    case Some{s}: False{}

def label(color: Bool, +s: String) -> String:
  match color:
    case True{}: SCon{Chr{27}, "[1m" ++ s ++ SCon{Chr{27}, "[0m"}}
    case False{}: s

def option(help: Bool, arg: String, no_color: Maybe<&2, String>, out: Bool, err: Bool) -> Script:
  match help:
    case True{}:
      Write{label(enabled(out, no_color), "usage:"), Print{" pkg --help", End{}}}
    case False{}:
      prefix = label(enabled(err, no_color), "error:")
      Die{2, prefix ++ " unexpected argument '" ++ arg ++ "' found", End{}}

def plan(args: List<String>, no_color: Maybe<&2, String>, out: Bool, err: Bool) -> Script:
  match args:
    case _ <> +arg <> rest:
      option(String.eq(arg, "--help"), arg, no_color, out, err)
    case _:
      PrintErr{"usage: pkg --help", Stop{2, End{}}}

def command(
  -R: Type, args: (List<String> -> R) -> R,
  env: String -> (Maybe<&2, String> -> R) -> R,
  terminals: (Bool -> Bool -> R) -> R, run: Script -> R
) -> R:
  args(xs => env("NO_COLOR", value => terminals(out => err => run(plan(xs, value, out, err)))))
