#!/bin/bash
set -euo pipefail
mkdir -p ten
for i in $(seq 0 30);do
 if [ -f "ten/done-$i" ];then continue;fi
 ./groups30 10 "$i" 31 <bothlist 2>"ten/groups-$i" | ./front 1 0 1 2>"ten/front-$i" | ./screen >"ten/list-$i.partial" 2>"ten/screen-$i"
 test "$(tail -1 "ten/groups-$i"|cut -d' ' -f10)" = "$(tail -1 "ten/front-$i" | cut -d' ' -f1)"
 test "$(tail -1 "ten/front-$i"|cut -d' ' -f5)" = "$(head -1 "ten/screen-$i" | cut -d' ' -f2)"
 mv "ten/list-$i.partial" "ten/list-$i"
 wc -l <"ten/list-$i" >"ten/done-$i"
 echo "$i" "$(cat "ten/done-$i")"
done
