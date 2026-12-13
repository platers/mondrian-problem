"""Replay the last seven cases from the second search, without generating graphs."""
from hashlib import sha256
from pathlib import Path
import subprocess
import sys

HERE = Path(__file__).resolve().parent


def cases(name):
    lines = (HERE / name).read_text().splitlines()
    return [line for line in lines if line.startswith("UNRESOLVED ")]


def count(line):
    _, vertices, code, s, t = line.split()
    neighbors = code.split(",")
    assert len(neighbors) == int(vertices)
    assert chr(97 + int(t)) in neighbors[int(s)]
    # One additional edge marks the boundary.
    return sum(map(len, neighbors)) // 2 - 1


def replay(exe, prime, inputs, expected):
    graphs = "".join(" ".join(line.split()[1:3]) + "\n" for line in inputs)
    result = subprocess.run([exe, str(prime)], input=graphs, text=True,
                            stdout=subprocess.PIPE, check=True)
    assert result.stdout.splitlines() == expected


def main():
    if not __debug__:
        raise SystemExit("Enable assertions.")
    for name, record in [("layout23", "run23"), ("layout24", "run24"),
                         ("triple_test", "recheck")]:
        digest = sha256((HERE / f"{name}.cpp").read_bytes()).hexdigest()
        assert digest in (HERE / f"{record}.txt").read_text().split(), name

    retained = cases("recheck.txt")
    assert list(map(count, retained)) == [23]*2 + [24]*5
    assert not cases("run23.txt") and len(cases("run24.txt")) == 1
    if len(sys.argv) > 1:
        build = Path(sys.argv[1]).resolve()
        for k, first, second in [(23, 29, 31), (24, 23, 29)]:
            group = [line for line in retained if count(line) == k]
            replay(build / f"layout{k}", first, group, cases(f"run{k}.txt"))
            replay(build / "triple_test", second, group, group)
        print("Both C++ methods match their recorded outcomes on these seven graphs.")

    lifted = subprocess.check_output(
        [sys.executable, "-B", HERE / "finishcross.py", HERE / "recheck.txt"], text=True)
    assert lifted == (HERE / "lifted.txt").read_text()
    survivors = [line.split(" prime ")[0] for line in lifted.splitlines() if line.endswith(" left 1")]
    assert survivors == ["24 " + " ".join(cases("run24.txt")[0].split()[2:])]
    print("Seven recorded cases lifted exactly. One 24-tile graph remains.")


if __name__ == "__main__":
    main()
