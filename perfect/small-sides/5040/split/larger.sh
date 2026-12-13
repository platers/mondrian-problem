#!/bin/bash
set -euo pipefail
pt=${1:-../../../search/plantri}
cc=(g++ -O3 -std=c++17 -march=native -I.. -I../../blocks)
for m in 12 15;do
 python3 -B ../../blocks/graphs.py "$m" "$pt" > "g$m"
done
"${cc[@]}" -DPRIME=3 -DSIDE=5040 -DTILES=42 twelve.cpp -o twelve
"${cc[@]}" -DPRIME=5 -DSIDE=5040 -DTILES=42 fifteen.cpp -o fifteen
./twelve <g12 > d42-3-12 2> count12
./fifteen <g15 > d42-5-15.bin 2> count15
test "$(wc -l <d42-3-12)" -eq 513577
test "$(wc -c <d42-5-15.bin)" -eq 268435456
"${cc[@]}" outside.cpp -o outside
cat stage/remaining-? |./outside >still42.txt 2>updated
diff larger.txt updated
