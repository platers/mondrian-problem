import sys
from pathlib import Path
sys.path.insert(0,str(Path(__file__).resolve().parents[1]/'catalogue'))
from fractions import Fraction as Q
from rebuild import board,irreducible
import collections,csv,os
from functools import cache
@cache
def fragment(code):
 if code[0] in '([':
    depth=0;parts=[];start=1
    for i,c in enumerate(code):
        if c in '([':depth+=1
        if c in ')]':
            depth-=1
            if depth==0:parts.append(code[start:i]);z=code[i+1:];break
        if c==','and depth==1:parts.append(code[start:i]);start=i+1
    x,ij,y,uv=parts[:4]
    def norm(h,e):
        i,j=map(int,e)
        X,E=fragment(h)
        f=lambda t:(t-X[i])/(X[j]-X[i])
        return f(X[3-i-j]),[(f(a),f(b))for a,b in E]
    u,U=norm(x,ij);v,V=norm(y,uv)
    if len(parts)==6:
        w,W=norm(*parts[4:])
        assert u*v*w==1
        X=sorted([Q(1),u,u*v])
        E=U+[(u*a,u*b)for a,b in V]+[(u*v*a,u*v*b)for a,b in W]
    else:
        X=sorted([u,v,Q(1)]);E=U+V
 else:
    u,v,z=code.split(':');u,v=int(u),int(v)
    X=[-Q(1,u+v),Q(1,v),Q(1,u)]
    E=[(Q(0),x)for x in X]
 for c in z:
    if c=='r':
        X=[-x for x in X[::-1]]
        E=[(-x,-y) for x,y in E]
    elif c in 'ABC':
        i,j={'A':(0,1),'B':(1,2),'C':(0,2)}[c]
        E=E+[(X[i],X[j])]
    elif c in 'DEF':
        i='DEF'.index(c)
        f=sum(1/(a-b) for x,y in E for a,b in [(x,y),(y,x)]if a==X[i])
        if i==1 and f<0:
            X=[-x for x in X[::-1]];E=[(-x,-y)for x,y in E];f=-f
        t=X[i]+1/f
        E=E+[(X[i],t)]
        X=sorted([t]+[u for j,u in enumerate(X)if j!=i])
    else:raise ValueError(c)
 f=lambda v:(v-X[0])/(X[2]-X[0])
 return [Q(0),f(X[1]),Q(1)],[(f(a),f(b))for a,b in E]
def main(files):
 seen=set();os.makedirs('hits',exist_ok=True)
 for file in files:
    for line in open(file):
        k,n,_,x,y=line.strip().split();k,n=int(k),int(n)
        X,E=fragment(x)
        if y!='-':
            Y,F=fragment(y)
            assert X==Y
            E=E+F
        W=sorted(abs(x-y)for x,y in E);H=[1/(k*w)for w in W]
        assert len(W)==k==len(set(W)) and len(set(W+H))>=2*k-1
        key=min(tuple(W),tuple(H[::-1]))
        if key in seen:continue
        seen.add(key)
        z=board(E)
        if not z:print('noplane',k,n,flush=True);continue
        m,T=z
        assert n==m
        name=f'hits/{k}-{n}-{len(seen)}.csv'
        with open(name,'w')as f:
            a=csv.writer(f);a.writerow(['id','x','y','width','height']);a.writerows([(i,*t)for i,t in enumerate(T,1)])
        print(k,n,float(k*max(max(W),max(H))**2),irreducible(T),name,x,y,flush=True)
if __name__=='__main__':main(sys.argv[1:])
