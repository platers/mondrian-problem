#!/bin/bash
set -euo pipefail
c++ -std=c++17 -O3 -march=native checktable.cpp -o checktable
for f in 10-0 5-0 10-17 5-17;do
  echo "$f"
  ./checktable 100 <"cachebench/$f"
done
