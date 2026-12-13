"""Exact aspect bounds, allowing independent stretching on each axis."""
import csv, json
from pathlib import Path
from fractions import Fraction as F

base=Path(__file__).resolve().parents[1]
def solve(T):
    A={w*h for x,y,w,h in T}
    assert len(A)==1
    wide=max(F(w,h) for x,y,w,h in T)
    tall=max(F(h,w) for x,y,w,h in T)
    ratio=F(max(w for x,y,w,h in T),min(w for x,y,w,h in T))
    assert wide*tall==ratio**2
    return ratio,len(T),wide,tall

def catalogue():
    for k in (24,30,37):
        with (base/f'solution{k}.csv').open()as f:
            rows=csv.reader(f)
            next(rows)
            yield [list(map(int,r[1:])) for r in rows]
    for t in json.loads((base/'catalogue/irreducible.json').read_text()):
        yield t['tiles']

def check():
    a=sorted(map(solve,catalogue()))
    assert len(a)==30
    r,k,L,B=a[0]
    assert k==30 and L==F(98304,6125) and B==F(88445,6534)
    assert 30*B>L**2
    assert a[1][0]==F(440,27)>L
    print('catalogue entries',len(a))
    print('least possible by stretching a single block',r,'at',k,'tiles')
    print('next smallest',a[1][0],'at',a[1][1],'tiles')
    print('30-piece square, widest and tallest',L,B)
    print('margin in strip inequality',30*B-L*L)
if __name__=='__main__':check()
