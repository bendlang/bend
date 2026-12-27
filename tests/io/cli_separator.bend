# A separator can precede the file, or follow it and its first arguments.
import Base

def Cli.separator() -> IO(U32):
  import "./cli_separator.js"

def main() -> IO(Unit):
  do IO<Unit>:
    n : U32 <- Cli.separator()
    IO.print(U32.show(n))

#|0
