"""Verify concrete Pegg-bound certificates for all 3 <= n <= 3000.

Format: n provenance x y width height x y width height ...
Coordinates start at the top left, though reversing the y-axis works too.
'local' is a new search. 'known' is a coordinate conversion from PhoenixSmaug's
records/solutions.json and 'oeis' is from data/import/oeis_solutions.txt.
'houston' is from HoustonWeHaveABug's mondrian_achievements.txt (side 97).
See data/README.md for the source revisions. Python 3, no dependencies.
"""

from pathlib import Path
import gzip
from collections import Counter
from fractions import Fraction as F
from check import check

if not __debug__:
    raise SystemExit("Run without -O")


def log_upper(n):
    # log x = 2 sum z^(2i+1)/(2i+1) for z = (x-1)/(x+1).
    # Reduce n to [1,2) and bound the tail by a geometric sum.
    def series(z):
        return sum(
            2 * z ** (2 * i + 1) / (2 * i + 1) for i in range(10)
        ) + 2 * z**21 / (21 * (1 - z * z))

    k = n.bit_length() - 1
    return k * series(F(1, 3)) + series(F(n - 2**k, n + 2**k))


exceptions = {*range(3, 68), 71, 76, 87, 100, 112}
cnt = Counter()
total = 0
with gzip.open((Path(__file__).resolve().parent / "data" / "peg3000.txt.gz"), "rt") as f:
    for n in range(3, 3001):
        side, source, *data = next(f).split()
        assert int(side) == n and len(data) % 4 == 0
        boxes = [tuple(map(int, data[i : i + 4])) for i in range(0, len(data), 4)]
        d = check(n, boxes)
        if n in (10, 13):
            assert d == 8
        elif n in exceptions:
            assert (10 * d - 29) * log_upper(n) < 10 * n
        else:
            assert d * log_upper(n) < n, n
        cnt[source] += 1
        total += len(boxes)
    assert not f.read().strip()
print("Pegg bound verified for all 2998 sides from 3 to 3000 inclusive.")
print("Checked", total, "tiles.", dict(cnt))
