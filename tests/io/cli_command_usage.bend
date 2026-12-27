# Extra arguments to guide and base must not fall through to file handling.
import Base

def Cli.command_usage() -> IO(U32):
  import "./cli_command_usage.js"

def main() -> IO(Unit):
  do IO<Unit>:
    n : U32 <- Cli.command_usage()
    IO.print(U32.show(n))

#|0
