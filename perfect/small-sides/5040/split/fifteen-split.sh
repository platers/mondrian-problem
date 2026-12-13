#!/bin/bash
set -euo pipefail
mkdir -p fifteens
part=$1
for ((i=part;i<31;i+=5));do
 d=fifteens
 if [[ -f "$d/done-$i" ]];then continue;fi
 ./fifteengroups 15 "$i" 31 <bothlist 2>"$d/groups-$i" | ./skip 1 0 1 2>"$d/front-$i" | ./screen >"$d/list-$i.partial" 2>"$d/screen-$i"
 test "$(tail -1 "$d/groups-$i"|cut -d' ' -f10)" = "$(tail -1 "$d/front-$i" | cut -d' ' -f1)"
 test "$(tail -1 "$d/front-$i"|cut -d' ' -f5)" = "$(head -1 "$d/screen-$i" | cut -d' ' -f2)"
 mv "$d/list-$i.partial" "$d/list-$i"
 wc -l <"$d/list-$i" >"$d/done-$i"
 echo "$i" "$(cat "$d/done-$i")"
done
