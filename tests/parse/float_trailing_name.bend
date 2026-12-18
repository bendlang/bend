# a name glued to a float is not a second term: 1.5x fails in the
# numeric literal, as 1x and 1.x do, instead of parsing 1.5 and x as
# a parallel let that then asks for '='
import Base

law main:
  U32

def main():
  1.5x

#|SOME PROOFS FAIL
#|Error:
#|- expected : a numeric literal (NUMBER is U32, NUMBER n is Nat)
#|- observed : 'x'
#|Location:
#| 9 | def main():
#|10>|   1.5x
#|   |      ^
#|11 |
#|exit 1
