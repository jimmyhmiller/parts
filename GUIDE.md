# The first hour

From an empty canvas to a small game: things fall, you catch them with a basket, and it counts. After that a
test, a mistake on purpose, and time going backwards.

What stands in the grey boxes is typed exactly as it is there. `./check-guide.py` types all of this guide into
an empty codebase and compares what is there after each step.

| Sign | Key |
|---|---|
| ⏎ | Enter: take this, go on to the next line. On an empty line: this list is done |
| ⇥ | Tab: go to the next thing to fill in |
| ⎋ | Escape: leave the card, back to the canvas |
| ⌘P | run the program, and stop it |

Begin with an empty folder:

    ./run.sh
    mkdir my-game && build/parts my-game

## 1. Something to count

There is no file to make and nothing to save. On the canvas you type what you want to have. A **cell** is one
value that the program keeps.

```keys
cell score ⏎ number ⇥ 0 ⎋
cell basket ⏎ number ⇥ 400 ⎋
```
<!-- wants score: (one number forever 0) -->
<!-- wants basket: (one number forever 400) -->

`score` is a number and begins with 0. `basket` is how far from the left the basket is. Both live `forever`: that is
the region they are in, and you can make others with a shorter life.

![](docs/guide/1.png)

## 2. Several things that fall

A **collection** is made by saying its first rows. The first row names the fields, and so makes the shape of a row;
the rows after it just fill them in.

```keys
rows drops ⏎
at = at(100, 0), speed = 3 ⏎
at(300, -100), 4 ⏎
⏎ ⎋
```
<!-- wants drops: (collection Drop forever (stored rows) (rows (Drop :at (at 100 0) :speed 3) (Drop :at (at 300 -100) :speed 4))) -->

There are two parts now: `drops`, and the shape `Drop` that its rows have. Type `Drop` on the canvas to look at it.

![](docs/guide/2.png)

## 3. The basket moves

`play` is the function that is done once for each frame. Its two first lines ask whether an arrow is held.

```keys
play ⏎
if held.left then basket -= 6 ⏎
if held.right then basket += 6 ⏎
draw-box(at(basket - 50, 380), at(100, 12), rgb(1,1,1)) ⎋
⌘P
```
<!-- wants play: (function nothing (do (if (. held left) (set basket (- basket 6))) (if (. held right) (set basket (+ basket 6))) (draw-box (at (- basket 50) 380) (at 100 12) (rgb 1 1 1)))) -->

⌘P runs it. Click the picture and hold an arrow: the basket goes. Escape gives the keys back to the editor. **Leave it
running.** Everything from here on you change while it runs.

![](docs/guide/3.png)

## 4. The drops fall

Go into `play` again: the cursor is where you left it, at the end of the last line, so ⏎ makes a new one.
`for d in drops` begins a **pipeline**: what follows in it is done with
each row.

```keys
play ⏎ ⏎
for d in drops ⏎
each ⏎
d.at.y += d.speed ⏎
if d.at.y > 400 then d.at = at(random(0, 640), 0) ⏎
draw-disc(d.at, 10, rgb(0.3,0.6,1)) ⎋
```
<!-- wants play: (function nothing (do (if (. held left) (set basket (- basket 6))) (if (. held right) (set basket (+ basket 6))) (draw-box (at (- basket 50) 380) (at 100 12) (rgb 1 1 1)) (pipe (from d drops) (each (set (. (. d at) y) (+ (. (. d at) y) (. d speed))) (if (> (. (. d at) y) 400) (set (. d at) (at (between 0 640) 0))) (draw-disc (. d at) 10 (rgb 0.3 0.6 1)))))) -->

The names of other languages are understood: `random` became `between`, as it is called here.

![](docs/guide/4.png)

## 5. Is it caught?

A question deserves a name of its own. `caught` is a function that takes a drop and answers yes or no.

```keys
function caught ⏎
d: Drop ⇥ yes-no ⇥
d.at.y > 370 && abs(d.at.x - basket) < 50 ⎋
```
<!-- wants caught: (function (params (param d Drop)) yes-no (and (> (. (. d at) y) 370) (< (abs (- (. (. d at) x) basket)) 50))) -->

It is not used yet, so nothing changes in the picture.

![](docs/guide/5.png)

## 6. A test, before it is used

A test is a part like any other. It is run as soon as it is there, and again only when something it depends on has
changed: the line at the top right says how many ran.

```keys
test catches ⏎
expect caught(Drop(at = at(basket, 380), speed = 1)) ⏎
expect caught(Drop(at = at(basket, 300), speed = 1)) = no ⎋
```
<!-- wants catches: (test (do (expect (caught (Drop :at (at basket 380) :speed 1)) yes) (expect (caught (Drop :at (at basket 300) :speed 1)) no))) -->
<!-- tests: 1 tests, 0 failed -->

![](docs/guide/6.png)

## 7. Count

Now `play` asks it. You left it at the last line of `each`, so that is where ⏎ goes on. With ⏎ after `then`, the `if` has
lines of its own. Each ⏎ on an empty line goes one further out: out of the `if`, and then out of the pipeline.

```keys
play ⏎ ⏎
if caught(d) then ⏎
score += 1 ⏎
d.at = at(random(0, 640), 0) ⏎
⏎ ⏎
draw-number(at(20,20), 24, score, rgb(1,1,1)) ⎋
```
<!-- wants play: (function nothing (do (if (. held left) (set basket (- basket 6))) (if (. held right) (set basket (+ basket 6))) (draw-box (at (- basket 50) 380) (at 100 12) (rgb 1 1 1)) (pipe (from d drops) (each (set (. (. d at) y) (+ (. (. d at) y) (. d speed))) (if (> (. (. d at) y) 400) (set (. d at) (at (between 0 640) 0))) (draw-disc (. d at) 10 (rgb 0.3 0.6 1)) (if (caught d) (do (set score (+ score 1)) (set (. d at) (at (between 0 640) 0)))))) (draw-number (at 20 20) 24 score (rgb 1 1 1)))) -->
<!-- tests: 1 tests, 0 failed -->

That is the game, and it never stopped. Click the picture and catch some.

![](docs/guide/7.png)

## 8. Change your mind, in the test first

The basket should catch a little beyond its edge too. Say so in the test, before it is so:

```keys
catches ⏎ ⏎
expect caught(Drop(at = at(basket + 60, 380), speed = 1)) ⎋
```
<!-- tests: 1 tests, 1 failed -->

`catches` is red, and says what came instead of what.

![](docs/guide/8.png)

## 9. And make it so

The cursor is where you left it, at the `50` at the end of `caught`. What you type takes its place.

```keys
caught ⏎ 80 ⎋
```
<!-- wants caught: (function (params (param d Drop)) yes-no (and (> (. (. d at) y) 370) (< (abs (- (. (. d at) x) basket)) 80))) -->
<!-- tests: 1 tests, 0 failed -->

It is green again, and the game, which is still running, has the wider reach.

![](docs/guide/9.png)

## 10. Back in time

Press ⌘P to stop the program, and drag the bar at the bottom to the left: the program goes back, with everything it kept.
Change something, `80` to `150` say, and press ⇧⌘P: the keys you pressed in the picture are pressed again, for the
program as it is now.

## Where to go from here

- `machine Light` on the canvas: things that are in one state at a time (`examples/nightwatch.parts` has a guard).
- `kind Dial`: a new kind of part, with its own look and its own way to be changed by hand (`examples/curve.parts`).
- `point -> number` on the canvas: finds parts by what they take and give.
- [README.md](README.md) has all the keys, and [DESIGN.md](DESIGN.md) says why things are as they are.
