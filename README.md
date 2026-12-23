# Parts

A visual, low-level language whose code is a database, compiled by Stogir on every edit.
[DESIGN.md](DESIGN.md) says what it is for, how it works and what is not built yet.

    ./run.sh                              builds build/parts and says how it is used
    build/parts examples/nightwatch.parts test all
    build/parts examples/nightwatch.parts check

| Check | What it does |
|---|---|
| `./check-all.sh [seed]` | all of the below side by side, in under a minute |
| `./check-kinds.sh` | parts of kinds, changing a kind in use, and that machines do what they always did |
| `./check-changing-kinds.sh [seed]` | random keys in kinds with all that follows, then undone |
| `./check-editor.sh [seed]` | types every part again from nothing, and presses random keys |
| `./check-hands.sh [seed]` | random keys and mouse in the whole window |
| `./check-export.sh`, `./check-ends.sh`, `./seeds.sh` | exported programs, how things end, random edits |

`bench/guards.parts` is the stress level, and `bench/guards.c` the same program in C.
