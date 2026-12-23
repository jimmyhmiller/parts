#!/bin/bash
# Makes things from nothing with the keys someone would press, and compares what is there then.
cd "$(dirname "$0")"; t=$(mktemp -d); p=${PARTS:-build/parts}
by() {   # by NAME PART WANTED STEPS…
  n=$1 part=$2 want=$3; shift 3; mkdir "$t/$n"
  $p "$t/$n" shot "${PICTURES:-$t}/$n.png" "$@" > "$t/$n.out" 2>&1 || echo "$n: ended with $?"
  got=$($p "$t/$n" show "$part" | sed '1d;/^  (uses/,$d;/^used by/,$d' | tr -s ' \n' ' ' | sed 's/^ //;s/ $//')
  # of a part that uses nothing, the bracket that ends it is still there
  $p "$t/$n" show "$part" | grep -q '^  (uses' || got=${got%)}
  if [ "$got" = "$want" ]; then echo "$n: ok"; else echo "$n: wrong"; echo "  is     $got"; echo "  wanted $want"; fi; }
(rows="type:balls key:down key:down key:down key:enter"
by holes play '(function nothing (draw-disc (at 1 2) ? ?))' type:play key:enter type:draw-disc key:enter 'type:at(1,2)' key:enter &
by offered play '(function nothing (draw-disc (at 1 2) ? ?))' type:play key:enter type:draw-d key:enter 'type:at(1,2)' key:enter &
by lines play '(function nothing (do (let x 5) (draw-disc (at x 1) 2 (rgb 1 0 0)) ?))' type:play key:enter 'type:let x = 5' key:enter 'type:draw-disc(at(x,1),2,rgb(1,0,0))' key:enter &
by comma balls '(collection Ball forever (stored rows) (rows (Ball :at (at 1 2) :size 3) (Ball :at (at 4 5) :size 6)))' $rows 'type:at=at(1,2),size=3' key:enter 'type:at(4,5),6' key:enter key:enter &
by tab balls '(collection Ball forever (stored rows) (rows (Ball :at (at 1 2) :size 3) (Ball :at (at 4 5) :size 6)))' $rows 'type:at=at(1,2)' key:tab 'type:size=3' key:enter 'type:at(4,5)' key:tab type:6 key:enter key:enter &
by named balls '(collection Ball forever (stored rows) (rows (Ball :at (at 1 2) :size 3) (Ball :at (at 4 5) :size 6)))' $rows 'type:at=at(1,2),size=3' key:enter 'type:size=6' key:tab 'type:at(4,5)' key:enter key:enter &
by machine Light '(machine (change l Lamp) (state Red#1 (after 2 (to Green))) (state Green#2 (after 3 (to Red))))' 'type:shape Lamp' key:enter 'type:at:point' key:enter key:enter key:escape 'type:machine Light' key:enter type:l key:tab type:Lamp key:tab type:Red key:enter 'type:after 2 Green' key:enter key:enter type:Green key:enter 'type:after 3 Red' key:enter &
by fields Lamp '(shape (field at#1 point) (field size#2 number 3))' type:Lamp key:down key:enter 'type:at:point' key:enter 'type:size:number=3' key:enter key:escape &
by light lamp '(one Lamp forever (Lamp :mode (make Light.Red)))' 'type:shape Lamp' key:enter 'type:mode:Light' key:enter key:escape 'type:machine Light' key:enter type:l key:tab type:Lamp key:tab type:Red key:enter 'type:after 1 Green' key:enter key:enter type:Green key:enter 'type:after 1 Red' key:enter key:escape 'type:cell lamp' key:enter type:Lamp key:tab type:forever key:tab 'type:Lamp(Light.Red)' key:escape 'type:function play' key:enter 'type:step lamp' key:enter 'type:if lamp.mode is Red' key:tab 'type:draw-disc(at(100,100),20,rgb(1,0,0))' key:tab 'type:draw-disc(at(100,200),20,rgb(0,1,0))' key:escape key:space &
by whole play '(function nothing (pipe (from b balls) (each (draw-disc (. b at) (. b size) (rgb 1 0 0)))))' $rows 'type:at=at(100,100),size=9' key:enter 'type:at(200,50),20' key:enter key:enter key:escape type:play key:enter 'type:from b in balls' key:enter type:each key:enter 'type:draw-disc(b.at,b.size,rgb(1,0,0))' key:enter key:escape key:space &
by gather best '(gather (params (param x number)) number (keeps (field so#1 number 0.0)) (adds (set so (+ so x))) so)' 'type:gather best' key:enter type:x:number key:tab type:number key:tab type:so:number=0.0 key:enter 'type:so:so+x' key:tab type:so key:enter &
by kept balls '(collection Ball forever (stored columns 30) (rows (Ball :size 3)))' $rows 'type:size=3' key:enter key:enter click:326,156 type:30 key:enter click:183,156 &
made='(do (add balls (Ball :at pointer :size 6)) (pipe (range i 0 5) (each (draw-disc pointer i (rgb 1 0 0))))))'
by reads play "(function nothing $made" $rows 'type:at = at(1, 2), size = 3' key:enter key:enter key:escape type:play key:enter 'type:add to balls : Ball(at = pointer, size = 6)' key:enter 'type:range i from 0 to 5' key:enter type:each key:enter 'type:draw-disc(pointer,i,rgb(1,0,0))' &
by brackets play "(function nothing $made" $rows 'type:at=at(1,2),size=3' key:enter key:enter key:escape type:play key:enter 'type:add(balls,Ball(size=6,at=pointer))' key:enter 'type:range i 0 5' key:enter type:each key:enter 'type:draw-disc(pointer,i,rgb(1,0,0))' &
counts='type:cell score'; cell="key:enter type:whole key:tab type:0 key:escape"
by cell score '(one whole forever 0)' "$counts" $cell &
by set play '(function nothing (do (set score (+ score 1)) (if (> score 10) (set score 0)) (set score (+ score 2))))' "$counts" $cell type:play key:enter 'type:score = score + 1' key:enter 'type:if score > 10 then score = 0' key:enter key:enter 'type:score = score + 2' key:enter key:escape &
by else play '(function nothing (do (var on yes) (if (= on no) (set on no) (set on yes)) (let same (= on no))))' type:play key:enter 'type:var on = yes' key:enter 'type:if on = no then on = no else on = yes' key:enter key:enter 'type:let same = on = no' key:enter key:escape &
by inputs f '(function (params (param x number) (param y number)) number (+ (* x 2) y))' 'type:function f' key:enter 'type:(x: number, y: number) number' key:tab 'type:x * 2 + y' key:enter key:escape &
by input f '(function (params (param x number)) number (if (> x 1) 2 3))' 'type:function f' key:enter 'type:x: number' key:tab type:number key:tab 'type:if x > 1 then 2 else 3' key:escape &
by remove play '(function nothing (pipe (from b balls) (each (set (. b n) (+ (. b n) 1)) (if (> (. b n) 9) (remove b)))))' $rows 'type:at=at(1,2),n=1' key:enter key:enter key:escape type:play key:enter 'type:from b in balls' key:enter type:each key:enter 'type:b.n = b.n + 1' key:enter 'type:if b.n > 9 then remove b' key:escape &
by else-line play '(function nothing (do (if (> score 10) (do (set score 0) (set score (+ score 1))) (set score 5)) (set score (- score 2))))' "$counts" $cell type:play key:enter 'type:if score > 10' key:enter 'type:score = 0' key:enter 'type:score += 1' key:enter 'type:else score = 5' key:enter key:enter 'type:score -= 2' key:escape &
by elsewhere play '(function nothing (do (var on yes) (pipe (range i 0 5) (each (if (= on yes) (set on no))))))' type:play key:enter 'type:var on = true' key:enter 'type:for i in 0 to 5' key:enter type:each key:enter 'type:if on = true then on = false' key:escape &
by struct S '(shape (field a#1 whole) (field b#2 yes-no))' 'type:struct S' key:enter type:a:int key:enter 'type:b: bool' key:enter key:escape &
three="type:play key:enter type:score=1 key:enter type:score=2 key:enter type:score=3"
by away play '(function nothing (do (set score 1) (set score 3)))' "$counts" $cell $three key:up key:delete key:delete key:escape &
by wider play '(function nothing (do (set score 1) (set score 3)))' "$counts" $cell $three key:up key:shift-up key:delete key:delete key:escape &
by signs play '(function nothing (do (var x 3) (set x (mod x 2)) (let y (or (and (!= x 4) (not (= x 5))) (> x (mod (neg x) 3))))))' type:play key:enter 'type:var x = 3' key:enter 'type:x %= 2' key:enter 'type:let y = x != 4 && !(x == 5) || x > -x % 3' key:escape &
by expect grows '(test (expect (+ (grow 2) 1) 6))' 'type:function grow' key:enter 'type:x: number' key:tab type:number key:tab 'type:x * 2 + 1' key:enter key:escape 'type:test grows' key:enter 'type:assert grow(2) + 1 == 6' key:enter key:escape &
by states Door '(machine (change d Ball) (state Closed#1 (on knock (to Open)) (on push (to Open))) (state Open#2 (after 2 (to Closed))) (state Broken#3))' 'type:shape Ball' key:enter 'type:n: whole' key:enter key:escape 'type:machine Door' key:enter type:d key:tab type:Ball key:tab 'type:Closed on knock Open' key:enter 'type:on push Open' key:enter 'type:Open after 2 Closed' key:enter 'type:state Broken' key:escape &
by one-line play '(function nothing (do (if (> score 1) (set score 0) (set score 9)) (if (> score 2) (do (set score (- score 1)) (set score (* score 3)))) (set score 3)))' "$counts" $cell type:play key:enter 'type:if score > 1 then score = 0' key:enter 'type:else score = 9' key:enter 'type:if score > 2 then' key:enter 'type:score -= 1' key:enter 'type:score *= 3' key:enter key:enter 'type:score = 3' key:escape &
by either f '(function (params (param x number)) number (if (> x 1) 2 3))' 'type:function f' key:enter 'type:x: number' key:tab type:number key:tab 'type:if x > 1 then 2' key:enter type:3 key:escape &
lamp=('type:shape Lamp' key:enter 'type:mode: Light' key:enter key:escape 'type:machine Light' key:enter type:l key:tab type:Lamp key:tab)
# an event is said where the states are, before or after them
by event-first Light '(machine (change l Lamp) (events (event press#2)) (state Red#1 (after 2 (to Green))) (state Green#3 (after 3 (to Red)) (on press (to Red))))' "${lamp[@]}" 'type:event press' key:enter 'type:Red after 2 Green' key:enter 'type:Green after 3 Red' key:enter 'type:on press Red' key:escape &
by event-later Light '(machine (change l Lamp) (events (event press#2) (event hit#3)) (state Red#1 (after 2 (to Green))) (state Blue#4 (after 1 (to Red))))' "${lamp[@]}" 'type:Red after 2 Green' key:enter 'type:event press' key:enter 'type:event hit' key:enter 'type:Blue after 1 Red' key:escape &
# expecting something that is a yes or no is expecting a yes
by holds t '(test (do (expect (> 3 2) yes) (expect (> 3 4) no)))' 'type:test t' key:enter 'type:expect 3 > 2' key:enter 'type:expect 3 > 4 to be no' key:escape &
# a kind, with all that it has; and a part of it, called in a test
dial=('type:kind Dial' key:enter type:number key:tab 'type:the 0 * 2' key:enter)
by kind Dial '(kind (holds (form dial :slots "e" :looks "0" :new "(dial ?)" :is "part" :says "")) (means (gives call (function number (* (the 0) 2)))) (looks (draw-disc (at 60 60) (the 0) (rgb 1 0 0))) (hands (hand (at (the 0) 20) (the 0))) (checks (gap "too far")))' "${dial[@]}" type:looks key:enter 'type:draw-disc(at(60,60), the 0, rgb(1,0,0))' key:enter type:hands key:enter 'type:hand at(the 0, 20)' key:tab 'type:the 0' key:enter type:checks key:enter 'type:gap "too far"' key:escape &
by of-a-kind t '(test (expect (knob) 8))' "${dial[@]}" key:escape 'type:dial knob' key:enter type:4 key:escape 'type:test t' key:enter 'type:expect knob() = 8' key:escape &
# what cannot go on so stays as it was typed
by words f '(function whole (wrong "foo bar baz"))' 'type:function f' key:enter type:whole key:tab 'type:foo bar baz' key:escape &
by bare Dial '(kind (holds (form dial :slots "e" :looks "0" :new "(dial ?)" :is "part" :says "")) (means (gives call (function number (* (the 0) 2)))) (checks (wrong "if the 0 > 9") (gap "far")))' "${dial[@]}" type:checks key:enter 'type:if the 0 > 9' key:enter 'type:gap "far"' key:escape &
# whoever comes back to a card is where they left it; and a type keeps all that was typed there
by back f '(function (params (param d number)) yes-no (< (- d 3) 80))' 'type:function f' key:enter 'type:d: number' key:tab type:yes-no key:tab 'type:d - 3 < 50' key:escape type:f key:enter type:80 key:escape &
by asks t '(test (do (expect (f 1) yes) (expect (f 9) no)))' 'type:function f' key:enter 'type:d: number' key:tab type:yes-no key:tab 'type:d < 5' key:escape 'type:test t' key:enter 'type:expect f(1)' key:enter 'type:expect f(9) = no' key:escape &
by no-type f '(function (params (param d number)) (wrong "seen + = 1") (+ d 1))' 'type:function f' key:enter 'type:d: number' key:tab 'type:seen += 1' key:tab 'type:d + 1' key:escape &
# a whole small game: catch what falls
by game play '(function nothing (do (if (. held left) (set basket (- basket 6))) (if (. held right) (set basket (+ basket 6))) (pipe (from d drops) (each (set (. (. d at) y) (+ (. (. d at) y) (. d speed))) (if (and (> (. (. d at) y) 370) (< (abs (- (. (. d at) x) basket)) 50)) (set score (+ score 1))) (if (> (. (. d at) y) 400) (set (. d at) (at (between 0 640) 0))) (draw-disc (. d at) 10 (rgb 0.3 0.6 1)))) (draw-box (at (- basket 50) 380) (at 100 12) (rgb 1 1 1)) (draw-number (at 20 20) 24 score (rgb 1 1 1))))' \
  'type:cell score' key:enter type:number key:tab type:0 key:escape 'type:cell basket' key:enter type:number key:tab type:400 key:escape \
  'type:rows drops' key:enter 'type:at = at(100, 0), speed = 3' key:enter 'type:at(300, -100), 4' key:enter key:enter key:escape type:play key:enter \
  'type:if held.left then basket -= 6' key:enter 'type:if held.right then basket += 6' key:enter 'type:for d in drops' key:enter type:each key:enter 'type:d.at.y += d.speed' key:enter \
  'type:if d.at.y > 370 && abs(d.at.x - basket) < 50 then score += 1' key:enter 'type:if d.at.y > 400 then d.at = at(random(0, 640), 0)' key:enter 'type:draw-disc(d.at, 10, rgb(0.3,0.6,1))' key:enter key:enter \
  'type:draw-box(at(basket - 50, 380), at(100, 12), rgb(1,1,1))' key:enter 'type:draw-number(at(20,20), 24, score, rgb(1,1,1))' key:escape key:cmd-p frames:60 &
near() {   # cards that are opened one after another are beside each other, also large ones
  mkdir "$t/near"; $p "$t/near" put < examples/curve.parts
  $p "$t/near" shot "${PICTURES:-$t}/near.png" type:hearing key:enter key:escape type:knob key:enter key:escape type:Dial key:enter key:escape > "$t/near.out" 2>&1
  far=$(awk '$1 != "view" {n++; if ($2>3000||$2<-3000||$3>3000||$3<-3000) f++} END{print n+0, f+0}' "$t/near/.canvas")
  if [ "$far" = "3 0" ]; then echo "near: ok"; else echo "near: wrong"; echo "  cards, and how many are far away: $far"; fi; }
mkdir "$t/shopping"; cp tests/shopping.txt "$t/shopping/"
of_file() {   # a program that adds up what a file says, typed from nothing, and its test
  $p "$t/shopping" shot "${PICTURES:-$t}/shopping.png" 'type:cell list' key:enter type:text key:tab 'type:file("shopping.txt")' key:escape \
    'type:function amount-of' key:enter 'type:line: text' key:tab type:whole key:tab 'type:let gap = place-of(line, " ", 0)' key:enter 'type:whole-in(cut(line, gap + 1, length(line)))' key:escape \
    'type:function total' key:enter 'type:what: text' key:tab type:whole key:tab 'type:for line in lines(list)' key:enter 'type:where has-at(line, 0, what)' key:enter 'type:sum amount-of(line)' key:escape \
    'type:test totals' key:enter 'type:expect total("apples") = 8' key:enter 'type:expect total("plums") = 0' key:escape > "$t/shopping.out" 2>&1
  says=$($p "$t/shopping" check; $p "$t/shopping" test all | sed 's/;.*//')
  if [ "$says" = "1 tests, 0 failed" ]; then echo "shopping: ok"; else echo "shopping: wrong"; echo "  $says"; fi; }
of_file &
by breaks n '(function whole (pipe (from w (pieces "a\tb" "\t")) (count)))' 'type:function n' key:enter type:whole key:tab 'type:for w in pieces("a\tb", "\t")' key:enter type:count key:escape &
by renamed play '(function nothing (set points (+ points 1)))' 'type:cell score' key:enter type:whole key:tab type:0 key:escape type:play key:enter 'type:score += 1' key:escape key:cmd-k type:score key:enter key:shift-cmd-r type:points key:enter key:escape &
undone() {   # deleting a part and naming it anew are undone like anything else, also after it was saved
  mkdir "$t/undone"; $p "$t/undone" put < examples/nightwatch.parts; $p "$t/undone" shot "$t/undone0.png" key:escape > "$t/undone.out" 2>&1; cp -R "$t/undone" "$t/undone-was"
  go() { $p "$t/undone" shot "${PICTURES:-$t}/undone.png" "$@" >> "$t/undone.out" 2>&1; diff -rq -x .canvas -x .outcomes "$t/undone" "$t/undone-was" > "$t/undone.diff" 2>&1 || { bad="$bad; $1 $2: $(head -3 "$t/undone.diff")"; }; }
  bad=
  go key:cmd-k type:walk key:enter key:cmd-back key:cmd-z
  go key:cmd-k type:walk key:enter key:shift-cmd-r type:goes key:enter key:cmd-z
  go key:cmd-k type:walk key:enter key:shift-cmd-r type:goes key:enter key:cmd-back key:cmd-z key:cmd-z key:shift-cmd-z key:cmd-z
  go key:cmd-k type:coins key:enter key:cmd-back key:cmd-k type:walk key:enter key:shift-cmd-r type:goes key:enter key:cmd-z key:escape key:cmd-z
  go key:cmd-k type:walk key:enter key:down key:back key:escape key:cmd-z
  if [ -z "$bad" ]; then echo "undone: ok"; else echo "undone: wrong$bad"; fi; }
undone &
by hidden-word f '(function (params (param from point)) (row balls) (pipe (from b balls) (least (distance (. b at) from))))' $rows 'type:at=at(1,2),n=1' key:enter key:enter key:escape 'type:function f' key:enter 'type:from: point' key:tab 'type:row balls' key:tab 'type:for b in balls' key:enter 'type:least distance(b.at, from)' key:escape &
by same-shape gems '(collection Gem forever (stored rows) (rows (Gem :at (at 10 20) :worth 5)))' 'type:shape Gem' key:enter 'type:at: point' key:enter 'type:worth: whole = 1' key:enter key:escape 'type:rows gems' key:enter 'type:at = at(10, 20), worth = 5' key:enter key:enter key:escape &
table() { n=$1 want=$2 gives=$3; shift 3; by "$n" f "$want" 'type:choice Mood' key:enter type:calm key:enter type:angry key:enter key:escape 'type:cell c' key:enter type:whole key:tab type:0 key:escape \
  'type:function f' key:enter 'type:m: Mood' key:tab "type:$gives" key:tab 'type:table m' key:tab type:calm key:tab "$@" key:escape; }
table table-gives '(function (params (param m Mood)) number (table (when m) (case (cells (is calm)) 1) (case (cells (is angry)) 3)))' number type:1 key:enter type:angry key:tab type:3 &
table table-does '(function (params (param m Mood)) nothing (table (when m) (case (cells (is calm)) (do (set c 1) (set c (+ c 2)))) (case (cells (is angry)) (set c 0))))' nothing 'type:c = 1' key:enter 'type:c += 2' key:enter key:enter type:angry key:tab 'type:c = 0' &
by after-count t '(test (do (let n (pipe (from b balls) (count))) (expect n 1)))' $rows 'type:at=at(1,2),n=1' key:enter key:enter key:escape 'type:test t' key:enter 'type:let n = from b in balls' key:enter type:count key:enter 'type:expect n = 1' key:escape &
by just-count f '(function whole (pipe (from b balls) (count)))' $rows 'type:at=at(1,2),n=1' key:enter key:enter key:escape 'type:function f' key:enter type:whole key:tab 'type:from b in balls' key:enter type:count key:enter key:escape &
by joined label '(function (params (param n whole)) text (+ (+ "score " n) "!"))' 'type:function label' key:enter 'type:n: whole' key:tab type:text key:tab 'type:"score " + n + "!"' key:escape &
by sets-in-test t '(test (do (set score 9) (if (= score 9) (set score 10)) (expect score 10)))' 'type:cell score' key:enter type:whole key:tab type:0 key:escape 'type:test t' key:enter 'type:score = 9' key:enter 'type:if score = 9 then score = 10' key:enter 'type:expect score = 10' key:escape &
by still-compares t '(test (= score 0))' 'type:cell score' key:enter type:whole key:tab type:0 key:escape 'type:test t' key:enter 'type:score = 0' key:enter key:escape &
by own-names g '(function whole (pipe (from l lines) (sum list)))' 'type:cell list' key:enter type:whole key:tab type:1 key:escape 'type:lines' key:down key:down key:down key:enter 'type:n = 1' key:enter key:enter key:escape 'type:function g' key:enter type:whole key:tab 'type:from l in lines' key:enter 'type:sum list' key:escape &
# a machine typed as it reads on its card, and with the states said first
by machine-reads Door '(machine (change g whole) (events (event opened#2) (event closed#3)) (state Shut#1 (on opened (to Open))) (state Open#4 (on closed (to Shut))))' 'type:machine Door' key:enter 'type:g: whole' key:enter 'type:event opened' key:enter 'type:event closed' key:enter 'type:state Shut' key:enter 'type:on opened go Open' key:enter 'type:state Open' key:enter 'type:on closed go to Shut' key:escape &
by machine-first Door '(machine (change ? ?) (events (event opened#1)) (state Shut#2 (on opened (to Open))))' 'type:machine Door' key:enter 'type:event opened' key:enter 'type:state Shut' key:enter 'type:on opened Open' key:escape &
by machine-named Door '(machine (change state whole) (state ?#1))' 'type:machine Door' key:enter 'type:state: whole' key:escape &
# one row, and what a reference refers to
by with-itself t '(test (do (let g (pipe (from b balls) (first-row))) (with g g (expect (. g n) 4))))' $rows 'type:at=at(1,2),n=4' key:enter key:enter key:escape 'type:test t' key:enter 'type:let g = from b in balls' key:enter type:first key:enter 'type:with g' key:enter 'type:expect g.n = 4' key:escape &
by with-then t '(test (do (let g (pipe (from b balls) (first-row))) (with g g (expect (. g n) 4)) (expect 1 1)))' $rows 'type:at=at(1,2),n=4' key:enter key:enter key:escape 'type:test t' key:enter 'type:let g = from b in balls' key:enter type:first key:enter 'type:with g then' key:enter 'type:expect g.n = 4' key:enter key:enter 'type:expect 1 = 1' key:escape &
by with-sets t '(test (do (let g (pipe (from b balls) (first-row))) (with b g (do (set (. b n) 7) (set (. b n) 8))) (let m (pipe (from b balls) (sum (. b n)))) (expect m 8)))' $rows 'type:at=at(1,2),n=4' key:enter key:enter key:escape 'type:test t' key:enter 'type:let g = from b in balls' key:enter type:first key:enter 'type:with b = g' key:enter 'type:b.n = 7' key:enter 'type:b.n = 8' key:enter key:enter 'type:let m = from b in balls' key:enter 'type:sum b.n' key:enter 'type:expect m = 8' key:escape &
by with-value t '(test (do (let g (pipe (from b balls) (first-row))) (let m (with g g (. g n) 0)) (expect m 4)))' $rows 'type:at=at(1,2),n=4' key:enter key:enter key:escape 'type:test t' key:enter 'type:let g = from b in balls' key:enter type:first key:enter 'type:let m = with g then g.n else 0' key:enter 'type:expect m = 4' key:escape &
by with-else t '(test (do (let g (pipe (from b balls) (first-row))) (let m (with b g (. b n) 0)) (expect m 4)))' $rows 'type:at=at(1,2),n=4' key:enter key:enter key:escape 'type:test t' key:enter 'type:let g = from b in balls' key:enter type:first key:enter 'type:let m = with b = g then b.n else 0' key:enter 'type:expect m = 4' key:escape &
# inputs said anew, with another after them
by inputs-anew f '(function (params (param n whole) (param base whole)) whole n)' 'type:function f' key:enter 'type:n: whole' key:tab type:whole key:tab type:n key:cmd-w 'type:f' key:enter 'type:n: whole, base: whole' key:escape &
by fields-anew Dot '(shape (field at#1 point) (field size#2 whole 4))' 'type:shape Dot' key:enter 'type:at: number' key:cmd-w 'type:Dot' key:enter 'type:at: point' key:enter 'type:size: whole = 4' key:escape &
near &
# what is typed after a type and Tab does not go over it; and what is new lives for ever, whatever regions there are
by region-said blocks '(collection Block level (stored rows))' 'type:shape Block' key:enter 'type:at: point' key:enter key:enter key:escape 'type:region level' key:enter type:forever key:escape 'type:collection blocks' key:enter type:Block key:tab type:level key:escape &
by region-new score '(one whole forever 0)' 'type:region level' key:enter type:forever key:escape 'type:cell score' key:enter type:whole key:tab type:0 key:escape &
by goes-on play '(function nothing (set score (+ score 1)))' 'type:cell score' key:enter type:whole key:tab type:0 key:escape type:play key:enter 'type:score = sco' key:tab 'type:+ 1' key:escape &
# an `else` on a line of its own is of the last `if` that has none; and an input that is changed needs no brackets
by else-ifs play '(function nothing (if (< score 1) (set score 1) (if (< score 3) (set score 2) (if (< score 5) (set score 3) (set score 4)))))' 'type:cell score' key:enter type:whole key:tab type:0 key:escape type:play key:enter 'type:if score < 1 then score = 1' key:enter 'type:else if score < 3 then score = 2' key:enter 'type:else if score < 5 then score = 3' key:enter 'type:else score = 4' key:escape &
by outer-else play '(function nothing (if (< score 1) (if (< score 3) (set score 2)) (set score 4)))' 'type:cell score' key:enter type:whole key:tab type:0 key:escape type:play key:enter 'type:if score < 1 then if score < 3 then score = 2' key:enter 'type:else score = 4' key:escape &
by change-input f '(function (params (change b whole)) nothing (set b (+ b 1)))' 'type:function f' key:enter 'type:change b: whole' key:tab type:nothing key:tab 'type:b += 1' key:escape &
# a part that is taken out and made again is what its name says, wherever that is said
by made-again ball '(one Ball forever (Ball :at (at 1 2) :kind (make Kind.Hard)))' 'type:choice Kind' key:enter type:Soft key:enter type:Hard key:enter key:enter key:escape 'type:shape Ball' key:enter 'type:at: point' key:enter 'type:kind: Kind' key:enter key:enter key:escape 'type:cell ball' key:enter type:Ball key:tab 'type:Ball(at = at(1, 2), kind = Kind.Hard)' key:escape type:play key:enter 'type:if ball.kind is Hard then ball.at.x += 1' key:escape type:Kind key:enter key:cmd-back type:Ball key:enter key:cmd-back 'type:choice Kind' key:enter type:Hard key:enter type:Soft key:enter key:enter key:escape 'type:shape Ball' key:enter 'type:kind: Kind' key:enter 'type:at: point' key:enter key:enter key:escape &
wait) | tee "$t/all"; echo "$(grep -c ': ok$' "$t/all") of 73 ok"
