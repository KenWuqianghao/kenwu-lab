"""compare.py ACTUAL EXPECTED: same number of lines, same text with numbers removed, and each number equal within 1% relative (absolute 1e-9 for zeros)."""
import re, sys
NUM = re.compile(r"[-+]?\d+(?:\.\d+)?(?:e[-+]?\d+)?")
def lines(p): return [l.strip() for l in open(p) if l.strip()]
a, e = lines(sys.argv[1]), lines(sys.argv[2])
bad = []
if len(a) != len(e): bad.append(f"{len(a)} lines, expected {len(e)}")
for x, y in zip(a, e):
    if NUM.sub("#", x) != NUM.sub("#", y): bad.append(f"text differs:\n  {x}\n  {y}"); continue
    for u, v in zip(NUM.findall(x), NUM.findall(y)):
        u, v = float(u), float(v)
        if abs(u - v) > 1e-9 + 0.01 * abs(v): bad.append(f"{u} != {v} in: {y}")
print("\n".join(bad) if bad else f"ok: {sys.argv[2]}")
sys.exit(1 if bad else 0)
