from pathlib import Path
def rows(p):
    a=[tuple(map(int,line.split()))for line in Path(p).read_text().splitlines()]
    assert len({r[:2]for r in a})==len(a)
    return a
def check(log,incoming,left,cap):
    s=Path(log).read_text().splitlines()[-1].split()
    n,m,sets,lines,states,calls,found,late=map(int,s[:8])
    assert len(incoming)==n==m==sets==lines==states and not found and late==len(left)
    allm={r[:2]for r in incoming}
    assert all(r[:2]in allm and r[2]==cap+1 for r in left)
    return calls
print('group inputs calls timeouts')
tail=[]
inputs=0
calls=0
for j in range(31):
    a=rows(f'fifteens/list-{j}')
    b=rows(f'sweep15/out-{j}')
    assert len(a)==int(Path(f'fifteens/done-{j}').read_text())
    assert len(b)==int(Path(f'sweep15/done-{j}').read_text())
    v=check(f'sweep15/log-{j}',a,b,3000000)
    print(j,len(a),v,len(b))
    tail+=b
    inputs+=len(a)
    calls+=v
assert inputs==599064 and tail==rows('left15')
print('total',inputs,calls,len(tail))
out=rows('late15')
print('retry',len(tail),check('loglate15',tail,out,200000000),len(out))
assert not out
