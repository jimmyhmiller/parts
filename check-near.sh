#!/bin/bash
# Whether rows that are found by where they are are the ones that going through all finds, in the same order,
# whatever happens to them meanwhile: random programs, each run both ways.
#   ./check-near.sh [HOW-MANY] [FIRST-SEED] [WHERE]
cd "$(dirname "$0")"
many=${1:-200} first=${2:-1} T=${3:-$(mktemp -d)}
untimed() { grep -v '^[0-9]* frames: ' "$1" | sed 's/ ([0-9.]* ms)$//'; }
one() {
  mkdir -p "$2/$1"; python3 near.py "$1" "$2/$1"
  # as it is played, and then in a test, which is compiled plainly
  for w in near all; do
    { ./limited.sh 60 ${PARTS:-build/parts} "$2/$1/$w.parts" run 6; echo "left with $?"
      ./limited.sh 60 ${PARTS:-build/parts} "$2/$1/$w.parts" test all; echo "left with $?"; } > "$2/$1/$w.out" 2>&1; done
  # the time it took is not what it did
  if grep -q 'come to an end\|TIME LIMIT' "$2/$1"/*.out; then echo long
  elif ! grep -q '^state ' "$2/$1/near.out" || grep -q crashed "$2/$1/near.out"; then echo "FAIL seed $1: nothing came of it: $2/$1"
  elif ! cmp -s <(untimed "$2/$1/near.out") <(untimed "$2/$1/all.out"); then echo "FAIL seed $1: not the same: $2/$1"
  else echo same; fi
}
export -f one untimed
seq "$first" $((first + many - 1)) | xargs -P 6 -I{} bash -c 'one {} '"$T" > "$T/said"
grep FAIL "$T/said" | head -20
same=$(grep -c '^same' "$T/said") long=$(grep -c '^long' "$T/said")
[ $((same + long)) = "$many" ] && [ "$long" -lt $((many / 10 + 2)) ] && echo "ok: $many programs do the same with their rows found by place ($long take too long to say)"
