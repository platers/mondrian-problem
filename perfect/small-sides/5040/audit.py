"""Verify which side-5040 tile counts still need work. Run without -O."""
from collections import defaultdict
from pathlib import Path
import sys
base=Path(__file__).resolve().parent
sys.path.insert(0,str(base.parent))
from size import boards
cases={(n,k,A,len(t)) for n,k,A,t in boards(5040) if n==5040 and k>=24}
assert cases=={tuple(map(int,row.split())) for row in (base/'inputs.txt').read_text().splitlines()}
modes={k:{'all':1} for n,k,a,b in cases if k>24}
modes[28]['all']=2
modes[35]['all']=3
modes[36]={'0':3,'1':3,'2':1,'3':1}
modes[42]={'0':1,'1':1,'2':1}
runs=defaultdict(dict)
for s in (base/'records.txt').read_text().splitlines():
    mode,*t,end=s.split()
    n,k,j,d,v,w,a,b,c,e,f=map(int,t)
    assert n==5040 and d==modes[k][mode] and 0<=j<d and end=='excluded'
    assert j not in runs[k,mode] and v>0 and w>0 and a>=b>=c>=e>=0 and f>=e
    runs[k,mode][j]=(a,b,c,e,f)
print('24 excluded at this side by the minimum-count classification')
print('tiles mode batches required joined oriented both-lines sweeps calls')
pending=[]
for k,dd in sorted(modes.items()):
    for m,d in dd.items():
        if (k,m)==(42,"1"): continue
        r=runs[k,m]
        print(k,m,len(r),d,*(sum(y) for y in zip(*r.values())))
        if len(r)<d: pending.append((k,m))
a=[list(map(int,r.split())) for r in (base/'split/settled14.txt').read_text().splitlines()[1:]]
assert len(a)==6 and [r[0] for r in a]==list(range(6))
assert all(r[1]==24659 and 0<=r[8]<=r[6]<=r[4]<=r[3]<=r[1] for r in a)
assert [sum(r[j]for r in a)for j in [1,3,4,6,8]]==[147954,7021,3161,10,0]
print('42 mode 1 has a separate multi-stage record, from 147954 to zero in six partitions')
print('Unresolved cases',pending)
