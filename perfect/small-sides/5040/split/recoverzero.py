"""Use only the first complete checkpoint of each worker."""
from pathlib import Path
def read(path,limit=None):
 data=Path(path).read_text().splitlines()[:limit]
 V=[]
 for s in data:
    x,y,z=map(int,s.split())
    assert not x&y and (x|y).bit_count()==42
    V.append((x,y,z))
 assert len(V)==len(set(v[:2] for v in V))
 return V
V=read('z5todo')
U=read('final-z5todo')
assert len(V)==115182 and len(U)==51863 and set(U).issubset(V)
L=set(z[:2] for z in V[:60000])
assert len(L)==60000
for i in range(3):
 log=Path(f'z5run/run-{i}').read_text().splitlines()[1].split()
 assert list(map(int,log[:5]))==[59998+i]+[20000]*4
 assert int(log[6])==0
 end=Path(f'z5run/left-{i}')
 if not end.exists():end=Path(str(end)+'.partial')
 Z=read(end,int(log[7]))
 assert len(Z)==int(log[7])
 prefix=set(v[:2] for v in V[i:60000:3])
 assert all((r,l)in prefix and pc==1100001 for r,l,pc in Z)
 L.difference_update({(r,l)for r,l,pc in Z})
 print(i,len(prefix),len(Z))
left=[t for t in U if t[:2]not in L]
print(len(L),len(left))
Path('residual-z5').write_text(''.join(f'{r} {l} {z}\n'for r,l,z in left))
