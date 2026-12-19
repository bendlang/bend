# Read an odd-sized slice into a larger buffer. Neither padding nor the
# unwritten part may appear in indexed reads or in the next write.
import Base
import ./file_binary.bend as T

def same(got: Maybe<&2, U32>, want: Maybe<&2, U32>) -> Bool:
  match got want:
    case Some{x} Some{y}: U32.is_eq(x, y)
    case None{} None{}: True{}
    case _ _: False{}

def byte(r: Bytes & Maybe<&2, U32>, want: Maybe<&2, U32>, name: String) -> IO(Bytes):
  (bytes, got) = r
  do IO<Bytes>:
    T.check(name, same(got, want))
    return bytes

def sized(r: Bytes & U32, +want: U32) -> IO(Bytes):
  (bytes, n) = r
  do IO<Bytes>:
    T.check("length " ++ U32.show(want), U32.is_eq(n, want))
    return bytes

def copied(r: File & (Bytes & Result<&1, &1, U32 & String, U32>)) -> IO(File):
  (file, (bytes, result)) = r
  do IO<File>:
    n : U32 <- IO.pass(U32, result)
    T.check("write count", U32.is_eq(n, 5))
    b : Bytes <- byte(Bytes.get(bytes, 4), Some{254}, "last byte retained")
    return file

def copy(r: File & Result<&1, &1, U32 & String, Bytes>) -> IO(File):
  (file, result) = r
  do IO<File>:
    b : Bytes <- IO.pass(Bytes, result)
    b : Bytes <- sized(Bytes.size(b), 5)
    b : Bytes <- byte(Bytes.get(b, 0), Some{0}, "zero byte")
    b : Bytes <- byte(Bytes.get(b, 1), Some{255}, "non-UTF-8 byte")
    b : Bytes <- byte(Bytes.get(b, 3), Some{128}, "high byte")
    b : Bytes <- byte(Bytes.get(b, 5), None{}, "padding hidden")
    b : Bytes <- byte(Bytes.get(b, 4294967295), None{}, "index does not wrap")
    r : File & (Bytes & Result<&1, &1, U32 & String, U32>) <- Bytes.write_at(file, 6, b)
    copied(r)

def empty(r: File & Result<&1, &1, U32 & String, Bytes>) -> IO(File):
  (file, result) = r
  do IO<File>:
    b : Bytes <- IO.pass(Bytes, result)
    b : Bytes <- sized(Bytes.size(b), 0)
    b : Bytes <- byte(Bytes.get(b, 0), None{}, "empty slice")
    return file

def main() -> IO(Unit):
  do IO<Unit>:
    salt : U32 <- IO.try(U32, IO.random_u32())
    +path : String = "bend_t_io_bytes_at_" ++ U32.show(salt)
    f : File <- IO.try(File, File.open(path, "w"))
    w : File & Result<&1, &1, U32 & String, Unit> <- File.write_bytes(f, [77, 0, 255, 3, 128, 254])
    f : File <- T.wrote(w)
    File.close(f)
    f : File <- IO.try(File, File.open(path, "r+"))
    r : File & Result<&1, &1, U32 & String, Bytes> <- Bytes.read_at(f, 0, 0)
    f : File <- empty(r)
    r : File & Result<&1, &1, U32 & String, Bytes> <- Bytes.read_at(f, 1, 9)
    f : File <- copy(r)
    r : File & Result<&1, &1, U32 & String, List<&2, U32>> <- File.read_bytes(f, 16)
    f : File <- T.read(r, [77, 0, 255, 3, 128, 254, 0, 255, 3, 128, 254], "exact bytes")
    File.close(f)
    gone : Result<&1, &1, U32 & String, U32 & (String & String)> <-
      Process.run("rm", ["-f", path], "", 128, 1000)
    return Unit{}

#|length 0
#|empty slice
#|length 5
#|zero byte
#|non-UTF-8 byte
#|high byte
#|padding hidden
#|index does not wrap
#|write count
#|last byte retained
#|exact bytes
