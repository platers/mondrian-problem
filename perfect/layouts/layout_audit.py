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
        assert len(G)==n and F==factorial(k) and s<t and t in G[s]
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

def verify_stats(fname):
    lines=Path(fname).read_text().splitlines()
    assert len(lines)==30
    ng=nr=0
    for m in range(6,21):
        i=2*(m-6)
        assert lines[i]==f'Edges {m}'
        words=lines[i+1].split()
        counts=dict(zip(words[::2],map(int,words[1::2])))
        assert counts['roots']==counts['graphs']*m and counts['unresolved']==0
        ng+=counts['graphs']
        nr+=counts['roots']
    assert (ng,nr)==(45976,901566)
    print(f'{ng} graphs, {nr} distinguished edge choices, no unresolved cases.')

if __name__=='__main__':
    verify_stats(sys.argv[1])
    sols=verify_solutions(sys.argv[2])
    print(f'{len(sols)} different printed assignments. Each has repeated lengths.')
