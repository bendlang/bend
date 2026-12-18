# A second handle sees only flushed writes. The writer sees its own
# bytes before size, positioned reads and writes, and close.
import Base
import ./file_binary.bend as T

def see(+path: String, count: U32, name: String) -> IO(Unit):
  do IO<Unit>:
    other : File <- IO.try(File, File.open(path, "r"))
    r : File & Result<&1, &1, U32 & String, U32> <- File.size(other)
    other : File <- T.sized(r, count, name)
    File.close(other)

def flush(f: File) -> IO(File):
  do IO<File>:
    r : File & Result<&1, &1, U32 & String, Unit> <- File.flush(f)
    T.wrote(r)

def write(f: File, s: String) -> IO(File):
  do IO<File>:
    r : File & Result<&1, &1, U32 & String, Unit> <- File.write(f, s)
    T.wrote(r)

def create(+path: String) -> IO(Unit):
  do IO<Unit>:
    f : File <- IO.try(File, File.open(path, "w"))
    f : File <- File.buffered(f)
    f : File <- write(f, "a")
    r : File & Result<&1, &1, U32 & String, Unit> <- File.write_bytes(f, [0, 255])
    f : File <- T.wrote(r)
    see(path, 0, "sequential writes held")
    f : File <- flush(f)
    f : File <- flush(f)
    see(path, 3, "flush exactly once")
    f : File <- write(f, "b")
    r : File & Result<&1, &1, U32 & String, U32> <- File.size(f)
    f : File <- T.sized(r, 4, "size drains")
    f : File <- write(f, "c")
    File.close(f)
    see(path, 5, "close drains")

def patch(+path: String) -> IO(Unit):
  do IO<Unit>:
    f : File <- IO.try(File, File.open(path, "r+"))
    f : File <- File.buffered(f)
    f : File <- write(f, "X")
    r : File & Result<&1, &1, U32 & String, List<&2, U32>> <- File.read_at(f, 0, 5)
    f : File <- T.read(r, [88, 0, 255, 98, 99], "read_at drains")
    f : File <- write(f, "12")
    w : File & Result<&1, &1, U32 & String, Unit> <- File.write_at(f, 1, [89])
    f : File <- T.wrote(w)
    f : File <- write(f, "Z")
    r : File & Result<&1, &1, U32 & String, List<&2, U32>> <- File.read_bytes(f, 2)
    f : File <- T.read(r, [99], "read follows buffered cursor")
    r : File & Result<&1, &1, U32 & String, List<&2, U32>> <- File.read_at(f, 0, 8)
    f : File <- T.read(r, [88, 89, 50, 90, 99], "write_at drains before patch")
    File.close(f)

def streams() -> IO(Unit):
  do IO<Unit>:
    f : File <- File.stdout()
    IO.write("one ")
    f : File <- write(f, "two ")
    f : File <- flush(f)
    File.close(f)
    err : File <- File.stderr()
    err : File <- flush(err)
    File.close(err)
    IO.print("three")

def main() -> IO(Unit):
  do IO<Unit>:
    salt : U32 <- IO.try(U32, IO.random_u32())
    +path : String = "bend_t_io_buffered_" ++ U32.show(salt)
    create(path)
    patch(path)
    gone : Result<&1, &1, U32 & String, U32 & (String & String)> <-
      Process.run("rm", ["-f", path], "", 128, 1000)
    streams()

#|sequential writes held
#|flush exactly once
#|size drains
#|close drains
#|read_at drains
#|read follows buffered cursor
#|write_at drains before patch
#|one two three
