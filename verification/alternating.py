"""Small exact demonstrations of the alternating-cuts proof.
Finite examples use adjustable branching, depth and perturbation size.
No floating point is used to place a single cut.
"""
from fractions import Fraction as F
import random, math

def example(n,B,h,S,b,seed,noise,cap):
    assert h%2==0
    k=B**h*S
    rng=random.Random(seed)
    cols=[]; starts=set()
    def split(x,y,w,l,s,j):
        if j==h:
            starts.add(len(cols))
            t,r=divmod(s,b)
            assert t>=r and b>=2
            for i in range(t):
                m=b+(i<r)
                W=w*m/s
                assert W*l==F(m*n*n,k)
                cols.append((x,y,W,l,m))
                x+=W
            return
        R=max(1, int(F(k,B**(j+1))*noise))
        z=[rng.randint(-R,R) for _ in range(B)]
        parts=[s//B+(i<s%B)+z[i]-z[(i+1)%B] for i in range(B)]
        assert sum(parts)==s and min(parts)>0
        for a in parts:
            if j%2==0: split(x,y,w*a/s,l,a,j+1); x+=w*a/s
            else: split(x,y,w,l*a/s,a,j+1); y+=l*a/s
    split(F(0),F(0),F(n),F(n),k,0)
    from collections import Counter
    load=Counter()
    boxes=[]; used=set(); mw=mh=0
    columns=[]
    # Width pass. Cut within each proper terminal block independently.
    pos=0
    def near(z):
        base=round(z)
        for a in range(2*k+5):
            yield base+((a+1)//2)*(1 if a%2 else -1)
    while pos<len(cols):
        x,y,w,l,m=cols[pos]
        s=pos
        at=x
        while pos<len(cols) and cols[pos][0]==at and cols[pos][1]==y and cols[pos][3]==l and (pos==s or pos not in starts):
            at+=cols[pos][2]; pos+=1
        assert pos-s>=2
        left,right=math.floor(x),math.floor(at)
        y0,y1=math.floor(y),math.floor(y+l)
        for i in range(s,pos-1):
            x,_,w,_,m=cols[i]
            last=(i==pos-2)
            for cut in near(x+w):
                if not left<cut<right:continue
                if load[cut-left]>=cap:continue
                if last and load[right-cut]>=cap:continue
                break
            else: raise ArithmeticError("No cut available")
            mw=max(mw,math.ceil(abs(cut-x-w)))
            load[cut-left]+=m
            columns.append((left,cut,y0,y1,y,l,m))
            left=cut
        m=cols[pos-1][-1]
        load[right-left]+=m
        columns.append((left,right,y0,y1,y,l,m))
    # Height pass. Repeating a height at a different width is legal.
    for x0,x1,y0,y1,y,l,m in columns:
        z=y0; width=x1-x0
        for i in range(1,m):
            goal=y+l*i/m
            for v in near(goal):
                first=v-z
                if not z<v<y1 or (width,first) in used:continue
                if i==m-1 and ((width,y1-v) in used or y1-v==first):continue
                break
            else: raise ArithmeticError("No cut available")
            mh=max(mh,math.ceil(abs(v-goal)))
            used.add((width,first))
            boxes.append((x0,z,width,first))
            z=v
        boxes.append((x0,z,width,y1-z)); used.add((width,y1-z))
    assert len(boxes)==len(used)==k
    assert len({tuple(sorted(pair)) for pair in used})==k
    assert max(w for w,l in used)<min(l for w,l in used)
    # Independently verify coverage by sweeping events. Active height intervals
    # must give a disjoint cover of the full height at each horizontal position.
    events={}
    for x,y,w,l in boxes:
        assert 0<=x<x+w<=n and 0<=y<y+l<=n
        events.setdefault(x,[]).append((1,y,y+l))
        events.setdefault(x+w,[]).append((-1,y,y+l))
    active=set()
    for x in sorted(events):
        for op,y,z in sorted(events[x]):
            if op==-1:active.remove((y,z))
            else:
                assert (y,z) not in active
                active.add((y,z))
        prev=0
        for y,z in sorted(active):
            assert y==prev
            prev=z
        assert prev==(n if x<n else 0)
    assert min(events)==0 and max(events)==n
    areas=[w*l for _,_,w,l in boxes]
    assert sum(areas)==n*n
    print(f"n={n:,}   k={k:,}   depth={h}   max cut displacement <= ({mw}, {mh})   spread={max(areas)-min(areas):,}   widths < heights. Coverage checked.")
    return boxes

if __name__=='__main__':
    if not __debug__: raise SystemExit("Run without -O")
    example(1_000_003,4,2,40,4,5,F(1,20),12)
    example(10_000_019,4,4,40,4,5,F(1,20),24)
    example(100_000_007,4,4,80,6,2,F(1,21),30)
    example(1_000_000_007,5,4,130,8,9,F(1,30),40)
    example(10_000_000_019,4,6,64,5,2,F(1,30),20)
