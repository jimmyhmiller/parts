#!/bin/sh
# Presses random keys in the kinds of two programs, with all that follows, and undoes them.
cd "$(dirname "$0")"; out=$(mktemp -d); n=${1:-1}
for i in $(seq $n $((n+7))); do (./limited.sh 90 build/parts selftest kinds $i ${2:-750} > $out/k$i 2>&1 || echo "exit $?" >> $out/k$i) & done; wait
bad=0; for i in $out/k*; do grep -q ' 0 went wrong' $i || { bad=1; head -c 1500 $i; tail -1 $i; }; done; rm -r "$out"
[ $bad = 0 ] && echo "kinds can change"; exit $bad
