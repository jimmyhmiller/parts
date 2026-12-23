#!/bin/sh
# Runs the random comparison for some seeds, four at a time: ./seeds.sh FIRST LAST
cd "$(dirname "$0")"; out=$(mktemp -d)
seq $1 $2 | xargs -P 4 -I{} sh -c "./limited.sh 60 build/parts selftest random {} > $out/{} 2>&1 || echo \"seed {} exit \$?\" >> $out/{}"
for i in $(seq $1 $2); do head -c ${3:-1500} $out/$i; done; rm -r "$out"
