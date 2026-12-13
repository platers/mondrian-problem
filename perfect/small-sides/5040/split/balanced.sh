#!/bin/bash
# After the mask lists and extended graph lists exist.
set -euo pipefail
for src in omit p5zero front checkzero checkmulti bloom multi;do
 g++ -O3 -std=c++17 -march=native -I.. -I../../blocks "$src.cpp" -o "$src"
done
./omit >bothlist 2>counts1
diff both.txt counts1
./p5zero <bothlist >z5list 2>counts2
test "$(wc -l <z5list)" -eq 4367575
./front 1 0 1 <z5list >z5todo 2>counts3
test "$(wc -l <z5todo)" -eq 115182
./checkzero <bothlist
./checkmulti
./bloom
bash zero-run.sh
