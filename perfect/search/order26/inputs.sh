#!/bin/bash
set -euo pipefail
mkdir -p inputs
run(){
  v=$1
  z=$2
  a=$3
  tag=$v-${z}
  ../plantri -pa -e27 "$v" "$z/$a" 2>"inputs/$tag.stat" | split -l 64000 -a 4 - "inputs/$tag."
  touch "inputs/$tag.done"
}
export -f run
{ for i in $(seq 0 15); do echo 14 "$i" 16;done; for i in $(seq 0 5);do echo 13 "$i" 6;done;echo 11 0 1;echo 12 0 1; } | xargs -n3 -P9 bash -c 'set -eo pipefail;run "$@"' generate
cat inputs/*.stat
