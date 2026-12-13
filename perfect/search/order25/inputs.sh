#!/bin/bash
set -euo pipefail
mkdir -p inputs
run(){
  v=$1
  z=$2
  a=$3
  tag=$v-${z}
  ../plantri -pa -e26 "$v" "$z/$a" 2>"inputs/$tag.stat" | split -l 64000 -a 4 - "inputs/$tag."
  touch "inputs/$tag.done"
}
export -f run
{ for i in $(seq 0 7); do echo 14 "$i" 8;done; for i in $(seq 0 2);do echo 13 "$i" 3;done;echo 11 0 1;echo 12 0 1; } | xargs -n3 -P6 bash -c 'set -eo pipefail;run "$@"' generate
cat inputs/*.stat
