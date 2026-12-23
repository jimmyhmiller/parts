#!/bin/bash
# Whether every process ends when the program does: at its end, killed at work, and killed in a loop without end.
cd "$(dirname "$0")" || exit 1
t=$(mktemp -d); mkdir -p "$t/build" "$t/src/library"; cp src/library/base.parts "$t/src/library/"; cp build/parts "$t/build/parts-ends"; bad=0
echo '(part play (function (params) nothing (do (var i 0) (while yes (set i (+ i 1))))))' > "$t/loop.parts"
look() { for _ in 1 2 3 4 5 6 7 8 9 10; do sleep 0.1; pgrep -f "$t/build/parts-ends" >/dev/null || { echo "  ok   $1"; return; }; done; echo "  FAIL $1"; pgrep -fl "$t/build/parts-ends"; pkill -9 -f "$t/build/parts-ends"; bad=1; }
"$t/build/parts-ends" tests/balls.parts run 3 | grep -q "3 frames" || { echo "  FAIL it does not run"; bad=1; }; look "nobody is left when it ends"
"$t/build/parts-ends" tests/first.parts test all >/dev/null; look "nor after tests"
"$t/build/parts-ends" "$t/loop.parts" run 1 >/dev/null & sleep 0.5; pgrep -f "$t/build/parts-ends" >/dev/null || { echo "  FAIL it was not at work"; bad=1; }; kill -9 $!; wait $! 2>/dev/null; look "nor when it is killed while a function does not end"
"$t/build/parts-ends" selftest random 3 200 >/dev/null & sleep 0.6; pgrep -f "$t/build/parts-ends" >/dev/null || { echo "  FAIL it was not at work"; bad=1; }; kill -9 $!; wait $! 2>/dev/null; look "nor when it is killed in the middle of tests"
rm -r "$t"; exit $bad
