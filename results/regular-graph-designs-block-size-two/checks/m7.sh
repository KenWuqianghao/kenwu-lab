#!/bin/bash
# All 6-regular graphs on 14 vertices. Needs geng (nauty 2.9.3). usage: GENG=/path/to/geng PY=/path/to/python ./m7.sh   (3 processes)
cd "$(dirname "$0")"; PY=${PY:-python3}; GENG=${GENG:-geng}; mkdir -p out; t0=$(date +%s)
for k in 0 1 2; do
  ( for r in $(seq $k 3 59); do $GENG -q -d5 -D5 14 $r/60; done | nice -n 5 $PY small_exact.py 7 part $k ) &
done; wait
$PY small_exact.py 7 merge 3 | tee out/m7.txt
echo "wall time $(( $(date +%s)-t0 )) s, 3 processes" | tee -a out/m7.txt
rm -f part_?.json part_?.npy
