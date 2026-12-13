#!/bin/bash
set -euo pipefail
count=6
mkdir -p stage
jobs=()
for ((j=0;j<count;j++));do
  (
  ./batch "$j" "$count" 60000 candidates.bin >stage/remaining-$j.tmp 2>stage/count-$j
  mv stage/remaining-$j.tmp stage/remaining-$j
  ) &
  jobs+=($!)
done
for w in "${jobs[@]}";do wait "$w";done
wc -l stage/remaining-? > stage/summary
