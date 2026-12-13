"""Compare all eight ways to put the 24-tile core beside a strip."""
from pathlib import Path
from fractions import Fraction as Q
from math import lcm,gcd
from itertools import combinations
import csv, re, sys

root=Path(sys.argv[1]) if len(sys.argv)>1 else Path(__file__).resolve().parents[2]
with open(root/'solution24.csv') as f:
    T=[tuple(Q(int(v),4435200) for v in t[1:])for t in list(csv.reader(f))[1:]]
def orbit(t):
    for B in (t,[(y,x,h,w)for x,y,w,h in t]):
        for a in (False,True):
            for b in (False,True):
                yield [(1-x-w if a else x,1-y-h if b else y,w,h)for x,y,w,h in B]

def variants():
    unique={}
    for j,B in enumerate(orbit(T)):
        f=Q(24,25)
        V=[(f*x,y,f*w,h)for x,y,w,h in B]+[(f,Q(0),1-f,Q(1))]
        n=lcm(*(v.denominator for t in V for v in t))
        assert all(x>=0 and y>=0 and x+w<=1 and y+h<=1 and w*h==Q(1,25) for x,y,w,h in V)
        for (x,y,w,h),(a,b,c,d) in combinations(V,2):
            assert x+w<=a or a+c<=x or y+h<=b or b+d<=y
        S=[tuple(int(v*n) for v in t)for t in V]
        assert gcd(*(a for x,y,w,h in S for a in (w,h)))==1
        same=[(i+1,r+1)for i,r in combinations(range(25),2) if sorted(S[i][2:])==sorted(S[r][2:])]
        if j<4:
            assert same and n==184800
            if j==0:print(n,'has matches',same)
        else:
            assert not same and n==110880000
            canonical=min(tuple(sorted(a))for a in orbit(V))
            unique.setdefault(canonical,S)
    assert len(unique)==2
    return list(unique.values())
if __name__=='__main__':
    first,second=variants()
    lean=(root/'lean/Minimum.lean').read_text().split('namespace Case25\n')[1].split('def tile')[0]
    data=[tuple(map(int,t)) for t in re.findall(r'⟨(\d+), (\d+), (\d+), (\d+)⟩',lean)]
    assert data==first
    print('Eight placements. Four fail, four pass, two distinct up to symmetry. Both have least side 110880000.')
    for label,V in [('a',first),('b',second)]:
        f=root/'search'/'order25'/f'case25{label}.csv'
        if f.exists():
            assert list(csv.reader(f.open()))==[['id','x','y','width','height']]+[[str(i),*map(str,t)]for i,t in enumerate(V,1)]
def reducible26():
    """Orient the outside strip on the right and the next one on top."""
    by_side={}
    for B in orbit(T):
        f=Q(24,25)
        V=[(x,f*y,w,f*h) for x,y,w,h in B]+[(Q(0),f,Q(1),1-f)]
        f=Q(25,26)
        D=[(f*x,y,f*w,h) for x,y,w,h in V]+[(f,Q(0),1-f,Q(1))]
        assert all(x>=0 and y>=0 and x+w<=1 and y+h<=1 and w*h==Q(1,26) for x,y,w,h in D)
        for (x,y,w,h),(a,b,c,d) in combinations(D,2):
            assert x+w<=a or a+c<=x or y+h<=b or b+d<=y
        assert len({tuple(sorted((w,h))) for x,y,w,h in D})==26
        n=lcm(*(v.denominator for t in D for v in t[2:]))
        assert all((z*n).denominator==1 for t in D for z in t)
        canonical=min(tuple(sorted(a)) for a in orbit(D))
        by_side.setdefault(n,set()).add(canonical)
    counts={n:len(z) for n,z in by_side.items()}
    assert counts=={2402400:4,2882880000:4}
    print("Reducible 26-tile drawings grouped by least side",counts)

if __name__=='__main__':
    reducible26()
