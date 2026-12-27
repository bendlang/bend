import Base

def write(v: ReadOnly<U32>) -> Array<U32>:
  a = Array.set(U32, v, 0, 7)
  a

#|SOME PROOFS FAIL
#|Error:
#|- expected : Array<U32>
#|- observed : ReadOnly<U32>
#|Context:
#|- v : ReadOnly<U32>
#|Location: write
#|3 | def write(v: ReadOnly<U32>) -> Array<U32>:
#|4>|   a = Array.set(U32, v, 0, 7)
#|  |                      ^
#|5 |   a
#|exit 1
