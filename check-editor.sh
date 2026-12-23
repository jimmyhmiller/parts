#!/bin/sh
# Retypes every part, and presses random keys for four seeds, at the same time.
cd "$(dirname "$0")"; out=$(mktemp -d)
(./limited.sh 60 build/parts selftest retype > $out/r 2>&1 || echo "exit $?" >> $out/r) &
for i in $(seq ${1:-1} $((${1:-1}+3))); do (./limited.sh 60 build/parts selftest keys $i ${2:-20000} > $out/k$i 2>&1 || echo "exit $?" >> $out/k$i) & done; wait
head -c ${3:-7000} $out/r; tail -2 $out/r; for i in $out/k*; do head -c 1500 $i; done; rm -r "$out"
