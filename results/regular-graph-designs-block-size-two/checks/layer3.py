"""The configurations that enum.cpp leaves (stdin). Exact integers. k=1 cut (S,L), miss numbers a on S, b on L, T = bound N(.) for t.
 E: every y in L: e(Miss(y)) >= (sum of the b_y smallest nonzero a) - M/2, added to the triangle bound.
 P: move y1,y2 to S (k=-1): n_i=m-3-b_i+eps, eps=[y1~y2]; M'=M-b1-b2+n1+n2.
 W: exchange y and x (k=1): M'=M-2a-2b+2nu+2(m-2), nu=[x not~ y]; new misses m-2-b+nu, m-2-a+nu.
A configuration is closed if one pair fails for both values of eps (or nu). Prints one line for each configuration."""
import re,sys
from itertools import combinations
def load(m,c): return [tuple(map(int,l.split())) for l in open(f'tab/{m}_{c}.txt') if l[0]!='#']
def N(tab,num,den):
    if num<=0: return 0
    for k,T in tab:
        if num*2**30<=k*den: return T
    return tab[-1][1]
sq=lambda s:sum(x*x for x in s)
def top_add(s,j): s=sorted(s,reverse=True); return [x+(i<j) for i,x in enumerate(s)]
def conj(B): return [sum(1 for b in B if b>i) for i in range(max(B,default=0))]
def joint(s,sub,add):
    """max of sum (z-e+f)^2 over 0/1 vectors e with sum sub (only on nonzero z) and f with sum add; None if impossible"""
    best={(0,0):0}
    for z in s:
        nb={}
        for (p,q),v in best.items():
            for e in (0,1):
                if e and (z==0 or p==sub): continue
                for f in (0,1):
                    if f and q==add: continue
                    k=(p+e,q+f); w=v+(z-e+f)**2
                    if nb.get(k,-1)<w: nb[k]=w
        best=nb
    return best.get((sub,add))
def closed(m,tab,M,B,A,t,T):
    B0=B+[0]*(m+1-len(B)); A0=A+[0]*(m-1-len(A)); nz=sorted(A)
    t=max(t,(m-2)*M-sq(A)-sq(B)+sum(max(0,sum(nz[:s])-M//2) for s in B))
    if t>T: return f'E t>={t}'
    for i,j in combinations(range(len(B)),2):
        ok=True
        for eps in (0,1):
            b1,b2=B0[i],B0[j]; n1,n2=m-3-b1+eps,m-3-b2+eps
            if min(n1,n2)<0: continue          # impossible
            M1=M-b1-b2+n1+n2
            if M1<=0: continue                 # delta=0
            rest=[B0[u] for u in range(m+1) if u not in(i,j)]
            S=n1*n1+n2*n2+sq(top_add(top_add(rest,n1),n2))+sq(conj([x for x in rest if x]))
            if max(t,(m-2)*M1-S)<=min(T,N(tab,2*m*M1,m*m-1)): ok=False
        if ok: return f'P b={B0[i]},{B0[j]}'
    for i in range(len(B)):
        for j in range(len(A)):
            ok=True
            for nu in (0,1):
                b,a=B0[i],A0[j]; M2=M-2*b-2*a+2*nu+2*(m-2); y,x=m-2-b+nu,m-2-a+nu
                if M2<=0: continue
                jb=joint([B0[u] for u in range(m+1) if u!=i],a-nu,m-2-b); ja=joint([A0[u] for u in range(m-1) if u!=j],b-nu,m-2-a)
                if jb is None or ja is None: continue
                if max(t,(m-2)*M2-y*y-x*x-jb-ja)<=min(T,N(tab,2*m*M2,m*m-1)): ok=False
            if ok: return f'W b={B0[i]} a={A0[j]}'
    return None
if __name__=='__main__':
    n=0; why=dict(E=0,P=0,W=0,OPEN=0)
    for l in sys.stdin:
        g=re.match(r'LEFT m=(\d+) (\w) M=(\d+) B=([\d,]+), A=([\d,]+), t>=(-?\d+) T=(\d+)',l)
        if not g: continue
        m,c,M,t,T=int(g[1]),g[2],int(g[3]),int(g[6]),int(g[7]); B=list(map(int,g[4].split(',')));A=list(map(int,g[5].split(','))); n+=1
        r=closed(m,load(m,c),M,B,A,t,T) or 'OPEN'; why[r.split()[0]]+=1
        print(f'm={m} {c} M={M} b={g[4]} a={g[5]} t>={t} N={T} : {r}')
    print('configurations',n,why)
