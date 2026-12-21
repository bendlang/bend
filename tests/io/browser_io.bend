# The browser entry returns main's exit code, while the ordinary module
# still exports just the callable pure definitions.
import Base

def Browser.run() -> IO(U32):
  import "./browser_io.js"

def main() -> IO(Unit):
  do IO<Unit>:
    code : U32 <- Browser.run()
    IO.print(U32.show(code))

#|42
