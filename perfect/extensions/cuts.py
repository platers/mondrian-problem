"""Find the least side using full cuts, single tiles and any of 30 patterns."""
from math import gcd, isqrt
from pathlib import Path
from functools import lru_cache
from collections import Counter
import json, csv, sys

root=Path(sys.argv[1]) if len(sys.argv)>1 else Path(__file__).resolve().parents[1]
ceiling=2402400

@lru_cache(None)
def factors(n):
    result=[]
    i=2
    while i*i<=n:
        if n%i==0:
            b=0
            while n%i==0:n//=i;b+=1
            result.append((i,b))
        i+=1 if i==2 else 2
    if n>1:result.append((n,1))
    return result

def divisors(n):
    d=[1]
    for p,e in factors(n):
        d=[a*p**b for a in d for b in range(e+1)]
    return d

def smallest(n):
    v=1
    for p,e in factors(n):v*=p**((e+1)//2)
    return v

def sources():
    for k in [24,30,37]:
        with open(root/f'solution{k}.csv')as f:
            yield [list(map(int,t[1:]))for t in list(csv.reader(f))[1:]]
    for z in json.loads((root/'catalogue'/'irreducible.json').read_text()):
        yield z['tiles']

patterns=[]
for i,t in enumerate(sources(),1):
    a=gcd(*(w for x,y,w,h in t))
    b=gcd(*(h for x,y,w,h in t))
    s=max(x+w for x,y,w,h in t)
    assert s==max(y+h for x,y,w,h in t)
    assert s%a==s%b==0
    X,Y=s//a,s//b
    dims=[(w//a,h//b) for x,y,w,h in t]
    A=X*Y//len(t)
    assert all(w*h==A for w,h in dims)
    patterns.append((i,len(t),A,X,Y,dims))
assert len(patterns)==30
boards=set()
for i,c,a,X,Y,dims in patterns:
    if max(X,Y)>ceiling:continue
    m=smallest(a)
    if m<=ceiling:print("base",i,c,a,X,Y,m)
    for n in range(m,ceiling+1,m):
        for k in divisors(n*n//a):
            if k>=c and n>=max(X,Y):boards.add((n,k))


def solve(n,k):
    A=n*n//k
    # All shapes of area A that fit in the square, one per rotated pair.
    D=[w for w in divisors(A) if w<=n and A//w<=n]
    if len(D)+1<2*k:return
    # (width,height,shape set) represents a rectangular subdrawing.
    from collections import defaultdict
    shelves=defaultdict(list)
    pending=[]
    seen=set()
    def insert(w,h,S,trace):
        if max(w,h)>n:return
        assert w*h==A*len(S)
        if (w,h,S) in seen:return
        seen.add((w,h,S))
        pending.append((w,h,S,trace))
    for w in D:insert(w,A//w,frozenset([min(w,A//w)]),'s')
    for i,c,a,X,Y,dims in patterns:
        if A%a or c>k:continue
        for u in divisors(A//a):
            v=A//a//u
            S=frozenset(min(w*u,h*v) for w,h in dims)
            if len(S)==c:
                insert(u*X,v*Y,S,str(i))
                insert(v*Y,u*X,S,str(i)+'t')
    solutions=[]
    forks=0
    for w,h,S,trace in pending:
        if w==h==n:solutions.append(trace)
        for axis,a,b in [('H',w,h),('V',h,w)]:
            L=shelves[axis,a]
            for d,T,other in L:
                if b+d>n or not S.isdisjoint(T):continue
                if min(len(S),len(T))>1:forks+=1
                W,H=(a,b+d) if axis=='H' else (b+d,a)
                insert(W,H,S|T,f'{axis}({other},{trace})')
            L.append((b,S,trace))
    return len(pending)-len(D),forks,solutions

total=forks=0;counts=Counter();winners=[]
for n,k in sorted(boards):
    out=solve(n,k)
    if out:
        nodes,f,hits=out
        counts[k]+=1
        total+=nodes
        forks+=f
        if hits:
            print('success',n,k,hits)
            winners.append((n,k))
print('boards',len(boards),'eligible',sum(counts.values()),'max tiles',max(counts))
print('rectangles with at least two tiles',total,'joins of two such rectangles',forks)
print(winners)
