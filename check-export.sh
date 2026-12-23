#!/bin/bash
# An exported program does what it does in the editor: after so many frames everything in its
# memory is the same. And one that comes to something unfinished says so and ends.
cd "$(dirname "$0")" || exit 1
t=$(mktemp -d); trap 'rm -r "$t"' EXIT; bad=0
same() { # NAME FILE FRAMES; an exported program writes to where it was started
  build/parts "$2" export "$t/$1" || { echo "$1 was not exported"; return 1; }
  local a b; a=$(build/parts "$2" run "$3" | grep '^state'); b=$(cd "$t" && "./$1" frames "$3" | grep '^state')
  if [ -n "$a" ] && [ "$a" = "$b" ]; then echo "$1: the same after $3 frames"; else echo "$1: $a, but exported $b"; return 1; fi
}
same game examples/nightwatch.parts 900 & p1=$!
same balls tests/balls.parts 700 & p2=$!
same guards bench/guards.parts 300 & p3=$!
same trail examples/trail.parts 300 & p4=$!
cp tests/shopping.parts tests/shopping.txt "$t/"      # it writes a file beside itself
same shopping "$t/shopping.parts" 20 & p5=$!
same joined tests/joined.parts 1500 & p6=$!
cat > "$t/stop.parts" <<'P'
(part count (one whole forever 0))
(part unused (one whole forever ?))
(part play (function (params) nothing (do (set count (+ count 1)) (if (= count 3) (set count (+ count ?))))))
P
build/parts "$t/stop.parts" export "$t/stop" > "$t/says"; grep -q 'it will stop if it comes here' "$t/says" || { echo "the export does not say where it will stop"; bad=1; }
"$t/stop" frames 2 > "$t/two" || { echo "it stopped too early"; bad=1; }
"$t/stop" frames 5 > "$t/five"; [ $? = 3 ] && grep -q '^stopped: this is unfinished' "$t/five" || { echo "it did not stop where it should:"; cat "$t/five"; bad=1; }
wait $p1 || bad=1; wait $p2 || bad=1; wait $p3 || bad=1; wait $p4 || bad=1; wait $p5 || bad=1; wait $p6 || bad=1
[ $bad = 0 ] && echo "exports are right"; exit $bad
