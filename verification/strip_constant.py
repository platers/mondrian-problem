"""Rational enclosure for the variational constant in Strip-constant.pdf.
Standard Python, no floating point in the certificate.
"""
from math import isqrt
from functools import lru_cache

if not __debug__: raise SystemExit('Run without -O')
R=2**31
S=10**16
T=100000
grid=10**8

@lru_cache(None)
def sums(i):
    # sums from 0 through i-1 of j, j^2, j^4
    v=i*(i-1)
    return v//2, v*(2*i-1)//6, v*(2*i-1)*(3*v-1)//30

def integrate(m,q):
    # q/R^3 in place of a*sqrt(m). Find all break points on the grid.
    breakpoints={0,R}
    def split(A,B,D):
        # Compare A*i*R^2 - B*i^3 with D on each monotone half.
        u=A*R**2
        j=min(isqrt(u//(3*B)),R-1)
        if j+1<R and u>B*(3*j*j+3*j+1):j+=1
        if j*(u-B*j*j)<=D:return
        i,k=0,j
        while i<k:
            z=(i+k)//2
            if z*(u-B*z*z)>D:k=z
            else:i=z+1
        breakpoints.add(i)
        i,k=j,R
        while i<k:
            z=(i+k)//2
            if z*(u-B*z*z)>D:i=z+1
            else:k=z
        breakpoints.add(i)
    split(2,2,q)             # base reaches 1
    if m>1:
        split(2,1,q)         # bonus becomes positive
        split(2*m,2*m,q)     # branch C reaches 1
        split(2*m,m+1,m*q)   # branch B reaches 1
        i,k=0,R
        while i<k:
            z=(i+k)//2
            if z**3>q:k=z
            else:i=z+1
        breakpoints.add(i)
    pieces=sorted(breakpoints)
    acc=0
    for i,j in zip(pieces,pieces[1:]):
        # A*i*R^2 - B*i^3 + D
        z=(i+j-1)//2
        def poly(t):return sum(r*(t[0]*R**2-t[1]*r*r)+t[2] for r in (i,z,j-1))
        base=(2,2,0)
        high=min((2*m,2*m,0),(2*m,m+1,-(m-1)*q),key=poly)
        a,b,d=min((0,0,q),max(base,high,key=poly),key=poly)
        u,v,w=sums(i)
        x,y,z4=sums(j)
        acc+=a*R**2*(y-v)-b*(z4-w)+d*(x-u)
    return S*acc//(R**2*q*m)

def invroot(m):
    return isqrt(S*S//(m**3))
tail=[0]*(T+1)
tail[T]=isqrt(4*S*S//(T+1))
for i in range(T,0,-1):
    tail[i-1]=tail[i]+invroot(i)
err=2+T+isqrt(4*S*S//T)-tail[T]

def bound(x,upper):
    # x/grid = a. Returns an upper or lower bound for S*I(a).
    M=(32*grid*grid)//(27*x*x)
    assert M<=T
    y=0
    for m in range(1,M+1):
        q=isqrt(x*x*m*R**6)//grid
        val=integrate(m,q+(not upper))
        e=2+5*S//(R*m)
        y+=val+(e if upper else -e)
    y+=4*grid*(tail[M]+(err if upper else 0))//(15*x)+int(upper)
    return y

# Test c^2*(x/(2*grid))^(2/3)*y/S against 1 after cubing.
def difference(x,y,c):
    return c**6*x*x*y**3-10**30*4*grid**2*S**3

# Provide a lower bound on the maximum at a = 0.39048.
assert difference(39048000,bound(39048000,False),135369)>0

# I(a) decreases. Bound the maximum on each interval by using I at
# the left endpoint and the increasing power of a at the right.
todo=[(grid//20,grid)]
count=0
while todo:
    i,j=todo.pop()
    if difference(j,bound(i,True),135368)<0:
        count+=1
    else:
        assert j-i>=2
        k=(i+j)//2
        todo.extend([(i,k),(k,j)])
print('Certified 1.35368 < C < 1.35369 with',count,'intervals on [1/20,1].')
