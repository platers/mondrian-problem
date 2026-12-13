from fractions import Fraction as Q
import networkx as nx
from math import lcm,gcd
import csv,sys,collections,os

def fragment(code):
    p,q,steps=code.split(':');p,q=int(p),int(q)
    X=[Q(-1,p+q),Q(1,q),Q(1,p)]
    f=[Q(-p-q),Q(q),Q(p)]
    G=[(Q(0),x) for x in X]
    for c in steps:
        if c=='r':
            X=[-u for u in X[::-1]]; f=[-z for z in f[::-1]]
            G=[(-x,-y) for x,y in G]; continue
        i,mask=divmod(ord(c)-65,4)
        for b,j in enumerate(j for j in range(3) if j!=i):
            if mask>>b&1:
                z=1/(X[i]-X[j]);f[i]+=z;f[j]-=z;G.append((X[i],X[j]))
        y=X[i]+1/f[i]
        G.append((X[i],y)); X[i]=y
        X,f=map(list,zip(*sorted(zip(X,f))))
    norm=lambda x:(x-X[0])/(X[2]-X[0])
    return norm(X[1]),[(norm(x),norm(y))for x,y in G]
def edges(line):
    k,a,b,mask=line.strip().split();mask=int(mask)
    t,E=fragment(a)
    if b!='nil':
        s,F=fragment(b);assert s==t;E+=F
    if mask&1:E.append((Q(0),t))
    if mask&2:E.append((t,Q(1)))
    assert len(E)==int(k)
    return E
def board(E):
    k=len(E)
    A=nx.Graph(E+[(Q(0),Q(1))])
    ok,D=nx.check_planarity(A)
    if not ok or len(A.edges)!=k+1:return None
    faces={};nf=0
    for i,j in D.edges():
        if (i,j) in faces:continue
        f=D.traverse_face(i,j)
        for u,v in zip(f,f[1:]+f[:1]):faces[u,v]=nf
        nf+=1
    Y={faces[0,1]:Q(0)}
    for _ in range(nf):
        for x,y in E:
            i,j=faces[x,y],faces[y,x]
            if i in Y:Y[j]=Y[i]+1/(k*(y-x))
            if j in Y:Y[i]=Y[j]-1/(k*(y-x))
    assert len(Y)==nf and max(Y.values())-min(Y.values())==1
    T=[]
    for x,y in E:
        i,j=faces[x,y],faces[y,x]
        T.append((min(x,y),min(Y[i],Y[j])-min(Y.values()),abs(x-y),abs(Y[i]-Y[j])))
    n=lcm(*(a.denominator for t in T for a in t))
    T=sorted([tuple(int(n*a)for a in t)for t in T],key=lambda t:(t[1],t[0]))
    for i,(x,y,w,h) in enumerate(T):
        assert 0<=x<x+w<=n and 0<=y<y+h<=n and k*w*h==n*n
        for u,v,a,b in T[:i]:
            assert x+w<=u or u+a<=x or y+h<=v or v+b<=y
    return n,T
def irreducible(T):
    K=len(T);A=T[0][2]*T[0][3]
    for x,_,w,_ in T:
        for X in {t[0]+t[2]for t in T if t[0]+t[2]>x}:
            z=[t for t in T if x<=t[0] and t[0]+t[2]<=X]
            for y in set(t[1] for t in z):
                for Y in set(t[1]+t[3] for t in z if t[1]+t[3]>y):
                    m,r=divmod((X-x)*(Y-y),A)
                    if r==0 and 1<m<K and sum(y<=b and b+d<=Y for a,b,c,d in z)==m:return False
    return True
def process(files):
    seen=set();total=collections.Counter()
    os.makedirs('certs',exist_ok=True)
    for file in files:
        for line in open(file):
            E=edges(line);k=len(E)
            W=sorted(abs(x-y) for x,y in E);H=[1/(k*w) for w in W]
            key=min(tuple(W),tuple(H[::-1]))
            if key in seen:continue
            seen.add(key)
            assert len(set(W))==k
            z=board(E)
            if not z:total['nonplanar']+=1;continue
            n,T=z
            perfect=len({tuple(sorted(t[2:]))for t in T})==k
            ir=irreducible(T)
            total[perfect,ir]+=1
            name=f'certs/{k}-{n}-{len(seen)}'
            with open(name+'.csv','w')as f:
                a=csv.writer(f);a.writerow(['id','x','y','width','height']);a.writerows([(i,*t)for i,t in enumerate(T,1)])
            print(k,n,float(max(max(W),max(H))**2*k),int(perfect),int(ir),name,line.strip(),flush=True)
    print(total,file=sys.stderr)
if __name__=='__main__':process(sys.argv[1:])
