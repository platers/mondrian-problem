"""Both possible sequences of alternating strips around the 24-tile pattern."""
from pathlib import Path
import csv
from fractions import Fraction as F
from math import lcm
def options(T,steps):
    result={}
    for transpose in [False,True]:
        a=[(h,w) if transpose else (w,h) for w,h in T]
        for j in range(steps+1):
            k=len(a)
            assert all(x*y*k==1 for x,y in a)
            assert len(set(x for x,y in a))==len(set(y for x,y in a))==k
            n=lcm(*(z.denominator for t in a for z in t))
            if len(set(tuple(sorted(t)) for t in a))==k:
                result.setdefault(k,set()).add(n)
            a=[(F(k,k+1)*y,x) for x,y in a]+[(F(1,k+1),F(1))]
    return result
def main(root):
    with open(root/'solution24.csv')as f:
        T=[(F(int(t[3]),4435200),F(int(t[4]),4435200))for t in list(csv.reader(f))[1:]]
    D=options(T,16)
    assert all(k in D for k in range(24,41))
    assert min((n,k) for k,L in D.items() for n in L)==(2402400,26)
    for k,L in sorted(D.items()):
        print(k,*sorted(n for n in L if not any(m<n and n%m==0 for m in L)))
if __name__=='__main__':main(Path(__file__).resolve().parents[1])
