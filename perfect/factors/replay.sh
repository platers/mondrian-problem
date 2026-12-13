#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")"
python3 -B sieve.py
scratch=$(mktemp -d)
trap 'rm -rf "$scratch"' EXIT
for mode in sweep recheck; do
  for limit in 11000 17000 80000;do
    "${CXX:-c++}" -std=c++17 -O3 -march=native -DSIDE_BOUND=$((limit+1)) "$mode.cpp" -o "$scratch/s$limit"
  done
  while read -r n k rest;do
    limit=11000
    if ((n>11000));then limit=17000;fi
    if ((n>17000));then limit=80000;fi
    "$scratch/s$limit" "$n" "$k" 0 1
  done <sweep.txt >"$scratch/$mode.txt"
  diff -u "$mode.txt" "$scratch/$mode.txt"
done
