import sys,re
for f in sys.argv[1:]:
    t=open(f).read();rows={}
    for m in re.finditer(r'^(\w+):\|(.*?)\s+\| avg',t,re.M):
        rows[m.group(1)]=[tuple(map(int,x.split()[1].split('/')[:2])) for x in m.group(2).split('|')]
    if not rows: print(f,'FAIL',t[:200]);continue
    B=['doom','pit','epic','grim'];out=[]
    for i,b in enumerate(B):
        pl=sum(w for w,l in rows[b])/4; rv=sum(l for w,l in [rows[x][i] for x in B])/4
        out.append(f"{b} {pl:.0f}+{rv:.0f}={(pl+rv)/2:.1f}")
    print(t.split('\n')[0],' | '.join(out))
