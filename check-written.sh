#!/bin/bash
# What a program writes: only when it is played, only beside itself, and what it is told when that did not go well.
cd "$(dirname "$0")" || exit 1
p=$PWD/build/parts; t=$(mktemp -d); bad=0
must() { if [ "$2" = "$3" ]; then echo "$1: ok"; else echo "$1: wrong"; echo "  is     $2"; echo "  wanted $3"; bad=1; fi; }
cp tests/shopping.parts tests/shopping.txt "$t/"; cd "$t" || exit 1; sums=$'apples: 8\npears: 4'
must "nothing is unfinished" "$("$p" shopping.parts check)" ""; "$p" shopping.parts test all > said; must "a test writes nothing" "$(ls | tr '\n' ' ')" "said shopping.parts shopping.txt "
"$p" shopping.parts run 3 > said; must "run writes it" "$(cat sums.txt)" "$sums"
mkdir out; "$p" shopping.parts export "$t/out/sums" > said; rm sums.txt
(cd out && ./sums frames 3 > said); must "an exported program writes it to where it was started" "$(cat out/sums.txt; ls sums.txt 2>&1)" "$sums"$'\n'"ls: sums.txt: No such file or directory"
# names: what is said, what the program is told in the next frame, and that nothing is there that was not before
one() { mkdir "$t/$1"; cd "$t/$1" || exit 1
  echo "(part told (one text forever \"\"))(part play (function (params) nothing (do (set told file-trouble) (write-file $2 \"x\"))))" > p.parts
  must "$1" "$("$p" p.parts run 2 | grep 'not written\|^told' | tr '\n' '|')$(ls | tr '\n' ' ')" "$3"; cd "$t" || exit 1; }
one no-folder '"out/a.txt"' 'out/a.txt was not written: there is no folder out|told = "out/a.txt was not written: there is no folder out"|p.parts '
one outside '"../a.txt"' '../a.txt was not written: no part of its name can begin with a .|told = "../a.txt was not written: no part of its name can begin with a ."|p.parts '
one from-the-top "\"$t/a.txt\"" "$t/a.txt was not written: it is to be beside the program, without a / before it|told = \"$t/a.txt was not written: it is to be beside the program, without a / before it\"|p.parts "
one the-program '"p.parts"' 'p.parts was not written: a program is kept in files of that kind|told = "p.parts was not written: a program is kept in files of that kind"|p.parts '
one no-name '""' 'a file was not written: it has no name|told = "a file was not written: it has no name"|p.parts '
one fine '"a.txt"' 'told = ""|a.txt p.parts '
# in the window: nothing when it is only opened, and nothing when what was played is gone back to and done again
mkdir "$t/again"; cd "$t/again" || exit 1
echo '(part n (one whole forever 0))(part play (function (params) nothing (do (set n (+ n 1)) (write-file "n.txt" (+ "" n)))))' > ../n.parts
begin() { mkdir "$1"; "$p" "$1" put < ../n.parts > /dev/null; f=$1; shift; "$p" "$f" shot "$f.png" "$@" > /dev/null 2>&1; }
begin opened frames:5; must "opening it writes nothing" "$(ls opened | grep txt)" ""
begin played key:cmd-p frames:20 key:cmd-p; begin gone-back key:cmd-p frames:20 key:cmd-p key:left key:left key:left key:left key:left key:left key:cmd-shift-p frames:2 key:cmd-p
must "going back and doing it again writes nothing" "$(cat gone-back/n.txt)" "$(cat played/n.txt)"; must "but playing does" "$([ "$(cat played/n.txt)" -gt 15 ] && echo yes)" yes; cd "$t" || exit 1
[ ! -e "$t/a.txt" ] || { bad=1; echo "a.txt is outside"; }
[ $bad = 0 ] && echo "written as it should"; exit $bad
