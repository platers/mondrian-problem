#!/bin/bash
# Work inside a scratch copy of small-sides/gap.
set -euo pipefail
pt=${1:-../../search/plantri}
cc=(g++ -O3 -std=c++17 -march=native -I../blocks -I../5040/split)
for p in 7 11 13;do
 python3 -B ../blocks/graphs.py "$p" "$pt" >"g$p" 2>"types-$p"
done
casegroup(){
 local n=$1 k=$2 p=$3 name=$4
 "${cc[@]}" -DSIDE=$n -DTILES=$k -DPRIME=$p ../blocks/block.cpp -o block
 ./block <"g$p" >"m$name" 2>"trace-$name"
}
casegroup 5460 26 13 26
casegroup 5460 28 13 28
casegroup 5460 39 13 39
casegroup 5544 33 11 5544
casegroup 5880 28 7 5880-28-7
casegroup 5940 27 11 5940-27-11
casegroup 5940 33 11 5940-33-11
python3 -B forced.py >fr 2>forced-record
diff -u shapes.txt forced-record
bash run-cases.sh
