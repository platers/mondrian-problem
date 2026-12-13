from math import lcm,gcd
from fractions import Fraction as Q
from collections import Counter
import csv,json
from pathlib import Path
def extend(n,T,swap):
    k=len(T)
    if swap:T=[(y,x,h,w)for x,y,w,h in T]
    if any(h==n for x,y,w,h in T):return
    T=[(k*x,(k+1)*y,k*w,(k+1)*h)for x,y,w,h in T]+[(k*n,0,n,(k+1)*n)]
    g=gcd(*(a for t in T for a in t))
    return ((k+1)*n//g,[(x//g,y//g,w//g,h//g) for x,y,w,h in T])
def distinct(T):
    return len({tuple(sorted([w,h])) for x,y,w,h in T})==len(T)
def sizes(start,dep):
    roots={}
    for i,(n,T) in enumerate(start):
        for axis in [0,1]:
            for j in range(dep+1):
                if distinct(T) and n not in roots:roots[n]=(i+1,axis,j)
                z=extend(n,T,axis if j==0 else 1)
                if not z:break
                n,T=z
            n,T=start[i]
    ans={}
    for n in sorted(roots):
        if all(n%m for m in ans):ans[n]=roots[n]
    return ans
def density(bases):
    table=Counter()
    for n in bases:
        diff=Counter({n:1})
        for m,z in table.items():diff[lcm(m,n)]-=z
        table.update(diff)
        table=Counter({m:z for m,z in table.items()if z})
    return sum(Q(z,m)for m,z in table.items())
def board(n,T):
    k=len(T)
    assert type(n) is int and n>0 and k>1 and distinct(T)
    for i,(x,y,w,h) in enumerate(T):
        assert all(type(z) is int for z in (x,y,w,h))
        assert 0<=x<x+w<=n and 0<=y<y+h<=n and k*w*h==n*n
        for a,b,c,d in T[:i]:
            assert a+c<=x or x+w<=a or b+d<=y or y+h<=b
    assert gcd(n,*(a for t in T for a in t))==1
    # Every proper rectangular union must have opposite corners
    # contributed by its top-left and bottom-right tiles.
    for x,y,_,_ in T:
        for a,b,c,d in T:
            X,Y=a+c,b+d
            if x>=X or y>=Y:continue
            inside=sum(x<=u and u+w<=X and y<=v and v+h<=Y for u,v,w,h in T)
            if 1<inside<k:assert inside*n*n<k*(X-x)*(Y-y)
    shapes=tuple(sorted((Q(min(w,h),n),Q(max(w,h),n))for _,_,w,h in T))
    return shapes

def main():
    here=Path(__file__).resolve().parent
    rows=json.loads((here/'irreducible.json').read_text())
    assert [z['trace']for z in rows]==(here/'traces.txt').read_text().splitlines()
    start=[(z['side'],z['tiles'])for z in rows]
    keys=set()
    for n,T in start:
        t=board(n,T)
        assert t not in keys
        keys.add(t)
    assert len(keys)==27
    print(len(start),'distinct irreducible tilings with different shape lists, counts',sorted(set(len(T)for n,T in start)))
    n,T=min(start,key=lambda z:len(z[1]))
    with open(here.parent/'solution39.csv') as f:
        assert [list(map(int,r[1:])) for r in list(csv.reader(f))[1:]]==T
    assert len({a for t in T for a in t[2:]})==78
    import re
    src=(here.parent/'lean/Smaller.lean').read_text()
    for k in range(39,42):
        block=src.split('namespace Case'+str(k)+'\n')[1].split('def tile')[0]
        numbers=re.findall(r'⟨(\d+), (\d+), (\d+), (\d+)⟩',block)
        assert [list(map(int,t)) for t in numbers]==[list(t) for t in T]
        assert str(n) in block and str(n*n//k) in block and distinct(T)
        if k==39:
            ratio=max((Q(max(w,h),min(w,h)),i)for i,(_,_,w,h)in enumerate(T,1))
            print(n,'side, area',n*n//k,'greatest ratio',ratio[0],'at tile',ratio[1])
        n,T=extend(n,T,1)
    bases=sizes(start,20)
    assert len(bases)==81
    saved=here/'bases.csv'
    if saved.exists():
        with open(saved) as f:
            assert [list(map(int,r)) for r in list(csv.reader(f))[1:]]==[[n,*val]for n,val in bases.items()]
    for b,(i,first,j) in bases.items():
        n,T=start[i-1]
        for count in range(j):
            n,T=extend(n,T,1 if count else first)
        assert n==b and distinct(T)
        for l,(x,y,w,h) in enumerate(T):
            assert 0<=x<x+w<=n and 0<=y<y+h<=n and w*h*len(T)==n*n
            assert all(a+c<=x or x+w<=a or b+d<=y or y+h<=b for a,b,c,d in T[:l])
    z=density(bases)
    print(len(bases),'incomparable successful bases, density of union',z)
    print('One in',float(1/z))
    assert z>Q(1,903000000)
    return bases
if __name__=='__main__':main()
