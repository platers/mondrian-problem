"""Check that the order-25 ledger balances. Run with assertions enabled."""
from pathlib import Path
from ast import literal_eval
from collections import Counter
import re,sys
from math import factorial
assert __debug__
root=Path(__file__).parent
path=Path(sys.argv[1]) if len(sys.argv)>1 else root/'ledger.txt'
lines=path.read_text().splitlines()
tags=[f'{v}-{i}' for v,ns in ((11,1),(12,1),(13,3),(14,8)) for i in range(ns)]
assert len(lines)==1+len(tags)
A,B=Counter(),Counter()
batches=0
for tag,line in zip(tags,lines):
    name,h,stats=line.split(' ',2)
    assert name==tag and re.fullmatch('[0-9a-f]{64}',h)
    c=literal_eval(stats)
    assert set(c)==set('graphs roots primes lifts singular unresolved skipped tied'.split())
    assert all(type(v)==int and v>=0 for v in c.values())
    assert c['graphs']>0 and c['roots']==26*(c['graphs']-c['skipped'])
    assert c['unresolved']==0 and c['primes']>=c['roots']+c['singular']
    batches+=(c['graphs']+63999)//64000
    if name.startswith('14-'):B.update(c)
    else:assert c['skipped']==c['tied']==0
    A.update(c)
assert lines[-1].startswith('total ') and dict(A)==literal_eval(lines[-1][6:])
assert B['graphs']==2*B['skipped']+B['tied']
assert A['graphs']==50194689 and batches==791
print('Batches',batches,'  Graphs',A['graphs'],'  Marked cases',A['roots'])
print('Duality at 14 vertices',B['graphs'],'=',B['skipped'],'x 2 +',B['tied'])
print('Unresolved',A['unresolved'])
