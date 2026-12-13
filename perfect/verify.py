"""Exact computational obstruction for perfect Mondrian squares with Omega(n) <= 5.
Pure Python 3.10+. Run with python3 verify.py. No SAT or numerical tolerances.
"""
from itertools import combinations_with_replacement, product
from collections import Counter, defaultdict
from math import isqrt, prod

def prime(p):
    return p >= 2 and all(p % i for i in range(2, isqrt(p)+1))

def candidates(r):
    # The smallest counterexample in the family has no common prime scale.
    primes = [p for p in range(2, 3**(r-1)+1) if prime(p)]
    for factors in combinations_with_replacement(primes,r):
        P = tuple(sorted(set(factors)))
        E = tuple(factors.count(p) for p in P)
        if any(prod(2*b+1 for q,b in zip(P,E) if q!=p)<p for p in P):
            continue
        n = prod(factors)
        # k divides n^2. A partial k leaves at most a divisors of the area.
        def counts(i,k,a):
            if 2*k > a+1:
                return
            if i == len(P):
                if k >= P[-1]:
                    yield k
                return
            for b in range(2*E[i]+1):
                yield from counts(i+1,k*P[i]**b,a//(2*E[i]+1)*(2*E[i]+1-b))
        for k in counts(0,1,prod(2*e+1 for e in E)):
            A = n*n//k
            R = A
            divisors = [1]
            for p in P:
                b = 0
                while R%p == 0:
                    b += 1
                    R //= p
                divisors = [v*p**j for v in divisors for j in range(b+1)]
            assert R==1
            T = [(x,A//x) for x in divisors if x*x<=A and A//x<=n]
            if len(T)<k:
                continue
            for p in P:
                # If p|A a shape can have at most one side avoiding p.
                # The selected count of such shapes is a positive multiple of p.
                c = sum(x%p!=0 or y%p!=0 for x,y in T)
                if A%p==0 and (c<p or c%p>len(T)-k):
                    break
            else:
                yield n,k,A,P,E,T

def oriented_sets(n,k,A,P,E,T):
    # If k is prime and occurs exactly once in n, every tile has exactly
    # one side divisible by k. The counting rule forces the same orientation
    # on every tile, after an optional transposition of the whole board.
    forced = prime(k) and n%k==0 and n%(k*k)!=0
    options = []
    for a,b in T:
        options.append(sorted((x,y) for x,y in {(a,b),(b,a)} if not forced or x%k==0))
    # Meet in the middle. Each vector counts sides avoiding p^j by axis.
    rules = [(i,p,p**j) for p,e in zip(P,E) for j in range(1,e+1) for i in (0,1)]
    contrib = {t:tuple(int(t[i]%q!=0) for i,p,q in rules) for pair in options for t in pair}
    def half(pool):
        def rec(i,S,vec):
            if len(S)>k or len(S)+len(T)-i<k:
                return
            if i==len(pool):
                yield S,vec
                return
            yield from rec(i+1,S,vec)
            for t in pool[i]:
                yield from rec(i+1,S+(t,),tuple(x+y for x,y in zip(vec,contrib[t])))
        yield from rec(0,(),(0,)*len(rules))
    def residue(vec,sign):
        return tuple((sign*v)%p for v,(_,p,_) in zip(vec,rules))
    mid = len(options)//2
    table = defaultdict(list)
    for S,v in half(options[:mid]):
        table[len(S),residue(v,1)].append(S)
    for U,u in half(options[mid:]):
        for S in table.get((k-len(U),residue(u,-1)),()):
            tiles = S+U
            if all(any(x%p!=0 or y%p!=0 for x,y in tiles) for p in P):
                yield tiles

def patterns(lengths,n):
    # Enumerate every index subset whose lengths sum to n.
    bits = [1]
    for a in lengths:
        bits.append(bits[-1] | (bits[-1]<<a))
    def visit(i,r,mask):
        if r==0:
            yield mask
            return
        if not ((bits[i]>>r)&1):
            return
        yield from visit(i-1,r,mask)
        if lengths[i-1]<=r:
            yield from visit(i-1,r-lengths[i-1],mask|(1<<(i-1)))
    return list(visit(len(lengths),n,0))

def consistent(T,n):
    # Every actual row and column meet in exactly one tile. For each actual
    # row, compatible columns must collectively cover every tile, and vice versa.
    W,H = zip(*T)
    X,Y = patterns(W,n),patterns(H,n)
    full = (1<<len(T))-1
    def supported(x,others):
        covered = 0
        for y in others:
            if (x&y).bit_count()==1:
                covered |= y
                if covered==full:
                    return True
        return False
    while X and Y:
        xx = [x for x in X if supported(x,Y)]
        yy = [y for y in Y if supported(y,xx)]
        if len(xx)==len(X) and len(yy)==len(Y):
            return True
        X,Y = xx,yy
    return False

def basic_lines(T,n):
    # Each tile belongs to at least one full row and one full column.
    for lengths in zip(*T):
        for i,x in enumerate(lengths):
            b=1
            for j,y in enumerate(lengths):
                if i!=j:
                    b |= b<<y
            if not ((b>>(n-x))&1):
                return False
    return True

def main():
    assert consistent([(2,3),(1,3)],3)
    assert consistent([(1,1)]*4,2)
    assert consistent([(2,3),(1,2),(1,1)],3)
    assert not consistent([(1,3),(2,2),(1,2)],3)
    counts=Counter()
    for r in range(1,6):
        for n,k,A,P,E,T in candidates(r):
            counts["pairs"]+=1
            tested,lines=0,0
            for tiles in oriented_sets(n,k,A,P,E,T):
                tested+=1
                if not basic_lines(tiles,n):
                    continue
                lines+=1
                if consistent(tiles,n):
                    raise RuntimeError(("UNRESOLVED",n,k,tiles))
            counts["oriented"]+=tested
            counts["lines"]+=lines
            print(f"Omega={r} n={n} k={k} oriented={tested} line-feasible={lines} survivors=0",flush=True)
    print("No survivors.",dict(counts))
if __name__=="__main__":
    main()
