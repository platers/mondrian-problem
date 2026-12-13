#!/bin/bash
set -euo pipefail
for name in project tight;do
  sed "s/project.hpp/$name.hpp/" control42.cpp >example42.cpp
  g++ -O3 -march=native -std=c++17 example42.cpp -o trial
  ./trial
  sed "s/tightlib.hpp/${name}lib.hpp/" second.cpp >example42.cpp
  g++ -O3 -march=native -std=c++17 example42.cpp -o trial
  ./trial 0 1 175000 < hard.txt > "$name"-check
  ./trial 0 1 4000000 < hard.txt > "$name"-check-long
done
