"""Cross-check the initial candidate list independently, without divisor-count pruning.
Also test the line predicates against valid tilings and small brute-force subset lists.
"""
from itertools import combinations_with_replacement, product
from math import prod
from random import Random
import verify as v

def candidates():
    # Every factor of the minimal side is <=81. Use a fixed prime list.
    primes = (2,3,5,7,11,13,17,19,23,29,31,37,41,43,47,53,59,61,67,71,73,79)
    assert primes==tuple(x for x in range(2,82) if all(x%a for a in range(2,x)))
    for factors in combinations_with_replacement((1,)+primes,5):
        n=prod(factors)
        if n==1:
            continue
        P=set(factors)-{1}
        D={1}
        for p in factors:
            D |= {x*p for x in D}
            D |= {x*p for x in D}
        # Independent checks of the same necessary conditions.
        if any(sum(d%p!=0 for d in D)<p for p in P):
            continue
        for k in D:
            if k<max(P) or k>(len(D)+1)//2:
                continue
            A=n*n//k
            choices={(d,A//d) for d in D if d<=n and A%d==0 and d<=A//d<=n}
            if len(choices)<k:
                continue
            for p in P:
                if A%p:
                    continue
                clean=sum(x%p==0 and y%p==0 for x,y in choices)
                if not any(k-rare<=clean and rare<=len(choices)-clean
                           for rare in range(p,k+1,p)):
                    break
            else:
                yield n,k,frozenset(choices)

def test():
    rng=Random(314159)
    for _ in range(100):
        n=rng.randrange(2,20)
        L=[rng.randrange(1,n+1) for _ in range(rng.randrange(1,12))]
        assert set(v.patterns(L,n))=={s for s in range(1<<len(L))
            if sum(a for i,a in enumerate(L) if s>>i&1)==n}
        T=[(n,n)]
        for _ in range(9):
            i=rng.randrange(len(T))
            a,b=T.pop(i)
            if rng.randrange(2) and a>1:
                x=rng.randrange(1,a); T.extend([(x,b),(a-x,b)])
            elif b>1:
                y=rng.randrange(1,b); T.extend([(a,y),(a,b-y)])
            else:
                T.append((a,b))
        assert v.basic_lines(T,n) and v.consistent(T,n)
    # A pinwheel with no initial full-length cut
    windmill=[(7,3),(3,7),(7,3),(3,7),(4,4)]
    assert v.consistent(windmill,10)
    print("Passed 100 subset checks, 100 random tilings and one pinwheel.")
    S={(n,k,frozenset(T)) for r in range(1,6) for n,k,A,P,E,T in v.candidates(r)}
    V=set(candidates())
    assert S==V, (S-V,V-S)
    print("Independent candidate list matches all",len(S),"pairs and their shape pools.")


def line_sets(values,n):
    # Compute patterns using a left/right join instead of prefix bitsets.
    def part(lo,hi):
        d=[(0,0)]
        for i in range(lo,hi):
            d.extend([(s+values[i],m|(1<<i)) for s,m in d if s+values[i]<=n])
        return d
    k=len(values)//2
    right={}
    for a,b in part(k,len(values)):
        right.setdefault(a,[]).append(b)
    return [x|y for a,x in part(0,k) for y in right.get(n-a,())]

def check_lines(T,n):
    X,Y=[line_sets(a,n) for a in zip(*T)]
    u=(1<<len(T))-1
    for L in [X,Y]:
        seen=0
        for x in L:
            seen|=x
        if seen!=u:
            return False
    # Simultaneously remove unsupported rows and columns.
    while X and Y:
        ax=[0]*len(X)
        ay=[0]*len(Y)
        for i,x in enumerate(X):
            for j,y in enumerate(Y):
                z=x&y
                if z and not (z&(z-1)):
                    ax[i]|=y
                    ay[j]|=x
        xx=[x for x,a in zip(X,ax) if a==u]
        yy=[y for y,a in zip(Y,ay) if a==u]
        assert len(xx)+len(yy)<len(X)+len(Y), "Reached a nonempty fixed point"
        X,Y=xx,yy
    return True

def rerun():
    total=0
    ok=0
    for r in range(1,6):
        for n,k,A,P,E,T in v.candidates(r):
            # Permute the join to expose implementation errors at the split.
            U=sorted(T)[::2]+sorted(T)[1::2]
            for m in v.oriented_sets(n,k,A,P,E,U):
                total+=1
                ok+=int(check_lines(m,n))
    print("Second line check.",total,"oriented sets,",ok,"requiring pruning, no survivors.")
    assert (total,ok)==(7501,1203)
if __name__=='__main__':
    test()
    rerun()
