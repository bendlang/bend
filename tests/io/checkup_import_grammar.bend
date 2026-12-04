# checkup must enforce the loader's import grammar before it reads or echoes
# a header target: non-.bend files, symlinks to them and dotted paths stay out.
import Base

def Checkup.import_grammar() -> IO(U32):
  import "./checkup_import_grammar.js"

def main() -> IO(Unit):
  do IO<Unit>:
    result : U32 <- Checkup.import_grammar()
    IO.print(U32.show(result))

#|0
