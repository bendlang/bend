# A positioned transfer packs bytes low end first, including a short tail.
import Base
import ./file_binary.bend as T

def Transfer() -> Type:
  File & (Array<U32> & Result<&1, &1, U32 & String, U32>)

def matches(a: Array<U32>, x: U32, y: U32) -> Bool:
  match a:
    case ANode{ANode{ALeaf{lo}, ALeaf{hi}}, ANode{ALeaf{v}, ALeaf{w}}}:
      U32.is_eq(lo, x) && U32.is_eq(hi, y) && U32.is_eq(v, 77) && U32.is_eq(w, 77)
    case _:
      False{}

def checked(p: Transfer(), n: U32, x: U32, y: U32, name: String) -> IO(File):
  (f, (a, r)) = p
  do IO<File>:
    got : U32 <- IO.pass(U32, r)
    T.check(name, U32.is_eq(got, n) && matches(a, x, y))
    return f

def rejected(p: Transfer(), code: U32, name: String) -> IO(File):
  (f, (a, r)) = p
  x = Pair.snd(Array<U32>, U32, a[0])
  do IO<File>:
    T.failed(U32, r, code, name)
    T.check("array retained", U32.is_eq(x, 99))
    return f

def roundtrip(f: File) -> IO(Unit):
  a = Array.set(U32, Array.new(U32, 2n, 77), 0, 2147483903)
  b = Array.set(U32, a, 1, 4294967295)
  do IO<Unit>:
    p : Transfer() <- File.write_packed_at(f, 1, 7, b)
    f : File <- checked(p, 7, 2147483903, 4294967295, "write preserves source")
    p : Transfer() <- File.read_packed_at(f, 1, 16, Array.new(U32, 2n, 77))
    f : File <- checked(p, 7, 2147483903, 16777215, "short read pads last word only")
    p : Transfer() <- File.read_packed_at(f, 3, 2, Array.new(U32, 2n, 77))
    f : File <- checked(p, 2, 32768, 77, "two bytes across an odd offset")
    p : Transfer() <- File.read_packed_at(f, 8, 4, Array.new(U32, 2n, 77))
    f : File <- checked(p, 0, 77, 77, "EOF keeps the array")
    p : Transfer() <- File.write_packed_at(f, 40, 0, Array.new(U32, 2n, 77))
    f : File <- checked(p, 0, 77, 77, "empty write")
    p : Transfer() <- File.read_packed_at(f, 0, 5, ALeaf{99})
    f : File <- rejected(p, 22, "oversize read")
    p : Transfer() <- File.write_packed_at(f, 0, 4294967295, ALeaf{99})
    f : File <- rejected(p, 22, "oversize write")
    p : File & Result<&1, &1, U32 & String, List<&2, U32>> <- File.read_bytes(f, 9)
    f : File <- T.read(p, [42, 255, 0, 0, 128, 255, 255, 255], "cursor, length and byte order")
    File.close(f)

def run(+path: String) -> IO(Unit):
  do IO<Unit>:
    f : File <- IO.try(File, File.open(path, "x"))
    p : File & Result<&1, &1, U32 & String, Unit> <- File.write_bytes(f, [42])
    f : File <- T.wrote(p)
    p : Transfer() <- File.read_packed_at(f, 0, 1, ALeaf{99})
    f : File <- rejected(p, 9, "write-only read")
    File.close(f)
    f : File <- IO.try(File, File.open(path, "r+"))
    roundtrip(f)
    f : File <- IO.try(File, File.open(path, "a"))
    p : Transfer() <- File.write_packed_at(f, 0, 4, ALeaf{99})
    f : File <- rejected(p, 22, "append rejected")
    File.close(f)
    gone : Result<&1, &1, U32 & String, U32 & (String & String)> <-
      Process.run("rm", ["-f", path], "", 128, 1000)
    return Unit{}

def main() -> IO(Unit):
  do IO<Unit>:
    salt : U32 <- IO.try(U32, IO.random_u32())
    run("bend_t_io_packed_" ++ U32.show(salt))

#|write-only read
#|array retained
#|write preserves source
#|short read pads last word only
#|two bytes across an odd offset
#|EOF keeps the array
#|empty write
#|oversize read
#|array retained
#|oversize write
#|array retained
#|cursor, length and byte order
#|append rejected
#|array retained
