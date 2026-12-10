import Base

def answer() -> IO(U32):
  import "./effect_include_lib.c"
  import "./effect_include_lib.js"

#|SOME PROOFS FAIL
#|Error: 1 def relies on unsafe or foreign code:
#|defs that depend on foreign effects: answer
#|exit 1
