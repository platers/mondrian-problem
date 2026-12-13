"""Exclude spreads 1 through 280 for the four specified 142-tile arms.
The reductions to the finite tests here are proved in Two areas on a prime square.
"""

from math import isqrt

if not __debug__:
    raise SystemExit("Run without -O")
M = 4096812488065024
H = 143222214792580171875
q = 142
A = M * H // q
primes = [3, 5, 7, 11, 13, 17, 19, 23, 29, 37, 41, 43, 47, 113]
assert all(A % p == 0 for p in primes)
candidates = [
    d
    for d in range(-280, 281)
    if d and all(d % p in {x * x % p for x in range(p)} for p in primes)
]
assert candidates == [t * t for t in range(1, 17)]
assert all((M * H) % t == 0 for t in range(1, 17))
assert M % 2**20 == H % 3**9 == 0
D = 569
e, f = 2894863832, 121359005
assert e * e - D * f * f == -1
unit = (e * e + D * f * f, 2 * e * f)
# The reducing unit e+f*sqrt(D) is smaller than 6e9.
assert e + 24 * f < 6 * 10**9
assert 568 * 6 * 10**9 < D * 80000**2
seeds = []
for y in range(1, 80001):
    for d in (-568, 568):
        m = D * y * y + d
        r = isqrt(m)
        if r * r == m:
            seeds.append((r, y, d))
assert seeds == [(1, 1, -568), (159319, 6679, -568)]
a, b = unit
for x, y, _ in seeds:
    for sign in (-1, 1):
        X, Y = sign * x % 768, y % 768
        start = (X, Y)
        for _ in range(16):
            assert (X + Y) % 256 != 0 or (X - Y) % 3 != 0
            X, Y = (a * X + D * b * Y) % 768, (a * Y + b * X) % 768
        assert (X, Y) == start
print("Four specified arms: all 560 signed nonzero defects through 280 excluded.")
print("16 squares, 2 reduced Pell pairs, 4 signed starting points, 16 steps each.")
