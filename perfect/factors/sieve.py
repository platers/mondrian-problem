"""Generate the complete list for the three factor-count bounds in README.md."""
from functools import lru_cache
from math import prod, isqrt
from pathlib import Path

@lru_cache(None)
def primes(limit):
    return [p for p in range(2, limit+1)
            if all(p % d for d in range(2, isqrt(p)+1))]

def compositions(total, length):
    if length == 1:
        yield (total,)
    else:
        for i in range(1, total-length+2):
            for rest in compositions(total-i, length-1):
                yield (i,) + rest

def bases(total, length):
    for e in compositions(total, length):
        d = prod(2*i+1 for i in e)
        if d < 53:  # fewer than 27 unordered pairs even before dividing by k
            continue
        bound = [(d//(2*i+1)+1)//2 for i in e]
        def extend(P):
            if len(P) == length:
                yield P
            else:
                for p in primes(bound[len(P)]):
                    if p > P[-1]:
                        yield from extend(P + (p,))
        for P in extend((2,)):
            yield prod(p**i for p, i in zip(P, e)), P, e

def divisors(P, e):
    result = [1]
    for p, i in zip(P, e):
        result = [d*p**j for j in range(i+1) for d in result]
    return result

def exponent(x, p):
    i = 0
    while x % p == 0:
        x //= p
        i += 1
    return i

def boards(n, P, e):
    limit = (prod(2*i+1 for i in e)+1)//2
    for k in range(max(27, P[-1]), limit+1):
        if n*n % k:
            continue
        A = n*n//k
        if A % 2:
            continue
        a = [2*i-exponent(k, p) for p, i in zip(P, e)]
        if prod(j+1 for j in a) < 2*k-1:
            continue
        shapes = [x for x in divisors(P, a) if x*x <= A <= n*x]
        if len(shapes) < k:
            continue
        for p, b, j in zip(P, e, a):
            bins = [0]*(j//2+1)
            for x in shapes:
                u = exponent(x, p)
                bins[min(u, j-u)] += 1
            for u, h in enumerate(bins):
                residue = k % p if b in (u, j-u) else 0
                bins[u] = h-(h-residue) % p
            if min(bins) < 0 or sum(bins) < k:
                break
            if j and bins[0] < (4 if p == 2 else p):
                break
        else:
            yield n, k, len(shapes)

def generate():
    for r, stop in [(3, 9), (4, 6), (5, 5)]:
        for total in range(r, stop+1):
            hits = []
            count = 0
            for n, P, e in bases(total, r):
                count += 1
                hits.extend(boards(n, P, e))
            print(f'{r} distinct, {total} total, {count} sides, {len(hits)} cases')
            yield from sorted(hits)

def audit():
    assert __debug__
    cases = list(generate())
    assert cases[-4:] == [(5220,29,32), (6090,29,34), (6510,31,35), (15810,31,31)]
    for n, k, _ in cases[-4:-1]:
        assert k in (29,31) and n < 360*k
    H = [h for h in range(510,15811) if 510**2 % h == 0]
    assert len(H) == 31 and sum(h % 2 for h in H) == 9
    records = []
    for name in ('sweep.txt', 'recheck.txt'):
        data = []
        for line in Path(__file__).with_name(name).read_text().splitlines():
            row = line.split()
            assert row[-1] == 'excluded' and len(row) == 11
            n,k,j,t,sets,nodes,turns,lines,states,calls = map(int, row[:-1])
            assert (j, t) == (0, 1) and 0 <= states <= lines <= turns <= nodes
            assert sets > 0 and max(nodes,calls) <= 50000000000
            A = n*n//k
            shapes = sum(A % x == 0 and A <= n*x for x in range(1, isqrt(A)+1))
            data.append((n,k,shapes,sets,nodes,turns,lines,states,calls))
        assert [r[:3] for r in data] == cases[:-4] and len(data) == 17
        records.append([r[:7] for r in data])
        print(name, 'columns from sets through recursive calls', *map(sum, zip(*(r[3:] for r in data))))
    assert records[0] == records[1]
    print('The two geometry checks agree on the input counts. No open records.')

if __name__ == '__main__':
    audit()
