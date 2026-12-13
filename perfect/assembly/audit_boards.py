"""Exact checks of the square records, their Lean data, and the strip base."""
from pathlib import Path
import re,csv,sys
from math import gcd
from fractions import Fraction as Q
base=Path(__file__).resolve().parents[1]
sys.path.insert(0,str(base/'catalogue'))
from check import board,extend,distinct,density,sizes
import json

def check():
    source=(base/'lean/Thirty.lean').read_text()+(base/'lean/Minimum.lean').read_text()
    start=[]
    for k in [24,30,37]:
        with open(base/f'solution{k}.csv')as f:
            T=[list(map(int,t[1:]))for t in list(csv.reader(f))[1:]]
        n=max(x+w for x,y,w,h in T)
        assert len(T)==k
        board(n,T)
        ratio=max(Q(max(w,h),min(w,h))for x,y,w,h in T)
        print(k,'tiles, side',n,'irreducible, largest aspect ratio',ratio)
        start.append((n,T))
        for count in range(k,{24:26,30:34,37:38}[k]):
            block=source.split('namespace Case'+str(count)+'\n')[1].split('def tile')[0]
            numbers=re.findall(r'⟨(\d+), (\d+), (\d+), (\d+)⟩',block)
            assert [list(map(int,t)) for t in numbers]==[list(t) for t in T]
            assert str(n) in block and str(n*n//count) in block and distinct(T)
            assert len({a for t in T for a in t[2:]})==2*count
            if count<33:n,T=extend(n,T,count!=30)
    n,T=start[0]
    n,T=extend(n,T,False)
    assert n==184800 and not distinct(T)
    n,T=extend(n,T,True)
    assert n==2402400 and distinct(T)
    with open(base/'solution26.csv')as f:
        assert T==[tuple(map(int,t[1:])) for t in list(csv.reader(f))[1:]]
    block=source.split('namespace Case26')[1].split('def tile')[0]
    assert T==[tuple(map(int,t)) for t in re.findall(r'⟨(\d+), (\d+), (\d+), (\d+)⟩',block)]
    print('26 tiles, side',n,'from two strips')
    old=json.loads((base/'catalogue'/'irreducible.json').read_text())
    start.extend((z['side'],z['tiles'])for z in old)
    roots=sizes(start,20)
    den=density(roots)
    print(len(roots),'base sizes. Density of their multiples',den,'or one in',float(1/den))
    with open(base/'assembly'/'bases.csv')as f:
        assert [list(map(int,r)) for r in list(csv.reader(f))[1:]]==[[m,*val]for m,val in roots.items()]
    return roots
if __name__=='__main__':check()
