#!/usr/bin/env python3
# Code that is being typed is unfinished most of the time, and must never stop the editor.
# Every form there is, with each of its places empty or filled with something that may not fit,
# wherever a step can be: all of it is compiled, both ways, and nothing may panic or crash.
import concurrent.futures, itertools, os, re, subprocess, sys, tempfile

os.chdir(os.path.dirname(os.path.abspath(__file__)))
PARTS = os.environ.get('PARTS', 'build/parts')
BEFORE = '''(part Ball (shape (field n whole 1) (field at point (at 0.0 0.0))))
(part balls (collection Ball forever (stored rows) (rows (Ball))))
(part one-ball (one Ball forever (Ball)))
(part Pick (choice (variant This (field n whole)) (variant That)))
(part twice (function (params (param x whole)) whole (* x 2)))
'''
FILLS = ['?', 'b', '1', 'balls', 'one-ball', 'nothing-there', '(. b n)', '(. b ?)', '(twice ?)', '(Ball)', 'yes']
NAMES = ['?', 'b', 'balls', 'one-ball', 'nothing-there']

atoms = {m[0]: m[1] for m in re.findall(r'^  \((\S+) "[^"]*" #\\(\S) "', open('src/parts/kinds.coil').read(), re.M)}
looks = re.findall(r'^  \(k/(\S+) "[^"]*" #\\(\S) "(\([^"]*)"', open('src/parts/looks.coil').read(), re.M)
# what is a part by itself, or only within one that says what a kind is, is no step
steps = [(kind, where, form) for kind, where, form in looks if where in 'esp']

def filled(kind, form):
    n, named = form.count('?'), atoms[kind] in 'br'
    if atoms[kind] in 'tq': return {form}          # its first place is text, not something to fill
    out = {form}
    for at in range(n):
        for fill in (NAMES if named and at == 0 else FILLS):
            for other in ('?', 'b', '1'):
                values = iter(fill if i == at else ('b' if named and i == 0 and other == '1' else other) for i in range(n))
                out.add(re.sub(r'\?', lambda _: next(values), form))
    return out

def places(where, form):
    if where == 'p': return [f'(pipe (from b balls) {form})', f'(pipe (from b balls) {form} (each (set (. b n) 2)))', f'(pipe {form} (count))']
    return [f'(pipe (from b balls) (each {form}))', f'(pipe (from b balls) (each (set (. b n) {form})))', f'(let v {form})', f'(with b one-ball {form})', f'(do (var b 1) {form})']

cases = sorted({body for kind, where, form in steps for f in filled(kind, form) for body in places(where, f)})
number = itertools.count()

def crashes(bodies, folder):
    path = os.path.join(folder, f'{next(number)}.parts')
    with open(path, 'w') as f:
        f.write(BEFORE)
        for i, body in enumerate(bodies): f.write(f'(part x{i} (function (params) nothing {body}))\n(part t{i} (test (do (x{i}) (expect 1 1))))\n')
    for how in ('all', 'fast'):
        r = subprocess.run([PARTS, path, 'test', how], capture_output=True, text=True, timeout=300)
        said = r.stdout + r.stderr
        if 'panic' in said: return ' '.join(said[said.find('panic'):].split())[:170]
        if r.returncode not in (0, 1) or f'{len(bodies)} tests' not in said: return f'{how}: ended with {r.returncode}: {said.strip()[-170:]}'

# of many that go wrong together, which one it is
def wrong(bodies, folder):
    says = crashes(bodies, folder)
    if not says: return []
    if len(bodies) == 1: return [(bodies[0], says)]
    half = len(bodies) // 2
    return wrong(bodies[:half], folder) + wrong(bodies[half:], folder)

with tempfile.TemporaryDirectory() as folder, concurrent.futures.ThreadPoolExecutor(4) as pool:
    found = [w for some in pool.map(lambda i: wrong(cases[i:i + 100], folder), range(0, len(cases), 100)) for w in some]
for body, says in found[:12]: print(f'{body}\n    {says}')
print(f'{len(steps)} forms, {len(cases)} unfinished steps, {len(found)} stopped it')
sys.exit(1 if found else 0)
