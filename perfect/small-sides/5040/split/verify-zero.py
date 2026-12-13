from pathlib import Path
prefix=[tuple(map(int,row.split())) for row in Path("residual-z5").read_text().splitlines()]
assert len(prefix)==32870
print("partition input calls remaining calls remaining")
for i in range(6):
 candidates=prefix[i::6]
 lines=Path(f'quickz/log-{i}').read_text().splitlines()
 late=[tuple(map(int,row.split())) for row in Path(f'quickz/left-{i}').read_text().splitlines()]
 a,b,c,d,e,calls,found,nd=map(int,lines[-1].split()[:8])
 assert a==len(prefix) and b==c==d==e==len(candidates) and found==0
 assert nd==len(late)==len(set(x[:2]for x in late))
 masks=set(x[:2] for x in candidates)
 assert all(x[:2]in masks and x[-1]==5000001 for x in late)
 a,b,c,d,e,retried,found,pending=map(int,Path(f'deep/log-{i}').read_text().splitlines()[-1].split()[:8])
 assert a==b==c==d==e==len(late) and found==pending==0
 assert not Path(f'deep/left-{i}').read_bytes()
 print(i,len(candidates),calls,nd,retried,pending)
