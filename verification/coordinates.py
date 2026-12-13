"""Check Pegg witnesses on all sides from 3001 through 13499, Python 3.
No optimization flags. Only exact arithmetic enters the verdict.
"""

from pathlib import Path
from fractions import Fraction as F
from bisect import bisect_left
import gzip

if not __debug__:
    raise SystemExit("Run without -O")


def series(z):
    # Upper bound on 2 atanh(z). Sum ten terms, majorize the rest geometrically.
    return sum(2 * z**j / j for j in range(1, 21, 2)) + 2 * z**21 / (21 * (1 - z * z))


log2 = series(F(1, 3))


def log_upper(n):
    k = n.bit_length() - 1
    return k * log2 + series(F(n - 2**k, n + 2**k))


def check(n, values):
    assert values[0] == n and (len(values) - 1) % 4 == 0
    count = (len(values) - 1) // 4
    assert count >= 2
    events = []
    shapes = set()
    areas = []
    for i in range(1, len(values), 4):
        x, y, w, h = values[i : i + 4]
        assert 0 <= x < x + w <= n and 0 <= y < y + h <= n
        shapes.add((min(w, h), max(w, h)))
        areas.append(w * h)
        events.append((x, 1, y, y + h))
        events.append((x + w, 0, y, y + h))
    assert len(shapes) == count and sum(areas) == n * n
    # All active half-open y-intervals are disjoint in each vertical slab.
    active = []
    for x, start, y, z in sorted(events):
        j = bisect_left(active, (y, z))
        if start:
            assert not j or active[j - 1][1] <= y
            assert j == len(active) or z <= active[j][0]
            active.insert(j, (y, z))
        else:
            assert active.pop(j) == (y, z)
    assert not active
    D = max(areas) - min(areas)
    assert D * log_upper(n) < n
    return count


if __name__ == "__main__":
    total = 0
    with gzip.open((Path(__file__).resolve().parent / "data" / "coordinates.txt.gz"), "rt") as f:
        for n in range(3001, 13500):
            total += check(n, list(map(int, next(f).split())))
        assert not f.read().strip()
    print(
        f"Verified all 10,499 sides from 3,001 through 13,499. Checked {total:,} tiles."
    )
