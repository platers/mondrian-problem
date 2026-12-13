from fractions import Fraction as Q
from math import gcd,lcm
from functools import cache
import sys,collections
@cache
def patch(code):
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
        a,b,p,q,A,W=patch(h)
        X=[0,a,a+b]
        J=[-p,p-q,q]
        R=X[j]-X[i]
        return (Q(X[3-i-j]-X[i],R),Q(J[3-i-j]*R,A)),Q(J[j]*R,A),Q(J[i]*R,A), [Q(w,abs(R))for w in W]
    t,L,f,P=norm(x,ij)
    u,M,g,T=norm(y,uv)
    if len(parts)==6:
        v,N,beta,U=norm(*parts[4:])
        a=t[0];b=a*u[0]
        assert b*v[0]==1 and f+g/a+beta/b==0
        (l,a1),(m,_),(r,a3)=sorted([(Q(1),L+v[1]/b),(a,t[1]+M/a),(b,u[1]/a+N/b)])
        T=[w*abs(a) for w in T]+[w*abs(b) for w in U]
    else:
        assert f+g==0
        (l,a1),(m,_),(r,a3)=sorted([t,u,(Q(1),L+M)])
    d=lcm(*(v.denominator for v in P+T));W=[int(v*d) for v in P+T]
    A=lcm(*W)
    a,b,p,q=(m-l)*d,(r-m)*d,-a1*A/d,a3*A/d
    assert all(t.denominator==1 for t in (a,b,p,q))
    a,b,p,q=map(int,(a,b,p,q))
 else:
  u,v,z=code.split(':')
  i,j=int(u),int(v)
  a,b,p,q,A=i*(i+2*j),j*j-i*i,i+j,i,i*j*(i+j)
  # Three unit-area rectangles in an L. Original vertex is at ij.
  W=[i*j,i*(i+j),j*(i+j)]
 for op in z:
    if op=='r':
        a,b,p,q=b,a,q,p
    elif op=='T':
        if p<q:a,b,p,q=b,a,q,p
        a,b,p,q=q,p-q,a+b,a
        W=[A//w for w in W]
    elif op in 'ABC':
        w={'A':a,'B':b,'C':a+b}[op];d=w//gcd(w,A)
        A*=d;p*=d;q*=d;W.append(w)
        if op!='B':p+=A//w
        if op!='A':q+=A//w
    else:
        h={'D':p,'E':abs(p-q),'F':q}[op]
        d=h//gcd(h,A);A*=d;a*=d;b*=d;W=[x*d for x in W];w=A//h;W.append(w)
        if op=='D':a+=w
        if op=='F':b+=w
        if op=='E':
            if p<q:a,b,p,q=b,a,q,p
            a+=w;b-=w
            if b<0:a,b,q=a+b,-b,p-q
 assert a*p+b*q==len(W)*A
 return a,b,p,q,A,W
def row(line):
 k,x,y=line.split();k=int(k)
 a,b,p,q,A,W=patch(x)
 if y!='-':
    c,d,r,s,B,V=patch(y)
    assert a*d==b*c and (p-q)*B*a==(s-r)*A*c
    W=[Q(w,a+b)for w in W]+[Q(w,c+d) for w in V]
 else:
    assert p==q
    W=[Q(w,a+b)for w in W]
 assert len(W)==k
 if len(set(W))!=k:return
 H=[1/(w*k)for w in W]
 if len(set(W+H))<2*k-1:return
 n=lcm(*(x.denominator for x in W+H))
 return k,n,min(tuple(sorted(W)),tuple(sorted(H)))
if __name__=='__main__':
 seen=set()
 for name in sys.argv[1:]:
    for l in open(name):
        z=row(l)
        if z and z not in seen:
            seen.add(z);print(*z[:2],l.strip())
 print('verified',len(seen),file=sys.stderr)
