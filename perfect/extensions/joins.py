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

def scan(n,k):
    A=n*n//k
    if sum(1 for w in divisors(A) if w<=n and A//w<=n)+1<2*k:return
    applicable=[rec for rec in patterns if k>=rec[1] and A%rec[2]==0]
    containers=[(X*u,Y*(A//a//u))for i,c,a,X,Y,dims in applicable for u in divisors(A//a)]
    @lru_cache(None)
    def ways(x,y):
        assert x*y%A==0
        c=x*y//A
        if c==1:return [(frozenset([min(x,y)]),'s')]
        if not any((w<=x and h<=y) or (w<=y and h<=x)for w,h in containers):return []
        sol=[]
        for i,count,a,X,Y,dims in applicable:
            if count!=c:continue
            for u,v in [(x,y),(y,x)]:
                if u%X or v%Y: continue
                t=frozenset(min(w*(u//X),h*(v//Y))for w,h in dims)
                if len(t)==count:sol.append((t,str(i)+('t' if u!=x else '')))
        for w,h,axis in [(x,y,'V'),(y,x,'H')]:
            d=c//gcd(c,w)
            for r in range(d,c//2+1,d):
                if (r!=1 and r<24) or c-r<24:continue
                z=w*r//c
                first=ways(z,h) if axis=='V' else ways(h,z)
                if not first:continue
                second=ways(w-z,h) if axis=='V' else ways(h,w-z)
                for p,i in first:
                    for q,j in second:
                        if p.isdisjoint(q):sol.append((p|q,f'{axis}({i},{j})'))
        return sol
    ans=ways(n,n)
    return ans,ways.cache_info().misses

total=0;counts=Counter();winners=[]
for n,k in sorted(boards):
    out=scan(n,k)
    if out:
        hits,nodes=out
        counts[k]+=1
        total+=nodes
        if hits:
            print('success',n,k,[s for t,s in hits])
            winners.append((n,k))
print('boards',len(boards),'eligible',sum(counts.values()),'max tiles',max(counts),'subproblems',total)
print(winners)
