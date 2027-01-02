#!/bin/sh
# loops: the whole folder's test, run after a sync with upstream.
#
#   sh demos/loops/test.sh             the checker, the output, the refusals
#   sh demos/loops/test.sh --verdict   the proofs by the Lean kernel too
set -u
here=$(cd "$(dirname "$0")" && pwd)
bend() { bun "$here/../../bend2/main.ts" "$@" 2>&1; }
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
bad=0

# says <name> <output> <text>: the output holds the text
says() {
  case "$2" in
    *"$3"*) echo "PASS $1" ;;
    *) echo "FAIL $1"; echo "$2"; bad=1 ;;
  esac
}

# refuses <name> <sed edit of main.bend> <def>: the edit breaks that proof
refuses() {
  rm -rf "$tmp/loops"; mkdir "$tmp/loops"; cp "$here"/*.bend "$tmp/loops"
  sed "$2" "$here/main.bend" > "$tmp/loops/main.bend"
  if cmp -s "$here/main.bend" "$tmp/loops/main.bend"; then
    echo "FAIL $1: the edit changed nothing"; bad=1; return
  fi
  says "$1" "$(bend "$tmp/loops/PROOF.bend")" "Location: $3"
}

says "the proofs check" "$(bend "$here/PROOF.bend")" "ALL PROOFS CHECK"
says "main runs" "$(bend "$here/main.bend")" "3 remainder 2
55"
refuses "a turn that breaks the invariant" 's/Div{a, c, 1n+q, /Div{a, c, 2n+q, /' div_keep
refuses "a turn that does not shrink" 's/Nat.sub(r, 1n+c)/r/' div_keep
refuses "a size that does not shrink" '/^def div_size/,/^$/s/^      r$/      1n/' div_less
refuses "a sum that is off by one" 's/Nat.add(1n+i, t)/Nat.add(i, t)/' sum_keep
if [ "${1:-}" = --verdict ]; then
  says "the kernel agrees" "$(bend "$here/PROOF.bend" --verdict)" "ALL PROOFS CHECK"
fi
exit $bad
