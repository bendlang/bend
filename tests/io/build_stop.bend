# A bend told to stop while it builds a binary (SIGTERM) stops its compiler
# and the child that compiler works in, removes the folder it built in, and
# ends by that signal.
import Base

def Build.stop() -> IO(U32):
  import "./build_stop.js"

def main() -> IO(Unit):
  do IO<Unit>:
    result : U32 <- Build.stop()
    IO.print(U32.show(result))

#|0
