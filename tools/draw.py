"""Recreate the three figures in the README from their exact integer witnesses."""
import csv
import gzip
import json
from pathlib import Path
import sys

ROOT = Path(__file__).resolve().parents[1]
DATA = ROOT / "verification" / "data"
sys.path.insert(0, str(ROOT / "verification"))
from check import check
from spiral import geometry, spiral


def witnesses():
    with gzip.open(DATA / "peg3000.txt.gz", "rt") as f:
        for line in f:
            n, _, *coords = line.split()
            if n == "10":
                break
    small = list(zip(*[iter(map(int, coords))] * 4))
    assert check(10, small) == 8 and len(small) == 6

    with (DATA / "24.csv").open() as f:
        equal = [tuple(int(row[k]) for k in ("x", "y", "width", "height"))
                 for row in csv.DictReader(f)]
    assert check(4435200, equal) == 0 and len(equal) == 24

    arms, m, h = geometry()
    cert = json.loads((DATA / "spiral1032.json").read_text())
    x, y = cert["uv"]
    u, v = x * m, y * h
    n = u + v
    prime = spiral(arms, u, v)
    assert len(prime) == 569 and n == cert["ecpp"][0][0] and len(str(n)) == 1032
    assert check(n, prime) ** 25 < n and len({w*h for _, _, w, h in prime}) == 2
    return [(10, small), (4435200, equal), (n, prime)]


def draw():
    ink, paper, red, blue, gold = "#152634", "#FFFDF6", "#DF4936", "#2866AB", "#FFC64A"
    out = ['<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 1140 415" role="img">',
           '<title>Three integer Mondrian tilings</title>',
           '<desc>Six tiles on side 10, a perfect 24-piece square, and a prime square with 569 tiles of two areas.</desc>',
           '<rect width="1140" height="415" fill="#F1F0EA"/>']
    captions = [("Side 10", "6 tiles  ·  spread 8"),
                ("Side 4,435,200", "24 tiles  ·  equal areas"),
                ("1,032-digit prime side", "569 tiles  ·  two areas")]
    for j, (n, boxes) in enumerate(witnesses()):
        out.append(f'<g transform="translate({30+380*j} 19)">')
        lw = [4.0, 2.6, 0.86][j]
        for i, (x, y, w, h) in enumerate(boxes):
            if j == 0:
                color = [blue, gold, paper, red, paper, paper][i]
            elif j == 1:
                color = {0: gold, 2: red, 5: blue, 10: gold, 13: red, 19: blue, 23: gold}.get(i, paper)
            else:
                color = red if i == 0 else ["#FFFDF6", "#FFE198", "#FFFDF6", "#9FC8E4"][(i-1)//142]
            # Python converts each ratio only after integer multiplication and division.
            out.append(f'<rect x="{320*x/n:.5f}" y="{320*y/n:.5f}" width="{320*w/n:.5f}" '
                       f'height="{320*h/n:.5f}" fill="{color}" stroke="{ink}" stroke-width="{lw}"/>')
        out.append(f'<rect width="320" height="320" stroke="{ink}" fill="none" stroke-width="4"/>')
        out.append(f'<g text-anchor="middle" fill="{ink}" font-family="Helvetica, Arial, sans-serif">')
        a, b = captions[j]
        out.append(f'<text x="160" y="355" font-size="23" font-weight="bold">{a}</text>')
        out.append(f'<text x="160" y="379" font-size="19">{b}</text></g></g>')
    out.append("</svg>")
    (ROOT / "docs" / "boards.svg").write_text("\n".join(out) + "\n", encoding="utf-8")


if __name__ == "__main__":
    if not __debug__:
        raise SystemExit("Enable assertions.")
    draw()
