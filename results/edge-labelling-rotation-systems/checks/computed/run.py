#!/usr/bin/env python3
"""run.py: all numbers of the paragraph "Computed" and of the search in 4-regular graphs. Needs the packages ziglang (C++ compiler) and
networkx. Three processes, about one minute. Output of the C++ programs: logs/.
search.cpp lists all rotation systems and tests those with the minimum number of faces. sample.cpp takes random rotation systems.
FIX0: the rotation at vertex 0 is fixed. This is correct for K6 (factor 24) and for K6 minus the edge 03 (factor 6), because the
automorphisms that fix vertex 0 permute its neighbours in all ways."""
import collections, os, pathlib, subprocess, sys, tempfile, time
from concurrent.futures import ThreadPoolExecutor
import networkx as nx
from networkx.generators.atlas import graph_atlas_g
D = pathlib.Path(__file__).resolve().parent; (D / 'logs').mkdir(exist_ok=True); t0 = time.time(); B = tempfile.mkdtemp()
for p in ('search', 'sample'): subprocess.run([sys.executable, '-m', 'ziglang', 'c++', '-O2', '-o', f'{B}/{p}', str(D / f'{p}.cpp')], check=True, stderr=subprocess.DEVNULL)
def job(name, prog, args, fix=False):
    env = {k: v for k, v in os.environ.items() if k != 'FIX0'}
    if fix: env['FIX0'] = '1'
    out = subprocess.run([f'{B}/{prog}', *map(str, args)], stdin=open(D / f'{name}.txt'), stdout=subprocess.PIPE, text=True, check=True, env=env).stdout
    (D / 'logs' / f'{name}.txt').write_text(out); return out.strip().split('\n')
def read(l):
    """graph of an input line: name n m u1 v1 ..."""
    w = l.split(); x = list(map(int, w[3:])); G = nx.Graph(zip(x[::2], x[1::2])); assert (len(G), G.size()) == (int(w[1]), int(w[2])); return G
def minimum(l):
    """(number of faces, not induced, all) for the minimum number of faces"""
    f, q = l.split('|')[1].split()[0].split(':'); return (int(f[1:]), *map(int, q.split('/')))
J = [('atlas838', 'search', [0]), ('reg4n8', 'search', [0]), ('K6', 'search', [0], True), ('K6-e', 'search', [0], True), ('K5', 'search', [1]),
     ('K7', 'sample', [0, 1, 60000, 1]), ('K8', 'sample', [0, 1, 10000, 1]), ('K9', 'sample', [0, 1, 2000, 1])]
with ThreadPoolExecutor(3) as ex: R = dict(zip([j[0] for j in J], ex.map(lambda j: job(*j), J)))
# the list: all connected graphs with maximum degree >= 3, up to 6 vertices and 14 edges, or 7 vertices and 13 edges
L = [read(l) for n in ('atlas838', 'K6-e') for l in (D / f'{n}.txt').read_text().strip().split('\n')]
A = [G for G in graph_atlas_g() if len(G) and nx.is_connected(G) and max(d for _, d in G.degree()) >= 3 and G.size() <= (13 if len(G) == 7 else 14)]
key = lambda G: (len(G), G.size(), tuple(sorted(d for _, d in G.degree()))); cls = collections.defaultdict(list)
for G in L: cls[key(G)].append(G)
assert len(L) == len(A) == 839 and all(sum(nx.is_isomorphic(G, H) for H in cls[key(G)]) == 1 for G in A)
assert len(R['atlas838']) == 838 and all(minimum(l)[1] == 0 for l in R['atlas838'])
f, bad, tot = minimum(R['K6-e'][0]); assert (f, 6 * bad, 6 * tot) == (2, 101436, 7404768)
print('PASS 839 graphs: only K6 minus an edge has a maximum genus system that is not induced (%d of %d)' % (6 * bad, 6 * tot))
f, bad, tot = minimum(R['K6'][0]); assert (f, 24 * bad, 24 * tot) == (1, 934560, 41582592); print('PASS K6: %d of %d one-face systems not induced' % (24 * bad, 24 * tot))
assert 'F1:0/2340' in R['K5'][0] and 'F5:150/462' in R['K5'][0]; print('PASS K5: one face 0 of 2340 not induced, five faces 150 of 462')
G4 = [read(l) for l in (D / 'reg4n8.txt').read_text().strip().split('\n')]
assert len(G4) == 6 and all(nx.is_connected(G) and set(dict(G.degree()).values()) == {4} and len(G) == 8 for G in G4) and not any(nx.is_isomorphic(G, H) for G in G4 for H in G4 if G is not H)
assert len(R['reg4n8']) == 6 and all(minimum(l)[1] == 0 for l in R['reg4n8']); print('PASS six connected 4-regular graphs with 8 vertices: all maximum genus systems are induced')
for n, want in ((7, 2), (8, 2), (9, 1)):
    f, a, i = map(int, R[f'K{n}'][0].split()); assert f == want; print(f'SAMPLE K{n}: {i} of {a} maximum genus systems induced')
print('ALL PASS  %.0f s' % (time.time() - t0))
