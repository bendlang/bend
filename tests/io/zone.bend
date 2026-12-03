# io (io_zone): the computer's time zone by name. TZ, when set, is the
# process's zone: a name is answered as it is (with or without the ":" or the
# path to the zoneinfo folder in front), and a rule, which has no name, is
# Fail. With TZ unset the answer is the machine's own zone, so the test
# prints only that there is one.
import Base

def put_tz(value: String) -> IO(Unit):
  import "./zone.c"
  import "./zone.js"

law said:
  for show  : Bool
  for value : String
  String

def said(show, value):
  match show:
    case True{}:
      value
    case False{}:
      "named"

law report:
  for tag  : String
  for show : Bool
  for r    : Result<&1, &1, (U32 & String), String>
  IO(Unit)

def report(tag, show, r):
  match r:
    case Done{value}:
      IO.print(String.append(tag, String.append("=", said(show, value))))
    case Fail{error}:
      (code, message) = error
      IO.print(String.append(tag, "=none"))

law try:
  for tag   : String
  for value : String
  for show  : Bool
  IO(Unit)

def try(tag, value, show):
  do IO<Unit>:
    p : Unit <- put_tz(value)
    r : Result<&1, &1, (U32 & String), String> <- IO.zone()
    report(tag, show, r)

law main:
  IO(U32)

def main():
  do IO<U32>:
    a : Unit <- try("name", "America/Sao_Paulo", True{})
    b : Unit <- try("colon", ":Asia/Kolkata", True{})
    c : Unit <- try("path", "/usr/share/zoneinfo/Europe/Lisbon", True{})
    d : Unit <- try("rule", "<-03>3", False{})
    e : Unit <- try("elsewhere", "/tmp/zone", False{})
    f : Unit <- try("empty", "", False{})
    g : Unit <- try("system", "-", False{})
    return 0

#|name=America/Sao_Paulo
#|colon=Asia/Kolkata
#|path=Europe/Lisbon
#|rule=none
#|elsewhere=none
#|empty=none
#|system=named
