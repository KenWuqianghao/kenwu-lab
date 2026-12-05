"""compare.py ACTUAL EXPECTED: same lines with numbers removed; integers and decimals equal;
numbers in e-notation (floating-point singular values) equal within a factor of 10."""
import re
import sys

NUM = re.compile(r"[-+]?\d+(?:\.\d+)?(?:e[-+]?\d+)?")


def lines(p):
    return [l.strip() for l in open(p) if l.strip()]


a, e = lines(sys.argv[1]), lines(sys.argv[2])
bad = []
if len(a) != len(e):
    bad.append(f"{len(a)} lines, expected {len(e)}")
for x, y in zip(a, e):
    if NUM.sub("#", x) != NUM.sub("#", y):
        bad.append(f"text differs:\n  {x}\n  {y}")
        continue
    for s, t in zip(NUM.findall(x), NUM.findall(y)):
        if "e" in t:
            u, v = float(s), float(t)
            if not (v / 10 <= u <= v * 10 or (u == 0 and v == 0)):
                bad.append(f"{s} != {t} in: {y}")
        elif s != t:
            bad.append(f"{s} != {t} in: {y}")
print("\n".join(bad) if bad else f"ok: {sys.argv[2]}")
sys.exit(1 if bad else 0)
