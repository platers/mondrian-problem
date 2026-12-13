"""Finite checks for Paper 20. Run with python3 -B paths.py."""
from collections import Counter,defaultdict
from pathlib import Path
import gzip
from seams import seam_rows,kernel,pairing

if not __debug__:
    raise SystemExit("Enable assertions.")

def graph(n,boxes):
    rows=seam_rows(n,boxes)
    rows+=[{i:1 for i,b in enumerate(boxes) if b[1]==0},
           {i:-1 for i,b in enumerate(boxes) if b[1]+b[3]==n}]
    edges=[]
    for i in range(len(boxes)):
        pos,=[j for j,row in enumerate(rows) if row.get(i)==1]
        neg,=[j for j,row in enumerate(rows) if row.get(i)==-1]
        edges.append((pos,neg))
    return rows,edges

def transpose(boxes):
    return [(y,x,h,w) for x,y,w,h in boxes]

def cuts(n,boxes,deleted,T):
    nodes,edges=graph(n,boxes)
    N=len(nodes)
    assert N<=16
    marked={N-2,N-1}
    for i in deleted: marked.update(edges[i])
    retained=[i for i in range(len(edges)) if i not in deleted]
    # Classes defined by all cuts of size <=T. Enumerate rather than using a flow package.
    cl=[0]*N
    canonical={}
    rows=[]
    for a in range(1,1<<(N-1)):
        bit=[(a>>i)&1 for i in range(N)]
        support={i:bit[u]-bit[v] for i,(u,v) in enumerate(edges)
                 if bit[u]!=bit[v] and i not in deleted}
        if len(support)>T: continue
        for i in range(N): cl[i]=2*cl[i]+bit[i]
        key=tuple(i for i in marked if bit[i])
        if key not in canonical:
            canonical[key]=support if key else {}
        ref=canonical[key]
        row={i:support.get(i,0)-ref.get(i,0) for i in retained
             if support.get(i,0)!=ref.get(i,0)}
        if row:
            assert sum(boxes[i][2]*v for i,v in row.items())==0
            assert sum(abs(v) for v in row.values())<=2*T
            rows.append(row)
    return rows+[{i:1} for i in deleted],N-len(set(cl)),len(marked)

def check(n,b,deleted,T):
    H,h,m=cuts(n,b,deleted,T)
    V,v,s=cuts(n,transpose(b),deleted,T)
    # The two marked subsets form groups in a laminar family on a cut tree.
    assert pairing(len(b),H,V)<=2*(m+s)+h+v
    return h+v

# Construct four-way junctions and missing-edge cases involving collinear walls.
def block():
    # At ordinate 12 the rows have exactly one common internal endpoint.
    bars=[(0,0,24,6),(0,18,24,6)]
    for y,step in [(6,1),(12,3)]:
        # Keep the upper row boundaries away from all lower internal endpoints except 12.
        cuts=[i for i in range(25) if i in (0,12,24) or
              (y==6 and i%3) or (y==12 and not i%3)]
        bars.extend((a,y,b-a,6) for a,b in zip(cuts,cuts[1:]))
    return bars

def bundle(boxes,offset,flip,drop):
    chart=transpose(boxes) if flip else boxes
    rows,edges=graph(48,chart)
    line=12+offset
    centers=[j for j,row in enumerate(rows) if any(chart[i][1]==line and s==1 for i,s in row.items())]
    assert len(centers)==2
    a,b=centers
    adj=defaultdict(list)
    for i,(u,v) in enumerate(edges):
        if i not in drop:
            adj[u].append((v,i,1))
            adj[v].append((u,i,-1))
    paths=[]
    for mid,i,s in adj[a]:
        for end,j,t in adj[mid]:
            if end==b:
                assert chart[i][3]*s+chart[j][3]*t==0
                paths.append({i:s,j:t})
    used=set()
    n=0
    for p in paths:
        if used.isdisjoint(p):
            used.update(p)
            n+=1
    assert n>4  # Each cut also has size >4.
    return paths

with gzip.open((Path(__file__).resolve().parent / "data" / 'peg3000.txt.gz'),'rt') as f:
    cases=total=0
    for line in f:
        n,src,*data=line.split()
        if int(n)>55: break
        b=[tuple(map(int,data[i:i+4])) for i in range(0,len(data),4)]
        if len(b)>12: continue
        for T in (2,3,4):
            for missing in (set(),{len(b)//2}):
                total+=check(int(n),b,missing,T)
                cases+=1
print(f"Checked {cases} cut systems by exhaustive enumeration, with {total} high tree edges in total.")
bars=block()
boxes=bars+[(x+24,y+24,w,h) for x,y,w,h in transpose(bars)]+[(24,0,24,24),(0,24,24,24)]
assert sum(w*h for _,_,w,h in boxes)==48**2
pairs=0
for missing in (set(),{2,len(bars)+2}):
    a=bundle(boxes,0,False,missing)
    b=bundle(boxes,24,True,missing)
    for p in a:
        for q in b:
            assert sum(s*q.get(i,0) for i,s in p.items())==0
            pairs+=1
print(f"Checked {pairs} pairs of short paths between collinear seams in two perpendicular bundles.")
