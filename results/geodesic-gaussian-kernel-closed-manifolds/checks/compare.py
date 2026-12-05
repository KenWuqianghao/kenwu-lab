"""compare.py ACTUAL EXPECTED: the same lines with the numbers removed, and each number equal within
1 % relative (1e-30 absolute for zeros). Exit code 1 on any difference."""
import re
import sys

NUM = re.compile(r"[-+]?\d+(?:\.\d+)?(?:e[-+]?\d+)?")


def lines(path):
    return [s.strip() for s in open(path) if s.strip()]


actual, expected = lines(sys.argv[1]), lines(sys.argv[2])
bad = [] if len(actual) == len(expected) else [f"{len(actual)} lines, expected {len(expected)}"]
for a, e in zip(actual, expected):
    if NUM.sub("#", a) != NUM.sub("#", e):
        bad.append(f"text differs:\n  got      {a}\n  expected {e}")
        continue
    for u, v in zip(map(float, NUM.findall(a)), map(float, NUM.findall(e))):
        if abs(u - v) > 1e-30 + 0.01 * abs(v):
            bad.append(f"{u} != {v} in: {e}")
print("\n".join(bad) if bad else f"ok: {sys.argv[2]}")
sys.exit(1 if bad else 0)
