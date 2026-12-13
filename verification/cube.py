"""Small exact checks for the proof with three exceptional tiles.
Run python3 -B cube.py without optimization. No third-party packages.
"""
from itertools import permutations, product, combinations
from math import comb

if not __debug__:
    raise SystemExit("Run without -O")
patterns = {p for b in [(12,12,12),(4,4,4),(12,6,6),(4,8,8)]
            for p in permutations(b)}
assert len(patterns) == 8
squares = {tuple((w * pow(12,-1,5))**2 % 5 for w in t) for t in patterns}
assert squares == set(product([1,4], repeat=3))
print("The eight squared lists reduce to the full sign cube modulo 5.")

from fractions import Fraction as F

models = set()
for p in patterns:
    for signs in product([1,-1],repeat=3):
        a,b,c = (F(w*s,12) for w,s in zip(p,signs))
        z = (3*a*b*c,a,b,c)
        models.add(tuple(x/z[0] for x in z))
assert len(models)==32

def cross(a,b):
    return tuple(a[i-2]*b[i-1] - b[i-2]*a[i-1] for i in range(3))

def line_check(projected):
    pts = {tuple(x/p[0] for x in p) for p in projected}
    sizes = []
    for p,q in combinations(pts,2):
        line = cross(p,q)
        if all(line):
            sizes.append(sum(sum(x*y for x,y in zip(line,t))==0 for t in pts))
    assert max(sizes)==3
    return len(pts),max(sizes)

def cr(a,b,c,d):
    return (a-c)*(b-d)/(a-d)/(b-c)

def star_check(pts):
    surviving = 0
    for a,b,c in combinations(pts,3):
        cols=list(zip(a,b,c))
        if any(len(set(col)) < 3 for col in cols):
            continue
        if any(not any(cross(r,s)) for r,s in combinations(cols,2)):
            continue
        surviving+=1
        for d in pts:
            quad=list(zip(a,b,c,d))
            if all(len(set(col))==4 for col in quad):
                assert len({cr(*col) for col in quad})>1
    return surviving

for i in range(4):
    ind=[j for j in range(4) if j!=i]
    ordinary=line_check([tuple(p[j] for j in ind) for p in models])
    inverse=line_check([tuple(1/p[j] for j in ind) for p in models])
    assert ordinary==inverse==((28 if i==0 else 32),3)
    surviving=star_check({tuple(p[j]/p[i] for j in ind) for p in models})
    assert surviving==(2320 if i==0 else 1056)
    print(f"Index {i}, triangle size {ordinary[0]}, both line maxima 3.")
    print(f"Star size 32, {surviving} eligible triples, no fourth point.")

# Taylor-map rank at small orders, using the Laurent monomial basis.
def powers(r):
    return [t for t in product(range(-r,r+1),repeat=3) if sum(map(abs,t))<=r]
def binomial(n,k):
    return comb(n,k) if n>=0 else (-1)**k*comb(k-1-n,k)
def term(e,j,t):
    v=1
    for a,b,x in zip(e,j,t):
        v = v * binomial(a,b) * pow(x,a-b,5) % 5
    return v
def matrix_rank(rows):
    pivots={}
    for row in rows:
        while any(row):
            k=next(i for i,v in enumerate(row) if v)
            if k not in pivots:
                pivots[k]=[x*pow(row[k],-1,5)%5 for x in row]
                break
            row=[(x-row[k]*y)%5 for x,y in zip(row,pivots[k])]
    return len(pivots)
for m in range(1,6):
    cols=powers(m+2)
    coeffs=[j for j in product(range(m),repeat=3) if sum(j)<m]
    rows=([term(e,j,t) for e in cols] for t in squares for j in coeffs)
    rank=matrix_rank(rows)
    assert rank == 8*comb(m+2,3)
    print(f"Order {m}, degree {m+2}, rank {rank} of {len(cols)} columns.")
print("The proof of full row rank for every order is in Paper 15.")
