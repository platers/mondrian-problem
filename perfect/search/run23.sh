#!/bin/bash
set -euo pipefail
k=$1
workers=$2
p=$3
dest="k$k-p$p"
mkdir "$dest"
m=$((k+1))
for ((v=(m+8)/3;v<=(m+2)/2;v++));do
  ./plantri -pa -e$m "$v"
done 2>"$dest/stats" | split -l 16000 -a 4 - "$dest/b"
export p
find "$dest" -name 'b????' -print0 |sort -z |xargs -0 -n1 -P "$workers" bash -c 'set -e; ./layout23 "$p" <"$0" >"$0.hits" 2>"$0.tmp";mv "$0.tmp" "$0.log"'
cat "$dest"/*.log > "$dest/counts"
cat "$dest"/*.hits > "$dest/output"
awk '{for(i=1;i<=11;i+=2)s[i]+=$(i+1)} END{for(i=1;i<=11;i+=2)printf "%s %d ",$i,s[i];print ""}' "$dest/counts"
wc -l "$dest/output"
