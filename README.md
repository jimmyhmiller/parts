# Parts

A visual, low-level language whose code is a database, compiled by Stogir on every edit.
[GUIDE.md](GUIDE.md) is the first hour: from an empty canvas to a small game.
[DESIGN.md](DESIGN.md) says what it is for, how it works and what is not built yet.

    ./run.sh                              builds build/parts and says how it is used
    build/parts FOLDER                    opens the codebase in FOLDER; an empty one is a new one
    build/parts examples/nightwatch.parts test all
    build/parts examples/nightwatch.parts check

To see the game: `mkdir -p my/game && build/parts my/game put < examples/nightwatch.parts`, then
`build/parts my/game`, and click its picture. Arrows walk, Escape leaves the picture, Space
stops and goes on, and the bar below goes back in time.

## By hand

An empty canvas says how to begin: type a name, choose what it is to be.

| Where | Keys |
|---|---|
| Canvas | type or Enter or ⌘K: find or make a part. Drag: move about. ⌘0: size 1. Space or ⌘P: run and stop. ⌘R: from the beginning |
| Searching | `cell lamp`, `rows balls`, `test bounces`, `machine Light`, `kind Dial`: a new one of that kind. Or by name, or by what it takes and gives (`point -> number`); `program` puts the picture back |
| A card | type what should be there. Enter or Tab takes what is offered; Tab goes to the next thing to fill in; Enter also makes another line, and on an empty line leaves the list. After `if a then b` in one line it goes on after the `if`; with Enter after `then`, the `if` has lines of its own. Escape leaves the card, with what was typed, and takes an empty last line along |
| A function | its inputs first, `x: number, y: number` with or without brackets, then what it gives. In what is only done, `score = 0` sets, `score = 0` elsewhere compares, and `else` is there once it is typed, also on a line of its own. `score += 1` works too, and so do `==`, `&&`, `\|\|`, `!` and `%` |
| A word from another language | `true`, `for`, `struct`, `int`, `delete` … become what they are called here |
| | Delete: what the cursor is at goes; again, and so does what it was in, and then the line. ⇧↑: all of what the cursor is in. ⌥↑, ⌥↓: moves the line |
| | ⌘Z, ⇧⌘Z: undo, redo, also of a deleted part or a new name; on the canvas, what was done last. ⌘⌫: delete the part. ⇧⌘R: rename it, typing replaces the old name. ⌘W: off the canvas |
| A value | `Dot(at = pointer, size = 6)`: `name =` goes to that field, in any order; without names they go in turn. What a card shows can be typed as it reads, `add to dots : …` |
| One row | end a pipeline with `first`, `least b.n` or `greatest b.n`: a reference, to no row if there is none. `with b = that then …` gives the row, and `with b then …` does if `b` is the reference already |
| Rows | `at=at(100,100),size=9` in the first row makes the fields; each row after it has the same cells. `,` or Tab after the last cell adds a field |
| How rows are kept | press `rows` or `columns`, `all` or `the last`, or type `last 90` after one of the first two (`examples/trail.parts`) |
| Which rows are near | `found near at` on a collection's card, `at` being its field that is a point |
| A machine | after a state's name, `after 2 Green`, `on hit Red` (or `on hit go Red`, as it reads) or `during …`, on the same line or the next. A state that a move goes to, or `state Red`, on the next line is another state |
| A pipeline | `from c in coins`, Enter, `average(c.worth)`. `gather spread` in the search makes another thing for one to end in |
| The picture | click it to play; Escape gives the keys back |
| A picture in a card | drag a ring: the numbers it stands for follow (`examples/curve.parts`) |

## Text and files

A text is never changed; a piece of one is only where it begins and how long it is, so taking one apart copies
nothing. Places are counted in bytes from 0.

`"score " + n + "!"` makes a new one, of texts, numbers and yes or no. It lives until the frame ends. Put in a cell
or a row it is copied to where that is, so it lives in the same region, and is gone when the region is cleared. Adding to
a variable again and again is no worse than once: `all += name + "\n"` a thousand times copies `all` about ten times.

| | |
|---|---|
| `a + b`, `"n = " + n` | one after the other. Of `1 + 2 + "a"` the numbers are added first, for they come first: `3a` |
| `length(t)`, `byte-at(t, 0)`, `cut(t, 2, 5)`, `=` | a place the text does not have, or one inside a character, stops the program there |
| `from line in lines(t)`, `from w in pieces(line, ",")` | goes through them; a line ends with its line break, `\n` or `\r\n` |
| `file("notes.txt")` | what the file says, from the folder of the codebase. It belongs to the program: an exported one carries it. When it changes, that is an edit, and only the tests that read it run again. At most 16 MB |
| `whole-in`, `number-in`, `is-whole`, `is-number`, `trimmed`, `place-of`, `has-at` | in the library, written in the language |

A cell that began as a file keeps what it has while the program runs, as with every edit; a function that reads
the file itself has the new text from the next frame on. `tests/shopping.parts` is a small program with all of this.

## Rows found by where they are

`found near at` on a collection's card, after how it is stored, names the field that says where a row is, a point.
From then on

    from b in balls
    where distance(a.at, b.at) < 10

looks only at the balls around `a`. Nothing else changes: the same rows come, in the same order, also when they move, are
added or go while they are gone through. It works where the `where` comes right after the `from`, asks for a `distance`
less than something, and what the distance and its limit are measured from has nothing to do with `b`. With `and` more can be asked, after it
or, if it only looks, before it. Where a `where` does not help, the card says *goes through all* beside the `from`.

It costs a call for each row that moves, and 16 to 28 bytes a row while the program runs; none of that is in what is saved.
It pays from some hundred rows on, if few of them are near; where most are, going through all is quicker. A collection that
keeps only the last so many rows cannot have it. `tests/meeting.parts` says what holds, `bench/meet.py` measures it.

## Checks

| Check | What it does |
|---|---|
| `./check-all.sh [seed]` | all of the below side by side, in under a minute |
| `./check-kinds.sh` | parts of kinds, changing a kind in use, and that machines do what they always did |
| `./check-changing-kinds.sh [seed]` | random keys in kinds with all that follows, then undone |
| `./check-editor.sh [seed]` | types every part again from nothing, and presses random keys |
| `./check-access.sh [seed]` | a build that stops at any access outside of a list, through all of the kinds of checks here |
| `./check-by-hand.sh` | makes small things from nothing with the keys someone would press |
| `./check-guide.py` | types [the guide](GUIDE.md) into an empty codebase, and compares each step with what it says |
| `./check-hands.sh [seed]` | random keys and mouse in the whole window |
| `selftest lasts SEED` | collections that keep the last rows, against a plain list, while storage changes and time goes back |
| `check-undo.sh FIRST LAST KEYS` | random keys in several parts, all undone and done again: codebase and files say the same to the letter |
| `check-killed.py SEED TIMES` | kills the editor at random, half of the time while it writes a file: at most the line being typed is lost |
| `./check-near.sh [HOW-MANY] [SEED]` | random programs whose rows meet, move, come and go: the same with rows found by where they are as with all gone through |
| `./check-files.sh` | a file that a program names: what happens when it changes, is missing, or is no text |
| `./check-words.py [SEED]` | random texts taken apart, against Python |
| `selftest texts SEED` | texts that a running program makes and stores, while shapes, storage and regions change and time goes back |
| `./check-names.py` | that a part of your own can have any name that the library has |
| `./check-export.sh`, `./check-ends.sh`, `./seeds.sh` | exported programs, how things end, random edits |

`bench/size.sh 100 1000 10000` says how long each key and each frame take in programs of so many parts, how
long opening does, and how much memory it takes (processor time of the editor, by `parts FOLDER speed STEPS…`).

`bench/drops.py` compares the small game without its picture with the same in C, at 1,000, 10,000 and 100,000 rows.
`bench/guards.parts` is the stress level, and `bench/guards.c` the same program in C.
