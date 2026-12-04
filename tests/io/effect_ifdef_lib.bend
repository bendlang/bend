import Base

def answer() -> IO(U32):
  import "./effect_ifdef_lib.js"
  import "./effect_ifdef_lib.c"

#|SOME PROOFS FAIL
#|Error: 1 def relies on unsafe or foreign code:
#|defs that depend on foreign effects: answer
#|exit 1
