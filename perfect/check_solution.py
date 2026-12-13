"""Independent verification with exact integers. Python 3.10+, standard library."""
from pathlib import Path
from itertools import combinations, pairwise
from csv import DictReader
import re

HERE = Path(__file__).resolve().parent
N = 1_366_041_600
K = 42
A = 44_430_229_831_680_000

def read_tiles():
    with (HERE / "solution.csv").open() as inp:
        data = list(DictReader(inp))
    assert [int(r["id"]) for r in data] == list(range(1, K+1))
    return [tuple(int(r[c]) for c in ("x", "y", "width", "height")) for r in data]

def check(tiles):
    assert len(tiles) == K
    assert all(0 < w and 0 < h and 0 <= x <= N-w and 0 <= y <= N-h
               for x,y,w,h in tiles)
    assert len({tuple(sorted((w,h))) for x,y,w,h in tiles}) == K
    assert len({d for x,y,w,h in tiles for d in (w,h)}) == 2*K
    areas = [w*h for x,y,w,h in tiles]
    assert min(areas) == max(areas) == A and sum(areas) == N*N
    for (x,y,w,h),(u,v,a,b) in combinations(tiles,2):
        assert x+w <= u or u+a <= x or y+h <= v or v+b <= y
    print(f"{K} tiles, {K*(K-1)//2} disjoint pairs, {K*2} different side lengths.")
    for axis, label in enumerate(["vertical", "horizontal"]):
        edges = sorted({z for t in tiles for z in (t[axis], t[axis]+t[2+axis])})
        assert edges[0] == 0 and edges[-1] == N
        for a,b in pairwise(edges):
            spans = sorted((t[1-axis],t[1-axis]+t[3-axis]) for t in tiles
                           if t[axis] <= a and b <= t[axis]+t[2+axis])
            pos = 0
            for start,stop in spans:
                assert start == pos and start < stop
                pos = stop
            assert pos == N
        print(f"All {len(edges)-1} {label} strips are covered exactly once.")
    print(f"{K} × {A:,} = {N*N:,} = {N:,}². Score {max(areas)-min(areas)}.")

if __name__ == "__main__":
    if not __debug__:
        raise RuntimeError("Run with assertions enabled")
    tiles = read_tiles()
    source = (HERE / "lean/Witness.lean").read_text()
    block = source.split("def data : List Rect := [")[1].split("]")[0]
    assert tiles == [tuple(map(int, g)) for g in
                     re.findall(r"⟨(\d+), (\d+), (\d+), (\d+)⟩", block)]
    print("The CSV matches every Lean coordinate.")
    check(tiles)
