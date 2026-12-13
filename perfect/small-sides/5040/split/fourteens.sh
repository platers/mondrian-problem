#!/bin/bash
set -euo pipefail
# From this folder, in a fresh scratch copy
pt=${1:-../../../search/plantri}
cc=(g++ -march=native -std=c++17 -O3 -I.. -I../../blocks)
printf '3 bc,ac,ab\n' >g3
for spec in 3-3 3-6 3-9 5-5 5-10 7-7 7-14;do
 p=${spec%-*}
 m=${spec#*-}
 if (( m!=3 ));then python3 -B ../../blocks/graphs.py "$m" "$pt" > "g$m";fi
 tool=../../blocks/block
 if (( m>7 ));then tool=../../blocks/collapsed;fi
 if (( m==9 ));then tool=../nine;fi
 "${cc[@]}" -DSIDE=5040 -DTILES=42 -DPRIME="$p" "$tool.cpp" -o gen
 ./gen <"g$m" >"sets42-$spec" 2>"generate-$spec"
done
for src in pack batch second;do "${cc[@]}" "$src.cpp" -o "$src";done
./pack 0 1 store >candidates.bin 2>pack.log
test "$(wc -c <candidates.bin)" -eq 136541872
bash hardtest.sh
bash run-small.sh
python3 -B inspect.py
bash larger.sh "$pt"
bash smallset.sh
