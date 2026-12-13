#!/bin/bash
set -euo pipefail
k=$1
threads=${2:-12}
prime=${3:-0}
if [ "$k" = 22 ]; then solver=layout22; else solver=layout21; fi
export solver
base=graph$k-$prime
mkdir "$base"
m=$((k+1))
for (( v=(m+8)/3; v<=(m+2)/2; v++ )); do
  ./plantri -pa -e$m $v
done > "$base/graphs" 2> "$base/plog"
wc -l "$base/graphs"
split -l 800 -a 4 "$base/graphs" "$base/piece-"
export prime
find "$base" -name 'piece-????' -print0 | sort -z | xargs -0 -n1 -P "$threads" bash -c 'set -e; ./"$solver" "$prime" < "$0" > "$0.out" 2> "$0.tmp"; mv "$0.tmp" "$0.stats"'
cat "$base"/*.stats > "$base/counts"
cat "$base"/*.out | sort -u > "$base/hits"
awk '{for(i=1;i<=11;i+=2)s[i]+=$(i+1)} END{for(i=1;i<=11;i+=2)printf "%s %d ",$i,s[i];print ""}' "$base/counts"
wc -l "$base/hits"
