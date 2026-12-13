from pathlib import Path
import sys
assert __debug__
size=int(sys.argv[1])
assert size in (5,10)
src=Path(f'small-{size}')
walk=Path(f'walk-{size}')
retry=Path(f'retry-{size}')
def load(p):
    rows=[tuple(map(int,t.split()))for t in p.read_text().splitlines()]
    assert len(rows)==len({t[:2]for t in rows})
    return rows
def audit(p,a,b,cap):
    n,m,sets,lines,states,calls,early,late=map(int,p.read_text().splitlines()[-1].split()[:8])
    assert n==m==len(a) and m>=sets>=lines>=states
    keys={t[:2]for t in a}
    assert len(b)==early+late and late==sum(t[2]==cap+1 for t in b)
    assert all(t[:2]in keys and 0<t[2]<=cap+1 for t in b)
    return calls
print('group inputs calls first calls second calls unresolved')
totals=[]
for j in range(171):
    if len(sys.argv)>2 and sys.argv[2]=='partial' and not (retry/f'done-{j}').exists():continue
    a=load(src/f'list-{j}')
    b=load(walk/f'after-{j}')
    c=load(walk/f'out-{j}')
    d=load(retry/f'left-{j}')
    assert len(a)==int((src/f'done-{j}').read_text()) and len(c)==int((walk/f'done-{j}').read_text())
    assert len(d)==int((retry/f'done-{j}').read_text())
    counts=[len(a),audit(walk/f'log-{j}',a,b,250000),len(b),audit(walk/f'alt-{j}',b,c,250000),len(c),audit(retry/f'log-{j}',c,d,20000000),len(d)]
    print(j,*counts)
    totals.append(counts)
print('total',*(sum(v)for v in zip(*totals)))
