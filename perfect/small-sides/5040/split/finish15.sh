#!/bin/bash
set -euo pipefail
# Start each sweep after its own group of orientations has been fully written.
mkdir -p sweep15
jobs=()
for j in 0 1 2 3 4;do
 (
  for ((i=j;i<31;i+=5));do
    test -f "sweep15/done-$i" && continue
    while [[ ! -f "fifteens/done-$i" ]];do sleep 10;done
    test "$(wc -l <fifteens/list-$i)" = "$(cat fifteens/done-$i)"
    ./mods 3000000 0 1 <"fifteens/list-$i" >"sweep15/out-$i.tmp" 2>"sweep15/log-$i"
    test "$(tail -1 "sweep15/log-$i"|cut -d' ' -f1)" = "$(cat fifteens/done-$i)"
    mv "sweep15/out-$i.tmp" "sweep15/out-$i"
    wc -l <"sweep15/out-$i" >"sweep15/done-$i"
  done
 )&
 jobs+=($!)
done
for job in "${jobs[@]}";do wait "$job";done
wc -l sweep15/out-*
