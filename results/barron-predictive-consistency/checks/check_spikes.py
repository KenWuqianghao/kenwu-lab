"""Theorem 1 with the R-part, computed. Groups j=1..J with codimension j, q_j=c 2^{-j^2}, R_i for i<=60 (the rest of the R-part has mean 2^{-61} and is left out).
L_n = sum_i r_i (1+a_i)^K (1-a_i)^{n-K} + sum_l q_l Z_l(rho_l), K ~ Bin(n,1/2) and the ranks independent. Groups later than j are set to Z=1 (their
L2 deviation is below 2^{n+j+3-k}) and earlier ones to Z=0 when n >= k_l + 200. Prints R_n (float, difference of E[-log L_n])."""
import numpy as np
from math import lgamma, log, exp
def ranklaw(n,k):              # exact law of the rank deficiency s = k - rho, s <= 200, of n random vectors in F_2^k
    # P(rank r) = 2^{(r-k)(n-r)} prod_{i<r}(1-2^{i-n}) (1-2^{i-k})/(1-2^{i-r}); logs
    out={}
    for r in range(max(0,min(n,k)-60),min(n,k)+1):
        lp=-(k-r)*(n-r)*log(2)
        for i in range(max(0,r-80),r): lp+=np.log1p(-2.0**(i-n))+np.log1p(-2.0**(i-k))-np.log1p(-2.0**(i-r))
        out[r]=exp(lp)
    return out
def logZ(n,k,m,r):
    if k-r<m: return None
    v=m*n*log(2)
    for i in range(1,m+1): v+=(k-r-k)*log(2)+np.log1p(-2.0**(-(k-r-m+i)))-np.log1p(-2.0**(-(k-m+i)))
    return v
c=.5/sum(2.0**(-j*j) for j in range(1,40)); q=lambda j:c*2.0**(-j*j); I=60
i=np.arange(1,I+1); r=2.0**-(i+1.0); a=1/(i+1.0)
def logR(n):
    K=np.arange(n+1); out=np.full(n+1,-np.inf)
    for t in range(I): out=np.logaddexp(out,log(r[t])+K*np.log1p(a[t])+(n-K)*np.log1p(-a[t]))
    return out
def EmlogL(n,j,k,extra=0.0):
    # mean of -log(R + q_j Z_j + later) at n; the groups < j are at 0
    later=sum(q(l) for l in range(j+1,40)); law=ranklaw(n,k); tot=mass=0.0
    K=np.arange(n+1); lp=np.array([lgamma(n+1)-lgamma(x+1)-lgamma(n-x+1) for x in K])-n*log(2); pk=np.exp(lp)
    lR=logR(n)
    for rk,p in law.items():
        z=logZ(n,k,j,rk); lL=np.logaddexp(lR,log(later)); lL=np.logaddexp(lL,log(q(j))+z) if z is not None else lL
        tot+=p*(pk*-lL).sum(); mass+=p
    return tot,mass
ks={1:300,2:900,3:4000,4:20000}
for j,k in ks.items():
    n0=k-j; rows=[]
    vals={n:EmlogL(n,j,k) for n in range(n0-8,n0+14)}
    assert all(abs(m-1)<1e-9 for _,m in vals.values()),[m for _,m in vals.values()]
    Rn={n:vals[n+1][0]-vals[n][0] for n in range(n0-8,n0+13)}
    best=max(Rn,key=Rn.get)
    n=n0; K=np.arange(n+1); pk=np.exp(np.array([lgamma(n+1)-lgamma(x+1)-lgamma(n-x+1) for x in K])-n*log(2))
    R=np.exp(np.minimum(logR(n),50))
    print('j=%d k=%d n_j=%d q_j=%.2e  median R-part/q_j=%.2e  P(R>2^-j q_j)=%.2e | max R_n=%.4f at n-n_j=%+d; R at n_j=%.4f; before (n_j-8) %.4f, after (n_j+12) %.4f'
      %(j,k,n0,q(j),np.interp(.5,np.cumsum(pk),R)/q(j),pk[R>2.0**-j*q(j)].sum(),Rn[best],best-n0,Rn[n0],Rn[n0-8],Rn[n0+12]))
