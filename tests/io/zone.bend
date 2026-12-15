# io (io_zone): the computer's time zone by name. TZ, when set, is the
# process's zone: a name the system holds is answered (with or without the
# ":" in front), the path of a zone's file gives its name, and the rest is
# Fail: a rule, which has no name, a zone the system does not hold, a file
# that is no zone's, a folder, a path outside zoneinfo, nothing. With TZ
# unset the answer is the machine's own zone, whatever it is: the test
# prints only that a TZ naming /etc/localtime says the same.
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

law key:
  for r : Result<&1, &1, (U32 & String), String>
  String

def key(r):
  match r:
    case Done{value}:
      String.append("+", value)
    case Fail{error}:
      (code, message) = error
      "none"

law same:
  for tag : String
  for eq  : Bool
  IO(Unit)

def same(tag, eq):
  match eq:
    case True{}:
      IO.print(String.append(tag, "=system"))
    case False{}:
      IO.print(String.append(tag, "=differs"))

law system:
  for tag   : String
  for value : String
  IO(Unit)

def system(tag, value):
  do IO<Unit>:
    a : Unit <- put_tz("-")
    b : Result<&1, &1, (U32 & String), String> <- IO.zone()
    c : Unit <- put_tz(value)
    d : Result<&1, &1, (U32 & String), String> <- IO.zone()
    same(tag, String.eq(key(b), key(d)))

law main:
  IO(U32)

def main():
  do IO<U32>:
    a : Unit <- try("name", "America/Sao_Paulo", True{})
    b : Unit <- try("colon", ":Asia/Kolkata", True{})
    c : Unit <- try("path", "/usr/share/zoneinfo/Europe/Lisbon", True{})
    d : Unit <- try("slashes", "/usr/share/zoneinfo//Europe/Lisbon", True{})
    e : Unit <- try("rule", "<-03>3", False{})
    f : Unit <- try("plain rule", "UTC0", False{})
    g : Unit <- try("unknown", "Nowhere/Land", False{})
    h : Unit <- try("folder", "America", False{})
    m : Unit <- try("other file", "leapseconds", False{})
    i : Unit <- try("trailing", "America/Sao_Paulo/", False{})
    n : Unit <- try("slash", "/usr/share/zoneinfo/Europe/Lisbon/", False{})
    j : Unit <- try("elsewhere", "/tmp/zone", False{})
    k : Unit <- try("empty", "", False{})
    l : Unit <- system("localtime", ":/etc/localtime")
    return 0

#|name=America/Sao_Paulo
#|colon=Asia/Kolkata
#|path=Europe/Lisbon
#|slashes=Europe/Lisbon
#|rule=none
#|plain rule=none
#|unknown=none
#|folder=none
#|other file=none
#|trailing=none
#|slash=none
#|elsewhere=none
#|empty=none
#|localtime=system
