"""All graphs (m=8) whose minimum cut has miss sequences B,A and t<=T. argv: configuration strings 'B|A'. Exact comparison for all x>=0."""
import sys, itertools
from flint import fmpz_mat, fmpz_poly
from pynauty import Graph, certificate
m=8; q=7; d=9; NB=9; NA=7; TMAX=8
def graphs(deg):          # all simple graphs with this degree sequence up to isomorphism preserving degree
    n=len(deg); adj=[0]*n; res={}
    def rec(rem):
        i=next((k for k in range(n) if rem[k]),None)
        if i is None:
            G=Graph(n,adjacency_dict={u:[v for v in range(n) if adj[u]>>v&1] for u in range(n)},
                    vertex_coloring=[set(k for k in range(n) if deg[k]==z) for z in sorted(set(deg))])
            res.setdefault(certificate(G),adj[:]); return
        c=[k for k in range(i+1,n) if rem[k]]
        for S in itertools.combinations(c,rem[i]):
            r=list(rem); r[i]=0
            for k in S: r[k]-=1; adj[i]|=1<<k; adj[k]|=1<<i
            rec(r)
            for k in S: adj[i]&=~(1<<k); adj[k]&=~(1<<i)
    rec(list(deg)); return list(res.values())
def edges_in(adj,S): return sum(bin(adj[u]&S).count('1') for u in range(len(adj)) if S>>u&1)//2
def tri(adj): return sum(bin(adj[u]&adj[v]).count('1') for u in range(len(adj)) for v in range(u) if adj[u]>>v&1)//3
Y=fmpz_poly([0,1])
def poly(M):
    c=fmpz_mat(M).charpoly()(Y+d).coeffs(); assert c[0]==0; return fmpz_poly(c[1:])
def full(aA,aB,miss):    # B vertices 0..8, A vertices 9..15 ; miss[y]=mask on A
    n=16; M=[[0]*n for _ in range(n)]
    for u in range(NB):
        for v in range(NB): M[u][v]=aB[u]>>v&1
        for x in range(NA):
            if not miss[u]>>x&1: M[u][9+x]=M[9+x][u]=1
    for u in range(NA):
        for v in range(NA): M[9+u][9+v]=aA[u]>>v&1
    return M
G0=[[0]*16 for _ in range(16)]
for i in range(7):
    for j in range(7,16): G0[i][j]=G0[j][i]=1
for k in range(9): i=7+k;j=7+(k+1)%9; G0[i][j]=G0[j][i]=1
P0=poly(G0); dP0=P0.derivative()
pos=lambda p:(lambda c:len(c)>0 and c[0]>0 and all(z>=0 for z in c))(p.coeffs())
for cfg in sys.argv[1:]:
    B,A=[list(map(int,s.split(','))) for s in cfg.split('|')]
    sB=B+[0]*(NB-len(B)); sA=A+[0]*(NA-len(A)); M=sum(B); base=6*M-sum(x*x for x in A+B)
    gB=[(g,tri(g)) for g in graphs([s+2 for s in sB])]; gA=[(g,tri(g)) for g in graphs(sA)]
    kB=[(g,t) for g,t in gB if base+t<=TMAX]; bips=[]
    def rec(y,rem,cur):
        if y==len(B): bips.append(cur[:]); return
        for S in itertools.combinations([x for x in range(NA) if rem[x]],B[y]):
            r=list(rem)
            for x in S: r[x]-=1
            cur.append(sum(1<<x for x in S)); rec(y+1,r,cur); cur.pop()
    rec(0,sA,[]); n=0; polys=set(); bad=0; mt=99
    for aA,tA in gA:
        for ms in bips:
            eA=sum(edges_in(aA,s) for s in ms)
            if base+tA+eA>TMAX: continue
            Mx=[sum(1<<y for y,s in enumerate(ms) if s>>x&1) for x in range(NA)]
            for aB,tB in kB:
                t=base+tA+tB+eA+sum(edges_in(aB,s) for s in Mx)
                if t>TMAX: continue
                n+=1; mt=min(mt,t); F=full(aA,aB,ms+[0]*(NB-len(B)))
                assert all(sum(r)==d for r in F)
                P=poly(F); key=tuple(int(z) for z in P.coeffs())
                if key in polys: continue
                polys.add(key)
                if not pos(P0-P) or not pos(P.derivative()*P0-dP0*P): bad+=1; print('HARD',cfg,t,ms,aA,aB)
    print(f'{cfg}: base t={base}, B-graphs {len(gB)} (kept {len(kB)}), A-graphs {len(gA)}, placements {len(bips)}, graphs with t<=8: {n} (min t {mt if n else None}), spectra {len(polys)}, not beaten by G0: {bad}',flush=True)
