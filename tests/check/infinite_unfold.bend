# an unsafe self-call on the same arguments never returns. checking the
# equation unfolds it and reports the loop.
type N is Data:
  Z{}
  S{p: N}

@unsafe def loop(n: N) -> N:
  loop(n)

law bad:
  for n: N
  {loop(n) == n : N}

def bad(n):
  {==}

#|SOME PROOFS FAIL
#|Error:
#|- expected : a term that halts
#|- observed : an infinite loop
#|Location:
#|7 | @unsafe def loop(n: N) -> N:
#|8>|   loop(n)
#|  |   ^^^^
#|9 |
#|exit 1
