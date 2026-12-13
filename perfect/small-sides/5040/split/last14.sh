#!/bin/bash
# Requires finalpass.sh, bloom14 and the mods executable.
set -euo pipefail
mkdir -p last14
jobs=()
for j in 0 1 2 3 4 5;do
 (
   while [[ ! -f "finalpass/done-$j" ]];do sleep 5;done
   test "$(cat "finalpass/done-$j")" = "$(wc -l <"finalpass/out-$j")"
   ./mods 1000000000 0 1 <"finalpass/out-$j" >"last14/out-$j.tmp" 2>"last14/log-$j"
   mv "last14/out-$j.tmp" "last14/out-$j"
 ) &
 jobs+=($!)
done
for z in "${jobs[@]}";do wait "$z";done
wc -l last14/out-? >last14/summary
cat last14/summary
