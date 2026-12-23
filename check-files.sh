#!/bin/bash
# What a file says belongs to the program: when it changes, the tests that read it run again, and no others;
# in the window too, while it is open. A file that is not there, or is no text, is a mistake that is pointed at.
cd "$(dirname "$0")" || exit 1
p=$PWD/${PARTS:-build/parts}; t=$(mktemp -d); bad=0
is() { if [ "$2" = "$3" ]; then echo "$1: ok"; else echo "$1: wrong"; echo "  is     $2"; echo "  wanted $3"; bad=1; fi; }
ran() { "$p" "$t/c" test | tail -1 | sed 's/ (.*//'; }
mkdir "$t/c"; "$p" "$t/c" put < tests/shopping.parts; echo '(part other (test (expect 1 1)))' | "$p" "$t/c" put
is missing "$("$p" "$t/c" check | head -1)" "list: there is no file shopping.txt in $t/c"
cp tests/shopping.txt "$t/c/"
is there "$("$p" "$t/c" check)" ''
is first "$(ran)" '3 tests, 0 failed; 3 had to run'
is again "$(ran)" '3 tests, 0 failed; 0 had to run'
touch "$t/c/shopping.txt"
is touched "$(ran)" '3 tests, 0 failed; 0 had to run'
echo 'apples 1' >> "$t/c/shopping.txt"
is changed "$(ran)" '3 tests, 2 failed; 2 had to run'
cp tests/shopping.txt "$t/c/"
is back "$(ran)" '3 tests, 0 failed; 2 had to run'
printf 'apples \377\n' > "$t/c/shopping.txt"
is no-text "$("$p" "$t/c" check | head -1)" 'list: shopping.txt is no text, or it cannot be read'
is while-open "$("$p" selftest file "$t")" 'a file that changes is an edit: ok'
exit $bad
