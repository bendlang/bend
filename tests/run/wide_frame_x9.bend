# a segment (steps calls itself out of tail) whose bank holds the 33 words of
# n and a 32-word record, and whose frame passes a page: 24 calls each take
# the record back in a 32-word buffer. Darwin's stack probe takes a frame's
# size in x9, which held the segment's 23rd argument word on arm64: clang 21
# crashed ("live register clobbered by inserted prologue instructions") until
# the bank left that slot to a pad nothing reads
import Base

type W is Data:
  W{a0: U32, a1: U32, a2: U32, a3: U32, a4: U32, a5: U32, a6: U32, a7: U32, a8: U32, a9: U32, a10: U32, a11: U32, a12: U32, a13: U32, a14: U32, a15: U32, a16: U32, a17: U32, a18: U32, a19: U32, a20: U32, a21: U32, a22: U32, a23: U32, a24: U32, a25: U32, a26: U32, a27: U32, a28: U32, a29: U32, a30: U32, a31: U32}

def W.bump(w: W, +k: U32) -> W:
  match w:
    case W{+a0, +a1, +a2, +a3, +a4, +a5, +a6, +a7, +a8, +a9, +a10, +a11, +a12, +a13, +a14, +a15, +a16, +a17, +a18, +a19, +a20, +a21, +a22, +a23, +a24, +a25, +a26, +a27, +a28, +a29, +a30, +a31}:
      W{(((a1 * 3 + a0 + k) .^. (a7 >> 3n)) * (a9 .|. 5) + (a13 << 2n) - a17 : U32), (((a2 * 3 + a1 + k) .^. (a8 >> 3n)) * (a10 .|. 5) + (a14 << 2n) - a18 : U32), (((a3 * 3 + a2 + k) .^. (a9 >> 3n)) * (a11 .|. 5) + (a15 << 2n) - a19 : U32), (((a4 * 3 + a3 + k) .^. (a10 >> 3n)) * (a12 .|. 5) + (a16 << 2n) - a20 : U32), (((a5 * 3 + a4 + k) .^. (a11 >> 3n)) * (a13 .|. 5) + (a17 << 2n) - a21 : U32), (((a6 * 3 + a5 + k) .^. (a12 >> 3n)) * (a14 .|. 5) + (a18 << 2n) - a22 : U32), (((a7 * 3 + a6 + k) .^. (a13 >> 3n)) * (a15 .|. 5) + (a19 << 2n) - a23 : U32), (((a8 * 3 + a7 + k) .^. (a14 >> 3n)) * (a16 .|. 5) + (a20 << 2n) - a24 : U32), (((a9 * 3 + a8 + k) .^. (a15 >> 3n)) * (a17 .|. 5) + (a21 << 2n) - a25 : U32), (((a10 * 3 + a9 + k) .^. (a16 >> 3n)) * (a18 .|. 5) + (a22 << 2n) - a26 : U32), (((a11 * 3 + a10 + k) .^. (a17 >> 3n)) * (a19 .|. 5) + (a23 << 2n) - a27 : U32), (((a12 * 3 + a11 + k) .^. (a18 >> 3n)) * (a20 .|. 5) + (a24 << 2n) - a28 : U32), (((a13 * 3 + a12 + k) .^. (a19 >> 3n)) * (a21 .|. 5) + (a25 << 2n) - a29 : U32), (((a14 * 3 + a13 + k) .^. (a20 >> 3n)) * (a22 .|. 5) + (a26 << 2n) - a30 : U32), (((a15 * 3 + a14 + k) .^. (a21 >> 3n)) * (a23 .|. 5) + (a27 << 2n) - a31 : U32), (((a16 * 3 + a15 + k) .^. (a22 >> 3n)) * (a24 .|. 5) + (a28 << 2n) - a0 : U32), (((a17 * 3 + a16 + k) .^. (a23 >> 3n)) * (a25 .|. 5) + (a29 << 2n) - a1 : U32), (((a18 * 3 + a17 + k) .^. (a24 >> 3n)) * (a26 .|. 5) + (a30 << 2n) - a2 : U32), (((a19 * 3 + a18 + k) .^. (a25 >> 3n)) * (a27 .|. 5) + (a31 << 2n) - a3 : U32), (((a20 * 3 + a19 + k) .^. (a26 >> 3n)) * (a28 .|. 5) + (a0 << 2n) - a4 : U32), (((a21 * 3 + a20 + k) .^. (a27 >> 3n)) * (a29 .|. 5) + (a1 << 2n) - a5 : U32), (((a22 * 3 + a21 + k) .^. (a28 >> 3n)) * (a30 .|. 5) + (a2 << 2n) - a6 : U32), (((a23 * 3 + a22 + k) .^. (a29 >> 3n)) * (a31 .|. 5) + (a3 << 2n) - a7 : U32), (((a24 * 3 + a23 + k) .^. (a30 >> 3n)) * (a0 .|. 5) + (a4 << 2n) - a8 : U32), (((a25 * 3 + a24 + k) .^. (a31 >> 3n)) * (a1 .|. 5) + (a5 << 2n) - a9 : U32), (((a26 * 3 + a25 + k) .^. (a0 >> 3n)) * (a2 .|. 5) + (a6 << 2n) - a10 : U32), (((a27 * 3 + a26 + k) .^. (a1 >> 3n)) * (a3 .|. 5) + (a7 << 2n) - a11 : U32), (((a28 * 3 + a27 + k) .^. (a2 >> 3n)) * (a4 .|. 5) + (a8 << 2n) - a12 : U32), (((a29 * 3 + a28 + k) .^. (a3 >> 3n)) * (a5 .|. 5) + (a9 << 2n) - a13 : U32), (((a30 * 3 + a29 + k) .^. (a4 >> 3n)) * (a6 .|. 5) + (a10 << 2n) - a14 : U32), (((a31 * 3 + a30 + k) .^. (a5 >> 3n)) * (a7 .|. 5) + (a11 << 2n) - a15 : U32), (((a0 * 3 + a31 + k) .^. (a6 >> 3n)) * (a8 .|. 5) + (a12 << 2n) - a16 : U32)}

def W.sum(w: W) -> U32:
  match w:
    case W{+a0, +a1, +a2, +a3, +a4, +a5, +a6, +a7, +a8, +a9, +a10, +a11, +a12, +a13, +a14, +a15, +a16, +a17, +a18, +a19, +a20, +a21, +a22, +a23, +a24, +a25, +a26, +a27, +a28, +a29, +a30, +a31}:
      (a0 * 1 + a1 * 2 + a2 * 3 + a3 * 4 + a4 * 5 + a5 * 6 + a6 * 7 + a7 * 8 + a8 * 9 + a9 * 10 + a10 * 11 + a11 * 12 + a12 * 13 + a13 * 14 + a14 * 15 + a15 * 16 + a16 * 17 + a17 * 18 + a18 * 19 + a19 * 20 + a20 * 21 + a21 * 22 + a22 * 23 + a23 * 24 + a24 * 25 + a25 * 26 + a26 * 27 + a27 * 28 + a28 * 29 + a29 * 30 + a30 * 31 + a31 * 32 : U32)

def steps(n: Nat, w: W) -> W:
  match n:
    case 0n:
      w
    case 1n+p:
      w = W.bump(w, 1)
      w = W.bump(w, 8)
      w = W.bump(w, 15)
      w = W.bump(w, 22)
      w = W.bump(w, 29)
      w = W.bump(w, 36)
      w = W.bump(w, 43)
      w = W.bump(w, 50)
      w = W.bump(w, 57)
      w = W.bump(w, 64)
      w = W.bump(w, 71)
      w = W.bump(w, 78)
      w = W.bump(w, 85)
      w = W.bump(w, 92)
      w = W.bump(w, 99)
      w = W.bump(w, 106)
      w = W.bump(w, 113)
      w = W.bump(w, 120)
      w = W.bump(w, 127)
      w = W.bump(w, 134)
      w = W.bump(w, 141)
      w = W.bump(w, 148)
      w = W.bump(w, 155)
      w = W.bump(w, 162)
      W.bump(steps(p, w), 99)

def main() -> IO(Unit):
  IO.print(U32.show(W.sum(steps(40n, W{0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15, 16, 17, 18, 19, 20, 21, 22, 23, 24, 25, 26, 27, 28, 29, 30, 31}))))

#|784434214
