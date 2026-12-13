"""Six-stage test of the thin-rectangle construction on a prime side.
Small hand-picked smooth blocks replace the asymptotic factor intervals.
An independent check excludes rotated matches. All arithmetic is exact.
"""
from collections import defaultdict
from math import isqrt,prod
if not __debug__:raise SystemExit("Run without -O")

def prime(n):
    return n>=2 and all(n%i for i in range(2,isqrt(n)+1))

def split(s,blocks):
    L=prod(blocks)
    d=[]
    for q in blocks:
        u=L//q
        d += [u]*(s*pow(u,-1,q)%q)
    a,b=divmod(s-sum(d),L)
    assert not b and a>=0
    d += [L]*a
    assert sum(d)==s and min(d)>1
    return d

def balanced(total,counts):
    s=sum(counts)
    out=[total*x//s for x in counts]
    for j in range(total-sum(out)):out[j]+=1
    assert sum(out)==total and min(out)>0
    assert all(abs(s*u-total*x)<s for x,u in zip(counts,out))
    return out

def distinct(d):
    g=isqrt(d)
    q,r=divmod(d-g*(g-1)//2,g)
    a=[q+i+(i>=g-r) for i in range(g)]
    assert sum(a)==d and len(set(a))==g and min(a)>0
    return a

def band(U,r,H):
    # Each cut finalizes one width. The last cut finalizes two.
    forbidden=used[H]
    left=0
    widths=[]
    for j in range(1,r):
        c=(j*U+r//2)//r
        for t in range(8*(len(forbidden)+3)):
            cut=c+(1 if t%2==0 else -1)*((t+1)//2)
            w=cut-left
            if w>0 and cut<U and w not in forbidden:
                if j<r-1 or (U-cut not in forbidden and U-cut!=w):break
        else:raise ArithmeticError("no feasible cut")
        forbidden.add(w)
        widths.append(w)
        left=cut
    widths.append(U-left)
    assert sum(widths)==U and min(widths)>0
    forbidden.add(U-left)
    boxes.extend((w,H) for w in widths)

def row(W,B,s,blocks,next_blocks):
    counts=split(s,blocks)
    for d,U in zip(counts,balanced(W,counts)):
        assert B%d==0
        if next_blocks:
            parts=distinct(d)
            assert sum(t*(B//d) for t in parts)==B
            for t in parts: row(U,t*(B//d),t,next_blocks,None)
        else:
            r=next(i for i in range(2,d+1) if d%i==0)
            H=r*(B//d)
            assert (d//r)*H==B
            for _ in range(d//r):band(U,r,H)

P=[10007,10009,10037,10039,10061,10067,10069,10079]
rows=[(2*p*1435,3*p,(2,p),(5,7)) for p in P]
p=1433
rows.append((p*957,p,(p,),(3,11)))
n=sum(y for y,k,_,_ in rows)
K=sum(k for y,k,_,_ in rows)
assert prime(n) and all(prime(t) for t in P+[p])
assert all(2*abs(K*y-k*n)<=n for y,k,_,_ in rows)
used=defaultdict(set)
boxes=[]
for y,k,start,end in rows:
    assert y%prod(start+end)==0
    row(n,y,k,start,end)
areas=[w*h for w,h in boxes]
assert len(boxes)==K==len({tuple(sorted(a)) for a in boxes})
assert min(areas)>0 and sum(areas)==n*n
assert min(w for w,h in boxes)>max(h for w,h in boxes)
print(f'Six stages. Prime n={n:,}, K={K:,}, {len(rows)} compatible rows.')
print(f'Checked nested dimensions, total area, distinct unordered shapes and orientation separation. Spread={max(areas)-min(areas):,}.')
