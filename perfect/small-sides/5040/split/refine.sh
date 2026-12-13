#!/bin/bash
set -euo pipefail
mkdir -p refine
count=6
cat stage/remaining-? > refine/in
jobs=()
for ((i=0;i<count;i++));do
 (
  ./second "$i" "$count" 3000000 <refine/in >refine/left-$i.tmp 2>refine/log-$i
  mv refine/left-$i.tmp refine/left-$i
 ) &
 jobs+=($!)
done
for j in "${jobs[@]}";do wait "$j";done
wc -l refine/left-? > refine/summary
