#!/bin/bash
set -euo pipefail
mkdir -p quickz
jobs=()
for j in 0 1 2 3 4 5;do
 (
   nice -n 16 ./quickmod 5000000 "$j" 6 <residual-z5 >"quickz/left-$j.tmp" 2>"quickz/log-$j"
   mv "quickz/left-$j.tmp" "quickz/left-$j"
 )&
 jobs+=($!)
done
for z in "${jobs[@]}";do wait "$z";done
wc -l quickz/left-? >quickz/summary
cat quickz/summary
