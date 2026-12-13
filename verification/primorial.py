"""An exact test of the growing-depth construction in Paper 16.
Finite choices of prime blocks replace the very large asymptotic cutoffs.
Run python3 -B primorial.py without optimization.
"""
from collections import Counter, defaultdict
from math import prod, isqrt

if not __debug__:
    raise SystemExit("Enable assertions.")
primes = [p for p in range(3,5000,2) if all(p%j for j in range(3,isqrt(p)+1,2))]
Z = prod(primes[:6])
n = Z**2
used = defaultdict(set)
all_shapes = set()
areas = []
depths = Counter()

def labels(d):
    # Row sizes are odd primes or powers of two.
    parts = []
    rest = d
    for p in primes:
        if rest-p < 2:
            break
        parts.append(p)
        rest -= p
    else:
        raise ArithmeticError("Extend prime table")
    if rest%2:
        parts.append(3)
        rest -= 3
    parts += [1<<i for i in range(1,rest.bit_length()) if (rest>>i)&1]
    assert sum(parts)==d and min(parts)>=2 and max(Counter(parts).values())<=2
    return parts

def panels(s,block):
    Q=prod(block)
    parts=[]
    for p in block:
        t=Q//p
        parts += [t]*(s*pow(t,-1,p)%p)
    a,b=divmod(s-sum(parts),Q)
    assert a>=0 and b==0
    parts += [Q]*a
    assert sum(parts)==s and all(Q%d==0 and d>=2 for d in parts)
    return parts

def finish(W,H,s,depth):
    forbidden=used[H]
    left=0
    widths=[]
    for j in range(1,s):
        center=(W*j+s//2)//s
        for t in range(8*(len(forbidden)+3)):
            cut=center+((-1)**t)*((t+1)//2)
            w=cut-left
            if w<=0 or w in forbidden or cut>=W:
                continue
            if j<s-1 or (W-cut not in forbidden and w!=W-cut):
                break
        else:
            raise ArithmeticError("No cut available")
        forbidden.add(w)
        widths.append(w)
        left=cut
    widths.append(W-left)
    forbidden.add(W-left)
    assert sum(widths)==W and min(widths)>0 and len(widths)==s
    for w in widths:
        assert tuple(sorted((H,w))) not in all_shapes
        all_shapes.add(tuple(sorted((H,w))))
        areas.append(w*H)
    depths[depth]+=s

def row(W,H,s,depth):
    if depth==0 and s>442:
        block=[13,17]
    elif depth<2 and s>30:
        block=[3,5]
    else:
        return finish(W,H,s,depth)
    assert H%prod(block)==0
    sizes=panels(s,block)
    widths=[W*d//s for d in sizes]
    for i in range(W-sum(widths)):
        widths[i]+=1
    assert min(widths)>0 and sum(widths)==W
    for d,u in zip(sizes,widths):
        assert abs(u*s-W*d)<s and H%d==0
        rows=labels(d)
        assert sum(H//d*t for t in rows)==H
        for t in rows:
            row(u,H//d*t,t,depth+1)

start=labels(Z)
assert sum(t*Z for t in start)==n
for t in start:
    row(n,t*Z,t,0)
assert len(areas)==len(all_shapes)==Z and sum(areas)==n*n
assert depths[2]>0 and len(depths)==3
print(f"Odd side {n:,}. {Z:,} tiles, {len(start)} initial rows.")
print("Tile counts at 0, 1 and 2 rounds:",*(depths[i] for i in range(3)))
print("Six stages. Distinct unordered shapes, nested dimensions and total area verified.")
print(f"Spread {max(areas)-min(areas):,}. Maximum tiles at one height {max(map(len,used.values())):,}.")
