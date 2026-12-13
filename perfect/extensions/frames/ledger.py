"""Verify weighted graph counts and lift totals. With --raw rebuild the ledger from scratch files."""
from pathlib import Path
import sys,hashlib,re
from collections import Counter
assert __debug__
here=Path(__file__).resolve().parent
raw='--raw' in sys.argv
def text(p):return Path(p).read_text()
def digest(p):return hashlib.sha256(Path(p).read_bytes()).hexdigest()
def nums(p):return list(map(int,re.findall(r'\d+',text(p))))
# Graph counts at each number of edges m, in order of increasing v.
graphs={6:[1],7:[],8:[1],9:[1],10:[2],11:[2],12:[2,8],13:[11],14:[8,42],
        15:[5,74],16:[76,296],17:[38,633],18:[14,768,2635],19:[558,6134],20:[219,8822,25626]}
def choices(m,part):
    r=m-2
    return [k for k in (41,42) if k-r>=24 and ((k-r>=27)==(part=='A'))]
def checkpart(part,lo,hi,src,groups):
    expected=Counter()
    for m in range(lo,hi+1):
        for z,v in enumerate(graphs[m],(m+8)//3):expected[m,z]=v
    if raw:
        lines=text(src).splitlines()
        fields=Counter()
        for s in lines:
            v,g=s.split()
            assert len(g.split(','))==int(v)
            fields[(len(g)-g.count(','))//2,int(v)]+=1
        assert fields==expected,(fields,expected)
        if part!='A':
            assert ''.join(text(p) for p in groups)==text(src)
    total=[0]*9
    for f in groups:
        if raw:
            n='new' if f=='g1' else f+'.new'
            pairs=[('checklog','checked')] if f=='g1' else ([(f+'.41sum',f+'.41out'),(f+'.42sum',f+'.42out')] if part=='B' else [(f+'.summary',f+'.out')])
            q=nums(f+'.log')
            assert q[0]==len(text(f).splitlines()) and q[2]==len(text(n).splitlines())
            cases=[nums(g) for g,_ in pairs]
            for (g,h),case in zip(pairs,cases):
                assert case[4]==len(text(h).splitlines()) and case[5]==0
                hits.extend(text(h).splitlines())
            if part=='B':
                for k,case in zip((41,42),cases):
                    assert sum(line.endswith(' '+str(k))for line in text(n).splitlines())==case[0]
            data=q+[sum(col)for col in zip(*cases)]
            print(part,f,*data,digest(f),digest(n))
        else:
            p,u,*z=next(linesin).split()
            assert (p,u)==(part,f) and len(z)==11
            data=list(map(int,z[:9]))
        assert len(data)==9 and data[2]==data[3] and data[4]==data[5]+data[6] and not data[-1]
        total=[a+b for a,b in zip(total,data)]
    e=sum(v*m*(m-1)*len(choices(m,part))for (m,_),v in expected.items())
    assert total[:2]==[sum(expected.values()),e]
    return total
def batches(d,size):
    return [f'{d}/g{chr(97+i//26)}{chr(97+i%26)}' for i in range(size)]
hits=[]
if not raw:linesin=iter((here/'ledger.txt').read_text().splitlines())
sums=[checkpart('A',6,17,'g1',['g1']),checkpart('B',17,19,'g41',batches('larger',8)),checkpart('C',20,20,'g42',batches('last',50))]
if raw:
    for h in sorted(hits):print(h)
else:
    hits=list(linesin)
    for name,z in zip('ABC',sums):print(name,*z)
    print('total',*(sum(t)for t in zip(*sums)))
assert sorted(hits)==sorted((here/'hits.txt').read_text().splitlines())
assert sum(z[7] for z in sums)==len(hits)==2
