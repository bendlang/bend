# A TZ inherited empty (UTC on Linux) is set, not missing: IO.get_env answers
# "" and a Process.run child inherits it. Bun reads such a TZ as undefined.
import Base

def Host.env_empty_tz() -> IO(U32):
  import "./env_empty_tz.js"

def main() -> IO(Unit):
  do IO<Unit>:
    status : U32 <- Host.env_empty_tz()
    IO.print(U32.show(status))

#|0
