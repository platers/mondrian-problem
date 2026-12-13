"""All reducible 27-piece squares, after making the last two strips top and right."""
from fractions import Fraction as Q
from itertools import combinations
from math import lcm
from pathlib import Path
import sys
sys.path.insert(0,str(Path(__file__).resolve().parents[1]/'order25'))
from variants import T,orbit

def add_right(t):
    f=Q(len(t),len(t)+1)
    return [(f*x,y,f*w,h)for x,y,w,h in t]+[(f,Q(0),1-f,Q(1))]
def transpose(t):
    return [(y,x,h,w)for x,y,w,h in t]
def flip(t):
    return [(1-x-w,y,w,h)for x,y,w,h in t]

found={}
for core in orbit(T):
    r=add_right(core)
    for s in (r,flip(r)):
        b=add_right(transpose(add_right(transpose(s))))
        assert len(b)==27 and len({tuple(sorted((w,h))) for x,y,w,h in b})==27
        for x,y,w,h in b:
            assert x>=0 and y>=0 and x+w<=1 and y+h<=1 and w*h==Q(1,27)
        for (x,y,w,h),(u,v,a,c) in combinations(b,2):
            assert x+w<=u or u+a<=x or y+h<=v or v+c<=y
        n=lcm(*(v.denominator for t in b for v in t[2:]))
        assert all((z*n).denominator==1 for t in b for z in t)
        canonical=min(tuple(sorted(a))for a in orbit(b))
        found.setdefault(n,set()).add(canonical)
totals={n:len(V) for n,V in found.items()}
print(totals)
assert totals=={32432400:8,8648640000:8}
