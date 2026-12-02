"""Theorem 3(a), Monte Carlo: one group 1 + a w_v, all v != 0 in F_2^k. Fraction of runs where some Lambda_v reaches N = 2^k - 1 at a time <= t_j."""
import numpy as np
rng=np.random.default_rng(5); a=.5; I=.5*((1+a)*np.log(1+a)+(1-a)*np.log(1-a))
for k in (6,9,12,14):
    N=2**k-1; T=int(np.ceil(2*np.log(N)/I)); runs=200; hit=0; first=[]; maxb=[]
    v=np.arange(1,2**k)
    for _ in range(runs):
        S=np.zeros(N); mb=0
        for t in range(1,T+1):
            x=int(rng.integers(2**k)); par=np.bitwise_count(v&x)&1
            S+=np.where(par==0,np.log1p(a),np.log1p(-a)); Z=np.exp(S).mean(); mb=max(mb,np.exp(S.max())/N/(.5*Z*1+.5+1e-300)*.5)
            if S.max()>=np.log(N): hit+=1; first.append(t); break
        maxb.append(mb)
    print('k=%d T=%d hit fraction %.3f (proof: limit >= 1/3), mean hit time %.1f, log N/I=%.1f, min time log N/log(1+a)=%.1f, median max beta %.3f'%(k,T,hit/runs,np.mean(first),np.log(N)/I,np.log(N)/np.log1p(a),np.median(maxb)))
