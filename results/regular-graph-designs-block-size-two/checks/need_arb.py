"""Rigorous table Tmax(D): largest integer t for which W<=0 is not excluded for some delta<=D and some integer x>=0.
Certificates (theta,p) are chosen in floating point; every inequality used is evaluated with python-flint arb (128 bit).
Cells are closed intervals with end points k/2^30 that cover [0,q-1] (mu>=1 for every graph with an edge).
usage: need_arb.py growth X m1 m2 ...   -> tab/m_crit.txt lines "k T" (delta<=k/2^30 : T, cumulative maximum)"""
import sys, math, warnings, numpy as np
from flint import arb, ctx, fmpq
ctx.prec=128; warnings.filterwarnings('ignore')
DEN=2**30
R=lambda x: arb(fmpq(*float(x).as_integer_ratio()))       # exact conversion of a float
def f(l,c,A):
    if A: return l**4/(c-l)
    u=l/c; return c**3*(-(1-u).log()-u-u*u/2-u**3/3)
def fp(l,c,A):
    if A: return l**3*(4*c-3*l)/(c-l)**2
    u=l/c; return c*c*u**3/(1-u)
def ff(l,c,A):
    if A: return l**4/(c-l)
    u=l/c; return c**3*(-np.log1p(-u)-u-u*u/2-u**3/3)
def ffp(l,c,A):
    if A: return l**3*(4*c-3*l)/(c-l)**2
    u=l/c; return c*c*u**3/(1-u)
def lo(a): return a.lower()
def down(k): return (k*10**4//DEN)/10**4   # k/DEN rounded down to 4 decimals, for the printed summary
def fl_up(a):  # integer >= floor of every number in the ball
    return int(a.upper().floor().unique_fmpz())
THETA=[0,1/16,1/8,3/16,1/4,5/16,3/8,7/16,1/2,9/16,5/8,11/16,3/4,13/16,7/8,15/16,1]
def table(m,A,X,growth):
    q=m-1; d=m+1; w=6 if A else 2; N=2*m-2; C0=d**3-6*(m*m-1)
    ks=[0,int(1e-3*DEN)]
    while ks[-1]<(q-1)*DEN: ks.append(min((q-1)*DEN,int(ks[-1]*growth)+1))
    ks=np.array(ks,dtype=object); a=ks[:-1]; b=ks[1:]
    d1=np.array([int(z)/DEN for z in a]); d2=np.array([int(z)/DEN for z in b]); md=(d1+d2)/2
    muf=q-md; Sf=2*q+2*q*md-md**2; nf=np.minimum(q-d1,np.sqrt(2*q+2*q*d2-d2**2))*(1+1e-12)+1e-12
    mean=-(2+md)/N; pf=(Sf/N+nf*mean)/(mean+nf); pf=np.where(np.isfinite(pf)&(np.abs(pf)<q),pf,0.5)
    pf=np.maximum(pf,-nf*0.9)
    best=[]   # per x: float choice of theta
    Es=[]
    pi=arb.pi(); cosines=[2*(2*pi*j/(m+1)).cos() for j in range(1,m+1)]
    fc=np.array([float(z.mid()) for z in cosines])
    for x in range(X+1):
        c=arb(d+2*m*x); E=sum((f(z,c,A) for z in cosines),arb(0)); Es.append((c,E,f(arb(-q),c,A)))
        cf=float(d+2*m*x); Ef=ff(fc,cf,A).sum(); base=ff(-float(q),cf,A)-ff(-muf,cf,A)+Ef
        vals=[]
        for t in THETA:
            g=lambda l:ff(l,cf,A)+t*w/6*l**3; gp=lambda l:ffp(l,cf,A)+t*w/2*l*l
            sl=(g(pf)-g(-nf))/(pf+nf); ok=gp(-nf)+gp(pf)-2*sl>=0; a2=(gp(pf)-sl)/(pf+nf)
            K=t*w/6*(C0-muf**3)-base+N*g(pf)+gp(pf)*N*(mean-pf)+a2*(Sf-2*pf*N*mean+N*pf*pf)
            v=-K/((1-t)*w) if t<1 else np.where(K>0,-1.,np.inf)
            vals.append(np.where(ok&np.isfinite(v),v,np.inf))
        vals=np.array(vals); best.append(vals)
    out=[]; cum=0
    for i in range(len(a)):
        k1,k2=int(a[i]),int(b[i]); D1=arb(fmpq(k1,DEN)); D2=arb(fmpq(k2,DEN)); mid=arb(fmpq(k1+k2,2*DEN)); h=arb(fmpq(k2-k1,2*DEN))
        ball=D1.union(D2); n=R(nf[i]); p=R(pf[i])
        assert (n>=q-D1) or (n*n>=2*q+2*q*D2-D2*D2)
        assert p+n>0 and p<q
        S=lambda z:2*q+2*q*z-z*z
        def cellmin(F,dF): return F(mid)-h*abs(dF(ball))
        # minorant of l^3
        s=p*p-p*n+n*n; a2=(3*p*p-s)/(p+n); a1=3*p*p-2*p*a2; a0=p**3-a1*p-a2*p*p
        tl=cellmin(lambda z:C0-(q-z)**3+a0*N-a1*(2+z)+a2*S(z), lambda z:3*(q-z)**2-a1+a2*(2*q-2*z))/6
        T=0
        for x in range(X+1):
            c,E,fq=Es[x]
            fmu=cellmin(lambda z:f(z-q,c,A),lambda z:fp(z-q,c,A))
            up=(fq+E-fmu)/w
            cand=[]
            Ub=fl_up(up)
            if x<X:
                order=np.argsort(best[x][:,i]); done=0
                for j in order:
                    if done or not np.isfinite(best[x][j,i]): continue
                    t=fmpq(int(THETA[j]*16),16); tw=arb(t*w/6)
                    g=lambda l:f(l,c,A)+tw*l**3; gp=lambda l:fp(l,c,A)+3*tw*l*l
                    gn,gP,dP=g(-n),g(p),gp(p); sl=(gP-gn)/(p+n)
                    if not (gp(-n)+dP-2*sl>=0): continue
                    done=1; a2=(dP-sl)/(p+n); a1=dP-2*p*a2; a0=gP-a1*p-a2*p*p
                    K=cellmin(lambda z:tw*(C0-(q-z)**3)-fq-E+f(z-q,c,A)+a0*N-a1*(2+z)+a2*S(z),
                              lambda z:3*tw*(q-z)**2+fp(z-q,c,A)-a1+a2*(2*q-2*z))
                    if j==16:
                        if K>0: Ub=0
                        else: done=0
                    else: Ub=min(Ub,fl_up(-K/((1-t)*w)))
            if Ub>=1 and not (tl>Ub): T=max(T,Ub)   # tl>Ub is True only if it is certain
        cum=max(cum,T); 
        if not out or out[-1][1]!=cum: out.append([k2,cum])
        else: out[-1][0]=k2
    return out,len(a)
if __name__=='__main__':
    growth=float(sys.argv[1]); X=int(sys.argv[2])
    for m in map(int,sys.argv[3:]):
        for A in (0,1):
            o,nc=table(m,A,X,growth)
            open(f'tab/{m}_{"DA"[A]}.txt','w').write(f'# m={m} X={X} growth={growth} cells={nc}\n'+''.join(f'{k} {t}\n' for k,t in o))
            print(m,'DA'[A],'cells',nc,'T=0 up to',down(o[0][0]) if o[0][1]==0 else None,'Tmax',o[-1][1],'reached at',down(o[-2][0]),flush=True)
