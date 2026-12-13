#!/bin/bash
set -euo pipefail
mkdir -p ten-sweep
python3 -B audit-ten.py > ten-ledger
diff -u ten-expected.txt ten-ledger
for i in $(seq 0 30);do cat "ten/list-$i";done >ten-sweep/candidates
jobs=()
for j in 0 1 2;do
 (
    nice -n 15 ./quickmod 3000000 "$j" 3 <ten-sweep/candidates >"ten-sweep/left-$j.tmp" 2>"ten-sweep/log-$j"
    mv "ten-sweep/left-$j.tmp" "ten-sweep/left-$j"
 ) &
 jobs+=($!)
done
for job in "${jobs[@]}";do wait "$job";done
wc -l ten-sweep/left-? >ten-sweep/summary
cat ten-sweep/summary
