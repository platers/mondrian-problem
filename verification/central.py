"""Finite checks for Paper 18. No third-party packages. Use Python 3.9+."""
from fractions import Fraction as F
from math import gcd,prod
from collections import Counter
from itertools import product

if not __debug__:
    raise SystemExit("Enable assertions.")

s=F(53,100)
r=F(74,100)
def exp2(x):
    # Enclose 2^x using only comparisons of integers.
    H=10**16
    a,b=0,8*H
    while b-a>1:
        mid=(a+b)//2
        if mid**x.denominator <= (1<<x.numerator)*H**x.denominator:
            a=mid
        else:
            b=mid
    return F(a,H),F(b,H)
lo,hi=exp2(1+s)
pl,ph=exp2(r)
theta=(lo-2-s,hi-2-s)
psi=(pl-1-r,ph-1-r)
al=(2*r*(s-theta[1])-psi[1])/(1+r)
ah=(2*r*(s-theta[0])-psi[0])/(1+r)
assert F(18654812781,10**11)<al<ah<F(18654812782,10**11)
assert (F(187,1000)*(1+r)+psi[1])/(2*r)<F(173,1000)
assert (F(499,1000)-F(173,1000))*(1-2*r)+F(187,1000)*(1+s-r)/2<-F(8,100)
print("Proved by integer comparisons: 0.18654812781 < a_* < 0.18654812782.")
print("Large J exponent below -0.08 even for sqrt(K) >= L^0.499.")

def matrix_group(q):
    G=[]
    for x,y in product(range(q),repeat=2):
        # All second columns satisfy x*t - y*z = 1.
        if gcd(gcd(x,y),q)>1:
            continue
        if gcd(x,q)==1:
            a=pow(x,-1,q)
            G.extend((x,y,z,(1+y*z)*a%q) for z in range(q))
        elif gcd(y,q)==1:
            a=pow(y,-1,q)
            G.extend((x,y,(x*t-1)*a%q,t) for t in range(q))
        else:
            G.extend((x,y,z,t) for z,t in product(range(q),repeat=2)
                     if (x*t-y*z-1)%q==0)
    assert all((x*t-y*z)%q==1 for x,y,z,t in G)
    assert len(set(G))==len(G)
    return G
def conjugate(Fm,U,q):
    A,E,C=Fm
    x,y,z,t=U
    return ((A*x*x+2*E*x*y+C*y*y)%q,
            (A*x*z+E*(x*t+y*z)+C*y*t)%q,
            (A*z*z+2*E*z*t+C*t*t)%q)

forms=[(1,0,1),(1,0,4),(1,1,3),(2,1,2),(2,1,5),(2,0,4),
       (2,2,6),(3,0,6),(4,0,8),(4,1,9),(5,1,7)]
cases=0
for p,limit in ((2,4),(3,3),(5,2),(7,1),(11,1),(13,1)):
    for nu in range(1,limit+1):
        q=p**nu
        group=matrix_group(q)
        assert len(group)==q**3*(p*p-1)//(p*p)
        for f in forms:
            A,E,C=f
            b=A*C-E**2
            vals=Counter(conjugate(f,U,q) for U in group)
            counts=Counter()
            for (m,h,l),v in vals.items():
                assert (m*l-h*h-b)%q==0
                counts[h]+=v
            assert len(set(vals.values()))==1
            g=gcd(A,E,C)
            assert max(counts.values())*q <= 16*(nu+1)*gcd(g,q)*len(group)
            if g%p and p==2:
                assert max(vals.values()) <= 32*q
            if nu==1 and 2*b%p!=0:
                roots=[a for a in range(p) if (a*a+b)%p==0]
                # A specified ordinary value has p^2 - 1 - (p-1)*rho first columns.
                assert all(counts[h]==p*p-1-(p-1)*len(roots)
                             for h in range(p) if h not in roots)
                assert sum(counts[h] for h in roots)==len(roots)*(p-1)*(2*p-1)
            cases+=1
print(f"Checked the residue distributions and stabilizers in {cases} cases.")
pivots=0
for q in range(2,11):
    for x0,y0,z0,t0 in matrix_group(q):
        for x in range(1,19):
            if (x-x0)%q: continue
            m=(x*t0-1-y0*z0)//q
            actual=sum((q*a*e+z0*a+y0*e-m)%x==0
                       for a,e in product(range(x),repeat=2))
            expected=F(x)
            for p in (2,3,5,7,11,13,17):
                if x%p==0 and q%p:
                    expected*=F(p-1,p)
            assert expected==actual
            pivots+=1
print(f"Checked {pivots} pivot congruences, including nonunit pivots.")
