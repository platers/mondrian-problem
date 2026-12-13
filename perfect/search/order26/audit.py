"""Count the partitions, graphs, marked edges and unresolved cases at 26."""
from pathlib import Path
from ast import literal_eval
from collections import Counter
import re, sys
assert __debug__
base=Path(__file__).resolve().parent
ledger=Path(sys.argv[1]) if len(sys.argv)>1 else base/'ledger.txt'
lines=ledger.read_text().splitlines()
counts=(base/'counts.txt').read_text().splitlines()
tags=[f'{v}-{i}' for v,N in [(11,1),(12,1),(13,6),(14,16)]for i in range(N)]
assert len(lines)==25 and len(counts)==48
expected={}
for flags,record in zip(counts[::2],counts[1::2]):
    name,opts,edges,v,part=flags.split()
    assert edges=='-e27' and opts=='-pa'
    i,t=map(int,part.split('/'))
    assert t=={11:1,12:1,13:6,14:16}[int(v)]
    key=f'{v}-{i}'
    assert key not in expected
    expected[key]=int(re.match(r'([0-9]+) (?:polytopes|triangulations) written',record)[1])
total=Counter()
batches=0
for tag,line in zip(tags,lines[:-1]):
    name,h,body=line.split(' ',2)
    assert tag==name and re.fullmatch('[0-9a-f]{64}',h)
    c=literal_eval(body)
    assert set(c)==set('graphs roots primes lifts singular unresolved'.split())
    assert all(type(v)==int and v>=0 for v in c.values())
    assert c['graphs']==expected[tag] and c['roots']==27*c['graphs']
    assert c['primes']>=c['roots'] and c['unresolved']==0
    batches+=(c['graphs']+63999)//64000
    total.update(c)
assert lines[-1].startswith('total ') and dict(total)==literal_eval(lines[-1][6:])
assert batches==1838 and total['graphs']==116900081 and total['roots']==3156302187
print('Partitions',len(tags),'batches',batches)
print('Graphs',total['graphs'],'marked edges',total['roots'])
print('Unresolved',total['unresolved'])
