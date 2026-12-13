"""Check the list of cases, coverage of the parallel runs, and stopping flags."""
from pathlib import Path
from collections import defaultdict
from size import boards
import sys

def check(path):
    jobs=defaultdict(dict)
    for row in path.read_text().splitlines():
        *values,status=row.split()
        assert status=='excluded',row
        n,k,i,count,vis,nodes,tests,lines,sweeps,steps=map(int,values)
        assert 0<=i<count and i not in jobs[n,k]
        assert 0<vis and 0<=sweeps<=lines<=tests<=nodes
        jobs[n,k][i]=count,vis,tests,lines,sweeps,steps
    assert jobs.keys()=={(n,k)for n,k,A,T in boards(3359)}
    print('side tiles oriented lines sweeps calls')
    for (n,k),v in sorted(jobs.items()):
        assert set(range(len(v)))==v.keys()
        assert all(x[0]==len(v) and x[1]==v[0][1]for x in v.values())
        print(n,k,*(sum(x[i] for x in v.values())for i in range(2,6)))
    print(len(jobs),'cases completed, no open branches reported.')
if __name__=='__main__':
    check(Path(sys.argv[1]) if len(sys.argv)>1 else Path(__file__).with_name('results.txt'))
