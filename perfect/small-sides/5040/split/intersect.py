"""Intersect two necessary tests by oriented masks, checking the inputs."""
from pathlib import Path
import sys
base,filtered,pieces,target,j=sys.argv[1:]
j=int(j)
def rows(file):
 for t in Path(file).read_text().splitlines():
  a,b,k=map(int,t.split())
  assert a&b==0 and (a|b).bit_count()==42
  yield a,b,k
total=list(rows(base))
assert len(total)==147954 and len({(a,b)for a,b,k in total})==147954
keep=set(rows(filtered))
assert len(keep)==57062 and keep.issubset(total)
A={(a,b)for a,b,k in keep}
partition={(a,b)for a,b,k in total[j::6]}
assert len(partition)==24659
tail=Path(pieces,'log-'+str(j)).read_text().splitlines()[-1].split()
assert tail[:3]==['done','147954','24659']
late=list(rows(Path(pieces,'left-'+str(j))))
assert len(late)==int(tail[3])+int(tail[4])
assert len(set((a,b) for a,b,k in late))==len(late)
assert all((a,b)in partition for a,b,k in late)
assert sum(k>3000000 for a,b,k in late)==int(tail[4])
out=[f'{a} {b} {k}\n' for a,b,k in late if (a,b) in A]
Path(target).write_text(''.join(out))
print(j,len(partition),len(late),len(out))
