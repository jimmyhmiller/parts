# Parts: design

*Draft 1, 2026-12-22. "Parts" is a working name. Nothing here is built except the timing spikes.*

A visual, low-level language. A program is a set of **parts** in a database, not text in files.
You pull parts onto a canvas, build them up and watch them run. Every edit is compiled by
Stogir with full optimization before the next frame is drawn, so there is no build step.

**Decided by Jimmy:** logic is drawn differently per construct; memory lives in regions you can
see; the first real program is a small game; this is a new project that reuses visual-lang's
canvas layers.

## 1. What we take, and what we avoid

| From | We take | We avoid |
|---|---|---|
| **Aurora** (Granger) | Programs should be observable and direct: real data shown after each step, with no hidden state | It was a demo. His essay says its strategy had already changed |
| **Dion** | Code is a tree with identities; how it looks is a separate choice, and one part can have several looks | |
| **Dark** | An edit is a database write; unfinished code still runs up to the hole; real inputs are kept as examples | Its structured editor was about half their codebase, was buggy, and was dropped. It was also cloud-only. See sections 8 and 9 |
| **Unison** | Caches keyed by content; a test need not run again if nothing it depends on changed | Making people think in hashes |

Sources: [Granger's essay](https://chris-granger.com/2014/03/27/toward-a-better-programming/),
[Dark's 50 ms deploys](https://blog.darklang.com/how-dark-deploys-code-in-50ms/),
[Dark's later status update](https://blog.darklang.com/an-overdue-status-update/),
[Unison's big idea](https://www.unison-lang.org/docs/the-big-idea/).
Dion's site could not be reached, so that row is from general knowledge and should be checked.

## 2. Is "never any compile time" real?

Measured in-process on this Mac (load average 15 to 30), from building the IR to having
called the finished code. Source: `spikes/compile-latency`.

| Function | Quick level | **Full optimizer** |
|---|---:|---:|
| 10 operations | 3 µs | **18–30 µs** |
| 50 operations | 7–11 µs | **47–54 µs** |
| 200 operations | 18 µs | **168–172 µs** |
| 1,000 operations | 75 µs | **1,025 µs** |
| A loop with 1 to 8 calls in it | – | **34–95 µs** |

These are medians; the slowest 1% of loop compiles took up to 0.74 ms. A frame at 120 Hz is 8,300 µs.
So **there is one optimization level, and it is the full one.** No debug build, no tiers.

What the numbers do not cover: real function bodies with many branches, large SIMD loops, and
our own type checking. The first milestone measures those.

The estimate for the worst edit, changing a struct that 2,000 functions use, is about 100 ms
on one core (2,000 × 50 µs). Section 4 says how that is kept out of the way.

## 3. The database

**A part has an identity and versions.** The identity is a random number that never changes.
Its name, contents and place on a canvas can all change. References between parts are by
identity, so a rename touches one record and recompiles nothing.

**Kinds of part:** shape (struct), choice (tagged union), collection, function, machine,
region, example, test, and kind (a macro, section 7).

**On disk** a codebase is a folder with one small file per part, in a fixed readable form, plus
a cache folder that can be deleted at any time. Git diffs, merges and blame work, and two
branches never mint the same identity. Canvases are stored separately from parts, so moving
a card never shows up as a code change. This is our answer to Dark's lock-in.

**A command line** reads, searches and edits the same database, so scripts and agents are not
shut out by the lack of source files.

## 4. Knowing exactly what changed

Each result is stored under a key made from everything that was read to produce it.

| Result | Its key covers |
|---|---|
| Type check of a part | its own tree, and the **signatures** of what it mentions |
| Machine code of a function | the above, the **layouts** it touches, and the **bodies** put in place of calls |
| Outcome of a test | the code keys of the functions it **actually entered** |

Three consequences:

- **Changes stop early.** Function signatures are written down, never inferred from the body.
  Editing a body therefore rechecks one part. It recompiles that part and the few that
  inlined it.
- **A changed key with an unchanged result stops there too.** If the new code is
  byte-for-byte the old code, nothing downstream moves.
- **Undo is free.** The old key is still in the cache.

**Tests.** A deterministic test that never enters a changed function must give the same result,
because it runs exactly as before. So each test run records which functions it entered, one
stored byte per function, including those that were inlined. After an edit, only tests that
entered something whose code changed are run. This is much sharper than "everything it could
possibly call". It holds only if tests are deterministic, so the type system tracks the clock,
randomness, files and the network as **needs**. A test must supply them, or it is marked
*always runs*.

**Big fan-out.** When one edit invalidates many functions, those the running program is about
to call and those on screen go first; the rest follow on other cores. A stale function's slot
points at a stub that compiles it on demand, so old code is never run by mistake.

## 5. Running

**The program runs in its own process.** Native code can loop forever or crash, and must not
take the editor with it. The editor compiles, and passes finished bytes to the program through
shared memory. The program's regions are in shared memory as well, so the editor reads live
values without asking for them. Stogir's `jit/code.coil` can already compile without loading,
"for a runtime that puts the code where it keeps code itself", which is what this needs.

**Swapping.** Functions call each other through a table of slots; an edit writes one slot. In
the spike a call through a slot ran as fast as a direct one (0.92–0.94 ns against 0.92–0.96).
That test had one dependent multiply per call, so it bounds the cost rather than proving it zero.
Small functions are inlined regardless, and an exported program has no slots.

**When.** Swaps happen between frames, when no function is part-way through. A loop that never
returns keeps its old code until it does, and the editor says so.

**Changing a struct while the program runs.** All state is in typed regions, so the program
converts it: walk each region, copy each row to the new layout, fix references. New fields get
their default. A change with no obvious conversion (text to number) asks you for one before it
takes effect.

**Unfinished code.** A hole, or a piece with a type error, compiles to a stop that names the
exact spot. Everything else keeps running. Reaching a hole pauses the program there with its
values showing; fill it and the frame runs again. It never returns a made-up value.

**Time travel.** Because state is only in regions, a frame can be saved by copying changed
pages. With the inputs recorded, any past frame can be replayed, **with today's code**.

**Live values.** A function on screen is also compiled in a *watched* form that records
every intermediate value. It runs on saved inputs against a copy of the state, so watching
costs the real program nothing. Watched code never performs outside effects.

**Export** compiles everything as one unit with direct calls and writes an ordinary executable
through Stogir's object writer.

## 6. The language

![A canvas: data in its region, a function with a hole, a pipeline, search, a test](docs/mockups/workspace.png)

*Mockup. Orange is a value from the running game.*

### Values and shapes
Sized integers, floats, small vectors, fixed arrays, text, shapes and choices. Shapes are
plain bytes: a card can flip over to show offsets, padding and size.

**Sketching:** start from an empty table and type example rows. The columns and types are
worked out from what you typed, and the rows are kept as the first example.
A new row has the cells of the row above it. `9` makes a field a `number`, since most of what is
sketched is a size, a place or a speed; what counts is written `whole` in the shape.

### Collections: what it is, apart from how it is stored
A collection says what it holds, what identifies a row, and whether order matters.
Separately it has a **storage** choice: rows together, columns apart, hash, sorted, grid.
Of these there are rows and columns so far; the ones for looking things up are still to come.
Their designs and what each costs are in the `parts` pad.
Code is written against the meaning. Changing storage recompiles the functions that use it
and converts the live data, so trying another layout takes one click. This is the main way
the language is both high-level and fast.

How many rows it keeps is chosen beside that: all, or the last so many that were added, for a
trail or a log. `add` then takes the place of the oldest, and a pipeline goes from the oldest to the
newest. A row that was removed still counts among the last until its place is used again. Changing the number while
the program runs keeps the newest rows; who refers to a row that had to go or to move finds it gone.

### Regions
Every value that outlives a call lives in a region, drawn as a box around what is in it.
Each region says which region it is inside. For the game: `forever ⊃ level ⊃ frame`.

- A region is freed all at once.
- A reference may point outward to something that lives at least as long, never inward. This
  is checked at compile time, and the refused arrow is drawn in red.
- **A text that is made**, `"score " + n`, lives for the frame. Stored in a cell or a row it is copied into memory that
  belongs to that cell or collection, and so to its region; nobody else ever refers to it there. It goes with the
  region, is saved and brought back with what holds it, and the room of texts that were written over is
  closed up between frames, by going through that one holder and nothing else.
- Things that come and go one at a time, such as bullets, live in a collection. Its rows are reused.
  What you hold is a **row reference**, an index and a generation, and looking one up says
  whether the row is still there. That is one compare and it is visible in the code.

This last point is the weakest part of the region choice, since a dead row is found when the
program runs and not before. The type forces you to handle it.

### Logic
One tree, drawn according to what it says:

- **Formulas** are typeset: fractions, roots, |v|, subscripts.
- **Conditions** are decision tables. The editor shows cases that overlap or are missing.
- **Collection work** is a pipeline (*where, each, sort, group, sum*) with real rows after
  each step. A pipeline compiles to one loop with no intermediate lists. A step that cannot
  be fused, such as sort, says so and names the region it uses.
- **Order-dependent work** is a numbered list of steps. Anything that writes is marked.

### State machines

![The guards' machine while the game runs](docs/mockups/machine.png)

*Mockup.*
A machine has states, each with its own data; events; moves with a condition and an action;
nesting; and time (*after 2 s*). It is used as a type: a guard has a field `brain : Watch`.
It compiles to a tag, a union and a switch, with no framework behind it.

Live, each state shows how many are in it; pick one guard and its state lights up with its
history. The editor reports states that cannot be reached and events with no answer.
The storage of a collection can be split by state, so stepping all sleeping guards is one tight loop.

## 7. Kinds: macros that reach into the editor

![Defining a Curve kind, and using it inside a formula](docs/mockups/kind.png)

*Mockup.*

A **kind** is a part that defines a new sort of part. It has up to six faces, and only the
first two are required:

| Face | Says |
|---|---|
| **Holds** | which slots it has and what fits in them |
| **Means** | the ordinary parts it turns into |
| **Looks** | a function from the part, and its live values, to a drawing |
| **Hands** | what can be dragged where, what keys do, what completion offers |
| **Lives** | how running values map back onto the drawing |
| **Checks** | mistakes it can point at, with fixes |

- **Kinds are written in the language**, compiled like everything else, and take effect as you
  edit them. Change *Looks* and every part of that kind on the canvas redraws.
- **No name capture.** References are identities, so generated code cannot pick up a wrong name.
- **Hands are declared**, not coded from mouse events. visual-lang's declarative dragging
  already does this: say which results are reachable, and the engine does the geometry.
- **A failing kind cannot take you down.** Kinds run in a helper process with a time limit. If
  *Looks* fails, the part is drawn in the plain form that every part has.

### How a kind works

*Decided while building M5.* The reader, printer, edit engine, completion and cards already work
from two tables: what each form holds, and how it is typed and shown. **A kind adds rows to
those tables.** So its parts are typed, searched, edited and undone by the same code as
everything else, and none of that code knows the kind.

- **Holds** is a list of *forms*, each with what the built-in ones have: a name, what its atom
  is, its slots, how it looks as text, and what a new one is.
- **Means** is a template, not a program that builds trees. It is ordinary parts with places
  for what the forms hold, repeated for each of a list where it says so. A part's meaning has
  at most one type, and any number of member functions (a machine's `step`, and one for each
  event), which are called through the first input's type.
- What is copied out of a part into its meaning **keeps its node's identity**. Live values,
  holes, stops and errors are therefore shown on what was drawn, with nothing said about it.
- The meaning is checked and compiled as any part is. It is made again only if the part or the
  *Means* of its kind changed.
- **Checks, Looks, Hands and Lives** are functions in the language over the part's forms, given
  to them as rows. These are what runs in the helper process.

**What is built (22 December 2026).** *Machine* is a kind in the library (`src/library/base.parts`)
and the compiler has no machine in it any more. The states of the game and of the stress level are
the same to the last bit as with the built-in one, and as fast. *Holds*, *Means* and *Checks* work;
checks are templates too, with `(check "…")` for what is wrong and `(gap "…")` for what is
unfinished, where `@` is the name of what it is at and `&` of what was noted. *Lives* needs nothing
said for a kind whose type is a choice: its cards show how many are in each state.

- **A kind can be changed while there are parts of it.** A form's row takes effect when it makes
  sense and all that is written in the form still has a place. Until then the form stays what it
  was, and the row says what is in the way. It is saved that way too (`(stands …)`).
- **Another name for a form** is taken over by the kind and by every part of it.
- **A kind that is unfinished** says so and stops nothing: its parts keep what they last meant.
- **A kind that is used** cannot be removed.
- What a kind makes can itself be of a kind, up to eight deep.
- One difference to the built-in machine: the field that a machine is in can be written directly.

**Looks and Hands are built (23 December 2026).** `examples/curve.parts` has two kinds with them.

- **Looks** is a template as *Means* is, of steps that draw: `(for-each point-of 0 (draw-disc …))`.
  What they come to is a function, so a look can use whatever the language has, and `this` in it
  is the part: a curve is drawn by calling it. The card is as large as what is drawn, from 0, 0 to
  the right and down. Under it the part is written as any other is.
- **Hands** says of each hand where it is and which numbers of the part it changes:
  `(hand (at (* 10.0 (the 0)) 20.0) (the 0))`. Nobody writes the way back from the pointer to
  the numbers. The engine changes each number a little, sees how the hand moves, and solves for
  where the pointer is; a hand that cannot get there goes as near as it can. Numbers are written
  as finely as a point on the canvas tells apart. One drag is one step to undo.
- What is written as something else than a number, `x + 1`, is not changed.
- **Both run in the process that watches**, with the state as it is now and a quarter of a second
  at most. A look that has no end, stops, crashes or is unfinished takes only the picture away; the
  card says why, and the part is edited, compiled and tested as before. What a look cannot be made
  of never holds up what the part means.

**Machine has a look of its own**, written in the library as any kind's is: its states in a row,
moves to later states as arrows above them, moves to earlier ones below, each with what sets it
off. A state that something is in is filled and says how many are; the one that is looked at has
a thick edge. How many are in each state is in the library's collection `state-counts`, which
the engine fills before it draws. Any kind whose type is a choice can read it in its look. It is
there for looks only: it is no part of what a program did, and its fingerprint leaves it out.
In a template's words `@` is a name, `&` the noted one's, and `{0}` child 0 as it is written.

**Not built:** what keys do in a picture and what completion offers there, as *Hands* of a kind.
*Lives* beyond a choice's states: a look reads the state, but is not told which values the part was
last used with.

**What a pipeline ends in is open (23 December 2026).** Its last step can be a part that gathers:
`from c in coins`, `average(c.worth)`. That is any part whose kind has it mean a shape `type`,
what is known so far; a function `add`, whose first input is that and changes, and whose others
are what comes of a row; and `result`. The engine knows nothing else of it. *Gather* in the library
is such a kind, and `average`, `smallest` and `largest` are of it. The code is the loop that
one would write by hand, to the instruction. A kind's forms can hold types too (`y`).
Still built in are the steps before the last (*from, range, where, let*) and *count, sum, some, first,
least, greatest* and *each*. `sum` works for all that can be added, which a part cannot say, as there
are no types that stand for others; *first*, *least* and *greatest* give a row (*first* is `first-row` in
the files, for a machine's moves have a `first` already).

**The proof:** Machine and Pipeline must end up written as kinds. If they need private hooks,
the kind system is not good enough.

## 8. The editor

- **Search is the front door.** One box finds parts by name, by type (`Guard → number`), by who
  uses them, and by what changed lately. Return places the result on the canvas.
- **A canvas is a view.** One part can be on many canvases and is the same part on all of them.
  Drag a card's edge to pull out what it uses, what uses it, or its tests.
- **Typing must be fast.** Formulas are typed left to right as you would anywhere, `a + b * c`,
  and become a tree as you go. Dragging is never the only way.

This is the largest risk, given Dark's experience. The answer to it:
1. **One edit engine** with a few operations (fill, replace, wrap, unwrap, move, delete) driven
   by each kind's *Holds*. No construct has its own editing code.
2. **Random testing from the start:** any sequence of keys leaves a well-formed tree, undo
   restores it exactly, and typing out what is displayed gives the same tree back.
3. **It has to win at the keyboard.** If typing a formula is slower than in a text editor, we stop and fix that first.

## 9. How it is built

```
 canvas, cards, search ──▶ edit engine ──▶ database ──▶ checker ──▶ CIR ──▶ Stogir
        ▲                                     │                               │ bytes
        └──────── live values (shared memory) ◀──────── program process ◀─────┘
```

All of it in Coil. The tables that define operators, their typing and their translation to CIR
go in Stogir-style declarative files, not long `cond` chains.

| Piece | Source |
|---|---|
| Window, Metal drawing, text, camera, scripted input | `vl.platform` from visual-lang |
| Layout and declarative dragging | `vl.scene`, `vl.drag`, adapted to our database |
| Compile and patch | Stogir, from a worktree of its own, as the prebuilt package `stogir/`: Coil compiles it once and links it from then on. Nothing it exports names a type of the backend, or Parts would have to load the backend to be built |
| Database, checker, translation, runtime, edit engine | new |

**Found on the way:** visual-lang does not compile with the current Coil, because `coil.str`
was replaced. The platform layer needs about 18 lines changed in 4 files, the scene code 6 more.

## 10. The game, and the order of work

**Nightwatch:** a top-down sneaking game. Guards patrol, hear, chase and give up; you collect
coins and leave. It needs shapes, collections, a machine, regions and speed.
A stress level has 100,000 guards.

| | Builds | Done when |
|---|---|---|
| **M0** The engine, no window | database, checker, translation, slots, program process, test records | From the command line: a function edit is live in under 1 ms. Of 1,000 tests only the affected ones run, and a randomized check against running all of them always agrees |
| **M1** The canvas | cards, search, formulas and decision tables, the edit engine and its random tests | You write the sight check entirely in the editor, with live values, and it is pleasant |
| **M2** Data | collections, storage choices, regions, pipelines, sketching from rows, live conversion | A field is added to Guard while the game runs, and no state is lost |
| **M3** Machines and time | machines with live counts, saved frames, replay with new code | A guard's bug is found by scrubbing back, fixed, and replayed |
| **M4** Nightwatch | whatever the game shows is missing; export | The game is played start to finish, and the stress level is within 10% of the same program in C |
| **M5** Kinds | the six faces; Machine and Pipeline rewritten as kinds | Neither uses a private hook |

M0 comes first because everything rests on it, and it can be proved wrong cheaply.

**Left out for now:** several people editing at once, threads in the language, platforms other
than macOS, and generic parts beyond collections.
