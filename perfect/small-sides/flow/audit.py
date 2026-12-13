"""Reconstruct the arithmetic case list and audit every batch at the new bound."""
from pathlib import Path
from collections import defaultdict
import sys
root=Path(__file__).resolve().parent
sys.path.insert(0,str(root.parent))
from size import boards

def audit(lower):
    wanted={(n,k) for n,k,A,T in boards(lower-1) if n>=3360 and n%2==0 and k>=25}
    batches=defaultdict(dict)
    for line in (root/'records.txt').read_text().splitlines():
        *fields,status=line.split()
        n,k,part,parts,vis,sets,nodes,oriented,lines,sweeps,calls=map(int,fields)
        if n>=lower:continue
        assert status=='excluded' and 0<=part<parts
        assert 0<vis and 0<=sweeps<=lines<=oriented<=nodes
        assert part not in batches[n,k]
        batches[n,k][part]=parts,vis,sets,oriented,lines,sweeps,calls
    assert set(batches)==wanted,(set(batches),wanted)
    print('side pieces batches shape_sets oriented_sets lines sweeps calls')
    for n,k in sorted(wanted):
        v=batches[n,k]
        assert v.keys()==set(range(v[0][0]))
        assert all(r[:3]==v[0][:3] for r in v.values())
        print(n,k,len(v),v[0][2],*(sum(r[i]for r in v.values())for i in range(3,7)))
    print('All cases below',lower,'covered, no open branches reported.')
if __name__=='__main__':audit(int(sys.argv[1]))
