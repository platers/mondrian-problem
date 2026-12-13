"""Lift the remaining weighted graph assignments and test exact lengths."""
from pathlib import Path
from math import factorial
import sys
def colors(x):
    forced={}
    for i in x:
        unknown=G[i]-x.keys()
        if len(unknown)>1:continue
        total=k if i==s else -k if i==t else 0
        for j in G[i]-unknown:
            if x[i]==x[j]:return
            total+=wt(i,j)*inv[(x[i]-x[j])%P]
        if unknown:
            if total%P==0:return
            j=next(iter(unknown))
            a=(x[i]+wt(i,j)*inv[total%P])%P
            if forced.setdefault(j,a)!=a:return
        elif total%P:return
    if len(x)==n:
        yield tuple(x[i] for i in range(n))
    elif forced:
        yield from colors({**x,**forced})
    else:
        i=min((G[i]-x.keys() for i in x if G[i]-x.keys()),key=len)
        j=max(i,key=lambda j:len(G[j]&x.keys()))
        for a in range(P):yield from colors({**x,j:a})
def check(sol):
    # Work on the F grid. Keep the boundary conditions fixed.
    v=[x*F%P for x in sol]
    v[t]=F
    M=[[(sum(wt(i,a)*inv[(v[i]-v[a])%P]**2 for a in G[i]) if i==j else
          -wt(i,j)*inv[(v[i]-v[j])%P]**2 if j in G[i] else 0)%P for j in I]+[int(i==j) for j in I]for i in I]
    for i in range(len(I)):
        z=next((j for j in range(i,len(I))if M[j][i]%P),None)
        if z is None:return 'singular'
        M[i],M[z]=M[z],M[i]
        M[i]=[u*inv[M[i][i]]%P for u in M[i]]
        for j in range(len(I)):
            if i!=j:
                c=M[j][i]
                M[j]=[(u-c*w)%P for u,w in zip(M[j],M[i])]
    q=P
    while q<=F:
        rhs=[sum(wt(i,j)*pow(v[i]-v[j],-1,q*P) for j in G[i]) for i in I]
        assert all(z%q==0 for z in rhs)
        for i,row in zip(I,M):
            v[i]+=q*(sum(a*(b//q) for a,b in zip(row[len(I):],rhs))%P)
        q*=P
    if max(v)>F:return False
    d=[abs(v[i]-v[j]) for i in range(n)for j in G[i] if i<j and wt(i,j)==1]
    big=abs(v[aa]-v[bb])
    if len(set(d))<k-B or min(d)<F//k or any((F*F//k)%z for z in d):return False
    if big<B*(F//k) or (B*F*F//k)%big:return False
    if not all(sum(F*F*wt(i,j)//(k*abs(v[i]-v[j]))*(1 if v[i]>v[j] else -1) for j in G[i])==0 for i in I):return False
    return tuple(v)
def wt(i,j):
 return B if (i==aa and j==bb)or(i==bb and j==aa)else 1
from fractions import Fraction as Q
from collections import Counter
cnt=Counter()
for f in sys.argv[1:]:
    for line in Path(f).read_text().splitlines():
        n,word,s,t,aa,bb,B,k=line.split()
        n,s,t,aa,bb,B,k=map(int,(n,s,t,aa,bb,B,k))
        G=[{ord(x)-97 for x in text} for text in word.split(',')]
        G[s].remove(t);G[t].remove(s)
        assert sum(map(len,G))//2==k-B+1
        I=sorted(set(range(n))-{s,t})
        F=factorial(k)
        for P in [29,31,37,41,43,47,53,59,61,67,71,73,79,83,89,97]:
            if P<=k:continue
            inv=[0]+[pow(x,-1,P) for x in range(1,P)]
            z=[check(x)for x in colors({s:0,t:1})]
            if 'singular' not in z:break
        else:
            print("unresolved",line,flush=True);cnt["singular"]+=1;continue
        answers=[x for x in z if x]
        cnt["resolved"]+=1
        for a in answers:
            print("hit",line,Q(abs(a[aa]-a[bb]),F),flush=True);cnt["hits"]+=1
print(cnt,file=sys.stderr)
