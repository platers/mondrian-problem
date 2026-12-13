#!/bin/bash
set -euo pipefail
pt=${1:-../../search/plantri}
cc=(g++ -O3 -std=c++17 -march=native)
printf '3 bc,ac,ab\n' >g3
for j in 5 6 9 10 12 13;do
 python3 -B ../blocks/graphs.py "$j" "$pt" >"g$j" 2>"types-$j"
done
for p in 3 5;do
 "${cc[@]}" -DSIDE=6120 -DTILES=34 -DPRIME="$p" ../blocks/collapsed.cpp -o graph
 sizes=(5 10)
 if ((p==3));then sizes=(3 6 9 12);fi
 for j in "${sizes[@]}";do
    ./graph <"g$j" >"q6120-34-$j" 2>"make-$j"
 done
done
"${cc[@]}" flex.cpp -o flex
./flex 6120 34 0 1 >replay-61 2>check-61
"${cc[@]}" -DSIDE=6240 -DTILES=26 -DPRIME=13 ../blocks/block.cpp -o graph
./graph <g13 >m6240 2>make-6240
"${cc[@]}" -DSIDE=6240 -DTILES=26 -DPRIME=13 hmore.cpp -o next
./next <m6240 >replay-62 2>check-62
cat replay-61 replay-62 >replay-both
diff -u through6240.txt replay-both
