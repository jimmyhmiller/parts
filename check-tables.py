#!/usr/bin/env python3
# Random decision tables, each tried with random values: what the compiled table gives must be what
# going through its rows one by one gives. A column that no row needed must not have been looked
# at: every column adds its own bit to `looked` when it is. check-tables.py [SEED] [TABLES]
import os, random, subprocess, sys, tempfile
os.chdir(os.path.dirname(os.path.abspath(__file__)))
r = random.Random(int(sys.argv[1]) if len(sys.argv) > 1 else 1)
tables = int(sys.argv[2]) if len(sys.argv) > 2 else 150
SIDES = ["a", "b", "c"]
out = ["(part level (region))", "(part looked (one whole level 0))",
       "(part Side (choice (variant a#1) (variant b#2 (field n#1 whole)) (variant c#3)))"]
for name, typ in (("saw-b", "yes-no"), ("saw-w", "whole"), ("saw-s", "Side")):
    out.append(f"(part {name} (function (params (param bit whole) (param x {typ})) {typ} (do (set looked (bit-or looked bit)) x)))")
tests = 0
for t in range(tables):
    columns = r.randint(1, 5)
    if t % 10 == 9: columns = r.randint(7, 9)
    kinds = [r.choice("bws") for _ in range(columns)]
    def cell(k):
        if r.random() < 0.4: return None
        if k == "b": return r.random() < 0.5
        if k == "w": return r.randint(0, 3)
        return r.choice(SIDES)
    seen, rows = set(), []
    for _ in range(r.randint(1, 6) if columns < 7 else 25):
        row = tuple(cell(k) for k in kinds)
        if row not in seen and any(c is not None for c in row): seen.add(row); rows.append(row)
    rows.append((None,) * columns)
    def text(k, c, j):
        if c is None: return "any"
        if k == "b": return "yes" if c else "no"
        if k == "w": return str(c)
        return f"(is {c} (as n{j}))" if c == "b" else f"(is {c})"
    params = " ".join(f"(param p{j} {dict(b='yes-no', w='whole', s='Side')[k]})" for j, k in enumerate(kinds))
    heads = " ".join(f"(saw-{k} {1 << j} p{j})" for j, k in enumerate(kinds))
    def gives(n, row):
        named = [f"n{j}" for j, c in enumerate(row) if kinds[j] == "s" and c == "b"]
        x = str(100 * n)
        for m in named: x = f"(+ {x} (. {m} n))"
        return x
    body = "\n  ".join(f"(case (cells {' '.join(text(k, c, j) for j, (k, c) in enumerate(zip(kinds, row)))}) {gives(n, row)})" for n, row in enumerate(rows))
    out.append(f"(part t{t} (function (params {params}) whole (table (when {heads})\n  {body})))")
    steps = []
    for _ in range(8):
        values = [r.random() < 0.5 if k == "b" else r.randint(0, 4) if k == "w" else r.choice(SIDES) for k in kinds]
        looked = 0
        for n, row in enumerate(rows):
            fits = True
            for j, c in enumerate(row):
                if c is None: continue
                looked |= 1 << j          # going from left to right, as far as is needed
                if c != values[j]: fits = False; break
            if fits: break
        want = 100 * n + sum(7 + j for j, c in enumerate(row) if kinds[j] == "s" and c == "b")
        def arg(j, k, v):
            if k == "b": return "yes" if v else "no"
            if k == "w": return str(v)
            return f"(Side.b :n {7 + j})" if v == "b" else f"(Side.{v})"
        steps += ["(set looked 0)", f"(expect (t{t} {' '.join(arg(j, k, v) for j, (k, v) in enumerate(zip(kinds, values)))}) {want})",
                  f"(expect (bit-or looked {looked}) {looked})"]
    out.append(f"(part test-{t} (test (do {' '.join(steps)})))")
    tests += 1
out.append("(part play (function (params) nothing (set looked 0)))")
with tempfile.TemporaryDirectory() as d:
    f = d + "/tables.parts"
    open(f, "w").write("\n".join(out) + "\n")
    bad = 0
    for way in (["test", "all"], ["test", "fast"]):
        got = subprocess.run(["build/parts", f] + way, capture_output=True, text=True).stdout.strip().split("\n")
        print(way[1], got[-1])
        if f"{tests} tests, 0 failed" not in got[-1]:
            bad = 1
            print("\n".join(got[:10]))
    if bad and len(sys.argv) > 3: open(sys.argv[3], "w").write("\n".join(out) + "\n")
sys.exit(bad)
