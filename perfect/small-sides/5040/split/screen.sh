#!/bin/bash
# The files still42.txt and z5todo come from the larger and balanced scripts.
set -euo pipefail
for src in screen screentest;do
  g++ -std=c++17 -O3 -march=native "$src.cpp" -o "$src"
done
./screentest
for file in z5todo still42.txt;do
 ./screen <"$file" >"retained-$file" 2>"screen-$file.log"
 diff -u "expected-$file" "screen-$file.log"
done
