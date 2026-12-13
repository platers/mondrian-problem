from pathlib import Path
import hashlib,sys
assert __debug__
def check():
    corpus=hashlib.sha256()
    u=[]
    for t in sorted(Path("check32").glob("p??")):
        rows=t.read_bytes()
        log=list(map(int,Path(str(t)+'.log').read_text().splitlines()[-1].split()[:5]))
        assert len(rows.splitlines())==log[0] and not Path(str(t)+'.out').read_bytes() and not log[-1]
        corpus.update(rows)
        u.append(log)
    assert corpus.digest()==hashlib.sha256(Path('cut32').read_bytes()).digest()
    assert len(u)==36
    for t in ('all32','cut32','all69'):
        print(t,hashlib.sha256(Path(t).read_bytes()).hexdigest())
    for name in ('jlog','cutlog','log69'):
        for row in Path(name).read_text().splitlines():
            s=row.split()
            if name=='jlog':
                if not s[0].isdecimal() or len(s)!=9:continue
                s=s[:-1]
            if name=='log69' and s[0]=='ready':continue
            print(name,*s)
    print('6720',*[sum(v)for v in zip(*u)])
    assert not Path('remain69').read_bytes()
    print('6930',*Path('stats69').read_text().splitlines()[-1].split()[:5])
if '--raw' in sys.argv:check()
else:
    data=Path(__file__).with_name('expected.txt').read_text().splitlines()
    def groups(name):
        z=[list(map(int,a.split()[1:])) for a in data if a.startswith(name+' ')]
        assert [r[:2] for r in z]==[[0,14],[7,7],[0,21],[7,14],[0,28],[7,21],[14,14]]
        return z
    A=groups('jlog')
    B=groups('log69')
    assert sum(v[4] for v in A)==4844631722 and sum(v[-1] for v in A)==6452675
    assert 'cutlog 6452675 1799332' in data
    assert sum(v[-1] for v in B)==21795
    assert data[-2:]==['6720 1799332 816749 280332 1396908686 0','6930 21795 4812 1395 10139912 0']
    print('6720 / 32 and 6930 / 33 checked recorded counts, zero survivors')
    later=Path(__file__).with_name('later.txt').read_text().splitlines()
    assert later[2:4]==['paired 2256084 47061492 2685 0','single 16360994 0']
    assert [(int(v[0]),int(v[1]),v[-1])for v in map(str.split,later) if v[0].isdecimal()]==[(7020,27,'excluded'),(7020,39,'excluded'),(7140,35,'excluded'),(7200,30,'excluded')]
    print('7020, 7140 and 7200 checked recorded exclusions')
