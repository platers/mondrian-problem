#!/bin/bash
set -euo pipefail
for x in "23 29 31" "24 23 29";do
 read -r k old p <<<"$x"
 dir=k$k-p$old
 dest="cross$k";mkdir "$dest"
 export p dest
 find "$dir" -name 'b????' -print0 |sort -z |xargs -0 -n1 -P 15 bash -c 'set -e; u="$dest/${0##*/}"; ./triple_test "$p" <"$0" >"$u.hits" 2>"$u.tmp"; mv "$u.tmp" "$u.log"'
 cat "$dest"/*.log > "$dest/counts"
 cat "$dest"/*.hits > "$dest/output"
 awk '{for(i=1;i<=13;i+=2)s[i]+=$(i+1)} END{for(i=1;i<=11;i+=2)printf "%s %d ",$i,s[i];print "",$13,$14}' "$dest/counts"
 wc -l "$dest/output"
done
