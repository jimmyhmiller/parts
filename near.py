#!/usr/bin/env python3
"""A random program whose rows are near each other, move, come and go while they are gone through.

near.py SEED DIR writes DIR/near.parts, in which they are found by where they are, and DIR/all.parts, the same with
all of them gone through. What the two do has to be the same (check-near.sh).
"""
import random, sys

seed, out = int(sys.argv[1]), sys.argv[2]
r = random.Random(seed)
wide = r.choice([3, 40, 400, 4000])
rows = r.choice([0, 3, 20, 30, 80, 150, 300])
far = r.choice([0.5, 2, 8, 30]) * wide / 40

def number():
    k = r.random()
    if k < .02: return r.choice(["1e30", "-1e30", "(/ 0.0 0.0)", "(/ 1.0 0.0)", "1e-25"])
    if k < .2: return str(r.randint(-wide, wide))
    return f"{r.uniform(-wide, wide):.2f}"
def place(names):
    k = r.random()
    if names and k < .7:
        n = r.choice(names)
        p = f"(. {n} at)"
        if r.random() < .3: p = f"(+ {p} (. {n} speed))"
        return p
    if k < .85: return "middle"
    return f"(at {number()} {number()})"
def radius(names):
    k = r.random()
    if k < .5: return f"{far:.3f}"
    if k < .6 and names: return f"(. {r.choice(names)} size)"
    if k < .7: return "reach"
    if k < .75: return r.choice(["0.0", "-1.0", "1e30", "(/ 0.0 0.0)", "1e-22"])
    return f"(* {far:.3f} {r.choice(['0.1', '0.5', '3.0', '12.0'])})"
def is_near(b, names):
    d = [f"(. {b} at)", place(names)]
    if r.random() < .5: d.reverse()
    d, x = f"(distance {d[0]} {d[1]})", radius(names)
    c = r.choice([f"(< {d} {x})", f"(<= {d} {x})", f"(> {x} {d})", f"(>= {x} {d})"])
    k = r.random()
    if k < .2: return f"(and (> (. {b} size) 1.0) {c})"
    if k < .4: return f"(and {c} (< (. {b} hits) 50))"
    if k < .45: return f"(and (odd (. {b} hits)) {c})"
    return c
budget = 0
def change(names, deep):
    """One thing done with the rows that have a name here."""
    global budget
    budget += 1
    n = r.choice(names) if names else None
    k = r.randint(0, 11)
    if n:
        # others come to where this one is, while those near it may be gone through
        if r.random() < .15: return f"(pipe (from m{budget} balls) (where (< (distance (. m{budget} at) (at {number()} {number()})) {far:.3f})) (each (set (. m{budget} at) (. {n} at))))"
        if k == 0: return f"(set (. {n} at) (+ (. {n} at) (. {n} speed)))"
        if k == 1: return f"(set (. (. {n} at) {r.choice('xy')}) {number()})"
        if k == 2: return f"(set (. {n} at) {place(names)})"
        if k == 3: return f"(if (> (. {n} hits) {r.randint(3, 60)}) (remove {n}))"
        if k == 4: return f"(set (. {n} hits) (+ (. {n} hits) 1))"
        if k == 5: return f"(push {n} {place(names)})"
    if k == 6: return f"(if (< many {rows + 60}) (do (set many (+ many 1)) (add balls (Ball :at {place(names)} :speed (at 1 0.5)))))"
    if k == 7: return f"(set middle {place(names)})"
    if k == 8: return f"(set reach (+ reach {r.choice(['0.25', '-0.5'])}))"
    if k == 9 and r.random() < .15: return "(do (clear level) (set many 0))"
    return walk(names, deep + 1) if deep < 2 and budget < 14 else f"(set seen (+ seen {'(. ' + n + ' hits)' if n else '1'}))"
def walk(names, deep):
    b = f"b{deep}{len(names)}"
    steps = f"(from {b} balls) (where {is_near(b, names)})"
    if r.random() < .2: steps += f" (where (> (. {b} size) 0.7))"
    if r.random() < .15:
        c = b + "c"
        steps += f" (from {c} balls) (where {is_near(c, names + [b])})"
        b2 = c
    else: b2 = b
    mine = names + [b] + ([b2] if b2 != b else [])
    k = r.random()
    if k < .55: return f"(pipe {steps} (each {' '.join(change(mine, deep) for _ in range(r.randint(1, 3)))}))"
    if k < .7: return f"(set seen (+ seen (pipe {steps} (count))))"
    if k < .8: return f"(set seen (+ seen (pipe {steps} (sum (. {b2} hits)))))"
    if k < .87: return f"(if (pipe {steps} (some)) (set seen (+ seen 1)))"
    end = r.choice(["(first-row)", f"(least (. (. {b2} at) x))", f"(greatest (. {b2} size))"])
    return f"(with w{budget} (pipe {steps} {end}) (do (set (. w{budget} hits) (+ (. w{budget} hits) 1)) (set (. w{budget} at) (+ (. w{budget} at) (. w{budget} speed)))) (set seen (+ seen 1)))"
def outer():
    k = r.random()
    if k < .3: return walk([], 0)
    if k < .4: return change([], 1)
    return f"(pipe (from a balls) (where (< (. a hits) {r.randint(20, 90)})) (each {' '.join(change(['a'], 0) for _ in range(r.randint(1, 3)))}))"

body = "\n    ".join(outer() for _ in range(r.randint(1, 4)))
text = f"""(part Ball (shape (field at#1 point) (field speed#2 point) (field size#3 number 1.0) (field hits#4 whole 0)))
(part level (region forever))
(part balls (collection Ball level (stored {r.choice(['rows', 'columns'])}) (found-near at)))
(part middle (one point forever (at 1 2)))
(part reach (one number forever {far:.3f}))
(part many (one whole level 0))
(part frames (one whole forever 0))
(part seen (one whole forever 0))
(part added (function (params) number (pipe (from b balls) (where (< (abs (. (. b at) x)) 1000000.0)) (sum (. (. b at) x)))))
(part plain (test (do (play) (play) (expect (added) 0.123))))
(part odd (function (params (param n whole)) yes-no (do (set seen (+ seen 1)) (= (mod n 2) 0))))
(part push (function (params (change b Ball) (param by point)) nothing (set (. b at) (+ (. b at) (* (- by (. b at)) 0.3)))))
(part fill (function (params) nothing
  (pipe (range i 0 {rows}) (each (add balls (Ball :at (at (between {-wide} {wide}) (between {-wide} {wide})) :speed (at (between -2 2) (between -2 2)) :size (between 0.5 3)))))))
(part play (function (params) nothing
  (do
    (if (= frames 0) (fill))
    (set frames (+ frames 1))
    {body})))
"""
open(out + "/near.parts", "w").write(text)
open(out + "/all.parts", "w").write(text.replace(" (found-near at)", ""))
