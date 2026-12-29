"""Exact comparison of every (m+1)-regular graph on 2m vertices with G0, for all real x>=0 at once.
Input on stdin: graph6 lines of the complements, which are the (m-2)-regular graphs on 2m vertices.
  P(c) = product of c-l over the nontrivial eigenvalues l = det(cI-A)/(c-d).
  D: G0 is better if P0-P > 0 for c>=d.   A: sum 1/(c-l) = P'/P, so G0 is better if P'P0-P0'P > 0 for c>=d.
Both polynomials are expanded in y=c-d. Nonnegative coefficients and a positive constant term prove the claim for all y>=0.
Completeness of the list: the graphs are pairwise non-isomorphic (different hashes of the canonical forms), and the sum of
(2m)!/|Aut| is the number of labelled (m-2)-regular graphs, which is counted here by dynamic programming.
usage: small_exact.py m < list.g6             all steps
       small_exact.py m part K < part.g6      one part, writes part_K.json and part_K.npy
       small_exact.py m merge K               combines the parts 0..K-1"""
import sys, json, hashlib, math, numpy as np
from collections import Counter
from functools import lru_cache
from flint import fmpz_mat, fmpz_poly
from pynauty import Graph, autgrp, certificate
def labelled(n,k):
    """number of labelled k-regular simple graphs on n vertices"""
    @lru_cache(None)
    def f(state):               # state[i] = number of vertices that still need i edges
        top=max((i for i in range(k+1) if state[i]),default=0)
        if top==0: return 1
        s=list(state); s[top]-=1
        def choose(i,need):     # take a_i neighbours among the vertices that need i edges
            if i==0: yield need==0,[0]*(k+1),1; return
            for a in range(min(s[i],need)+1):
                for ok,v,w in choose(i-1,need-a):
                    if ok: u=v[:]; u[i]=a; yield True,u,w*math.comb(s[i],a)
        tot=0
        for ok,a,w in choose(k,top):
            if not ok: continue
            r=s[:]
            for i in range(1,k+1): r[i]-=a[i]; r[i-1]+=a[i]
            tot+=w*f(tuple(r))
        return tot
    return f(tuple([0]*k+[n]))
def run(m,lines):
    n=2*m; d=m+1; Y=fmpz_poly([0,1])
    def poly(A):
        c=fmpz_mat(A).charpoly()(Y+d).coeffs(); assert c[0]==0; return fmpz_poly(c[1:])
    A0=[[0]*n for _ in range(n)]
    for i in range(m-1):
        for j in range(m-1,n): A0[i][j]=A0[j][i]=1
    for k in range(m+1):
        i=m-1+k; j=m-1+(k+1)%(m+1); A0[i][j]=A0[j][i]=1
    P0=poly(A0); dP0=P0.derivative()
    def pos(p): c=p.coeffs(); return len(c)>0 and c[0]>0 and all(x>=0 for x in c)
    r=dict(graphs=0,equal_to_G0=0,hardD=0,hardA=0,mass=0); H=[]; fact=math.factorial(n)
    for line in lines:
        s=line.strip(); r['graphs']+=1; assert ord(s[0])-63==n
        A=[[int(i!=j) for j in range(n)] for i in range(n)]; nb={i:[] for i in range(n)}
        bits=[(ord(ch)-63)>>k&1 for ch in s[1:] for k in (5,4,3,2,1,0)]; k=0
        for j in range(1,n):
            for i in range(j):
                if bits[k]: A[i][j]=A[j][i]=0; nb[i].append(j); nb[j].append(i)
                k+=1
        assert all(sum(row)==d for row in A)
        g=Graph(n,adjacency_dict=nb); a=autgrp(g); size=round(a[1]*10**a[2]); assert fact%size==0
        r['mass']+=fact//size; H.append(int.from_bytes(hashlib.blake2b(certificate(g),digest_size=8).digest(),'big'))
        P=poly(A)
        if P==P0: r['equal_to_G0']+=1; continue
        if not pos(P0-P): r['hardD']+=1; print('hardD',s)
        if not pos(P.derivative()*P0-dP0*P): r['hardA']+=1; print('hardA',s)
    return r,np.array(H,dtype=np.uint64)
def report(m,r,H):
    lab=labelled(2*m,m-2); distinct=len(np.unique(H))==len(H)
    ok=distinct and r['mass']==lab and r['equal_to_G0']==1 and r['hardD']==r['hardA']==0
    print(f"m={m}: {r['graphs']} graphs, pairwise non-isomorphic: {distinct}; sum of (2m)!/|Aut| = {r['mass']}, labelled graphs = {lab};",
          f"spectrum of G0: {r['equal_to_G0']}; G0 not strictly better: D {r['hardD']}, A {r['hardA']} ->","PASS" if ok else "FAIL",flush=True); return ok
if __name__=='__main__':
    m=int(sys.argv[1])
    if len(sys.argv)==2: r,H=run(m,sys.stdin); sys.exit(not report(m,r,H))
    if sys.argv[2]=='part':
        r,H=run(m,sys.stdin); json.dump(r,open(f'part_{sys.argv[3]}.json','w')); np.save(f'part_{sys.argv[3]}.npy',H)
    else:
        K=int(sys.argv[3]); tot=Counter()
        for i in range(K): tot.update(json.load(open(f'part_{i}.json')))
        sys.exit(not report(m,tot,np.concatenate([np.load(f'part_{i}.npy') for i in range(K)])))
