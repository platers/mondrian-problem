"""Independent check of the one remaining rooted graph. Python 3.9+, no dependencies."""
from pathlib import Path
from fractions import Fraction as Q
from math import lcm
from csv import reader
from itertools import permutations

P=23
n,line,s,t=next(l.split()[1:] for l in Path(__file__).with_name('run24.txt').read_text().splitlines()
                if l.startswith('UNRESOLVED '))
n,s,t=map(int,(n,s,t))
G=[{ord(x)-97 for x in word} for word in line.split(',')]
G[s].remove(t)
G[t].remove(s)
I=set(range(n))-{s,t}
assert len(G)==n and sum(map(len,G))==48 and all(i in G[j] for i in range(n) for j in G[i])
inv=[0]+[pow(x,-1,P) for x in range(1,P)]
# Use all the equations, including the terminal equations.
def colors(x):
    forced={}
    for i in x:
        unknown=G[i]-x.keys()
        if len(unknown)>1:continue
        total=24 if i==s else -24 if i==t else 0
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
        j=max(I-x.keys(),key=lambda j:len(G[j]&x.keys()))
        for a in range(P):yield from colors({**x,j:a})
sol,=colors({s:0,t:1})
print('Only solution modulo',P,sol)
# Interior Jacobian, using the negative of the equations.
M=[[sum(inv[(sol[i]-sol[a])%P]**2 for a in G[i]) if i==j else
    -inv[(sol[i]-sol[j])%P]**2 if j in G[i] else 0 for j in sorted(I)]for i in sorted(I)]
det=1
for i,row in enumerate(M):
    if not row[i]%P:
        z=next(j for j in range(i+1,len(M))if M[j][i]%P)
        M[z],M[i]=M[i],M[z]
        row=M[i]
        det=-det
    det=det*row[i]%P
    for j in range(i+1,len(M)):
        c=M[j][i]*inv[row[i]%P]
        M[j]=[(u-c*v)%P for u,v in zip(M[j],row)]
print('Determinant modulo',P,det)
assert det
# Identify the exact solution with the supplied drawing.
D=4435200
with (Path(__file__).resolve().parents[1]/'solution24.csv').open() as f:
    T=[tuple(map(int,t[1:])) for t in list(reader(f))[1:]]
cuts={D-y for x,y,w,h in T}|{0}
values=[next(z for z in cuts if (z-a*D)%P==0) for a in sol]
def candidates():
    # The two vertices with residue 9 have a two-way tie.
    c=[i for i in range(n) if sol.count(sol[i])>1]
    assert len(c)==2 and all(sol[i]==9 for i in c)
    for pair in permutations(z for z in cuts if (z-9*D)%P==0):
        v=values.copy()
        for i,z in zip(c,pair):v[i]=z
        if all(sum(Q(D,v[i]-v[j])for j in G[i])==0 for i in I):yield v
v,=candidates()
print('Exact potentials in units of 1/6600', [z//672 for z in v])
assert all(z%672==0 for z in v) and v[s]==0 and v[t]==D
intervals=sorted((D-max(v[i],v[j]),abs(v[i]-v[j])) for i in range(n) for j in G[i] if i<j)
assert intervals==sorted((y,h) for x,y,w,h in T)
assert lcm(*(Q(z,D).denominator for t in T for z in t[2:]))==D
# Hold those vertical intervals fixed. Sweep the leftmost open position.
Y=sorted({D-z for z in v})
def place(X,unused,tiles):
    if not unused:
        assert min(X)==max(X)==D
        yield tuple(sorted(tiles))
        return
    x=min(X)
    i=X.index(x)
    for y,h in unused:
        if y!=Y[i]:continue
        j=Y.index(y+h)
        if max(X[i:j])!=x:continue
        w=D*D//(24*h)
        assert w*h*24==D*D
        if x+w<=D:
            yield from place(X[:i]+[x+w]*(j-i)+X[j:],unused-{(y,h)},tiles+[(x,y,w,h)])
answers=list(place([0]*(n-1),set(intervals),[]))
assert len(answers)==2
assert set(answers)=={tuple(sorted(T)),tuple(sorted((D-x-w,y,w,h) for x,y,w,h in T))}
print('Two placements, exchanged by reflection. Least integer side for 24 tiles',D)
