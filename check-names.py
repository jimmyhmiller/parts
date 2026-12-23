#!/usr/bin/env python3
"""Whether somebody can give a part of their own any name that the library has, without the library minding."""
import os, re, subprocess, sys, tempfile
os.chdir(os.path.dirname(os.path.abspath(__file__)))
build = os.environ.get('PARTS', 'build/parts'); home = tempfile.mkdtemp(); bad = 0
names = re.findall(r'^\(part (\S+)', open('src/library/base.parts').read(), flags=re.M)
for n in names:
    f = f'{home}/{n}.parts'; open(f, 'w').write(f'(part {n} (function (params) whole 7))\n(part t (test (expect ({n}) 7)))\n')
    said = subprocess.run([build, f, 'check'], capture_output=True, text=True); ran = subprocess.run([build, f, 'test', 'all'], capture_output=True, text=True).stdout
    if (said.stdout + said.stderr).strip() or '1 tests, 0 failed' not in ran: bad += 1; print(f'{n}: {said.stdout}{said.stderr}{ran}')
print('ok' if not bad else 'wrong', len(names), 'names of the library,', bad, 'that nobody else can have')
sys.exit(1 if bad else 0)
