#!/bin/bash
# Where the time goes, in machine code: code.sh FILE.parts [FRAMES] writes, for each function that
# ran, its instructions with how many samples hit each.
cd "$(dirname "$0")" || exit 1
t=$(mktemp -d); mc=/opt/homebrew/opt/llvm/bin/llvm-mc
build/parts "$1" run "${2:-1500}" "$t/code" > "$t/out" & p=$!
sleep 1.2
worker=$(for q in $(pgrep -f "run ${2:-1500} $t/code"); do ps -o time=,pid= -p "$q"; done | sort | tail -1 | awk '{print $2}')
sample "$worker" 2 -mayDie -file "$t/sample" >/dev/null 2>&1
wait $p
python3 - "$t" "$mc" <<'P'
import re,subprocess,sys
t,mc=sys.argv[1:]
hits={}; stack=[]
tree=[]
for l in open(t+'/sample'):
    if l.startswith('Total number'): break
    m=re.match(r'^([ +!:|]*?)(\d+) (.*?)  .*?\[0x([0-9a-f]+)',l)
    if m: tree.append((len(m[1]),int(m[2]),m[3],int(m[4],16)))
for i,(d,n,name,a) in enumerate(tree):
    own=n
    for d2,n2,_,_ in tree[i+1:]:
        if d2<=d: break
        if d2==d+2: own-=n2
    k=a if name.startswith('???') else name
    hits[k]=hits.get(k,0)+own
total=sum(hits.values())
for k,v in sorted(((k,v) for k,v in hits.items() if isinstance(k,str) and v>5),key=lambda x:-x[1]): print(f"{v:6d} {k}")
L=open(t+'/code').read().split('\n')
out=[]
for h,b in zip(L[::2],L[1::2]):
    if not h: continue
    _,name,which,at=h.split(); at=int(at,16)
    asm=[x.strip() for x in subprocess.run([mc,'-disassemble','-triple=arm64-apple-darwin'],input=b,capture_output=True,text=True).stdout.split('\n') if x.strip() and not x.strip().startswith('.')]
    # a return address is the instruction after its call
    s=sum(hits.get(at+4*i,0) for i in range(len(asm)))
    out.append((s,name,which,at,asm))
for s,name,which,at,asm in sorted(out,key=lambda x:-x[0]):
    print(f"\n== {name} {which}: {s} of {total} samples, {len(asm)} instructions")
    if s:
        for i,x in enumerate(asm): print(f"{hits.get(at+4*i,0) or '':>6} {4*i:5x}  {x}".replace('\t',' '))
P
rm -r "$t"
