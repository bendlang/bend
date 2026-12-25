# a scrutinee a string pattern matched rebuilds each character as one literal,
# so it fits as a ~ argument; a renamed let in a type keeps its annotation
import Base

def app(~k: String, x: String) -> String:
  k ++ x

def f(s: String) -> String:
  match s:
    case "a long enough string literal":
      app(~s, "!")
    case other:
      other

def renamed() -> {(
    y : U32 = 5
    match y:
      case z:
        U32.add((w = z; w), 1)) == 6 : U32}:
  {==}

def main() -> IO(Unit):
  IO.print(f("a long enough string literal") ++ f("a long"))

#|a long enough string literal!a long
