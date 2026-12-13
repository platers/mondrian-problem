from pathlib import Path
def rows(name):
    s=[tuple(map(int,line.split()))for line in Path(name).read_text().splitlines()]
    assert len(s)==len({t[:2]for t in s})
    return s
def audit(t,inputs,outs,cap):
    a,b,c,d,e,calls,early,late=map(int,Path(t).read_text().splitlines()[-1].split()[:8])
    assert a==total and b==c==d==e==len(inputs)
    assert early==0 and late==len(outs)
    U={r[:2] for r in inputs}
    assert all(z[:2]in U and z[2]==cap+1 for z in outs)
    print(b,calls,early,late)
base=rows('ten-sweep/candidates')
assert base==[r for i in range(31) for r in rows(f'ten/list-{i}')]
total=len(base)
assert total==153835
L=[]
print('cases calls possible timeouts')
for j in range(3):
    y=rows(f'ten-sweep/left-{j}')
    audit(f'ten-sweep/log-{j}',base[j::3],y,3000000)
    L+=y
total=len(L)
assert total==19 and L==rows('ten-left')
audit('ten-finallog',L,rows('ten-final'),200000000)
assert not Path('ten-final').read_bytes()
