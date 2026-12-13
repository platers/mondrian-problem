"""Check and print selected upper bounds for A276523 as integer coordinates."""
import gzip
from pathlib import Path

from check import check

bounds = {87: 21, 93: 17, 96: 20, 98: 20, 99: 21, 100: 23}
if not __debug__:
    raise SystemExit("Run with assertions enabled")

with gzip.open(Path(__file__).parent / "data/peg3000.txt.gz", "rt") as rows:
    for row in rows:
        side, source, *values = row.split()
        n = int(side)
        if n in bounds:
            boxes = [tuple(map(int, values[i:i+4])) for i in range(0, len(values), 4)]
            assert source == "local" and check(n, boxes) == bounds[n]
            print(f"Side {n}, spread {bounds.pop(n)}")
            for box in boxes:
                print(*box)
            print()
assert not bounds, f"Missing sides: {sorted(bounds)}"
