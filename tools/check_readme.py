"""Run the published Python example in isolation and compare its entire output."""
import csv
from pathlib import Path
import subprocess
import sys
import tempfile

root = Path(__file__).resolve().parents[1]
readme = (root / "README.md").read_text(encoding="utf-8")
if readme.count("```python\n") != 1:
    raise SystemExit("Expected one Python example in README.md")
code, end, _ = readme.split("```python\n")[1].partition("\n```")
if not end:
    raise SystemExit("Unclosed Python example in README.md")
with tempfile.TemporaryDirectory() as tmp:
    output = subprocess.check_output(
        [sys.executable, "-I", "-S", "-c", code], cwd=tmp, text=True
    )
with (root / "perfect/solution24.csv").open(newline="") as f:
    expected = [" ".join(row[1:]) for row in list(csv.reader(f))[1:]]
if len(expected) != 24 or output.splitlines() != expected:
    raise SystemExit("README output differs from perfect/solution24.csv")
print("All 24 rows printed by the README agree with perfect/solution24.csv.")
