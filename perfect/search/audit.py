"""Independently check recovered rational potentials and the run transcript."""
from fractions import Fraction
from math import factorial
from pathlib import Path
import sys
def verify_solutions(fname):
    unique=set()
    for line in Path(fname).read_text().splitlines():
        typ,n,g,s,t,F,*x=line.split()
        assert typ=='repeated'
        n,s,t,F=map(int,(n,s,t,F))
        X=[Fraction(int(a),F) for a in x]
        assert len(X)==n and X[s]==0 and X[t]==1
        G=[[ord(c)-97 for c in z] for z in g.split(',')]
        k=sum(map(len,G))//2-1
        assert len(G)==n and F==factorial(k)//(20 if k==21 else 1) and s<t and t in G[s]
        h=[]
        for i,N in enumerate(G):
            assert 0<=X[i]<=1 and len(set(N))==len(N)
            total=0
            for j in N:
                assert i in G[j] and X[i]!=X[j]
                if {i,j}=={s,t}: continue
                d=X[i]-X[j]
                total+=1/d
                if i<j: h.append(abs(d))
            assert total==(-k if i==s else k if i==t else 0)
        assert len(h)==k and len(set(h))<k
        assert all((F/(v*k)).denominator==1 for v in h)
        unique.add(line)
    return unique

if __name__=='__main__':
    for k,total in [(20,374),(21,871)]:
        sols=verify_solutions(Path(__file__).with_name(f'hits{k}'))
        assert len(sols)==total
        print(k,len(sols),'exact assignments, all with a repeated length')
