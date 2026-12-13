import sys,hashlib
from pathlib import Path
assert __debug__
if '--raw' in sys.argv:
    for name in ('candidates','fewer','left'):
        b=Path(name).read_bytes()
        x=[tuple(map(int,t.split())) for t in b.splitlines()]
        assert len({(n,k)for n,k,h in x})==len(x)
        assert (5040,42,50)in x
        print(name,hashlib.sha256(b).hexdigest(),len(x),len({n for n,k,h in x}),len({k for n,k,h in x}),sum(k>=42 for n,k,h in x),max(k for n,k,h in x),max(h for n,k,h in x))
        if name=='left':
            assert {(n,k)for n,k,h in x if n<7560}=={(n,k)for n,k,h in x if n<=7140}
else:
    rec=Path(__file__).with_name('expected.txt').read_text().splitlines()
    assert len(rec)==8
    assert rec[-1].split()[2:]==['160999','20842','329','127855','494','585']
    print('Verified recorded census summary. Use run.sh to repeat the full calculation.')
