#!/bin/bash
# Parts of a kind that is defined in the codebase: they are saved and read again, and only
# the tests that an edit can change run after it, be it of a part or of the kind.
cd "$(dirname "$0")" || exit 1
d=$(mktemp -d); trap 'rm -r "$d"' EXIT; bad=0
want() { [ "$2" = "$3" ] || { echo "$1: $2, and not $3"; bad=1; }; }
ran() { build/parts "$d" test | tail -1 | sed 's/ (.*//'; }
part() { build/parts "$d" show "$1" | awk '/^\(part/{on=1} on{print} on&&/^ *\(uses/{u=1} /\)\)$/&&on&&u{exit}'; }
build/parts "$d" put < tests/kinds.parts
want "at first" "$(ran)" "6 tests, 0 failed; 6 had to run"
want "once more" "$(ran)" "6 tests, 0 failed; 0 had to run"
sed 's/5\.0 3\.0/5.0 4.0/' "$d"/flat~*.part > "$d/new"; build/parts "$d" put < "$d/new"
want "after a point is moved" "$(ran)" "6 tests, 0 failed; 1 had to run"
sed 's/10\.0 0\.8/10.0 0.6/' "$d"/hearing~*.part > "$d/new"; build/parts "$d" put < "$d/new"
want "after a point that tests ask for is moved" "$(ran | sed 's/, .*;/;/')" "6 tests; 5 had to run"
sed 's/10\.0 0\.6/10.0 0.8/' "$d"/hearing~*.part > "$d/new"; build/parts "$d" put < "$d/new"
want "after it is put back" "$(ran | sed 's/;.*//')" "6 tests, 0 failed"
sed 's/if done gives was/if done gives (+ was 1.0)/' "$d"/Curve~*.part > "$d/new"; cmp -s "$d/new" "$d"/Curve~*.part && { echo "the kind was not edited"; bad=1; }
build/parts "$d" put < "$d/new"
want "after the kind is edited" "$(ran | sed 's/.*; //')" "6 had to run"
# The library's machine does what the one that was once built into the compiler did, to the
# last bit: these are what that one came to.
state() { want "$1 after $2 frames" "$(build/parts $1 run $2 | grep '^state')" "state $3"; }
state examples/nightwatch.parts 1 76d460b67ecb5edd
state examples/nightwatch.parts 300 ed6a45363c844c96
state examples/nightwatch.parts 900 3d76397c838302cb
state bench/guards.parts 1 b70ce5e425455e0a
state bench/guards.parts 300 35d0d1004160752b

# What is wrong with a machine is said of it, and where one stops.
cat > "$d/door.parts" <<'P'
(part Door (machine (change h House) (events (event push (params)) (event lock (params)))
  (state Shut (on push (to Open)) (on lock (to Locked)))
  (state Open (on push (to Shut)) (ignore lock))
  (state Locked (ignore lock))
  (state Broken (on push (to Shut)) (ignore lock))))
(part House (shape (field door Door (Door.Shut))))
(part house (one House forever (House)))
(part is-open (function (params (param h House)) yes-no (in Open h)))
(part pushed (test (do (tell push house) (expect (is-open house) yes))))
(part stuck (test (do (tell lock house) (tell push house))))
P
want "what is wrong with a machine" "$(build/parts "$d/door.parts" check | grep '^[A-Z]' | sort)" 'Door: unfinished: Locked has no answer to push: a move, or `(ignore push)`, says what happens
Door: unfinished: nothing moves to Broken'
want "where a machine stops" "$(build/parts "$d/door.parts" test all | grep '^stuck' | sed 's/^.*, in //')" "Door: (state Locked#5 (ignore lock))"

# The forms of a kind can change while there are parts of it. What is written in them stays.
rm -r "$d"; mkdir "$d"; build/parts "$d" put < tests/kinds.parts
kind() { sed "$1" "$d"/Curve~*.part > "$d/new"; cmp -s "$d/new" "$d"/Curve~*.part && { echo "nothing was edited by $1"; bad=1; }; build/parts "$d" put < "$d/new" 2>&1; }
curve() { tr -s ' \n' ' ' < "$(ls "$d"/hearing~*.part)" | sed 's/^(part hearing [0-9a-f]* //'; }
kind 's/point-of/knot/g' > /dev/null
want "after a form is called something else" "$(ran | sed 's/;.*//')" "6 tests, 0 failed"
want "what is written then" "$(curve)" "(curve (knot 0.0 1.0) (knot 10.0 0.8) (knot 20.0 0.0))) "
kind 's/:slots "e e"/:slots "e e e?"/' > /dev/null
want "after there can be more in a form" "$(ran | sed 's/;.*//')" "6 tests, 0 failed"
want "a form that cannot hold less" "$(kind 's/:slots "e e e?"/:slots "e"/; s/:looks "at 0 : 1"/:looks "at 0"/' | grep -c 'is still what it was')" 1
want "what is there of it" "$(ran | sed 's/;.*//')" "6 tests, 0 failed"
want "it is saved as it stands" "$(grep -c '(stands' "$d"/Curve~*.part)" 1
want "a kind that is used" "$(build/parts "$d" remove Curve | sed "s,^[a-z]* ,,")" "is of this kind"
want "a form without end" "$(kind 's/:slots "k:knot\*"/:slots "k:curve"/' | grep -c 'without end')" 1
want "tests when a kind is wrong" "$(ran | sed 's/;.*//')" "6 tests, 0 failed"

# Values with names, after something else in a form; and a form that would leave them no place.
rm -r "$d"; mkdir "$d"; cat > "$d.parts" <<'P'
(part Order (kind
  (holds
    (form order :slots "k:line*" :looks "0*" :new "(order)" :is "part" :says "what somebody wants")
    (form line :slots "e k:give*" :looks "0 1," :new "(line ?)" :typed "line" :place "l" :says "one thing of it"))
  (means (gives call (function (params) number (do (var sum 0.0) (for-each line 0 (set sum (+ sum (the 0)))) sum))))))
(part lunch (order (line 2.0 :size 3.0 :big yes) (line 4.0)))
(part lunch-is (test (expect (lunch) 6.0)))
P
build/parts "$d" put < "$d.parts"; rm "$d.parts"
order() { tr -s ' \n' ' ' < "$(ls "$d"/lunch~*.part)" | sed 's/^(part lunch [0-9a-f]* //'; }
want "named values after something else" "$(ran | sed 's/;.*//')" "1 tests, 0 failed"
want "how they are written" "$(order)" "(order (line 2.0 :size 3.0 :big yes) (line 4.0))) "
sed 's/:slots "e k:give\*"/:slots "e e e"/; s/:looks "0 1,"/:looks "0"/' "$d"/Order~*.part > "$d/new"; cmp -s "$d/new" "$d"/Order~*.part && { echo "the order was not edited"; bad=1; }
want "a form with no place for named values" "$(build/parts "$d" put < "$d/new" 2>&1 | grep -c 'is still what it was')" 1
want "how they are written then" "$(order)" "(order (line 2.0 :size 3.0 :big yes) (line 4.0))) "

# A template can say the type of a function that takes nothing.
rm -r "$d"; mkdir "$d"; build/parts "$d" put <<'P'
(part Fixed (kind
  (holds (form fixed :slots "y e" :looks "0 : 1" :new "(fixed ? ?)" :is "part" :says "a value, by a call"))
  (means (gives call (function (params) (the 0) (the 1))))))
(part three (fixed whole 3))
(part three-is (test (expect (three) 3)))
P
want "a type that is written in the part" "$(ran | sed 's/;.*//')" "1 tests, 0 failed"
want "how such a function is written" "$(grep -c '(params) *$\|(function (params) (the 0) (the 1))' "$d"/Fixed~*.part)" 1

# What a kind draws of a part, and what is dragged there: each in a codebase of its own.
pictures=${PICTURES:-$(mktemp -d)}
drag() { # NAME FILE PART WANTED STEPS…
  local n=$1 f=$2 p=$3 w=$4 c; shift 4; c=$(mktemp -d)
  { build/parts "$c" put < "$f"; build/parts "$c" shot "$pictures/$n.png" "type:$p" key:enter "$@"; build/parts "$c" show "$p"; } 2>&1 | tr -s ' \n' ' ' | grep -qF "$w" && echo "ok $n" || echo "$n: no $w"
}
{
  drag no-hand tests/kinds.parts hearing "(point-of 10.0 0.8) (point-of 20.0 0.0)" drag:164,190,194,184 &
  drag point tests/kinds.parts hearing "(point-of 0.0 1.0) (point-of 13.0 0.5) (point-of 20.0 0.0)" drag:164,154,194,184 &
  drag undone-at-once tests/kinds.parts hearing "(point-of 0.0 1.0) (point-of 10.0 0.8) (point-of 20.0 0.0)" drag:164,154,194,184 key:cmd-z &
  drag in-sight tests/kinds.parts hearing "(point-of 23.6 1.1)" drag:64,134,300,60 &
  drag round examples/curve.parts knob "(dial 1.57 5)" drag:164,184,114,234 &
  drag far-round examples/curve.parts knob "(dial 3.05 5)" drag:164,184,30,190 &
  drag count examples/curve.parts knob "(dial 0.0 8)" drag:124,254,166,250 &
  wait
} > "$d/drags"
want "what was dragged" "$(grep -v '^ok' "$d/drags")" ""
# A kind that draws wrong takes only the picture away. In another process: so nothing here can stop.
sed '/^  (looks/,/^  (hands/{/^  (hands/!d;}' tests/kinds.parts > "$d/plain"
look() { # NAME WHAT-IT-DRAWS
  local c; c=$(mktemp -d); awk -v l="  (looks $2)" '/^  \(hands/{print l} {print}' "$d/plain" > "$c.parts"
  { build/parts "$c" put < "$c.parts"; build/parts "$c" shot "$pictures/$1.png" type:hearing key:enter key:back type:7 key:enter; build/parts "$c" show hearing; build/parts "$c" test; } 2>&1 | tr -s ' \n' ' ' > "$c.says"
  grep -qF "(curve (point-of 0.7" "$c.says" && grep -qF "0.908 is not 0.900" "$c.says" && echo "ok $1" || { echo "$1:"; head -c 600 "$c.says"; }
}
{
  look endless '(while yes (do (draw-disc (at 5.0 5.0) 2.0 (rgb 0.0 0.0 0.0)) (clear frame)))' &
  look halts '(halt "not today")' &
  look unfinished '(draw-disc ? 4.0 (rgb 0.0 0.0 0.0))' &
  look mistaken '(draw-disc 1.0 4.0 (rgb 0.0 0.0 0.0))' &
  look too-many '(var i 0) (while (< i 9000) (do (draw-disc (at 5.0 5.0) 2.0 (rgb 0.0 0.0 0.0)) (set i (+ i 1))))' &
  look nothing-there '(for-each point-of 0 (draw-number (at 10.0 20.0) 14.0 (the 5) (rgb 0.0 0.0 0.0)))' &
  wait
} > "$d/looks"
want "parts whose kind draws wrong" "$(grep -v '^ok' "$d/looks")" ""
want "how many were tried" "$(cat "$d/drags" "$d/looks" | wc -l | tr -d ' ')" 13

# The picture of a machine: the box of the state that the guards are in is filled, the others are white.
lit() { # NAME FILE: the colors within the three boxes of Watch
  local c; c=$(mktemp -d); build/parts "$c" put < "$2"; build/parts "$c" shot "$pictures/$1.png" type:Watch key:enter key:escape
  magick "$pictures/$1.png" -format '%[hex:p{320,442}] %[hex:p{700,442}] %[hex:p{1060,442}]' info: | sed 's/\([0-9A-F]\{6\}\)FF/\1/g'
}
sed 's/(Watch.Patrolling)/(Watch.Suspicious :where (at 0.0 0.0))/' examples/nightwatch.parts > "$d/heard.parts"
cmp -s "$d/heard.parts" examples/nightwatch.parts && { echo "the guards still start patrolling"; bad=1; }
lit patrolling examples/nightwatch.parts > "$d/lit1" & lit suspicious "$d/heard.parts" > "$d/lit2" & wait
want "the machine's picture while the guards patrol" "$(cat "$d/lit1")" "FFF2DE FFFFFF FFFFFF"
want "the machine's picture when they start suspicious" "$(cat "$d/lit2")" "FFFFFF FFF2DE FFFFFF"

[ $bad = 0 ] && echo "kinds are right"; exit $bad
