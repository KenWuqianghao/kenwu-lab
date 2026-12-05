#!/usr/bin/env bash
# CI entry point. Run from the result folder:   bash checks/ci.sh
# Default run (about 5 minutes on ubuntu-latest):
#   1. brute-force check of the four lower-bound colourings;
#   2. encode.py against brute force on 4000 random colourings;
#   3. regenerate the four CNFs and compare their sha256 with cnf_sha256.txt;
#   4. check the four stored certification logs (CNF hash, Kissat UNSAT, drat-trim VERIFIED);
#   5. build pinned Kissat 4.0.1 and drat-trim, and run the full pipeline on the known cell (4,7), n = 21.
# The four DRAT proofs (0.5 to 1.3 GB each) are not stored. FULL=1 bash checks/ci.sh also reruns Kissat and
# drat-trim on the four new cells (14 to 52 min per cell on one core here; they run in parallel).
# Needs python3 (3.9 or later, standard library only), git, make and a C compiler ($CC, default cc).
set -euo pipefail
HERE="$(cd "$(dirname "$0")" && pwd)"
cd "$HERE"
PY="${PYTHON:-python3}"
export PYTHON="$PY"
WORK="${WORK:-$(mktemp -d)}"
export WORK TOOLS="${TOOLS:-$WORK/tools}"
mkdir -p "$WORK"
start=$(date +%s)

echo "== 1. lower-bound colourings (brute force over all increasing tuples)"
"$PY" -B check_lower.py | tee "$WORK/lower.txt"
diff "$WORK/lower.txt" expected/lower.txt

echo "== 2. encode.py against brute force"
"$PY" -B validate_encoding.py | tee "$WORK/encoding.txt"
diff "$WORK/encoding.txt" expected/encoding.txt

echo "== 3. CNF sha256"
while read -r a b n h; do
  got=$("$PY" -B encode.py "$n" "$a" "$b" | sha256sum | cut -d' ' -f1)
  [ "$got" = "$h" ] || { echo "CNF a=$a b=$b n=$n: sha256 $got, expected $h"; exit 1; }
  echo "a=$a b=$b n=$n sha256 $got OK"
done < cnf_sha256.txt

echo "== 4. stored certification logs"
for cell in "4 8 25" "7 6 33" "5 7 27" "3 10 23"; do
  read -r a b n <<< "$cell"
  log="logs/drat_a${a}_b${b}_n${n}.log"
  h=$(awk -v a="$a" -v b="$b" -v n="$n" '$1==a && $2==b && $3==n {print $4}' cnf_sha256.txt)
  grep -q "^cnf sha256: $h$" "$log"
  grep -q "^s UNSATISFIABLE$" "$log"
  grep -q "^kissat exit code 20," "$log"
  grep -q "^s VERIFIED$" "$log"
  echo "$log: CNF hash, UNSAT and VERIFIED present"
done

echo "== 5. pinned solver pipeline on the known cell (4,7), n = 21"
bash build_tools.sh
bash certify.sh 4 7 21

if [ "${FULL:-0}" = 1 ]; then
  echo "== FULL: rerun Kissat and drat-trim on the four new cells"
  pids=()
  for cell in "4 8 25" "7 6 33" "5 7 27" "3 10 23"; do
    read -r a b n <<< "$cell"
    bash certify.sh "$a" "$b" "$n" > "$WORK/full_a${a}_b${b}_n${n}.log" 2>&1 &
    pids+=($!)
  done
  fail=0
  for p in "${pids[@]}"; do wait "$p" || fail=1; done
  cat "$WORK"/full_*.log
  [ "$fail" = 0 ]
fi

echo "ci.sh passed in $(( $(date +%s) - start )) s"
