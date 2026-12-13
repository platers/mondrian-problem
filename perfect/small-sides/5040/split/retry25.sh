#!/bin/bash
# Replay any case that survived both sweep directions. Keep every disagreement.
set -euo pipefail
size=$1
d="walk-$size"
e="retry-$size"
mkdir -p "$e"
for ((i=0;i<171;i++));do
  test -f "$e/done-$i" && continue
  while [[ ! -f "$d/done-$i" ]];do sleep 15;done
  test "$(wc -l <"$d/out-$i")" = "$(cat "$d/done-$i")"
  ./mods 20000000 0 1 <"$d/out-$i" >"$e/left-$i.tmp" 2>"$e/log-$i"
  test "$(tail -1 "$e/log-$i"|cut -d' ' -f1)" = "$(wc -l <"$d/out-$i"|tr -d ' ')"
  mv "$e/left-$i.tmp" "$e/left-$i"
  wc -l <"$e/left-$i" >"$e/done-$i"
  echo "$i" "$(cat "$d/done-$i")" "$(cat "$e/done-$i")"
done
