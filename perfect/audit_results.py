"""Run the companion audits, including checks of saved search output."""
from pathlib import Path
import subprocess
import sys

HERE = Path(__file__).resolve().parent
CHECKS = (
    "check_solution.py", "construct.py", "catalogue/check.py", "recipe30.py",
    "infinite/infinite.py 8", "search/audit.py", "search/walls/walls.py",
    "search/order26/thirdstrip.py", "small-sides/audit.py",
    "small-sides/flow/audit.py 3960", "small-sides/blocks/audit.py",
    "small-sides/5040/audit.py", "small-sides/5040/split/ledger.py",
    "small-sides/gap.py", "small-sides/range/audit.py", "factors/sieve.py",
    "extensions/join.py", "extensions/cuts.py", "extensions/chains.py",
    "extensions/four.py", "extensions/shape.py", "extensions/spectrum.py",
    "extensions/frames/ledger.py", "extensions/frames/verify.py",
)

if __name__ == "__main__":
    if not __debug__:
        raise SystemExit("Enable assertions.")
    for command in CHECKS:
        print(f"Checking {command}", flush=True)
        subprocess.run([sys.executable, "-B", *command.split()], cwd=HERE, check=True)

    print("Computing the density upper bound from the recorded prefix", flush=True)
    output = subprocess.check_output(
        [sys.executable, "-B", "density/tail.py", "151", "density/prefix.txt"],
        cwd=HERE, text=True)
    assert output == (HERE / "density/results.txt").read_text()
    print(output, end="")
