"""Run the three- and four-stage constructions in Stages.pdf.
Python 3, integer arithmetic. Each step checks exact filling of its parent.
"""
from math import gcd,isqrt

def balanced(total,weights):
    d=sum(weights)
    a=[total*x//d for x in weights]
    for i in range(total-sum(a)):a[i]+=1
    assert sum(a)==total and min(a)>0
    return a

def different(total,k):
    z,r=divmod(total-k*(k-1)//2,k)
    a=[z+i+(i>=k-r) for i in range(k)]
    assert sum(a)==total and min(a)>0 and len(set(a))==k
    return a

def verify(n,shapes,label):
    assert len({tuple(sorted(pair)) for pair in shapes})==len(shapes)
    assert all(w>0 and h>0 for w,h in shapes)
    areas=[w*h for w,h in shapes]
    assert sum(areas)==n*n
    print(f'{label}  n={n:,}, tiles={len(shapes):,}, spread={max(areas)-min(areas):,}')

def three(t):
    # For a small demonstration, use an expanded range of strip counts.
    n=t**13
    strips={}
    for s in range(3*t*t*2+1,t**5//10+1,2):
        rs=[r for r in range(t,2*t+1) if gcd(s,r)==1]
        if len(rs)*5<3*(t+1):continue
        a=next((r for r in rs if r+1 in rs),None)
        if a is None:continue
        m=(s-5*t*t)//sum(rs)
        b=s-m*sum(rs)
        q,r=divmod(b,a)
        assert q>=r
        mult={i:m+(i==a)*(q-r)+(i==a+1)*r for i in rs}
        strips[s]=[(i,j) for i,j in mult.items() if j]
        assert sum(i*j for i,j in strips[s])==s
    shapes=[]; heights=set()
    for s,W in zip(strips,balanced(n,list(strips))):
        groups=strips[s]
        for (r,m),G in zip(groups,balanced(n,[r*m for r,m in groups])):
            for H in different(G,m):
                assert H not in heights
                heights.add(H)
                shapes.extend((w,H) for w in different(W,r))
    verify(n,shapes,'Three stages')

def four(Z):
    assert Z & (Z-1)==0
    primes=[s for s in range(Z//4,Z//2) if all(s%i for i in range(2,isqrt(s)+1))]
    n=Z*sum(primes)
    shapes=[]; heights=set()
    for s in primes:
        bs=[s%4]+[1<<j for j in range(2,s.bit_length()) if s>>j&1]
        assert sum(bs)==s
        L=len(bs)
        ds=([1,1,2] if L%2 else [])+[1,3]*((L-3*(L%2))//2)
        ws=[4*((n*b-d*s)//(4*s))+d for b,d in zip(bs,ds)]
        for i in range((n-sum(ws))//4):ws[i]+=4
        assert len(ws)==L and sum(ws)==n
        for b,W in zip(bs,ws):
            if b<4:rs=[b]
            else:
                h=isqrt(b)//2*2
                rs=list(range(1,2*h,2))
                rs[-1]+=b-h*h
            assert sum(rs)==b
            used=0
            for r in rs:
                H=Z*s*r//b
                assert H not in heights and H%4==0
                heights.add(H)
                used+=H
                d=r*W%4
                assert d>0
                widths=[4*u+d for u in different((W-r*d)//4,r)]
                assert sum(widths)==W
                shapes.extend((w,H) for w in widths)
            assert used==Z*s
    verify(n,shapes,'Four stages')

if __name__=='__main__':
    if not __debug__:raise SystemExit('Run without -O')
    three(5)
    three(6)
    for z in [128,256,512,1024,2048]:four(z)
