"""Cross-check the first census on smaller sides by a second divisor construction.
Also exercise the three filters on the known 26-tile witness in a separate run.
"""
from pathlib import Path
from math import prod
from collections import Counter
import sys,subprocess
sys.path.insert(0,sys.argv[1])
from size import factor,val
assert __debug__
def gen(f):
    ans=[1]
    for p,e in f.items():
        ans=[a*p**i for a in ans for i in range(e+1)]
    return ans
def first(cut):
    for n in range(5040,cut,2):
        f=factor(n)
        if len(f)<3 or sum(f.values())<{3:10,4:7}.get(len(f),6):continue
        q=max(f)
        if prod(2*v+1 for p,v in f.items() if p!=q)<2*q-1:continue
        div=gen({p:2*e for p,e in f.items()})
        for k in div:
            if k<max(q,27) or 2*k>len(div)+1:continue
            area=n*n//k
            g={p:val(area,p)for p in f}
            if sum(j>0 for j in g.values())<3:continue
            if prod(j+1 for j in g.values())<2*k-1:continue
            T=[x for x in gen(g)if x*x<=area<=x*n]
            if len(T)<k:continue
            for p,b in f.items():
                a=g[p]
                groups=Counter(min(val(x,p),a-val(x,p))for x in T)
                cap=0
                for j in range(1+a//2):
                    minima=4 if j==0 and p==2 else p if j==0 else 0
                    residue=k%p if b in (a-j,j)else 0
                    x=groups[j]
                    choices=[z for z in range(minima,x+1)if z%p==residue]
                    if not choices:break
                    cap+=max(choices)
                else:
                    if cap>=k:continue
                break
            else:yield n,k,len(T)
cut=40000
data=set(tuple(map(int,r.split()))for r in open('candidates')if int(r.split()[0])<cut)
assert data==set(first(cut))
print('Divisor cross-check',len(data),'pairs below',cut)
n,k=2402400,26
A=n*n//k
h=sum(1 for x in gen(factor(A))if x*x<=A<=x*n)
sample=f'{n} {k} {h}\n'.encode()
for exe in ('./prune','./neutral'):
    p=subprocess.run([exe],input=sample,capture_output=True,check=True)
    assert p.stdout==sample
print('Known upper bound retained',n,k,h)
