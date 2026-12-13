"""When the number of pieces with a side indivisible by p is forced to p."""
from itertools import combinations
from math import isqrt
from pathlib import Path
import sys
sys.path.extend(['../','../../../outputs/Mondrian/small-sides'])
from size import factor
def check(n,k,p,file):
 A=n*n//k
 q=p**factor(A)[p]
 pairs=[(x,A//x) for x in range(1,isqrt(A)+1) if A%x==0 and A//x<=n]
 outer=sorted(x for pair in pairs for x in pair if x%q==0)
 inner=[pair for pair in pairs if all(x%p==0 for x in pair)]
 assert len(outer)+len(inner)==len(pairs) and p<=len(outer)<2*p
 assert len(inner)<k
 powers=[]
 for t,e in factor(A).items():
    for i in range(1,e+1):
       u=t**i
       powers.append((t,u,2*k if n%u==0 else 0))
 def ok(S):
    for t,u,r in powers:
       if (sum(x%u==0 for x in S)-r)%t:return False
    return True
 raw=left=0
 for b in map(int,Path(file).read_text().splitlines()):
    assert b.bit_count()==p and b>>len(outer)==0
    fixed=tuple((x,A//x) for i,x in enumerate(outer)if b>>i&1)
    for group in combinations(inner,k-p):
       raw+=1
       if ok(sum(fixed+group,())):
          left+=1;print(n,k,b,' '.join(str(x) for x,y in group))
 print(n,k,len(pairs),len(outer),len(inner),raw,left,file=sys.stderr)
check(5460,28,13,'m28')
check(5880,28,7,'m5880-28-7')
check(5940,27,11,'m5940-27-11')
