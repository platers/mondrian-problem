#!/bin/bash
set -euo pipefail
size=$1
n=$2
start=$3
end=$4
d="small-$size"
mkdir -p "$d"
jobs=()
for ((j=0;j<n;j++));do
 (
   for ((i=start+j;i<end;i+=n));do
     test -f "$d/done-$i" && continue
     ./quarter "$size" "$i" 171 <bothlist 2>"$d/groups-$i" | ./vec 1 0 1 2>"$d/front-$i" | ./screen >"$d/list-$i.tmp" 2>"$d/screen-$i"
     test "$(tail -1 "$d/groups-$i"|cut -d' ' -f10)" = "$(tail -1 "$d/front-$i"|cut -d' ' -f1)"
     test "$(tail -1 "$d/front-$i"|cut -d' ' -f5)" = "$(head -1 "$d/screen-$i" | cut -d' ' -f2)"
     mv "$d/list-$i.tmp" "$d/list-$i"
     wc -l <"$d/list-$i" >"$d/done-$i"
     echo "$i" "$(cat "$d/done-$i")"
   done
 )&
 jobs+=($!)
done
for job in "${jobs[@]}";do wait "$job";done
