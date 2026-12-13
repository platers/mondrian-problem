"""Independent check, side 5,040 with 42 pieces, 30 sides avoiding 5
all in the same direction. Only the Python standard library is needed."""
from collections import Counter, defaultdict
from functools import lru_cache
from itertools import product

N, A, K = 5040, 604800, 42
assert N*N == K*A
shapes = [(x,A//x) for x in range(120,778) if A%x == 0]
assert 119*N < A and 777**2 < A < 778**2
fixed = [x if x%5==0 else y for x,y in shapes if x%5 or y%5]
free = [(x,y) for x,y in shapes if x%5==y%5==0]
assert len(fixed)==31 and len(free)==19

# Number used, then numbers of selected widths divisible by each
# prime power. Keep full counts here. Reduce only at the join.
powers = [2,4,8,16,32,64,128,3,9,27,7]
moduli = [100]+[2]*7+[3]*3+[7]
assert all(K%p==0 for p in moduli[1:])
def signature(W):
    return [len(W)]+[sum(x%d==0 for x in W) for d in powers]

def orientations(group):
    for choice in product(*[(0,x,y) for x,y in group]):
        yield tuple(x for x in choice if x)

def candidates():
    index = defaultdict(list)
    for U in orientations(free[:11]):
        key = tuple(a%p for a,p in zip(signature(U),moduli))
        index[key].append(U)
    for V in orientations(free[11:]):
        for i in range(31):
            W = V+tuple(fixed[:i]+fixed[i+1:])
            key = tuple((K-a)%p for a,p in zip(signature(W),moduli))
            for U in index.get(key,()):
                yield U+W

def subsets(L):
    b = 1
    for x in L:
        b |= b<<x
    return b

# To make alternate rows carry equal area, the widths of odd-height
# pieces must split into two groups of the same sum.
def halves(X,Y):
    T = [x for x,y in zip(X,Y) if y%2]
    return sum(T)%2==0 and subsets(T) >> (sum(T)//2) & 1

# Every tile appears in some full straight section of the square.
def lines(X):
    for x in sorted(X,reverse=True):
        if not subsets(w for w in X if w!=x) >> (N-x) & 1:
            return False
    return True

# A tile starting in residue r adds its width at r, subtracts it
# at r + height. Each residue must have zero total change.
@lru_cache(None)
def balanced(m, pairs):
    assert N%m==0
    if not pairs:
        return True
    def sums(group, pin):
        choices = [range(m)]*len(group)
        if pin:
            choices[0] = [0]
        for starts in product(*choices):
            total = [0]*m
            for r,(w,h) in zip(starts,group):
                total[r] += w
                total[(r+h)%m] -= w
            yield tuple(total)
    cut = (len(pairs)+1)//2
    left = set(sums(pairs[:cut], True))
    return any(tuple(-v for v in s) in left for s in sums(pairs[cut:], False))

counts = defaultdict(Counter)
for X in candidates():
    assert len(X)==len(set(X))==42
    Y = tuple(A//x for x in X)
    b = counts[sum(x%7!=0 for x in X)]
    b['sets'] += 1
    if not halves(X,Y) or not halves(Y,X):
        continue
    b['halves'] += 1
    if not lines(X) or not lines(Y):
        continue
    b['lines'] += 1
    for m in (3,4,8):
        pairs = tuple(sorted((x,y%m) for x,y in zip(X,Y) if y%m))
        if not balanced(m,pairs):
            break
        b[m] += 1

print('Widths avoiding 7, assignments, halves, lines, period 3, period 4, period 8')
for u,b in sorted(counts.items()):
    print(u,*(b[x] for x in ('sets','halves','lines',3,4,8)))
assert sum(b['sets'] for b in counts.values())==123931
assert sum(b[8] for b in counts.values())==0
