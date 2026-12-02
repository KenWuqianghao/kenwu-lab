"""Checks of the building blocks on small models, by enumeration of all samples.
A: group formulas and predictive density with an R-part (exact, Fractions); risk and chain rule (floating point).
B: Lbar/L_N = K/(N eps) (exact, Fractions). C: Theorem 3 bounds on random and extreme models (floating point)."""
from fractions import Fraction as F
from itertools import product, combinations
from math import log, sqrt, comb
import random
def gauss(n,m):
    a=b=1
    for i in range(1,m+1): a*=2**(n-m+i)-1; b*=2**i-1
    return a//b
def span(vs):
    S={0}
    for v in vs: S|={s^v for s in S}
    return frozenset(S)
def subspaces(k,d): return {s for vs in combinations(range(1,2**k),d) if len(s:=span(vs))==2**d} if d else {frozenset({0})}
def A():
    k1,m1,k2,m2=2,1,3,2                       # block sizes and codimensions; digit 0 is block 0
    G1,G2=subspaces(k1,k1-m1),subspaces(k2,k2-m2); assert len(G1)==gauss(k1,m1) and len(G2)==gauss(k2,m2)
    r=[F(1,4),F(1,8)]; a=[F(1,2),F(1,3)]; q=[F(1,2),F(1,8)]
    cells=list(product((0,1),range(2**k1),range(2**k2)))
    comps=[(r[i],[1+a[i]*(1-2*x[0]) for x in cells]) for i in range(2)]+\
          [(q[0]/len(G1),[F(2**m1) if x[1] in V else F(0) for x in cells]) for V in G1]+\
          [(q[1]/len(G2),[F(2**m2) if x[2] in V else F(0) for x in cells]) for V in G2]
    assert sum(w for w,_ in comps)==1 and all(sum(f)==len(cells) for _,f in comps)
    P=len(cells); checked=0; prevD=None
    for n in (0,1):
        risk=D=0.0
        for X in product(range(P),repeat=n):
            lik=[w for w,_ in comps]
            for t in X: lik=[l*f[t] for l,(_,f) in zip(lik,comps)]
            L=sum(lik); K=sum(1 for t in X if cells[t][0]==0)
            rho=[len(span([cells[t][b] for t in X])).bit_length()-1 for b in (1,2)]
            Z=lambda k,m,rr: F(2**(m*n)*(gauss(k-rr,m) if k-rr>=m else 0),gauss(k,m))
            Lf=sum(ri*(1+ai)**K*(1-ai)**(n-K) for ri,ai in zip(r,a))+q[0]*Z(k1,m1,rho[0])+q[1]*Z(k2,m2,rho[1])
            assert L==Lf; checked+=1
            pred=[sum(l*f[c] for l,(_,f) in zip(lik,comps))/L for c in range(P)]
            assert sum(pred)==P and min(pred)>0
            risk+=-sum(log(p) for p in pred)/P/P**n; D+=-log(L)/P**n
        if prevD is not None: assert abs(D-prevD[0]-prevD[1])<1e-10
        prevD=(D,risk); print('A n=%d risk=%.6f D_n=%.6f'%(n,risk,D))
    for X in product(range(P),repeat=2):
        lik=sum(w*f[X[0]]*f[X[1]] for w,f in comps); K=sum(1 for t in X if cells[t][0]==0)
        rho=[len(span([cells[t][b] for t in X])).bit_length()-1 for b in (1,2)]
        Z=lambda k,m,rr: F(2**(2*m)*(gauss(k-rr,m) if k-rr>=m else 0),gauss(k,m))
        assert lik==sum(ri*(1+ai)**K*(1-ai)**(2-K) for ri,ai in zip(r,a))+q[0]*Z(k1,m1,rho[0])+q[1]*Z(k2,m2,rho[1]); checked+=1
    print('A ok:',checked,'samples, closed form of L_n equals the direct mixture; chain rule holds')
def model(m,npri,eps,rng,kind):
    while True:
        p0=[F(rng.randint(1,9)) for _ in range(m)]; s=sum(p0); p0=[x/s for x in p0]
        pri=[F(rng.randint(1,9)) for _ in range(npri)]; s=sum(pri); pri=[x/s for x in pri]
        ps=[]
        for _ in range(npri):
            qv=[F(rng.choice([0,0,1]) if kind else rng.randint(0,9)) for _ in range(m)]
            if not sum(qv): qv[0]=F(1)
            s=sum(qv); sub=F(rng.choice([1,1,rng.randint(1,4)]),4) if kind==2 else F(1)   # kind 2: mass outside supp p0
            sub=min(sub,F(1)); ps.append([eps*a+(1-eps)*sub*x/s for a,x in zip(p0,qv)])
        return p0,pri,ps
def evid(X,pri,f):
    tot=F(0)
    for w,g in zip(pri,f):
        for t in X: w*=g[t]
        tot+=w
    return tot
def B(trials=40):
    rng=random.Random(1)
    for _ in range(trials):
        eps=F(rng.randint(1,9),10); p0,pri,ps=model(3,3,eps,rng,rng.randint(0,2)); f=[[p[c]/p0[c] for c in range(3)] for p in ps]
        N=rng.randint(1,4); X=[rng.randrange(3) for _ in range(N)]; L=evid(X,pri,f)
        Lbar=sum(evid(X[:i]+X[i+1:],pri,f) for i in range(N))/N
        qf=[[(g[c]-eps)/(1-eps) for c in range(3)] for g in f]
        W=[sum(evid([X[i] for i in S],pri,qf) for S in combinations(range(N),s))/comb(N,s) for s in range(N+1)]
        b=[comb(N,s)*(1-eps)**s*eps**(N-s) for s in range(N+1)]
        assert sum(x*y for x,y in zip(b,W))==L
        assert Lbar/L==sum(b[s]*W[s]/L*(N-s) for s in range(N+1))/(N*eps)
    print('B ok:',trials,'random exact identities')
def C(trials=250):
    rng=random.Random(2); worst=worstA=0.0; cnt=0
    for _ in range(trials):
        m=rng.choice([2,3,4]); npri=rng.choice([1,2,3,5]); eps=F(rng.choice([1,2,3,5,8,9]),10); kind=rng.randint(0,2)
        p0,pri,ps=model(m,npri,eps,rng,kind); atom=rng.random()<.5
        if atom: ps[0]=p0[:]
        f=[[float(p[c]/p0[c]) for c in range(m)] for p in ps]; w=[float(x) for x in pri]; pz=[float(x) for x in p0]; D=[]
        nmax={2:9,3:6,4:5}[m]
        for n in range(nmax+1):
            s=0.0
            for X in product(range(m),repeat=n):
                pr=1.0; l=list(w)
                for t in X: pr*=pz[t]; l=[a*g[t] for a,g in zip(l,f)]
                s-=pr*log(sum(l))
            D.append(s)
        for n in range(nmax):
            R=D[n+1]-D[n]; bd=sqrt(2*max(D[n+1],0)/(float(eps)*(n+1))); cnt+=1
            assert R<=bd+1e-10,(n,R,bd)
            if bd>1e-9: worst=max(worst,R/bd)
            if atom and npri>1:
                ba=2*(-log(w[0]))/sqrt(float(eps)*(n+1)); assert R<=ba+1e-10; worstA=max(worstA,R/ba)
    print('C ok: %d inequalities, largest R/bound %.4f, atom form %.4f'%(cnt,worst,worstA))
import sys
for part in sys.argv[1:] or 'ABC': {'A':A,'B':B,'C':C}[part]()
