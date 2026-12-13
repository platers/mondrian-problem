"""Work from high group numbers while the original queue runs in ascending order.
All artifacts are private until checked. The ordinary queue skips completed groups.
"""
from pathlib import Path
from concurrent.futures import ThreadPoolExecutor
import os, subprocess, fcntl, sys
src = Path('small-10')
walk = Path('walk-10')
retry = Path('retry-10')
extra = Path('extra-10')
assert __debug__
for d in (walk,retry,extra):
    d.mkdir(exist_ok=True)
def do(i):
    w = extra / str(i)
    w.mkdir(exist_ok=True)
    with (w/'lock').open('a') as lock:
        try:
            fcntl.flock(lock, fcntl.LOCK_EX | fcntl.LOCK_NB)
        except BlockingIOError:
            return
        if (walk/f'done-{i}').exists() or (walk/f'log-{i}').exists():
            return
        if (w/'checked').exists():
            publish(i,w)
            return
        def sweep(exe,limit,file,out,log,reverse=False):
            env=os.environ.copy()
            env.pop('REVERSE',None)
            if reverse:
                env['REVERSE']='1'
            with file.open('rb') as f, (w/out).open('wb') as g, (w/log).open('wb') as h:
                subprocess.run([exe,str(limit),'0','1'],stdin=f,stdout=g,stderr=h,check=True,env=env)
            count,used,sets,lines,states,calls,early,late=map(int,(w/log).read_text().splitlines()[-1].split()[:8])
            assert count==used and used>=sets>=lines>=states
            retained=set()
            with (w/out).open() as rows:
                for row in rows:
                    a,b,c=map(int,row.split())
                    assert 0<c<=limit+1 and (a,b) not in retained
                    retained.add((a,b))
            assert len(retained)==early+late
            with file.open() as f:
                num=0
                for row in f:
                    a,b,c=map(int,row.split())
                    retained.discard((a,b))
                    num+=1
            assert not retained and num==count
            return count,early+late,calls
        a=sweep('./cachebench/cache',250000,src/f'list-{i}','after','log')
        assert a[0]==int((src/f'done-{i}').read_text())
        b=sweep('./cachebench/cache',250000,w/'after','out','alt',True)
        assert a[1]==b[0]
        c=sweep('./mods',20000000,w/'out','left','again')
        assert b[1]==c[0]
        (w/'done').write_text(str(b[1])+'\n')
        (w/'retry').write_text(str(c[1])+'\n')
        (w/'checked').write_text(str((a,b,c))+'\n')
        print('checked',i,a,b,c,flush=True)
        publish(i,w)
def safe(i):
    # Later completed groups do not represent the ascending front. Count
    # only still-unstarted work in this lane. Never overwrite a queue file.
    gap=0
    for j in range(i-4,-1,-4):
        if not (walk/f'done-{j}').exists() and not (walk/f'log-{j}').exists():
            gap+=1
            if gap>=4:break
    return gap>=4 and not (walk/f'log-{i}').exists() and not (retry/f'log-{i}').exists()
def publish(i,w):
        # The four ascending workers advance by four. Preserve their files even
        # if they catch up. Use hard links with exclusive creation, marker last.
        if not safe(i):
            print('separate',i,flush=True)
            return
        for key in ('log','after','alt','out'):
            os.link(w/key,walk/f'{key}-{i}')
        for key,dest in [('again','log'),('left','left')]:
            os.link(w/key,retry/f'{dest}-{i}')
        os.link(w/'retry',retry/f'done-{i}')
        os.link(w/'done',walk/f'done-{i}')
        print('published',i,flush=True)
def runner(_):
    # Prefer small groups near the high end, which can finish between
    # checkpoints. Unfinished calculations have no completion marker.
    seen=set()
    while True:
        candidates=[]
        for i in range(170,15,-1):
            if i in seen or (walk/f'done-{i}').exists() or not (src/f'done-{i}').exists():continue
            if not safe(i):continue
            candidates.append((-i//24,int((src/f'done-{i}').read_text()),i))
        if not candidates:return
        i=min(candidates)[2]
        seen.add(i)
        do(i)
if __name__=='__main__':
    if sys.argv[1]=='recover':
        for w in extra.glob('*/checked'): do(int(w.parent.name))
        sys.exit(0)
    threads=int(sys.argv[1])
    with ThreadPoolExecutor(threads) as pool:
        list(pool.map(runner,range(threads)))
