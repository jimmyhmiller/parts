#!/usr/bin/env python3
"""How long a frame of bench/meet.parts takes, with the balls found near where they are and with all gone through.

bench/meet.py [ROWS…]     each as a program of its own; both have to end in the same state
"""
import os, re, subprocess, sys, tempfile
here = os.path.dirname(os.path.abspath(__file__))
parts = os.path.join(here, "..", "build", "parts")
text = open(os.path.join(here, "meet.parts")).read()
t = tempfile.mkdtemp()
for rows in [int(x) for x in sys.argv[1:]] or [100, 1000, 10000, 100000]:
    said = {}
    frames = 5 if rows > 50000 else 40
    for how in ["near", "all"]:
        p = f"{t}/{how}{rows}"
        s = text.replace("ROWS", str(rows)).replace("WIDE", str(int(30 * rows ** .5)))
        open(p + ".parts", "w").write(s if how == "near" else s.replace(" (found-near at)", ""))
        r = subprocess.run([parts, p + ".parts", "export", p], capture_output=True, text=True)
        if r.returncode: sys.exit(r.stdout + r.stderr)
        o = subprocess.run([p, "frames", str(frames)], capture_output=True, text=True).stdout
        said[how] = [float(re.search(r"half within ([0-9.]+) us", o)[1]), re.search(r"^state .*", o, re.M)[0]]
    (near, a), (every, b) = said["near"], said["all"]
    print(f"{rows:7d} balls: {near / 1000:9.3f} ms a frame, going through all {every / 1000:10.3f} ms, {every / near:6.1f} times as long{'' if a == b else '   NOT THE SAME'}", flush=True)
