from pathlib import Path
from hashlib import sha256
def require(path):
    return Path('fifteens',path).read_text().splitlines()
def last(file):return require(file)[-1].split()
masks=[(i,s,604800//s)for i,s in enumerate([s for s in range(120,778) if 604800%s==0])]
fives=sum(1<<i for i,w,h in masks if w%5 or h%5)
omitted=sorted(fives^(1<<i)for i,w,h in masks if w%5 or h%5)
assert len(omitted)==31
allrows=[]
print('id raw pairs odd three powers lines probe halves thirds')
def decode(m):return {i for i in range(50) if (m>>i)&1}
for j in range(31):
    g=last('groups-'+str(j)); f=last('front-'+str(j))
    assert g[0]=='boards'and g[1]=='2475816'
    raw,hits,odd,three=map(int,g[3:10:2])
    first,used,powers,lines,probe,pc,early,late=map(int,f[:8])
    assert hits>=odd>=three==first==used>=powers>=lines>=probe==late and not early and pc==2*late
    a,b,c=require('screen-'+str(j))
    assert int(a.split()[1])==probe
    def parse(s,n):
        w=s.split()
        assert int(w[1])+int(w[3])+int(w[5])==n
        return int(w[5])
    halves=parse(b,probe);thirds=parse(c,halves)
    data=require('list-'+str(j))
    assert len(data)==thirds==int(last('done-'+str(j))[0])
    if j==0: assert sha256(Path('fifteens/list-0').read_bytes()).hexdigest()=='91bef1a813310fd2388e6eba862244dbbff764465d896d3dd2f1e9784bab494c'
    for line in data:
        r,l,t=map(int,line.split())
        assert t==2 and not r&l and (r|l).bit_count()==42 and (r|l)&fives==omitted[j]
        X=[u if r>>i&1 else v for i,u,v in masks if (r|l)>>i&1]
        assert sum(x%5!=0 for x in X)==15 and sum(x%7!=0 for x in X)==21
    allrows.append([raw,hits,odd,three,powers,lines,probe,halves,thirds])
    print(j,*allrows[-1])
print('total',*(sum(c) for c in zip(*allrows)))
