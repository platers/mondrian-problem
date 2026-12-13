"""All strip extensions of the 24-piece design, with exact witnesses for the five generators."""
from pathlib import Path
from fractions import Fraction as Q
from itertools import combinations
from math import gcd,lcm
import csv,sys
assert __debug__
here=Path(__file__).resolve().parent
root=here.parent
from chains import options
target=[2402400,4435200,32432400,15550254720,894669753007645655040]
orders=[26,24,27,31,43]
def drawing(k,T):
    t=T
    for j in range(24,k):
        d=Q(j,j+1)
        t=[(y,d*x,h,d*w)for x,y,w,h in t]+[(Q(0),d,Q(1),1-d)]
    assert len(t)==k
    return t
def check(k,n,t):
    assert n==lcm(*(v.denominator for r in t for v in r))
    u=[tuple(int(v*n)for v in r)for r in t]
    for x,y,w,h in u:assert 0<=x<x+w<=n and 0<=y<y+h<=n and w*h*k==n*n
    for (x,y,w,h),(a,b,p,q) in combinations(u,2):
        assert x+w<=a or a+p<=x or y+h<=b or b+q<=y
        assert sorted((w,h))!=sorted((p,q))
    return u
def density(a):
    return sum(Q((-1)**(i+1),lcm(*t))for i in range(1,len(a)+1)for t in combinations(a,i))
if __name__=='__main__':
    with open(root/'solution24.csv')as f:
        T=[tuple(Q(int(v),4435200) for v in r[1:])for r in list(csv.reader(f))[1:]]
    D=options([r[2:]for r in T],102)
    for x,y in [(16128,6600),(6600,16128)]:
        for k in range(24,126):
            n=lcm(x,y)
            if k!=25 or n!=184800:assert any(n%d==0 for d in target)
            if k<=42 and (k!=25 or n!=184800):assert any(n%d==0 for d in target[:4])
            x,y=y,(k+1)*(x//gcd(x,k))
        assert (x*y)%(126*8515584000)==0
    assert 184800 not in D[25]
    assert 24*T[12][2]==25*T[18][3] and 24*T[18][2]==25*T[12][3]
    base=sorted(n for n in {n for ns in D.values()for n in ns}
                if all(n==d or n%d for ns in D.values()for d in ns))
    assert base==target
    for n,k in zip(target,orders):
        assert n in D[k]
        u=check(k,n,drawing(k,T))
        if k in (27,31,43):
            dest=here/f'strip{k}.csv'
            if '--write' in sys.argv:
                with dest.open('w')as f:
                    w=csv.writer(f,lineterminator='\n')
                    w.writerow(['id','x','y','width','height'])
                    for j,a in enumerate(u,1):w.writerow([j,*a])
            with dest.open()as f:
                assert [tuple(map(int,r))for r in list(csv.reader(f))[1:]]==[(j,*a)for j,a in enumerate(u,1)]
        print('count',k,'side',n)
    assert density(target[:4])==Q(74623,116626910400)
    assert density(target)==Q(92000708368033,143786210304800194560)
    print('density',density(target))
