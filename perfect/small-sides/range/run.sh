#!/bin/bash
# Run from an empty scratch directory with a copy of the files in range.
set -euo pipefail
S=$1
sed '/^int main(int argc/,$d' prune.cpp >prune_base.hpp
for f in census prune neutral;do
 "${CXX:-c++}" -std=c++17 -O3 -march=native "$f.cpp" -o "$f"
done
./census >candidates 2>totals
./prune <candidates >fewer 2>>totals
./neutral <fewer >left 2>>totals
python3 -B cross.py "$S" >>totals
python3 -B audit.py --raw >>totals
cat totals
diff -u expected.txt totals
