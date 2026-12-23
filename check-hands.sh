#!/bin/bash
# Random hands on the window, four at a time, on copies: check-hands.sh [FIRST-SEED] [THINGS] [PARTS-FILE] [ROUNDS].
# They run in the debugger, so that a crash says where it was.
cd "$(dirname "$0")" || exit 1
first=${1:-1}; n=${2:-600}; file=${3:-tests/balls.parts}; rounds=${4:-1}
t=$(mktemp -d); cp -R build "$t/build"; mkdir -p "$t/src"; cp -R src/library "$t/src/"; bad=0
for r in $(seq 1 "$rounds"); do
  for s in $(seq $((first + 4 * r - 4)) $((first + 4 * r - 1))); do
    (mkdir "$t/$s"; "$t/build/parts" "$t/$s" put < "$file" > /dev/null
     ./limited.sh 90 lldb -b -o run -o 'bt 18' -o quit -- "$t/build/parts" "$t/$s" hands "$s" "$n" > "$t/$s.txt" 2>&1) &
  done; wait
done
for s in $(seq "$first" $((first + 4 * rounds - 1))); do
  if grep -q '^hand .* 0 wrong' "$t/$s.txt"; then grep '^hand' "$t/$s.txt"
  else bad=1; echo "seed $s:"; grep -a '^TIME LIMIT\|^panic\|wrong\|goes$\|frame #\|stop reason' "$t/$s.txt" | sed 's/0x[0-9a-f]*//g' | cut -c1-170 | head -${LINES_SHOWN:-20}; fi
done
# one that crashed stays, stopped, if the debugger was ended by the time limit
pkill -9 -f "^$t/build/parts " 2> /dev/null
rm -r "$t"; exit $bad
