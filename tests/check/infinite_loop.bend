# a redex that returns to itself is an infinite loop. the checker reports
# it inside the halt window instead of reducing forever.
law bad:
  (x => x(x))(x => x(x))

def bad():
  (x => x(x))(x => x(x))

#|SOME PROOFS FAIL
#|Error:
#|- expected : a term that halts
#|- observed : an infinite loop
#|Location:
#|3 | law bad:
#|4>|   (x => x(x))(x => x(x))
#|  |                    ^^^^
#|5 |
#|exit 1
