"""Run each finished plantri batch once, then reconcile the generator totals."""
from concurrent.futures import ThreadPoolExecutor, wait, FIRST_COMPLETED
from pathlib import Path
import sys,subprocess,time,re,hashlib
from collections import Counter
source=Path('inputs')
dest=Path('cases')
dest.mkdir(exist_ok=True)
jobs=[f'{v}-{i}' for v,ns in ((11,1),(12,1),(13,3),(14,8)) for i in range(ns)]
def process(f):
    out=dest/(f.name+'.out')
    log=dest/(f.name+'.log')
    if not log.exists():
        tmp=log.with_suffix('.tmp')
        with open(f,'rb')as inp,open(out,'wb')as o,open(tmp,'wb')as stats:
            subprocess.run(['./order25','29'],stdin=inp,stdout=o,stderr=stats,check=True)
        tmp.rename(log)
    A=log.read_text().split()
    totals={key:int(val) for key,val in zip(A[::2],A[1::2])}
    assert totals['roots']==26*(totals['graphs']-totals['skipped'])
    assert totals['unresolved']==len(out.read_text().splitlines())
    return totals
def ready():
    done=True
    for tag in jobs:
        seq=sorted(source.glob(tag+'.[a-z][a-z][a-z][a-z]'))
        seq=[f for f in seq if f.suffix not in ('.stat','.done')]
        if not (source/(tag+'.done')).exists():
            done=False;seq=seq[:-1]
        for f in seq:yield f
    if done:yield None
def summary():
    A=Counter()
    with open('survivors','wb')as out,open('ledger','w')as ledger:
        for tag in jobs:
            stat=(source/(tag+'.stat')).read_text()
            expected=int(re.search(r'(\d+) polytopes written',stat)[1])
            B=Counter()
            h=hashlib.sha256()
            for f in sorted(source.glob(tag+'.[a-z][a-z][a-z][a-z]')):
                if f.suffix in ('.stat','.done'):continue
                assert (dest/(f.name+'.log')).exists()
                z=process(f)
                buf=f.read_bytes()
                h.update(buf)
                assert buf.count(b'\n')==z['graphs']
                out.write((dest/(f.name+'.out')).read_bytes())
                B.update({k:v for k,v in z.items() if k!='lengths'})
            assert B['graphs']==expected
            A.update(B)
            print(tag,h.hexdigest(),dict(B),file=ledger)
        print('total',dict(A),file=ledger)
    print('finished',dict(A),flush=True)
if __name__=='__main__':
    limit=int(sys.argv[1])
    with ThreadPoolExecutor(limit) as pool:
        active=set();launched=set();finished=False
        while active or not finished:
            if len(active)<limit*2 and not finished:
                for f in ready():
                    if f is None:
                        finished=True;break
                    if f in launched:continue
                    launched.add(f);active.add(pool.submit(process,f))
                    if len(active)==limit*2:break
            if active:
                done,active=wait(active,timeout=60,return_when=FIRST_COMPLETED)
                for task in done:task.result()
                print('completed',len(launched)-len(active),flush=True)
            elif not finished:time.sleep(3)
    summary()
