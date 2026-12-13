"""Rebuild the four smallest squares in the family of strip extensions."""
import csv
from fractions import Fraction as Q
from math import lcm
from pathlib import Path

root = Path(__file__).resolve().parents[1]
def read(k):
    with open(root / f'solution{k}.csv') as f:
        return [tuple(map(int,t[1:])) for t in list(csv.reader(f))[1:]]

start = [tuple(Q(n,4435200) for n in t) for t in read(24)]
def flip(T, u, v):
    return [(1-x-w if u else x, 1-y-h if v else y, w, h) for x,y,w,h in T]

def transpose(T):
    return [(y,x,h,w) for x,y,w,h in T]

def extend(T):
    f = Q(len(T),len(T)+1)
    return [(f*y,x,f*h,w) for x,y,w,h in T] + [(f,Q(0),1-f,Q(1))]

def side(T):
    if len({tuple(sorted((w,h))) for x,y,w,h in T}) != len(T):
        return None
    return lcm(*(z.denominator for t in T for z in t))

for T,expected in [(start,[4435200,110880000,2882880000,8648640000,242161920000]),
                   (transpose(start),[4435200,None,2402400,32432400,129729600])]:
    for size in expected:
        assert side(T)==size
        T=extend(T)

def canonical(T):
    return min(tuple(sorted(flip(t,u,v))) for t in [T,transpose(T)]
               for u in (False,True) for v in (False,True))

n = 2402400
boards = set()
for u in (False,True):
    for v in (False,True):
        T=extend(extend(flip(transpose(start),u,v)))
        assert side(T)==n
        assert len({d for x,y,w,h in T for d in (w,h)})==52
        for i,(x,y,w,h) in enumerate(T):
            assert 0<=x<x+w<=1 and 0<=y<y+h<=1 and w*h==Q(1,26)
            assert all((n*z).denominator==1 for z in (x,y,w,h))
            for a,b,c,d in T[:i]:
                assert x+w<=a or a+c<=x or y+h<=b or b+d<=y
        if not u and not v:
            assert [tuple(z*n for z in t) for t in T]==read(26)
        boards.add(canonical(T))
assert len(boards)==4
print('The five counts agree. Four 26-piece variants, each with 52 distinct lengths, are inequivalent under all eight square symmetries.')
