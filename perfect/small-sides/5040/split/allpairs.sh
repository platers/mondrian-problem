#!/bin/bash
set -eu
for p in 0 1 2 3 4;do
 bash fifteen-split.sh "$p" >"status-$p" &
 jobs[$p]=$!
done
for z in "${jobs[@]}";do wait "$z";done
