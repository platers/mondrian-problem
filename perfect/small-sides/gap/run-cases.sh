#!/bin/bash
set -euo pipefail
cc=(g++ -O3 -std=c++17 -march=native -I../blocks -I../5040/split)
one(){
 local n=$1 k=$2 p=$3 name=$4 src=$5
 "${cc[@]}" -DSIDE=$n -DTILES=$k -DPRIME=$p "$src.cpp" -o candidate
 ./candidate <"m$name" 2>"search-$name"
}
{
 one 5460 26 13 26 ../blocks/halves
 one 5460 39 13 39 faster
 one 5544 33 11 5544 ../blocks/complement
 one 5940 33 11 5940-33-11 more
 "${cc[@]}" left.cpp -o left
 ./left 5670 27
 ./left 5880 28 fixed <fr
 ./left 5940 27 fixed <fr
} >runs
diff -u results.txt runs
