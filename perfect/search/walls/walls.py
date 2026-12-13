"""Count maximal straight internal seams in the coordinate files and audit the logs."""
import ast, csv, re
from pathlib import Path
assert __debug__
base=Path(__file__).resolve().parent
def seams(tiles):
    by={}
    for x,y,w,h in tiles:
        by.setdefault(y,[]).append((x,x+w))
        by.setdefault(y+h,[]).append((x,x+w))
    out=[]
    for y,s in sorted(by.items()):
        if y==0 or y==max(by):continue
        hi=-1
        for l,r in sorted(s):
            if hi<l:out.append([y,l,r])
            else:out[-1][2]=max(hi,r)
            hi=max(hi,r)
    return out
def count(fn):
    with fn.open()as f:
        tiles=[tuple(map(int,row[1:])) for row in list(csv.reader(f))[1:]]
    H=seams(tiles)
    V=seams([(y,x,h,w)for x,y,w,h in tiles])
    C=[(x,y) for y,a,b in H for x,c,d in V if a<x<b and c<y<d]
    assert len(tiles)==1+len(C)+len(H)+len(V)
    print(fn.name,'horizontal',len(H),'vertical',len(V),'crossings',len(C))
    return len(H),len(V),len(C)
assert count(base/'../../solution24.csv')==(11,12,0)
assert count(base/'../../solution26.csv')==(13,12,0)
s=(base/'../run24.txt').read_text()
assert re.findall(r'([0-9]+) polytopes written',s)==['36528','1556952','8085725']
assert re.search(r'\bunresolved 1\b', s) and re.findall(r'UNRESOLVED (\d+) ',s)==['13']
counts={24:36528+1556952}
for k in [25,26]:
    rows=(base/f'../order{k}/ledger.txt').read_text().splitlines()
    counts[k]=0
    for n in (11,12):
        q,=[r for r in rows if r.startswith(str(n)+'-')]
        d=ast.literal_eval(q.split(' ',2)[2])
        assert d['roots']==(k+1)*d['graphs'] and d['unresolved']==0
        counts[k]+=d['graphs']
for r in (base/'ledger.txt').read_text().splitlines():
    k,h,*p=r.split()
    k=int(k)
    d={a:int(b)for a,b in zip(p[::2],p[1::2])}
    assert re.fullmatch('[0-9a-f]{64}',h) and k not in counts
    assert d['roots']==(k+1)*d['graphs'] and d['unresolved']==0
    counts[k]=d['graphs']
assert counts=={24:1593480,25:1348567,26:790998,27:306470,28:70454,29:7595}
print(counts,sum(counts.values()),'graphs,',sum((k+1)*v for k,v in counts.items()),'choices')
