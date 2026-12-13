#!/bin/bash
# Run from an empty scratch copy with GNU tools and plantri 5.8.
set -euo pipefail
pt=${1:-../../search/plantri}
workers=${2:-12}
mkdir logs
cc=( g++ -O3 -std=c++17 -march=native )
for i in 5 7 10 11 13 14; do
  python3 -B graphs.py "$i" "$pt" >"g$i" 2>"logs/graph$i"
  wc -l "g$i"
done
"${cc[@]}" auditfilter.cpp -o compare
./compare
one(){
  local n=$1 k=$2 p=$3 alg=$4 key="$1-$2"
  opts=( -DSIDE="$n" -DTILES="$k" -DPRIME="$p" )
  "${cc[@]}" "${opts[@]}" block.cpp -o "b$key"
  ./b"$key" <"g$p" >"b$key.out" 2>"logs/b$key"
  "${cc[@]}" "${opts[@]}" "$alg.cpp" -o "c$key"
  ./c"$key" <"b$key.out" >"logs/result$key" 2>"logs/c$key"
  cat "logs/result$key"
}
seven(){
  local k=$1
  opts=( -DSIDE=4200 -DTILES="$k" )
  "${cc[@]}" "${opts[@]}" -DPRIME=5 block.cpp -o "a$k"
  "${cc[@]}" "${opts[@]}" -DPRIME=7 block.cpp -o "s$k"
  for i in 5 10; do
    ./a"$k" <"g$i" >"five$k-$i" 2>"logs/five$k-$i"
  done
  ./s"$k" <g7 >"seven$k" 2>"logs/seven$k"
  if [[ $k == 25 ]]; then
    ./s25 <g14 >paths25 2>logs/paths25
    "${cc[@]}" twentyfive.cpp -o t25
    ./t25 >logs/result25 2>logs/join25
    cat logs/result25
  else
    "${cc[@]}" "${opts[@]}" -DPRIME=7 collapsed.cpp -o collapse
    ./collapse <g14 >paths35 2>logs/paths35
    "${cc[@]}" fast35.cpp -o t35
    seq 0 11|xargs -P "$workers" -n1 bash -c 'set -e; ./t35 "$0" 12 >logs/result35."$0" 2>logs/join35."$0"'
    cat logs/result35.*
  fi
}
one 3960 33 11 complement &
p1=$!
one 4368 26 13 complement &
p2=$!
one 4620 33 11 halves &
p3=$!
one 4680 26 13 halves &
p4=$!
one 4680 39 13 complement &
p5=$!
seven 25 &
p6=$!
for p in $p1 $p2 $p3 $p4 $p5 $p6;do wait "$p";done
seven 35
sort -n -k1,1 -k2,2 -k3,3 logs/result* >rerun.txt
diff -u records.txt rerun.txt
python3 -B audit.py
