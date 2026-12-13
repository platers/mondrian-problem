"""Verify the small-group records and orientation of every input to geometry."""
from hashlib import sha256
from itertools import combinations
from pathlib import Path
from sys import argv
assert __debug__
size=int(argv[1])
assert size in (5,10)
d=Path(f'small-{size}')
def last(n):
    return (d/n).read_text().splitlines()[-1].split()
T=[(x,604800//x)for x in range(120,778)if 604800%x==0]
def bits(p):
    return [sum(1<<i for i,t in enumerate(T) if t[k]%p!=0)for k in (0,1)]
a,b=bits(5)
c,e=bits(7)
assert len(T)==50 and not a&b and not c&e
central=((1<<50)-1)^(a|b)
groups=sorted(central^(1<<i)^(1<<j) for i,j in combinations([k for k in range(50) if central>>k&1],2))
assert len(groups)==171
def screen(line,n):
    w=line.split()
    assert int(w[1])+int(w[3])+int(w[5])==n
    return int(w[5])
print('group matches odd three powers lines rare halves thirds')
totals=[]
prefix=sha256()
for j in range(171):
    f=last(f'front-{j}')
    g=last(f'groups-{j}')
    assert g[:4]==['boards','2475816','raw','131072']
    hits,odd,three=map(int,g[5:10:2])
    first,used,powers,lines,probe,pc,early,late=map(int,f[:8])
    assert hits>=odd>=three==first==used>=powers>=lines>=probe==late and not early and pc==2*late
    z,y,x=(d/f'screen-{j}').read_text().splitlines()
    assert int(z.split()[1])==probe
    halves=screen(y,probe)
    thirds=screen(x,halves)
    raw=(d/f'list-{j}').read_bytes()
    data=raw.splitlines()
    assert len(data)==thirds==int(last(f'done-{j}')[0])
    assert len(set(data))==len(data)
    if j<13:prefix.update(raw)
    if j==0:
        h={5:'211ffe85f57b3cce75418323dc4f225cc99c542aaa2ec583a2f4912faca85734',
           10:'6594e948a0bbb412b3ad7f7b8bca52fb878543f27499285eae338c03eefc0c68'}
        assert sha256(raw).hexdigest()==h[size]
    for line in data:
        r,l,t=map(int,line.split())
        assert t==2 and not r&l and (r|l).bit_count()==42 and (r|l)<1<<50
        assert (r|l)&central==groups[j]
        assert ((r&a)|(l&b)).bit_count()==size and ((r&c)|(l&e)).bit_count()==21
    totals.append([hits,odd,three,powers,lines,probe,halves,thirds])
    print(j,*totals[-1])
if size==5:assert prefix.hexdigest()=='003e0f4d563246cd8a8c4778b6cdd9ab6de7b9dd5686b348dd9b764e0a2b4e49'
print('total',*(sum(c)for c in zip(*totals)))
