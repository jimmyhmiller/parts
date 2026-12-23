#!/usr/bin/env python3
"""Types what GUIDE.md says into an empty codebase, and compares what is there after each step.

  check-guide.py [--pictures]        with PARTS=FILE another build than build/parts

The keys are those of its blocks. After a block, `<!-- wants PART: TEXT -->` says what the part is then, and
`<!-- tests: TEXT -->` what running the tests ends with. Each step begins from nothing, with all the keys before it.
With --pictures the pictures in docs/guide are made anew.
"""
import os, re, subprocess, sys, tempfile
from concurrent.futures import ThreadPoolExecutor
os.chdir(os.path.dirname(os.path.abspath(__file__)))
build = os.environ.get('PARTS', 'build/parts'); home = tempfile.mkdtemp()
KEYS = {'⏎': 'enter', '⇥': 'tab', '⎋': 'escape', '↓': 'down', '↑': 'up', '⌫': 'back', '⌦': 'delete', 'P': 'cmd-p', 'K': 'cmd-k', 'Z': 'cmd-z', 'R': 'cmd-r'}

def steps(block):
    out = []
    for line in block.strip().split('\n'):
        for x in re.split(r'\s*(⇧?⌘[A-Z]|[⏎⇥⎋↓↑⌫⌦])\s*', line.strip()):
            if not x: continue
            m = re.fullmatch(r'(⇧?)⌘([A-Z])', x)
            if m: out.append('key:' + (KEYS[m[2]].replace('cmd-', 'cmd-shift-') if m[1] else KEYS[m[2]]))
            elif x in KEYS: out.append('key:' + KEYS[x])
            else: out.append('type:' + x)
    return out + ['frames:60']
def is_now(at, part):
    s = subprocess.run([build, at, 'show', part], capture_output=True, text=True).stdout
    s = re.split(r'^used by', '\n'.join(s.split('\n')[1:]), flags=re.M)[0]
    uses = re.search(r'^  \(uses', s, flags=re.M)
    s = ' '.join((s[:uses.start()] if uses else s).split())
    return s if uses else s[:-1].strip()

guide = open('GUIDE.md').read()
parts = re.split(r'^## ', guide, flags=re.M)[1:]
runs, keys = [], []
for p in parts:
    blocks = re.findall(r'^```keys\n(.*?)^```', p, flags=re.M | re.S)
    if not blocks: continue
    keys = keys + [s for b in blocks for s in steps(b)]
    runs.append((p.split('\n')[0], keys, re.findall(r'<!-- wants (\S+): (.*?) -->', p), re.findall(r'<!-- tests: (.*?) -->', p), re.search(r'docs/guide/(\S+)\.png', p)))
def run(n):
    title, keys, wants, tests, picture = runs[n]
    at = f'{home}/{n}'; os.mkdir(at); bad = []
    png = f'docs/guide/{picture[1]}.png' if picture and '--pictures' in sys.argv else f'{home}/{n}.png'
    r = subprocess.run([build, at, 'shot', png] + keys, capture_output=True, text=True)
    if r.returncode: bad.append('it ended: ' + (r.stdout + r.stderr)[-400:])
    for part, want in wants:
        got = is_now(at, part)
        if got != want: bad.append(f'{part}\n  is     {got}\n  wanted {want}')
    for want in tests:
        got = subprocess.run([build, at, 'test', 'all'], capture_output=True, text=True).stdout
        if want not in got: bad.append(f'the tests say\n{got}  wanted {want}')
    if picture and not os.path.exists(f'docs/guide/{picture[1]}.png'): bad.append(f'there is no picture {picture[1]}')
    return title, bad
if '--pictures' in sys.argv: os.makedirs('docs/guide', exist_ok=True)
wrong = 0
with ThreadPoolExecutor(4) as pool:
    for title, bad in pool.map(run, range(len(runs))):
        print(f'{title}: ' + ('ok' if not bad else 'wrong')); wrong += bool(bad)
        for b in bad: print('  ' + b)
print(f'{len(runs)} steps of the guide, {wrong} wrong')
sys.exit(1 if wrong else 0)
