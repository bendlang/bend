# checkup resolves each header target as the loader does before it reads or
# echoes it: non-.bend files, links to them, dotted paths (linked or not) and
# a local directory named as a hub hash stay out.
import Base

def Checkup.import_grammar() -> IO(U32):
  import "./checkup_import_grammar.js"

def main() -> IO(Unit):
  do IO<Unit>:
    result : U32 <- Checkup.import_grammar()
    IO.print(U32.show(result))

#|0
