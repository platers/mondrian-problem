"""Bound the upper density by keeping a lower bound on the even failures."""
from collections import defaultdict
from pathlib import Path
import sys
B=int(sys.argv[1])
J=25
X=1<<J
H=1<<18
unit=10**15
def up(a,b):return (a+b-1)//b
def primes():
 sieve=bytearray([1])*X
 for p in range(2,X):
    if sieve[p]:
        yield p
        if p*p<X:sieve[p*p:X:p]=bytes(len(range(p*p,X,p)))
live={int(d):int(w)for d,w in (v.split()for v in Path(sys.argv[2]).read_text().splitlines())}
U=unit
large=0
def show(tag,w):print(tag,w,'units out of',unit,'or',w/unit)
for p in primes():
 if p>=H:
    large+=up(U,p*(2*p-1))
    U=up(U*(p+1),p-1)
    continue
 U=up(U*(p+1),p-1)
 if p<=B:
    live={d:w*(p-1)//p for d,w in live.items()}
    continue
 nxt=defaultdict(int)
 for d,w in live.items():
    nxt[d]+=w*(p-1)//p
    if d>=2*p-1:continue
    e,f=1,p
    while f<=w:
        y=w*(p-1)//(p*f)
        if y:nxt[min(2*H,d*(2*e+1))]+=y
        e,f=e+1,f*p
 live=nxt
small=unit//2-sum(live.values())
rest=up(8*U,J*X)
show('Small primes',small)
show('Middle primes',large)
show('Far tail',rest)
show('Total',small+large+rest)
