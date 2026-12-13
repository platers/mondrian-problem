"""Check a fixed point of the two line tests and an independent obstruction."""
import json
from pathlib import Path
from math import factorial, gcd
d = json.loads(Path(__file__).with_name("example.json").read_text())
n,T,X,Y = d['side'], d['tiles'], d['rows'], d['columns']
k = len(T)
assert (n,k)==(15120,48)
assert all(0<w<=n and 0<h<=n and w*h*k==n*n for w,h in T)
assert len({tuple(sorted(t)) for t in T})==k
assert gcd(n,*(x for t in T for x in t))==1
assert factorial(k)%n==0
for j,lines in enumerate((X,Y)):
    L=[t[j] for t in T]
    for p in (2,3,5,7):
        q=1
        while q<=n:
            q*=p
            assert (sum(x%q==0 for x in L)-k*(n%q==0))%p==0
            if n%q==0:
                assert all(x*factorial(sum(y%q!=0 for y in L))%q==0 for x in L)
    for mask in lines:
        assert 0<mask<1<<k and sum(x for i,x in enumerate(L) if (mask>>i)&1)==n
    assert lines
    for mask in lines:
        reach=0
        for other in (Y,X)[j]:
            if (mask & other).bit_count()==1:
                reach|=other
        assert reach==(1<<k)-1
print(f'{k} distinct shapes. All prime-power and local denominator checks pass.')
print(f'{len(X)} rows and {len(Y)} columns form a mutually supporting family.')
exceptional=[(w,h) for w,h in T if h%2 and w%3]
assert exceptional==[(2800,1701)] and n%2==0
print('Impossible. Only (2800, 1701) has odd height and width not divisible by 3.')
