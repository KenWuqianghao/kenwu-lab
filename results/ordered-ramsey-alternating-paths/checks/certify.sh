#!/usr/bin/env bash
# Certify one UNSAT cell: no 2-colouring of K_n has neither a red C_a^mon nor a blue P_b^alt.
#   bash checks/certify.sh a b n
# Writes the CNF with encode.py, checks its sha256 against cnf_sha256.txt (when the cell is listed there),
# runs Kissat with a binary DRAT proof, and checks the proof with drat-trim. Prints a log; exit 0 only for
# "s UNSATISFIABLE" and "s VERIFIED". The proof is deleted at the end (it can be over 1 GB).
# Env: TOOLS (from build_tools.sh), KISSAT, DRAT_TRIM, WORK (scratch folder for CNF and proof), PYTHON.
set -euo pipefail
a=$1; b=$2; n=$3
HERE="$(cd "$(dirname "$0")" && pwd)"
TOOLS="${TOOLS:-$HERE/tools}"
KISSAT="${KISSAT:-$TOOLS/kissat/build/kissat}"
DRAT_TRIM="${DRAT_TRIM:-$TOOLS/drat-trim/drat-trim}"
WORK="${WORK:-$HERE/../work}"
PYTHON="${PYTHON:-python3}"
mkdir -p "$WORK"
cnf="$WORK/a${a}_b${b}_n${n}.cnf"; prf="$WORK/a${a}_b${b}_n${n}.drat"
"$PYTHON" -B "$HERE/encode.py" "$n" "$a" "$b" > "$cnf"
h=$(sha256sum "$cnf" | cut -d' ' -f1)
echo "cell a=$a b=$b n=$n"
echo "cnf sha256: $h"
echo "cnf header: $(head -1 "$cnf")"
want=$(awk -v a="$a" -v b="$b" -v n="$n" '$1==a && $2==b && $3==n {print $4}' "$HERE/cnf_sha256.txt")
if [ -n "$want" ]; then
  [ "$h" = "$want" ] || { echo "CNF sha256 differs from cnf_sha256.txt ($want)"; exit 1; }
  echo "cnf sha256 matches cnf_sha256.txt"
fi
echo "kissat: $("$KISSAT" --version)"
t0=$(date +%s)
set +e
"$KISSAT" -q "$cnf" "$prf" > "$WORK/a${a}_b${b}_n${n}.kissat.out" 2>&1
rc=$?
set -e
t1=$(date +%s)
grep -a '^s ' "$WORK/a${a}_b${b}_n${n}.kissat.out" || true
echo "kissat exit code $rc, wall $((t1 - t0)) s"
[ "$rc" = 20 ] || { echo "not UNSAT"; rm -f "$prf"; exit 1; }
echo "proof bytes: $(stat -c %s "$prf")"
echo "proof sha256: $(sha256sum "$prf" | cut -d' ' -f1)"
"$DRAT_TRIM" "$cnf" "$prf" -t 100000 > "$WORK/a${a}_b${b}_n${n}.drat.out" 2>&1 || true
t2=$(date +%s)
tr '\r' '\n' < "$WORK/a${a}_b${b}_n${n}.drat.out" | grep -a -E '^s |^c (verification time|finished parsing|number of)' || true
echo "drat-trim wall $((t2 - t1)) s"
rm -f "$prf"
tr '\r' '\n' < "$WORK/a${a}_b${b}_n${n}.drat.out" | grep -a '^s VERIFIED' > /dev/null
