"""Reconstruct the case list. Verify coverage, partition sizes and exclusion."""
from pathlib import Path
import sys
from collections import defaultdict
root=Path(__file__).resolve().parent
sys.path.insert(0,str(root.parent))
from size import boards

def check():
    expected={(n,k) for n,k,A,T in boards(5039) if n>=3960 and n%2==0 and k>=25}
    batches=defaultdict(dict)
    for row in (root/'records.txt').read_text().splitlines():
        *nums,result=row.split()
        n,k,i,d,v,t,a,b,c,e,f=map(int,nums)
        assert result=='excluded' and 0<=i<d
        assert i not in batches[n,k] and v>0 and t>0 and a>=b>=c>=e>=0 and f>=e
        assert d==(12 if (n,k)==(4200,35) else 1)
        batches[n,k][i]=(d,v,t,a,b,c,e,f)
    assert set(batches)==expected
    print('side tiles batches candidates oriented line_tests sweeps calls')
    for n,k in sorted(expected):
        p=batches[n,k]
        assert p.keys()==set(range(p[0][0])) and all(z[:3]==p[0][:3] for z in p.values())
        print(n,k,len(p),*(sum(z[i]for z in p.values())for i in range(3,8)))
    print('All cases from 3960 through 5039 covered. No open branches reported.')
if __name__=='__main__':check()
