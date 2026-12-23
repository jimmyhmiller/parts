#!/usr/bin/env python3
"""How long a frame of the small game takes without its picture, against the same in C.

  bench/drops.py [ROUNDS]      with PARTS=FILE another build than build/parts, CC2=FILE where stogir-cc is

Each round runs them by turns; what is said is the quickest frame of all rounds, as others may be at work too.
What comes of the game has to be the same everywhere.
"""
import os, re, subprocess, sys, tempfile
os.chdir(os.path.dirname(os.path.abspath(__file__)) + '/..')
parts = os.environ.get('PARTS', 'build/parts'); stogir = os.environ.get('CC2', '../stogir-c/out/bin/stogir-cc')
rounds = int(sys.argv[1]) if len(sys.argv) > 1 else 5
t = tempfile.mkdtemp(); source = open('bench/drops.parts').read()
for rows, times in ((1000, 100), (10000, 10), (100000, 1)):
    open(f'{t}/{rows}.parts', 'w').write(source.replace('ROWS', str(rows)).replace('TIMES', str(times)))
    run = {'Parts': [parts, f'{t}/{rows}.parts', 'run', '200']}
    for name, cc in (('clang -O2', ['clang']), ('stogir-cc -O2', [stogir])):
        out = f'{t}/{name.split()[0]}-{rows}'
        subprocess.run(cc + ['-O2', f'-DROWS={rows}', f'-DTIMES={times}', 'bench/drops.c', '-o', out], check=True)
        run[name] = [out, '200']
    best, said = {}, {}
    for _ in range(rounds):
        for name, cmd in run.items():
            s = subprocess.run(cmd, capture_output=True, text=True, check=True).stdout
            best[name] = min(best.get(name, 1e9), float(re.search(r'quickest ([\d.]+)', s)[1]) / times)
            said[name] = [m for w in ('score', 'basket', 'across', 'along') for m in re.findall(rf'^{w} = (\S+)$', s, re.M)]
    # Coil writes some numbers with a last digit one lower (coil-bugs, format-precision-rounds-twice)
    if any(abs(float(a) - float(b)) > 0.00101 for x in said.values() for a, b in zip(x, said['Parts'], strict=True)): print('  not the same comes of it:', said)
    c = best['clang -O2']
    print(f'{rows:6} rows: ' + ', '.join(f'{n} {b:.2f} us' + ('' if n == 'clang -O2' else f' ({b / c:.2f}×)') for n, b in best.items()))
