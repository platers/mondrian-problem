"""Exact checker for Spread one. Run python3 -B one.py, without -O.
An optional path selects another certificate with the same base pattern.
"""
from fractions import Fraction as F
from math import gcd, lcm
from pathlib import Path
import sys

if not __debug__:
    raise SystemExit("Run without -O")
file = Path(sys.argv[1]) if len(sys.argv) > 1 else (Path(__file__).resolve().parent / "data" / "one.txt")
params, seed, joins, indices = file.read_text().strip().split("\n\n")
q, e, f, J, M, H = map(int, params.split())
K = 4 * q + 1
assert min(q, e, f, J, M, H) > 0 and e*e - K*f*f == 1
assert K > 9 and e > 4 and e**min(J, 1000) > 2*M*H
assert M % q == 0 and gcd(M, H) == 1 and M % 2 == 0 and H % 2

# Integer geometry. This also checks that M and H suffice for positions.
def cover(W, Z, tiles):
    k = len(tiles)
    for i, (x, y, w, h) in enumerate(tiles):
        assert 0 <= x < x+w <= W and 0 <= y < y+h <= Z
        assert k*w*h == W*Z
        for a, b, c, d in tiles[:i]:
            assert x+w <= a or a+c <= x or y+h <= b or b+d <= y

def pairs(s, size):
    a = [int(x) for x in s.replace(",", " ").split()]
    assert len(a) % size == 0
    return [a[i:i+size] for i in range(0, len(a), size)]

base = pairs(seed, 4)
assert len(base) == 24
cover(16128, 6600, base)
patterns = [None, [(F(0), F(0), F(1), F(1))],
            [(F(x,16128), F(y,6600), F(w,16128), F(h,6600))
             for x, y, w, h in base]]

def pattern(i):
    assert 1 <= abs(i) < len(patterns)
    t = patterns[abs(i)]
    return t if i > 0 else [(y,x,h,w) for x,y,w,h in t]

for i, j in pairs(joins, 2):
    a, b = pattern(i), pattern(j)
    r = F(len(a), len(a)+len(b))
    patterns.append([(r*x, y, r*w, h) for x,y,w,h in a] +
                    [(r+(1-r)*x, y, (1-r)*w, h) for x,y,w,h in b])

arms = [pattern(int(i)) for i in indices.split()]
assert len(arms) == 4 and all(len(t) == q for t in arms)
for t in arms:
    scaled = [(M*x, H*y, M*w, H*h) for x,y,w,h in t]
    assert all(z.denominator == 1 for box in scaled for z in box)
    cover(M, H, [tuple(map(int, box)) for box in scaled])
widths = {w for t in arms for x,y,w,h in t}
heights = {h for t in arms for x,y,w,h in t}
assert len(widths) == len(heights) == 4*q
assert lcm(*(x.denominator for x in widths)) == M
assert lcm(*(y.denominator for y in heights)) == H
print(f"{len(patterns)-3} joins, four arms of {q} tiles, {4*q} distinct widths.")
print(f"{4*q*(q-1)//2} pairs checked inside the arms. M = {M}, H = {H}.")

# Work modulo 2MH in the ring Z[sqrt(K)]. All powers are exact residues.
modulus = 2*M*H
def multiply(r, s):
    a, b = r
    c, d = s
    return ((a*c + K*b*d) % modulus, (a*d + b*c) % modulus)

t = (1, 0)
for bit in bin(J)[2:]:
    t = multiply(t, t)
    if bit == '1':
        t = multiply(t, (e,f))
n, X = multiply((-1, 1), t)
assert n % 2 == X % 2 == 1
assert (n+X) % (2*M) == (n-X) % (2*H) == 0
assert (n*n - K*X*X + 4*q) % modulus == 0
print(f"J = {J}. Norm-one unit and both grid congruences verified.")
print(f"Certificate passed for {K} tiles. See the proof for the infinite family.")

# Optional strengthening in the main example. Sieve and test every prime.
if q == 1381 and J == 1707579178666707028062707538591744:
    bound = 1_000_000
    composite = bytearray(bound+1)
    count = 0
    for p in range(2, bound+1):
        if composite[p]:
            continue
        if p*p <= bound:
            for i in range(p*p, bound+1, p):
                composite[i] = 1
        count += 1
        a, b = 1, 0
        for bit in bin(J)[2:]:
            # Use norm one in the doubling step.
            a, b = (2*a*a - 1) % p, (2*a*b) % p
            if bit == "1":
                a, b = (e*a + K*f*b) % p, (f*a + e*b) % p
        assert (K*b-a) % p
    assert count == 78498
    print(f"None of the {count} primes through {bound} divides the first side.")
