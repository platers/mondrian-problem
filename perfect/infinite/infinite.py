"""Exact verification and construction of the three growing regions.
Python 3.10+, standard library, run with assertions on.
"""
from fractions import Fraction as Q
from math import lcm
from pathlib import Path
from itertools import combinations
from collections import defaultdict
import json,sys,csv

# Each pair of signed radii and vertical directions is based at (0,0).
# A point (r,s) designates an arm of signed width r, directed up or down by s.
arms = [((-16,1),(-15,-1)), ((-13,-1),(16,-1)), ((-14,1),(15,1))]
initial = [10,7,12]
coeff = [3,13,42]
baseX = [29,13,14]
seeds = [[tuple(map(Q,row)) for row in rows]
         for rows in json.loads(Path(__file__).with_name('seeds.json').read_text())]

def v2(x):
    assert x
    def v(a):return (a&-a).bit_length()-1
    return v(abs(x.numerator))-v(x.denominator)

def F(m):
    z=Q(1)
    for j in range(1,m+1):z*=Q(2*j,2*j-1)
    return z

def rect(x,y,u,v):
    return (min(x,u),min(y,v),abs(u-x),abs(v-y))

def grow(g,M):
    # Horizontal shrink, reciprocal vertical stretch, then two new L's.
    # Work from the outside inward to avoid repeated rescaling.
    assert M>=initial[g]
    z=Q(1)
    T=[]
    for j in range(M,initial[g],-1):
        a=z*Q(2*j-1,2*j)
        for r,s in arms[g]:
            T.append(rect(r*a,0,r*z,s*Q(2*j,abs(r))/z))
            T.append(rect(0,s*Q(2*j-2,abs(r))/a,r*a,s*Q(2*j,abs(r))/z))
        z=a
    T.extend((x*z,y/z,w*z,h/z)for x,y,w,h in seeds[g])
    assert len(T)==4*M
    return T

def verify(T,shape):
    # Exact vertical sweep. Each open slab between consecutive x coordinates
    # has the intended coverage with multiplicity exactly 1.
    X=sorted({a for x,y,w,h in T+shape for a in (x,x+w)})
    for x,y,w,h in T:
        assert w>0 and h>0 and w*h==1
    for a,b in zip(X,X[1:]):
        U=sorted((y,y+h) for x,y,w,h in T if x<=a<x+w)
        V=sorted((y,y+h) for x,y,w,h in shape if x<=a<x+w)
        for S in (U,V):
            assert all(u==v for (_,u),(v,_) in zip(S,S[1:]))
        assert len(U)>0 and len(V)>0 and (U[0][0],U[-1][1])==(V[0][0],V[-1][1])
    # A crossing is exactly a point with four tile corners.
    corners=defaultdict(int)
    for x,y,w,h in T:
        for a in [x,x+w]:
            for b in [y,y+h]:corners[a,b]+=1
    assert max(corners.values())<4

def vertical(T):
    # Maximal vertical seams, represented by (x,low,high).
    line=defaultdict(list)
    for x,y,w,h in T:
        for a in (x,x+w):line[a].append((y,y+h))
    nodes=[]
    for x,parts in line.items():
        for l,r in sorted(parts):
            if nodes and nodes[-1][0]==x and nodes[-1][2]>=l:
                nodes[-1]=x,nodes[-1][1],max(nodes[-1][2],r)
            else:nodes.append((x,l,r))
    return nodes

def graph(T):
    V=vertical(T)
    assert len({x for x,l,r in V})==len(V)
    return {(x,x+w)for x,y,w,h in T}

def triconnected(E):
    V={v for e in E for v in e}
    adj=defaultdict(set)
    for a,b in E:
        assert a!=b
        adj[a].add(b);adj[b].add(a)
    assert min(map(len,adj.values()))>=3 and len(V)>=4
    for a,b in combinations(V,2):
        remain=V-{a,b}
        stack=[remain.pop()]
        while stack:
            v=stack.pop()
            more=adj[v]&remain
            stack.extend(more);remain-=more
        assert not remain
    return len(V)

def check_seeds():
    E={(0,29)}
    for g,m in enumerate(initial):
        assert len(seeds[g])==4*m
        for j in [m,m+1,60]:
            T=grow(g,j)
            verify(T,[rect(0,0,r,s*Q(2*j,abs(r)))for r,s in arms[g]])
            assert len(set(t[2]for t in T))==len(T)
            graph(T)
            for r,_ in arms[g]:
                if j>m:
                    assert sum(a==r or a+w==r for a,b,w,h in T)==1
        # The last bar and last stub have the same scaled valuation.
        # Seed boundary events and widths lie far below it.
        # One expansion gives the start graph. Identify only the
        # three distinguished terminal lines of each region.
        U=grow(g,m+1)
        edges=graph(U)
        def name(x):
            if x==0 or any(x==r for r,s in arms[g]):return baseX[g]+x
            return g,x
        for x,y in edges:
            e=name(x),name(y)
            assert e not in E
            E.add(e)
        # Upper bounds on the valuations of the finitely many constants.
        W=[w*F(m) for _,_,w,_ in seeds[g]]
        assert max(v2(z) for z in W)<60
        events=[a*F(m) for x,y,w,h in seeds[g] for a in [x,x+w] if a] if g==0 else [
                b/F(m) for x,y,w,h in seeds[g] for b in [y,y+h] if b]
        assert max(abs(v2(z)) for z in events)<60
        assert v2(F(54))>70
        assert len(edges)==len(U)
        print('ABC'[g],4*m,'seed tiles, checked to level 60')
    assert len(E)==129
    print('Start graph',triconnected(E),'vertices,',len(E),'edges. Survives every two-vertex deletion.')

def drawing(H):
    assert H%2==0 and H>=8
    T=[]
    for g,c in enumerate(coeff):
        T.extend((x+baseX[g],y+[3*H,4*H,0][g],w,h)
                 for x,y,w,h in grow(g,c*H//2))
    return T

def final_graph(T):
    # Reconstruct all seams from coordinates independently of the
    # abstract induction. Check connectivity after every pair deletion
    # by testing for articulation points after each possible first one.
    nodes=vertical(T)
    sys.setrecursionlimit(max(3000,len(nodes)*2))
    byx=defaultdict(list)
    for i,(x,l,r) in enumerate(nodes):byx[x].append((i,l,r))
    def seam(x,y,h):
        z=[i for i,l,r in byx[x] if l<=y and y+h<=r]
        assert len(z)==1
        return z[0]
    edges=[(seam(x,y,h),seam(x+w,y,h)) for x,y,w,h in T]
    assert len(byx[0])==len(byx[29])==1
    edges.append((byx[0][0][0],byx[29][0][0]))
    assert len(set(edges))==len(edges)
    n=len(nodes)
    adj=[[]for _ in nodes]
    for x,y in edges:
        adj[x].append(y);adj[y].append(x)
    for skip in range(n):
        seen=[-1]*n
        def visit(x,parent,depth):
            seen[x]=low=depth
            children=0
            for y in adj[x]:
                if y==skip or y==parent:continue
                if seen[y]!=-1:low=min(low,seen[y])
                else:
                    children+=1
                    z=visit(y,x,depth+1)
                    assert parent==-1 or z<depth
                    low=min(low,z)
            assert parent!=-1 or children<=1
            return low
        visit(int(skip==0),-1,0)
        assert seen.count(-1)==1
    print(n,'geometric seam vertices, no one- or two-vertex cut.')

def finite(H,target=None):
    T=drawing(H)
    verify(T,[(0,0,29,4*H)])
    final_graph(T)
    k=len(T)
    assert k==116*H
    Z=[(Q(x,29),Q(y,4*H),Q(w,29),Q(h,4*H)) for x,y,w,h in T]
    assert len({v for t in Z for v in t[2:]})==2*k
    n=lcm(*(v.denominator for t in Z for v in t))
    print(k,'tiles, all dimensions distinct, integral side has',len(str(n)),'digits')
    if target:
        with open(target,'w') as f:
            a=csv.writer(f);a.writerow(['id','x','y','width','height'])
            for i,row in enumerate(Z,1):a.writerow([i]+[int(n*v)for v in row])
if __name__=='__main__':
    check_seeds()
    if len(sys.argv)>1:finite(int(sys.argv[1]),sys.argv[2] if len(sys.argv)>2 else None)
