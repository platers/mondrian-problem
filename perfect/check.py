"""Compare the 24-piece construction, coordinates and drawings. Standard library only."""
import csv
import json
from fractions import Fraction
from itertools import combinations
from math import lcm
from pathlib import Path
from xml.etree import ElementTree

if not __debug__:
    raise SystemExit("Run without -O or PYTHONOPTIMIZE to enable the proof checks.")

import three
import third

HERE = Path(__file__).resolve().parent
N = 4_435_200
A = 819_624_960_000


def read_board():
    with (HERE / "solution24.csv").open() as f:
        rows = list(csv.reader(f))
    assert rows[0] == ["id", "x", "y", "width", "height"]
    assert len(rows) == 25
    tiles = []
    for i, row in enumerate(rows[1:], 1):
        number, x, y, w, h = map(int, row)
        assert number == i
        assert 0 <= x < x+w <= N and 0 <= y < y+h <= N
        assert w*h == A
        tiles.append((x, y, w, h))
    for (x, y, w, h), (u, v, a, b) in combinations(tiles, 2):
        assert x+w <= u or u+a <= x or y+h <= v or v+b <= y
    # Disjoint interiors and full area prove coverage. Distinct lengths
    # rule out congruence in either orientation.
    assert len(tiles)*A == N*N
    lengths = [z for tile in tiles for z in tile[2:]]
    assert len(set(lengths)) == 48
    assert lcm(*(Fraction(z, N).denominator for z in lengths)) == N
    return tiles


def stretch(boxes, width, height):
    return {(x*N/width, y*N/height, (X-x)*N/width, (Y-y)*N/height)
            for x, X, y, Y in boxes}


def drawing_data(file, name):
    # Both offline viewers embed their coordinates in literal JSON arrays.
    source = (HERE / file).read_text().split(f"const {name}=", 1)[1]
    return json.JSONDecoder().raw_decode(source)[0]


def check_drawings(tiles):
    steps = drawing_data("Build.html", "steps")
    assert sorted(s[0] for s in steps) == list(range(1, 25))
    for i, x, y, w, h, width, height, *_ in steps:
        assert (x, y, w, h) == tiles[i-1]
        assert Fraction(width)*N == w and Fraction(height)*N == h
    start = drawing_data("Start.html", "tiles")
    assert sorted(s[-1] for s in start) == list(range(1, 25))
    for x, y, w, h, width, height, _, i in start:
        tile = tiles[i-1]
        assert tuple(round(z*N) for z in (x, y, w, h)) == tile
        assert Fraction(width)*N/3 == tile[2] and Fraction(height)*N/8 == tile[3]
    drawing = ElementTree.parse(HERE / "square24.svg")
    rects = [r for r in drawing.findall(".//{*}rect") if r.get("fill") != "none"]
    assert [t.text.split(" · ")[0] for t in drawing.findall(".//{*}rect/{*}title")] == [f"Tile {i}" for i in range(1, 25)]
    for rect, tile in zip(rects, tiles, strict=True):
        for name, expected in zip(("x", "y", "width", "height"), tile):
            assert round(Fraction(rect.attrib[name])*N/1440) == expected


if __name__ == "__main__":
    board = read_board()
    assert stretch(three.tiles, 3, 8) == set(board) == stretch(third.pieces.values(), 1, 1)
    print(f"Side {N:,}. 24 tiles of area {A:,}. All 276 pairs separated, 48 distinct lengths.")
    check_drawings(board)
    print("Both rational constructions, both offline viewers and the SVG agree.")
