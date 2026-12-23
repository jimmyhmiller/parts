#!/bin/bash
# Random keys in several parts by turns, all of it undone and then done again: the codebase and its files
# have to say to the letter what they said before.   check-undo.sh FIRST LAST KEYS
cd "$(dirname "$0")" || exit 1
t=$(mktemp -d)
for i in $(seq "$1" "$2"); do mkdir "$t/$i"; ${PARTS:-build/parts} selftest undo "$i" "$3" "$t/$i" > "$t/$i.txt" 2>&1 || touch "$t/bad" & done
wait
cat "$t"/*.txt; if [ -e "$t/bad" ]; then echo "undoing goes wrong"; else echo "undoing is right"; fi
rm -r "$t"
