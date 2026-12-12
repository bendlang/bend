# A field read can escape (#2229). On a hit the selected entry's two
# lists outlive the table; on a miss neither does. Retaining the fields
# both at the call to pick and again in its hit arm leaked on both paths.
import Base

type Entry is Data:
  Entry{key: List<&2, U32>, sig: List<&2, U32>, id: U32}

def Entry.id(e: Entry) -> U32:
  match e:
    case Entry{k, s, i}: i

def Entry.key(e: Entry) -> List<&2, U32>:
  match e:
    case Entry{k, s, i}: k

def Entry.sig(e: Entry) -> List<&2, U32>:
  match e:
    case Entry{k, s, i}: s

def color(+e: Entry) -> List<&2, U32>:
  List.append(&2, U32, Entry.key(e), Entry.sig(e))

def pick(hit: Bool, +e: Entry, rest: Maybe<&2, List<&2, U32>>) -> Maybe<&2, List<&2, U32>>:
  match hit:
    case True{}: Some{color(e)}
    case False{}: rest

def find(xs: List<&2, Entry>, +id: U32) -> Maybe<&2, List<&2, U32>>:
  match xs:
    case Nil{}: None{}
    case +e <> t: pick(U32.is_eq(Entry.id(e), id), e, find(t, id))

def value(m: Maybe<&2, List<&2, U32>>) -> U32:
  match m:
    case Some{[a, b, c]}: U32.add(U32.mul(a, 100), U32.add(U32.mul(b, 10), c))
    case _: 0

def table(n: Nat, +i: U32) -> List<&2, Entry>:
  match n:
    case 0n: []
    case 1n+k: Entry{[i, 1], [U32.add(i, 2)], i} <> table(k, U32.add(i, 1))

def once(+xs: List<&2, Entry>) -> U32:
  a = find(xs, 3)
  b = find(xs, 8)
  c = find(xs, 1)
  U32.add(value(a), U32.add(value(b), value(c)))

def main() -> IO(Unit):
  IO.print(U32.show(once(table(8n, 0))))

#|428
