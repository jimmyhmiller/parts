#!/usr/bin/env python3
# A program of about N parts, in the shape of the small game that check-by-hand.sh types: scenes, each with
# a score, a basket, drops, what is done in a frame, a question and a test. `play` does one scene of all.
#   bench/grow.py N FOLDER
import os, sys

SCENE = '''(part score-{i} {:016x} (one number forever 0))
(part basket-{i} {:016x} (one number forever 400))
(part Drop-{i} {:016x} (shape (field at point) (field speed number)))
(part drops-{i} {:016x} (collection Drop-{i} forever (stored rows) (rows
  (Drop-{i} :at (at 100 0) :speed 3) (Drop-{i} :at (at 300 -100) :speed 4) (Drop-{i} :at (at 500 -200) :speed 5))))
(part caught-{i} {:016x} (function (params (param d Drop-{i})) yes-no
  (and (> (. (. d at) y) 370) (< (abs (- (. (. d at) x) basket-{i})) 50))))
(part play-{i} {:016x} (function (params) nothing
  (do
    (if (. held left) (set basket-{i} (- basket-{i} 6)))
    (if (. held right) (set basket-{i} (+ basket-{i} 6)))
    (pipe (from d drops-{i})
      (each
        (set (. (. d at) y) (+ (. (. d at) y) (. d speed)))
        (if (caught-{i} d) (set score-{i} (+ score-{i} 1)))
        (if (> (. (. d at) y) 400) (set (. d at) (at (between 0 640) 0)))
        (draw-disc (. d at) 10 (rgb 0.3 0.6 1))))
    (draw-box (at (- basket-{i} 50) 380) (at 100 12) (rgb 1 1 1))
    (draw-number (at 20 20) 24 score-{i} (rgb 1 1 1)))))
(part t-caught-{i} {:016x} (test (do
  (expect (caught-{i} (Drop-{i} :at (at basket-{i} 380) :speed 1)) yes)
  (expect (caught-{i} (Drop-{i} :at (at basket-{i} 300) :speed 1)) no))))
'''
n, folder = int(sys.argv[1]), sys.argv[2]
scenes, group = max(1, (n - 2) // 7), 40
ids = iter(range(0x1000000000000000, 0x1fffffffffffffff, 0x9e3779b97f5))
parts = []
for i in range(scenes):
    parts += ['(part ' + p for p in SCENE.format(*(next(ids) for _ in range(7)), i=i).split('(part ')[1:]]
groups = range(0, scenes, group)
for g in groups:
    calls = ' '.join(f'(if (= scene {i}) (play-{i}))' for i in range(g, min(g + group, scenes)))
    parts.append(f'(part group-{g} {next(ids):016x} (function (params) nothing (do {calls} (set seen (+ seen 1)))))\n')
parts.append(f'(part scene {next(ids):016x} (one whole forever 0))\n')
parts.append(f'(part seen {next(ids):016x} (one whole forever 0))\n')
calls = ' '.join(f'(if (and (>= scene {g}) (< scene {g + group})) (group-{g}))' for g in groups)
parts.append(f'(part play {next(ids):016x} (function (params) nothing (do {calls} (set seen (+ seen 1)))))\n')
os.makedirs(folder)
for p in parts:
    with open(f'{folder}/{p.split()[1]}~{p.split()[2][-4:]}.part', 'w') as f: f.write(p)
print(len(parts), 'parts')
