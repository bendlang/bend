# -o <out> --dev builds the binary with clang -O1 and no GPU lane: it writes
# no GPU program, and the binary's ! runs on the cores. --dev with no binary
# to build is refused.
import Base

def Build.dev() -> IO(U32):
  import "./build_dev.js"

def main() -> IO(Unit):
  do IO<Unit>:
    result : U32 <- Build.dev()
    IO.print(U32.show(result))

#|0
