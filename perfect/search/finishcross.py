"""Resolve the remaining cases from the triple test by direct integer lifting."""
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
            total+=inv[(x[i]-x[j])%P]
        if unknown:
            if total%P==0:return
            j=next(iter(unknown))
            a=(x[i]+inv[total%P])%P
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
    M=[[(sum(inv[(v[i]-v[a])%P]**2 for a in G[i]) if i==j else
          -inv[(v[i]-v[j])%P]**2 if j in G[i] else 0)%P for j in I]+[int(i==j) for j in I]for i in I]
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
        rhs=[sum(pow(v[i]-v[j],-1,q*P) for j in G[i]) for i in I]
        assert all(z%q==0 for z in rhs)
        for i,row in zip(I,M):
            v[i]+=q*(sum(a*(b//q) for a,b in zip(row[len(I):],rhs))%P)
        q*=P
    if max(v)>F:return False
    d=[abs(v[i]-v[j]) for i in range(n)for j in G[i] if i<j]
    if len(set(d))<k or min(d)<F//k or any((F*F//k)%z for z in d):return False
    return tuple(v)
for f in sys.argv[1:]:
    for line in Path(f).read_text().splitlines():
        if not line.startswith('UNRESOLVED '):continue
        _,n,word,s,t=line.split()
        n,s,t=map(int,(n,s,t))
        G=[{ord(x)-97 for x in text} for text in word.split(',')]
        G[s].remove(t);G[t].remove(s)
        k=sum(map(len,G))//2
        assert k in (23,24)
        I=sorted(set(range(n))-{s,t})
        F=k*factorial(k-2)
        for P in [29,31,37,41,43,47,53,59,61,67,71,73,79,83,89,97]:
            inv=[0]+[pow(x,-1,P) for x in range(1,P)]
            z=[check(x)for x in colors({s:0,t:1})]
            if 'singular' not in z:break
        else:raise ValueError(line)
        answers=[x for x in z if x]
        print(k,word,s,t,'prime',P,'assignments',len(z),'left',len(answers),flush=True)
        for a in answers:print('potential',a)
