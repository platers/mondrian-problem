#!/bin/bash
set -euo pipefail
mkdir -p z5run
jobs=()
for j in 0 1 2;do
 (
 nice -n 14 ./multi 1100000 "$j" 3 <z5todo >"z5run/left-$j.partial" 2>"z5run/run-$j"
 mv "z5run/left-$j.partial" "z5run/left-$j"
 ) &
 jobs+=($!)
done
for z in "${jobs[@]}";do wait "$z";done
wc -l z5run/left-? |tee z5run/summary
