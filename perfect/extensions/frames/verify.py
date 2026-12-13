"""Re-lift both positive graphs in Python and verify the pictures by exact fractions."""
from pathlib import Path
from fractions import Fraction as Q
from math import lcm
from itertools import combinations
import csv,sys,runpy,tempfile
assert __debug__
here=Path(__file__).resolve().parent
root=here.parents[1]
def valid(T):
    assert sum(w*h for x,y,w,h in T)==1
    for x,y,w,h in T:assert 0<=x<x+w<=1 and 0<=y<y+h<=1
    for (x,y,w,h),(u,v,a,b) in combinations(T,2):
        assert x+w<=u or u+a<=x or y+h<=v or v+b<=y
    assert len({tuple(sorted((w,h)))for x,y,w,h in T})==len(T)
    return lcm(*(z.denominator for t in T for z in t))
def frame(line):
    tag,v,word,s,t,a,b,B,k=line.split()
    s,t,a,b,B,k=map(int,(s,t,a,b,B,k))
    assert tag=='hit' and k==42 and B in (25,27)
    # Recover every lift for this graph. The faster solver stopped at a hit.
    with tempfile.TemporaryDirectory()as d:
        sample=Path(d)/'one'
        sample.write_text(line[4:]+'\n')
        args=sys.argv
        try:
            sys.argv=['lift.py',str(sample)]
            result=runpy.run_path(str(here.parent/'lift.py'))
        finally:sys.argv=args
    z,=result['answers']
    Y=[Q(y,result['F'])for y in z]
    G=[[ord(c)-97 for c in text]for text in word.split(',')]
    def weight(i,j):
        if {i,j}=={s,t}:return -42
        return B if {i,j}=={a,b} else 1
    # One x-coordinate per face. The two sides of each directed edge
    # differ by its signed width. The rotation order identifies equal faces.
    X={(s,t):Q(0)}
    def setx(key,val):assert X.setdefault(key,val)==val
    for _ in range(2*len(G)):
        for i,R in enumerate(G):
            for j,u in enumerate(R):
                if (i,u) in X:
                    setx((u,i),X[i,u]+Q(weight(i,u),42)/(Y[u]-Y[i]))
                    setx((R[j-1],i),X[i,u])
    shift=min(X.values())
    assert max(X.values())-shift==1
    out=[]
    for i,R in enumerate(G):
        for j in R:
            if i<j and weight(i,j)>0:
                r=min(X[i,j],X[j,i])-shift,min(Y[i],Y[j]),abs(X[i,j]-X[j,i]),abs(Y[i]-Y[j])
                assert r[2]*r[3]==Q(weight(i,j),42)
                if weight(i,j)>1:big=r
                else:out.append(r)
    assert len(out)==42-B
    n=valid([big]+out)
    assert n==lcm(*(v.denominator for r in out for v in r[2:]))
    assert n=={27:7502880,25:1823270400}[B]
    small={(Q(203,660),Q(110,1421)),(Q(35,1056),Q(176,245))}
    other={(Q(224,8075),Q(8075,9408)),(Q(5376,8075),Q(8075,225792))}
    assert (small if B==27 else other)<={r[2:]for r in out}
    print('outer',len(out),'minimum grid',n,'opening',*big)
    return B,(big,out)
def read(name,n):
    with open(root/name)as f:
        data=list(csv.reader(f))[1:]
        assert [int(t[0])for t in data]==list(range(1,len(data)+1))
        return [tuple(Q(int(z),n)for z in r[1:]) for r in data]
def orbit(T):
    for A in (T,[(y,x,h,w)for x,y,w,h in T]):
        for a in [0,1]:
            for b in [0,1]:yield [(1-x-w if a else x,1-y-h if b else y,w,h)for x,y,w,h in A]
def strip(T):
    d=Q(len(T),len(T)+1)
    return [(d*x,y,d*w,h)for x,y,w,h in T]+[(d,Q(0),1-d,Q(1))]
def turn(T):return [(y,x,h,w)for x,y,w,h in T]
def options(outer,B,T):
    (x,y,X,Y),o=outer
    sides=set()
    for seed in (T,turn(T)):
        a=seed
        for j in range(B-24):a=strip(turn(a))
        for u in (a,turn(a)):
            b=o+[(x+X*i,y+Y*j,X*w,Y*h)for i,j,w,h in u]
            assert len(b)==42 and all(w*h*42==1 for i,j,w,h in b)
            if len({tuple(sorted(r[2:]))for r in b})==42:sides.add(valid(b))
    return sorted(sides)
def build(B,outer,T):
    (x,y,X,Y),o=outer
    res={}
    for seed in orbit(T):
        a=strip(seed)
        for f in (0,1) if B==27 else (0,):
            z=[(1-i-w if f else i,j,w,h)for i,j,w,h in a]
            if B==27:z=strip(turn(strip(turn(z))))
            for g in orbit(z):
                t=o+[(x+X*i,y+Y*j,X*w,Y*h)for i,j,w,h in g]
                if len({tuple(sorted(r[2:]))for r in t})!=42:continue
                assert all(w*h*42==1 and w<1 and h<1 for x,y,w,h in t)
                res[tuple(t)]=valid(t)
    return res
if __name__=='__main__':
    T=read('solution24.csv',4435200)
    assert valid(T)==4435200
    frames=dict(frame(line)for line in (here/'hits.txt').read_text().splitlines())
    assert set(frames)=={25,27}
    allgrids=options(((0,0,Q(1),Q(1)),[]),42,T)
    print('only strips',allgrids)
    for B,outer in frames.items():
        expected,filename={25:(20055974400,'inset25.csv'),27:(26335108800,'inset27.csv')}[B]
        grids=options(outer,B,T)
        z=build(B,outer,T)
        assert sorted(set(z.values()))==grids
        assert all(n%2402400==0 or n%4435200==0 for n in grids)
        assert z[tuple(read(filename,expected))]==min(grids)==expected
        allgrids.extend(grids)
        print('inside',B,'grids',grids)
    assert min(allgrids)==20055974400
    print('minimum at 42 with a 24-piece block',min(allgrids))
