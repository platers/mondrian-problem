#!/bin/bash
set -euo pipefail
mkdir -p smallset
count=6
cat still42.txt > smallset/in
jobs=()
for ((i=0;i<count;i++));do
 (
  ./second "$i" "$count" 3000000 <smallset/in >smallset/left-$i.tmp 2>smallset/log-$i
  mv smallset/left-$i.tmp smallset/left-$i
 ) &
 jobs+=($!)
done
for j in "${jobs[@]}";do wait "$j";done
wc -l smallset/left-? > smallset/summary
