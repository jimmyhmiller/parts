#!/bin/sh
# Types every part of every program there is again, from nothing.
cd "$(dirname "$0")"; bad=0; o=$(mktemp)
for f in examples/nightwatch.parts examples/curve.parts examples/trail.parts bench/guards.parts tests/choices.parts tests/kinds.parts tests/gathers.parts tests/last.parts tests/first.parts tests/meeting.parts; do
  ./limited.sh 60 build/parts selftest retype $f > $o 2>&1 || { bad=1; echo "== $f"; grep -v '^[0-9]*  *\(parts\|dyld\) ' $o | cut -c1-${1:-600}; }
done
rm $o; [ $bad = 0 ] && echo "all of it can be typed"
