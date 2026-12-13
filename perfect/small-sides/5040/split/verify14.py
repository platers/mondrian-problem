from pathlib import Path
from subprocess import check_output
from sys import executable
def read(p):return Path(p).read_bytes()
def masks(p):
 rows=[tuple(map(int,l.split()))for l in Path(p).read_text().splitlines()]
 assert len(rows)==len(set(row[:2]for row in rows))
 return rows
def settle(p,j,input,limit):
 left=masks(f'{p}/out-{j}')
 total,used,checked,lines,states,calls,found,late=map(int,Path(f'{p}/log-{j}').read_text().splitlines()[-1].split()[:8])
 assert total==used==checked==lines==states==len(input)
 assert len(left)==late and not found
 S=set(i[:2] for i in input)
 assert all(pc==limit+1 and (r,l) in S for r,l,pc in left)
 return left,calls
print('partition entries first-calls unfinished intersection next-calls unfinished last-calls unfinished')
for j in range(6):
 folder=Path('smallset')
 n,p,t,u,v,found,late,calls=map(int,(folder/f'log-{j}').read_text().splitlines()[-2].split()[:8])
 assert (n,p,t,u,v,found)==(j,6,147954,24659,24659,0)
 out=check_output([executable,'-B','intersect.py','still42.txt','retained-still42.txt','smallset','copy14',str(j)])
 assert read('copy14')==read(f'finalpass/in-{j}') and out==read(f'finalpass/join-{j}')
 x=masks('copy14')
 assert list(map(int,out.split()))==[j,u,late,len(x)]
 y,next_calls=settle('finalpass',j,x,20000000)
 z,last_calls=settle('last14',j,y,1000000000)
 assert not z
 print(j,u,calls,late,len(x),next_calls,len(y),last_calls,len(z))
