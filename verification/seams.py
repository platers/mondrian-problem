"""Check seam counting and the restricted pairing in Paper 19 on finite layouts.
Run python3 -B seams.py in the verification directory. No third-party modules.
"""
from collections import defaultdict
from fractions import Fraction as F
from pathlib import Path
import gzip
if not __debug__:
    raise SystemExit("Enable assertions.")

def seam_rows(n,boxes):
    # The first axis varies along the seam.
    points=defaultdict(list)
    for i,(x,y,w,h) in enumerate(boxes):
        if y>0: points[y].append((x,x+w,i,1))
        if y+h<n: points[y+h].append((x,x+w,i,-1))
    rows=[]
    for lines in points.values():
        # Intervals that only touch at one point stop at a crossing.
        end=-1
        for l,r,i,sgn in sorted(lines):
            if l>=end:
                rows.append({})
            rows[-1][i]=sgn
            end=max(end,r)
    for row in rows:
        assert sum(boxes[i][2]*s for i,s in row.items())==0
    return rows

def kernel(k,rows):
    # Sparse exact elimination. One row per pivot.
    pivots={}
    for row in rows:
        r={i:F(v) for i,v in row.items()}
        while r:
            i=min(r)
            if i not in pivots:
                pivots[i]={j:v/r[i] for j,v in r.items()}
                break
            scale=r[i]
            for j,v in pivots[i].items():
                val=r.get(j,0)-scale*v
                if val: r[j]=val
                else: r.pop(j,None)
    basis=[]
    for j in range(k):
        if j in pivots: continue
        u={j:1}
        for i,row in sorted(pivots.items(),reverse=True):
            s=-sum(v*u[h] for h,v in row.items() if h in u)
            if s: u[i]=s
        basis.append(u)
    return basis

def pairing(k,rows,cols):
    A=kernel(k,rows)
    B=kernel(k,cols)
    gram=[]
    for a in A:
        r={}
        for t,b in enumerate(B):
            s=sum(v*b[i] for i,v in a.items() if i in b)
            if s: r[t]=s
        gram.append(r)
    return len(B)-len(kernel(len(B),gram))

def verify(n,boxes):
    k=len(boxes)
    rows=seam_rows(n,boxes)
    cols=seam_rows(n,[(y,x,h,w) for x,y,w,h in boxes])
    points=defaultdict(int)
    b=0
    for x,y,w,h in boxes:
        for i in (x,x+w):
            for j in (y,y+h):
                points[i,j]+=1
        b+=(x==0)+(x+w==n)+(y==0)+(y+h==n)
    crossings=sum(v==4 for v in points.values())
    assert len(rows)+len(cols)==k-1+crossings
    sizes=[len(a) for a in rows+cols]
    assert sum(4-j for j in sizes)==b-4+4*crossings
    assert pairing(k,rows,cols)==1
    for cutoff in (3,5):
        drop={k//2}
        def kept(rs):
            return [a for a in rs if len(a)<=cutoff and not drop.intersection(a)]+[{i:1} for i in drop]
        t=pairing(k,kept(rows),kept(cols))
        assert t<=1+4*len(drop)+sum(z>cutoff for z in sizes)
    return crossings

cases=[]
with gzip.open((Path(__file__).resolve().parent / "data" / "peg3000.txt.gz"),"rt") as f:
    for line in f:
        n,_,*data=line.split()
        n=int(n)
        if n<=110 or n in (140,200,435,780,989,1299,2026,3000):
            cases.append((n,[tuple(map(int,data[i:i+4])) for i in range(0,len(data),4)]))
s=sum(verify(*r) for r in cases)
print(f"Verified counts and exact pairing ranks on {len(cases)} stored tilings with {s} crossings.")
# Crossings and equal lengths are allowed in the general rank claim.
for m in range(2,9):
    assert verify(m,[(i,j,1,1) for i in range(m) for j in range(m)])==(m-1)**2
print("Also checked grids of orders 2 through 8. Each layout tested with all seams and two sets of deletions.")
