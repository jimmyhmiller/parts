#!/bin/bash
# Everything there is to check, side by side; says only what went wrong, and at the end how long it took.
cd "$(dirname "$0")" || exit 1
t=$(mktemp -d); cat examples/nightwatch.parts tests/journey.parts > "$t/game.parts"
check() { name=$1; want=$2; shift 2; ("$@" > "$t/$name" 2>&1; if grep -Eq "$want" "$t/$name"; then echo "ok   $name"; else echo "FAIL $name"; tail -${LINES_SHOWN:-12} "$t/$name"; fi) & }
start=$(date +%s)
check first '^2[0-9] tests, 5 failed' build/parts tests/first.parts test all          # five are meant to fail
check first-fast '^2[0-9] tests, 5 failed' build/parts tests/first.parts test fast
check game '^9 tests, 0 failed' build/parts "$t/game.parts" test all
check game-fast '^9 tests, 0 failed' build/parts "$t/game.parts" test fast
check live 'goes on after an edit' build/parts selftest live
check tables '^fast 150 tests, 0 failed' ./check-tables.py "${1:-1}"
check choices '^11 tests, 1 failed' build/parts tests/choices.parts test fast          # one is meant to
check gathers '^18 tests, 0 failed' build/parts tests/gathers.parts test all
check gathers-fast '^18 tests, 0 failed' build/parts tests/gathers.parts test fast
check last '^11 tests, 0 failed' build/parts tests/last.parts test all
check last-fast '^11 tests, 0 failed' build/parts tests/last.parts test fast
check lasts ' 0 wrong' build/parts selftest lasts "${1:-1}" 3000
check export 'exports are right' ./check-export.sh
check kinds 'kinds are right' ./check-kinds.sh
check ends 'middle of tests' ./check-ends.sh
check retype 'all of it can be typed' ./retype.sh
check editor 'seed 4: .* 0 went wrong' ./check-editor.sh
check changing 'kinds can change' ./check-changing-kinds.sh "${1:-1}"
check unfinished ', 0 stopped it' ./check-unfinished.py
check seeds 'seed 4: 100 edits, 0 diff' ./seeds.sh 1 4 600
wait
check access '^nothing outside' ./check-access.sh "${1:-1}"
check by-hand '^70 of 70 ok' ./check-by-hand.sh
check runs '^12 tests, 0 failed' build/parts tests/runs.parts test all
check runs-fast '^12 tests, 0 failed' build/parts tests/runs.parts test fast
check meeting '^10 tests, 0 failed' build/parts tests/meeting.parts test all
check meeting-fast '^10 tests, 0 failed' build/parts tests/meeting.parts test fast
check near '^ok' ./check-near.sh 150 "$((${1:-1} * 1000))"
check names '^ok' ./check-names.py
check words '^17 tests, 0 failed' build/parts tests/words.parts test all
check words-fast '^17 tests, 0 failed' build/parts tests/words.parts test fast
check joined '^13 tests, 0 failed' build/parts tests/joined.parts test all
check joined-fast '^13 tests, 0 failed' build/parts tests/joined.parts test fast
check kept ' 0 wrong' build/parts selftest texts "${1:-1}" 2000
check files 'while-open: ok' ./check-files.sh
check texts '^ok 1500' ./check-words.py ${1:-1} 300
check guide ' 0 wrong' ./check-guide.py
check undo 'undoing is right' ./check-undo.sh "${1:-1}" "$((${1:-1} + 5))" 300
check killed ' 0 wrong' ./check-killed.py "${1:-1}" 16
check hands "^hand $((${1:-1} + 4)): .* 0 wrong" ./check-hands.sh "$((${1:-1} + 1))" 500 examples/nightwatch.parts
wait
grep -h 'FAIL\|[1-9][0-9]* differences\|[1-9][0-9]* went wrong\|^panic' "$t"/*
echo "$(($(date +%s) - start)) s"; rm -r "$t"
