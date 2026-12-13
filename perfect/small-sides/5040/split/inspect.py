"""Collect first-pass counters and confirm all partitions were present."""
from pathlib import Path
import sys
folder=Path(sys.argv[1] if len(sys.argv)>1 else 'stage')
rows=[]
for i in range(6):
    log=(folder/f'count-{i}').read_text().splitlines()
    assert log[-1]=='done 8533867'
    data=list(map(int,log[-2].split()[:-1]))
    j,n,k,sets,lines,sweeps,saved,possible,late,nodes=data
    assert j==i and n==6 and k==len(range(i,8533867,n))
    assert k>=sets>=lines>=sweeps>=saved==possible+late
    assert possible==0 and nodes>=late*60001
    f=folder/f'remaining-{i}'
    if f.is_file():
        with f.open() as src:
            count=0
            for line in src:
                r,l,p=map(int,line.split())
                assert p==60001 and r&l==0 and (r|l).bit_count()==42
                count+=1
        assert count==saved
    rows.append(data[2:])
print('part candidates sets lines sweeps retained possible limited calls')
for i,row in enumerate(rows):print(i,*row)
print('total',*map(sum,zip(*rows)))
