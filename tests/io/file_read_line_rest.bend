# io (io_file_read_line_rest): File.read_line takes one line and nothing
# past it, so the next read answers the rest of the file: after a whole
# line, after a 300-byte line cut at 280 and finished by the next call,
# after a whole 300-byte line, and after a line cut at max. The first line
# below also splits a two-byte character across the 16 KiB read buffer.
import Base
import ./file_binary.bend as T

def tmp(salt: U32) -> String:
  "/tmp/bend_t_io_read_line_rest_" ++ U32.show(salt)

def line(m: File & Result<&1, &1, U32 & String, String>) -> IO(File):
  (f, r) = m
  do IO<File>:
    s : String <- IO.pass(String, r)
    u : Unit <- IO.print("[" ++ s ++ "]")
    return f

def prefix(n: Nat, rest: String) -> String:
  match n:
    case 0n: rest
    case 1n+k: prefix(k, SCon{'x', rest})

def long_line(m: File & Result<&1, &1, U32 & String, String>) -> IO(File):
  (f, r) = m
  do IO<File>:
    s : String <- IO.pass(String, r)
    T.check("one line across a UTF-8 refill", String.eq(String.drop(s, 16383n), "é\n"))
    return f

def main() -> IO(Unit):
  do IO<Unit>:
    +salt : U32 <- IO.try(U32, IO.random_u32())
    f : File <- IO.try(File, File.open(tmp(salt), "w"))
    w : File & Result<&1, &1, U32 & String, Unit> <- File.write(f,
      prefix(16383n, "é\nab\n" ++ String.repeat("0123456789", 30n) ++ "\n"
        ++ String.repeat("abcdefghij", 30n) ++ "\nlonger\nend\nlast"))
    f : File <- T.wrote(w)
    File.close(f)
    g : File <- IO.try(File, File.open(tmp(salt), "r"))
    m : File & Result<&1, &1, U32 & String, String> <- File.read_line(g, 20000)
    g : File <- long_line(m)
    m : File & Result<&1, &1, U32 & String, String> <- File.read_line(g, 64)
    g : File <- line(m)
    b : File & Result<&1, &1, U32 & String, List<&2, U32>> <- File.read_at(g, 16386, 3)
    g : File <- T.read(b, [97, 98, 10], "positioned read leaves the line buffer alone")
    m : File & Result<&1, &1, U32 & String, String> <- File.read_line(g, 280)
    g : File <- line(m)
    m : File & Result<&1, &1, U32 & String, String> <- File.read_line(g, 64)
    g : File <- line(m)
    m : File & Result<&1, &1, U32 & String, String> <- File.read_line(g, 512)
    g : File <- line(m)
    m : File & Result<&1, &1, U32 & String, String> <- File.read_line(g, 3)
    g : File <- line(m)
    b : File & Result<&1, &1, U32 & String, List<&2, U32>> <- File.read_bytes(g, 1)
    g : File <- T.read(b, [103], "byte read takes the next buffered byte")
    m : File & Result<&1, &1, U32 & String, String> <- File.read(g, 64)
    g : File <- line(m)
    done : Unit <- File.close(g)
    gone : Result<&1, &1, U32 & String, U32 & (String & String)> <-
      Process.run("rm", ["-f", tmp(salt)], "", 128, 1000)
    return done

#|one line across a UTF-8 refill
#|[ab
#|]
#|positioned read leaves the line buffer alone
#|[0123456789012345678901234567890123456789012345678901234567890123456789012345678901234567890123456789012345678901234567890123456789012345678901234567890123456789012345678901234567890123456789012345678901234567890123456789012345678901234567890123456789012345678901234567890123456789]
#|[01234567890123456789
#|]
#|[abcdefghijabcdefghijabcdefghijabcdefghijabcdefghijabcdefghijabcdefghijabcdefghijabcdefghijabcdefghijabcdefghijabcdefghijabcdefghijabcdefghijabcdefghijabcdefghijabcdefghijabcdefghijabcdefghijabcdefghijabcdefghijabcdefghijabcdefghijabcdefghijabcdefghijabcdefghijabcdefghijabcdefghijabcdefghijabcdefghij
#|]
#|[lon]
#|byte read takes the next buffered byte
#|[er
#|end
#|last]
