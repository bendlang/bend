# The same 80-word row read in place, through an identity, and through a
# boxed getter (#2229). The fork borrows the table until both readers join.
# All three walkers should peek the row, never take all eight lists.
import Base

type Part is Data:
  Part{p: U32, a: U32, b: U32, c: U32, d: U32, e: U32, f: U32, g: U32, h: U32}

type Row is Data:
  Row{a: Part, b: Part, c: Part, d: Part, e: Part, f: Part, g: Part, h: Part,
      t: List<&2, U32>, u: List<&2, U32>, v: List<&2, U32>, w: List<&2, U32>,
      x: List<&2, U32>, y: List<&2, U32>, z: List<&2, U32>, q: List<&2, U32>}

def part(i: U32) -> Part:
  Part{i, 1, 2, 3, 4, 5, 6, 7, 8}

def row(+i: U32) -> Row:
  Row{part(i), part(1), part(2), part(3), part(4), part(5), part(6), part(7),
      [i, 1], [2], [3], [4], [5], [6], [7], [8]}

def table(n: Nat, +i: U32) -> List<&2, Row>:
  match n:
    case 0n: []
    case 1n+k: row(i) <> table(k, U32.add(i, 1))

def len(xs: List<&2, U32>, n: U32) -> U32:
  match xs:
    case Nil{}: n
    case Con{x, t}: len(t, U32.add(n, 1))

def Part.p(r: Part) -> U32:
  match r:
    case Part{p, a, b, c, d, e, f, g, h}: p

def Row.key(r: Row) -> U32:
  match r:
    case Row{a, b, c, d, e, f, g, h, t, u, v, w, x, y, z, q}:
      U32.add(Part.p(a), len(t, 0))

def Row.a(r: Row) -> Part:
  match r:
    case Row{a, b, c, d, e, f, g, h, t, u, v, w, x, y, z, q}: a

def Row.t(r: Row) -> List<&2, U32>:
  match r:
    case Row{a, b, c, d, e, f, g, h, t, u, v, w, x, y, z, q}: t

def Row.read(+r: Row) -> U32:
  U32.add(Part.p(Row.a(r)), len(Row.t(r), 0))

def walk_a(xs: List<&2, Row>, acc: U32) -> U32:
  match xs:
    case Nil{}: acc
    case Con{r, t}: walk_a(t, U32.add(acc, Row.key(r)))

def walk_b(xs: List<&2, Row>, acc: U32) -> U32:
  match xs:
    case Nil{}: acc
    case Con{r, t}: walk_b(t, U32.add(acc, Row.key(r)))

def same(xs: List<&2, Row>) -> List<&2, Row>:
  xs

def run_b(xs: List<&2, Row>) -> U32:
  walk_b(same(xs), 0)

def walk_c(xs: List<&2, Row>, acc: U32) -> U32:
  match xs:
    case Nil{}: acc
    case Con{r, t}: walk_c(t, U32.add(acc, Row.read(r)))

def reads(+xs: List<&2, Row>) -> String:
  a b = walk_a(xs, 0) run_b(xs)
  c = walk_c(xs, 0)
  n = List.length(&2, Row, xs)
  U32.show(a) ++ "/" ++ U32.show(b) ++ "/" ++ U32.show(c) ++ "/" ++ Nat.show(n)

def main() -> IO(Unit):
  IO.print(reads(table(8n, 0)))

#|44/44/44/8
