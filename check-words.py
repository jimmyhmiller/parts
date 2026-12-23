#!/usr/bin/env python3
"""Random texts taken apart by Parts, against the same by Python: check-words.py [SEED] [HOW-MANY]"""
import os, random, subprocess, sys, tempfile
os.chdir(os.path.dirname(os.path.abspath(__file__)))
r = random.Random(int(sys.argv[1]) if len(sys.argv) > 1 else 1); many = int(sys.argv[2]) if len(sys.argv) > 2 else 300
build = os.environ.get('PARTS', 'build/parts')
q = lambda s: '"' + s.replace('\\', '\\\\').replace('"', '\\"').replace('\n', '\\n').replace('\r', '\\r').replace('\t', '\\t') + '"'
text = lambda n: ''.join(r.choice(['a', 'b', 'ab', ',', ' ', '\n', '\r\n', '\r', '\t', 'é', '→', '7', '-', '.', '"', '\\']) for _ in range(r.randrange(n)))
def lines(t):
    l = t.split('\n')
    if l[-1] == '': l.pop()
    else: return [x[:-1] if x.endswith('\r') else x for x in l[:-1]] + [l[-1]]
    return [x[:-1] if x.endswith('\r') else x for x in l]
size = lambda s: len(s.encode())
def digest(l):  # what `over` does with each piece in turn
    h = 7
    for x in l:
        h = (h * 31 + size(x)) % 1000003
        for b in x.encode(): h = (h * 31 + b) % 1000003
    return h
out = ['''(part so-far (one whole forever 7))
(part over (function (params (param t text)) nothing (do
  (set so-far (mod (+ (* so-far 31) (length t)) 1000003))
  (pipe (range i 0 (length t)) (each (set so-far (mod (+ (* so-far 31) (byte-at t i)) 1000003)))))))
(part by-lines (function (params (param t text)) whole (do (pipe (from l (lines t)) (each (over l))) so-far)))
(part by-pieces (function (params (param t text) (param by text)) whole (do (pipe (from l (pieces t by)) (each (over l))) so-far)))''']
for n in range(many):
    t, by, u = text(14), text(3), text(4); e = [f'(expect (length {q(t)}) {size(t)})']
    a, b = sorted((r.randrange(len(t) + 1), r.randrange(len(t) + 1))); x, y = size(t[:a]), size(t[:b])
    e.append(f'(expect (cut {q(t)} {x} {y}) {q(t[a:b])})')
    e.append(f'(expect (= (cut {q(t)} {x} {y}) {q(u)}) {"yes" if t[a:b] == u else "no"})')
    e.append(f'(expect (place-of {q(t)} {q(u)} {x}) {t.encode().find(u.encode(), x)})')
    e.append(f'(expect (trimmed {q(t)}) {q(t.strip(" " + chr(9) + chr(10) + chr(13)))})')
    out.append(f'(part text{n} (test (do {" ".join(e)})))')
    out.append(f'(part lines{n} (test (expect (by-lines {q(t)}) {digest(lines(t))})))')
    out.append(f'(part pieces{n} (test (expect (by-pieces {q(t)} {q(by)}) {digest(t.split(by) if by else [t])})))')
    s = r.choice(['', '-', '+']) + str(r.randrange(10 ** r.randrange(1, 9))) + r.choice(['', '', 'x', '.', '.5', '.025'])
    try: whole = int(s)
    except ValueError: whole = None
    out.append(f'(part whole{n} (test (expect {f"(whole-in {q(s)}) {whole}" if whole is not None else f"(is-whole {q(s)}) no"})))')
    try: number = float(s)
    except ValueError: number = None
    out.append(f'(part number{n} (test (expect {f"(number-in {q(s)}) {number!r}" if number is not None else f"(is-number {q(s)}) no"})))')
f = tempfile.mkdtemp() + '/words.parts'; open(f, 'w').write('\n'.join(out) + '\n')
bad = subprocess.run([build, f, 'check'], capture_output=True, text=True); print(bad.stdout[:1000] + bad.stderr[:1000], end='')
good = not bad.stdout
for how in ('all', 'fast'):
    s = subprocess.run([build, f, 'test', how], capture_output=True, text=True).stdout.strip().split('\n')
    if ' 0 failed' not in s[-1]: print('\n'.join(s[:6]))
    good = good and ' 0 failed' in s[-1]
print('ok' if good else f'wrong, in {f}', 5 * many, 'tests of texts')
sys.exit(0 if good else 1)
