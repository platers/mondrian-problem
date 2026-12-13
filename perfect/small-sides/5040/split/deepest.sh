#!/bin/bash
set -euo pipefail
mkdir -p deep
for j in 0 1 2 3 4 5;do
 (
   while [[ ! -f "quickz/left-$j" ]];do sleep 3;done
   test "$(tail -1 quickz/log-$j | cut -d' ' -f1)" = 32870
   nice -n 16 ./mods 100000000 0 1 <"quickz/left-$j" >"deep/left-$j.tmp" 2>"deep/log-$j"
   mv "deep/left-$j.tmp" "deep/left-$j"
 )&
 jobs[$j]=$!
done
for z in "${jobs[@]}";do wait "$z";done
wc -l deep/left-? >deep/summary
cat deep/summary
