#!/bin/bash
set -euo pipefail
size=$1
n=$2
start=$3
end=$4
src="small-$size"
d="walk-$size"
mkdir -p "$d"
jobs=()
for ((j=0;j<n;j++));do
 (
    for ((i=start+j;i<end;i+=n));do
      test -f "$d/done-$i" && continue
      while [[ ! -f "$src/done-$i" ]];do sleep 5;done
      test "$(wc -l <"$src/list-$i")" = "$(cat "$src/done-$i")"
      solver=./fast
      if [[ $size == 5 ]]; then
        case "$i" in
          137|139|149|151|160|161|163|164|170) solver=./cache;;
        esac
      elif [[ $size == 10 ]]; then
        solver=./cuttag
      fi
      "$solver" 250000 0 1 <"$src/list-$i" >"$d/after-$i.tmp" 2>"$d/log-$i"
      test "$(tail -1 "$d/log-$i"|cut -d' ' -f1)" = "$(cat "$src/done-$i")"
      mv "$d/after-$i.tmp" "$d/after-$i"
      REVERSE=1 "$solver" 250000 0 1 <"$d/after-$i" >"$d/out-$i.tmp" 2>"$d/alt-$i"
      test "$(tail -1 "$d/alt-$i"|cut -d' ' -f1)" = "$(wc -l <"$d/after-$i"|tr -d ' ')"
      mv "$d/out-$i.tmp" "$d/out-$i"
      wc -l <"$d/out-$i" >"$d/done-$i"
      echo "$i" "$(cat "$src/done-$i")" "$(cat "$d/done-$i")"
    done
 )&
 jobs+=($!)
done
for job in "${jobs[@]}";do wait "$job";done
