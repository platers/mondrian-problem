#!/bin/bash
# Continue from wide-run.sh with g3,g5,g6,g9,g10,g12 already present.
set -euo pipefail
pt=${1:-../../search/plantri}
cc=(g++ -O3 -std=c++17 -march=native)
for j in 7 14;do
 python3 -B ../blocks/graphs.py "$j" "$pt" >"g$j" 2>"types-$j"
done
for k in 30 35;do
 for p in 3 5 7;do
   "${cc[@]}" -DSIDE=6300 -DTILES="$k" -DPRIME="$p" ../blocks/collapsed.cpp -o graph
   case $p in
    3) sizes=(3 6 9 12) ;;
    5) sizes=(5 10) ;;
    7) sizes=(7 14) ;;
   esac
   for j in "${sizes[@]}";do
     ./graph <"g$j" >"q6300-$k-$j" 2>"graph-$k-$j"
   done
 done
done
"${cc[@]}" flex.cpp -o flex
./flex 6300 30 0 1 >replay-30 2>check-30
for i in 0 1 2;do
 ./flex 6300 35 "$i" 3 >"replay-35-$i" 2>"check-35-$i"
done
"${cc[@]}" outside.cpp -o outside
./outside 6480 27 >replay-27 2>check-27
cat replay-30 replay-35-0 replay-35-1 replay-35-2 replay-27 >replay-next
diff -u through6719.txt replay-next
