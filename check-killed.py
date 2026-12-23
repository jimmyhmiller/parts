#!/usr/bin/env python3
"""Kills the editor at random moments, and looks whether anything is lost but the line being typed.

  check-killed.py SEED TIMES        with PARTS=FILE another build than build/parts

One codebase is gone on with after each kill, as a hand would. Each round adds a cell, adds a line to
`play`, and gives an earlier cell another name; what has been marked as done has to be there.
"""
import os, random, re, signal, subprocess, sys, tempfile, threading, time
os.chdir(os.path.dirname(os.path.abspath(__file__)))
build = os.environ.get('PARTS', 'build/parts')
seed, times = int(sys.argv[1]), int(sys.argv[2])
dice = random.Random(seed)
home = tempfile.mkdtemp(); at = home + '/p'
subprocess.run(['python3', 'bench/grow.py', '30', at], check=True, capture_output=True)
# as the editor writes it itself
subprocess.run([build, at, 'speed', 'mark:saved'], check=True, capture_output=True)

def parts():
    """What each part's file says, by identity."""
    out = {}
    for f in sorted(os.listdir(at)):
        if not f.endswith('.part'): continue
        s = open(f'{at}/{f}').read()
        m = re.match(r'\(part (\S+) ([0-9a-f]{16})', s)
        if not m or s.count('(') != s.count(')'): wrong(f'{f} is not whole: {s[:80]!r}'); continue
        if m[2] in out: wrong(f'{f} is there twice')
        if f != f'{m[1]}~{m[2][-4:]}.part': stray.append(f)
        out[m[2]] = (m[1], s)
    return out
bad = []; stray = []
def wrong(s): bad.append(s); print('  ' + s)

def steps(n):
    s = ['key:cmd-k', f'type:cell kept{n}', 'key:enter', 'type:whole', 'key:tab', f'type:{1000 + n}', 'key:escape',
         'key:cmd-k', 'type:play', 'key:enter', 'key:down', 'key:enter', f'type:seen += {1000 + n}', 'key:escape']
    if n % 3 == 0: s += ['key:cmd-k', f'type:kept{n}', 'key:enter', 'key:cmd-shift-r', f'type:called{n}', 'key:enter']
    return s + [f'mark:done-{n}']

first = parts(); amid = 0; done = set(); next_one = 1; kills = 0; begun = 0
for turn in range(times):
    p = subprocess.Popen([build, at, 'speed'] + [s for n in range(next_one, next_one + 40) for s in steps(n)], stdout=subprocess.PIPE, stderr=subprocess.PIPE, text=True)
    lines = []
    opened = threading.Event()
    def read():
        for l in p.stdout:
            lines.append(l)
            if l.startswith('open:'): opened.set()
        opened.set()
    r = threading.Thread(target=read); r.start()
    opened.wait(); time.sleep(dice.random() * 1.2)
    if turn % 2:
        # just when a file is being written
        until = time.time() + 3
        while time.time() < until and p.poll() is None and not any(f.endswith('.new') for f in os.listdir(at)): pass
    p.send_signal(signal.SIGKILL); p.wait(); r.join()
    if p.returncode != -signal.SIGKILL: wrong(f'it ended by itself: {p.returncode} {p.stderr.read()[-400:]}'); break
    kills += 1; amid += any(f.endswith('.new') for f in os.listdir(at))
    for l in lines:
        m = re.match(r'done-(\d+), keys', l)
        if m: done.add(int(m[1]))
    now = parts(); play = next(s for name, s in now.values() if name == 'play')
    for i, (name, s) in first.items():
        if i not in now: wrong(f'turn {turn}: {name} is gone')
        elif name != 'play' and now[i][1] != s: wrong(f'turn {turn}: {name} says something else')
    kept = {}
    for name, s in now.values():
        m = re.fullmatch(r'kept(\d+)(called)?\d*', name)
        if m: kept.setdefault(int(m[1]), []).append((m[2] or 'kept', s))
    for n in sorted(done):
        if n not in kept: wrong(f'turn {turn}: the cell of round {n} is gone'); continue
        if len(kept[n]) != 1: wrong(f'turn {turn}: the cell of round {n} is there {len(kept[n])} times')
        name, s = kept[n][0]
        if str(1000 + n) not in s: wrong(f'turn {turn}: the cell of round {n} lost what it is: {s}')
        if name != ('called' if n % 3 == 0 else 'kept'): wrong(f'turn {turn}: the cell of round {n} has its old name')
        if str(1000 + n) not in play: wrong(f'turn {turn}: the line of round {n} in play is gone')
    # of a round that was cut short there may be more or less; the next begins after it
    begun = max([begun] + list(done) + list(kept)); next_one = begun + 1
    # it opens again, and nothing is said to be unreadable
    said = subprocess.run([build, at, 'check'], capture_output=True, text=True)
    if said.returncode < 0 or 'at byte' in said.stdout + said.stderr or 'panic' in said.stderr: wrong(f'turn {turn}: it does not open again: {(said.stdout + said.stderr)[-300:]}')
    if bad: break
print(f'seed {seed}: killed {kills} times, {amid} while a file was being written, in {begun} rounds, {len(done)} of them whole, {len(stray)} files had their old name, {len(bad)} wrong')
if bad: print('  see ' + at)
sys.exit(1 if bad else 0)
