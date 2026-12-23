#!/bin/bash
# With a build that stops at any access outside of a list, or of memory that was given back: programs typed again,
# random keys and hands, all tests, and what is typed by hand. Only a build like that shows such a thing each time.
cd "$(dirname "$0")" || exit 1
t=$(mktemp -d); mkdir -p "$t/build" "$t/src"; cp -R src/library "$t/src/"; p=$t/build/parts; export PARTS=$p
coil build --debug-checks -o "$p" > "$t/built" 2>&1 || { cat "$t/built"; exit 1; }
one() { n=$1; shift; ./limited.sh 200 "$@" > "$t/$n.txt" 2>&1 || { echo "wrong: $n"; grep -a 'debug-checks\|panic\|TIME LIMIT\|wrong' "$t/$n.txt" | cut -c1-300 | head -5; }; }
{
  for f in examples/nightwatch.parts tests/kinds.parts tests/gathers.parts; do one "retype-$(basename $f)" "$p" selftest retype $f & done
  one keys "$p" selftest keys "${1:-1}" 4000 &
  one kinds "$p" selftest kinds "${1:-1}" 200 &
  one random "$p" selftest random "${1:-1}" &
  one texts "$p" selftest texts "${1:-1}" 500 &
  for f in kinds gathers joined last meeting words; do one "test-$f" "$p" tests/$f.parts test all & done
  (mkdir "$t/h"; "$p" "$t/h" put < examples/nightwatch.parts > /dev/null; one hands "$p" "$t/h" hands "${1:-1}" 400) &
  (./limited.sh 200 ./check-by-hand.sh > "$t/by-hand.txt" 2>&1; grep -v ': ok$' "$t/by-hand.txt" | grep -v '^\([0-9]*\) of \1 ok') &
  wait
} > "$t/all"
cat "$t/all"; [ -s "$t/all" ] && exit 1; echo "nothing outside of what is there"
