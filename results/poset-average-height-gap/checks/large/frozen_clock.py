"""Needs numpy 2.0 or later (np.trapezoid). Floating-point test of the schedule lemma, the choice of the primes and the range of the frozen mean with the real parameters, fast chain frozen.
Columns: r; m = number of classes; K/r; max a_i*R (<1); max r|A_i-a_i|/delta (bound 3.5+o(1)); min, max of L; sum of s; min range gamma(q+)-gamma(q-)."""
import numpy as np, math, sys
def g(u): return np.where(u<1e-9,1-u/2,u/np.expm1(np.clip(u,1e-300,700)))
def isprime(n): return n>1 and all(n%d for d in range(2,math.isqrt(n)+1))
def grid(n1,s):
    b=math.log(n1)+5; return np.unique(np.concatenate([np.linspace(0,b+30,6001),b+30+np.geomspace(1e-3,60/s,6001)])),b
def run(w,dl,R):
    r=(w+1)*R; u=1/((w+5)*R)
    sig=np.sort(np.array([j/R+(a+3)*u for j in range(R) for a in range(w)]))[::-1]; n=len(sig)
    tau=0.0; p=0; steps=[]; a=np.zeros(n); Tb=np.zeros(n)
    while p<n:
        q=p
        while q<n and sig[q]-1>tau-1/R: q+=1
        a[p:q]=tau+1-sig[p:q]; Tb[p:q]=tau; p=q; steps.append(tau); tau-=1/(R+p)
    Tst=-tau; Tb+=Tst; K=len(steps); assert a.min()>=-1e-9 and a.max()*R<1+1e-9
    th=dl/(w+1); P=np.rint(a*r/dl).astype(int); cls={}
    for i in range(n):
        if P[i]>=1: cls.setdefault((P[i],int(Tb[i]/th)),[]).append(i)
    used=set(); err=np.abs(a*r/dl)*(P==0); Ls=[]; rng=[]; smax=0
    for key,I in cls.items():
        I=np.array(I); T=Tb[I]; h,e=np.histogram(T,60); s0,_=np.histogram(T,e,weights=T); ok=h>0; TT=s0[ok]/h[ok]; wt=h[ok]
        def ev(s,pts):
            c,b=grid(len(I),s); d=c[:,None]-TT[None]; good=(c>TT.max()+1e-9); Q=np.zeros(len(c))
            Q[good]=np.exp((wt*np.log(-np.expm1(-d[good]))).sum(1)); ph=Q*np.exp(-s*(c-b)); D=np.trapezoid(ph,c)
            return np.array([np.trapezoid(np.where(good,ph*g(np.maximum(c-t,1e-9)),0),c) for t in pts])/D,c,ph
        al=key[0]*dl/r; lo,hi=1e-9,1.0
        if ev(1.0,[T[0]])[0][0]<al: return (r,'no s<=1 for a class')
        for _ in range(50):
            mid=math.sqrt(lo*hi)
            if ev(mid,[T[0]])[0][0]<al: lo=mid
            else: hi=mid
        L=math.ceil(1/hi)
        while not isprime(L) or L in used: L+=1
        used.add(L); Ls.append(L); A,c,ph=ev(1/L,TT); err[I]=np.abs(np.interp(T,TT,A)-a[I])*r/dl
        t=L*math.log(L); cm=np.concatenate([[0],np.cumsum((ph[1:]+ph[:-1])/2*np.diff(c))]); f=ph*c; cf=np.concatenate([[0],np.cumsum((f[1:]+f[:-1])/2*np.diff(c))])
        G=lambda x: np.interp(x,c,cf)/np.interp(x,c,cm); rng.append(G(3*t)-G(t))
    return (r,len(cls),f'{K/r:.3f}',f'{a.max()*R:.3f}',f'{err.max():.3f}',min(Ls),max(Ls),f'{sum(1/x for x in Ls):.3f}',f'{min(rng):.2f}')
print(__doc__)
for w,dl,Rs in((2,1.0,(30,300,3000)),):
    for R in Rs: print(f'w={w} delta={dl}',*run(w,dl,R),flush=True)
