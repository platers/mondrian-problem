"""Regenerate the 12-vertex exclusions. Use python3 replay.py PATH_TO_PLANTRI."""
import hashlib, subprocess, sys, tempfile
from pathlib import Path
assert __debug__
plantri=Path(sys.argv[1]).resolve()
root=Path(__file__).resolve().parent
with tempfile.TemporaryDirectory()as tmp:
    exe=Path(tmp)/'edge'
    subprocess.run(['c++','-O3','-march=native','-DCHECK','-std=c++17',root/'edge.cpp','-o',exe],check=True)
    control,=[r for r in (root/'../run24.txt').read_text().splitlines()if r.startswith('UNRESOLVED ')]
    graph=' '.join(control.split()[1:3])+'\n'
    run=subprocess.run([exe,'29','24'],input=graph,text=True,stdout=subprocess.PIPE,check=True)
    assert run.stdout.splitlines()==[control]
    for line in (root/'ledger.txt').read_text().splitlines():
        k,digest,stats=line.split(' ',2)
        data=subprocess.check_output([plantri,'-pa',f'-e{int(k)+1}','12'])
        assert hashlib.sha256(data).hexdigest()==digest
        r=subprocess.run([exe,'29',k],input=data,check=True,capture_output=True)
        print(k,r.stderr.decode().strip(),flush=True)
        assert r.stderr.decode().strip()==stats and not r.stdout
print('All three exclusions reproduced.')
