"""Regenerate plantri streams through 24 tiles and compare the search inputs.

Usage: python3 inputs.py /path/to/plantri
This checks the input enumeration only. It does not run the arithmetic filters.
"""
from hashlib import sha256
from pathlib import Path
import re
import subprocess
import sys

HERE = Path(__file__).resolve().parent


def expected(edges):
    k = edges - 1
    if k < 20:
        log = (HERE.parent / "layouts/counts.txt").read_text()
        row = log.split(f"Edges {edges}\n")[1].splitlines()[0]
        digest = None
    elif k < 23:
        log = (HERE / "records.txt").read_text()
        digest = re.search(rf"([0-9a-f]{{64}})  graph{k}-\d+/graphs", log)[1]
        group = log[log.index(f"graph{k}-"):]
        row = next(line for line in group.splitlines() if line.startswith("graphs "))
    else:
        log = (HERE / f"run{k}.txt").read_text()
        digest = re.search(r"([0-9a-f]{64})  -\n", log)[1]
        row = next(line for line in log.splitlines() if line.startswith("graphs "))
    return int(row.split()[1]), int(row.split()[3]), digest


def check(plantri, edges):
    # Euler's bound gives e <= 3v - 6. Use the smaller of a graph and its dual.
    count = 0
    stream = sha256()
    for v in range((edges + 8) // 3, (edges + 2) // 2 + 1):
        cmd = [plantri, "-pa", f"-e{edges}", str(v)]
        with subprocess.Popen(cmd, stdout=subprocess.PIPE) as gen:
            while chunk := gen.stdout.read(1024 * 1024):
                count += chunk.count(b"\n")
                stream.update(chunk)
            if gen.wait():
                raise SystemExit(f"plantri failed for {edges} edges and {v} vertices")
    graphs, roots, digest = expected(edges)
    if (count, count * edges) != (graphs, roots):
        raise SystemExit(f"{edges} edges: got {count} graphs, expected {graphs} and {roots} roots")
    if digest and stream.hexdigest() != digest:
        raise SystemExit(f"{edges} edges: SHA-256 mismatch ({stream.hexdigest()})")
    print(f"{edges-1} tiles, {count:,} graphs, {roots:,} boundary choices" +
          (", SHA-256 matches" if digest else ""), flush=True)
    return count, roots


if __name__ == "__main__":
    if len(sys.argv) != 2:
        raise SystemExit(__doc__)
    totals = [check(sys.argv[1], e) for e in range(6, 26)]
    print(f"Matched {sum(g for g, _ in totals):,} graphs and {sum(r for _, r in totals):,} boundary choices.")
