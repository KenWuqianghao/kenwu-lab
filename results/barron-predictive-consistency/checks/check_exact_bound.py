"""Certified lower bound of R_{n_j} for the infinite prior of Theorem 1 (R-part included), in exact rational arithmetic; only k_j = k and n = k - j enter,
with all earlier groups assumed at the k_l given. Events: F1 (probability >= 1 - 2^{-j}), earlier groups dead (union bound), later groups + R-tail <= t (Markov).
On them beta >= q_j Z_j/(R_60(K) + t + q_j Z_j), and D >= 2 (beta - 2^{-j})^2 (Pinsker on S*). The mean over K ~ Bin(n,1/2) is exact."""
from fractions import Fraction as F
from math import comb
S=sum(F(1,2**(j*j)) for j in range(1,12)); clo=F(1,2)/(S+F(1,2**140)); chi=F(1,2)/S
def run(j,k,prev):
    n=k-j; G=1
    for i in range(1,j+1): G=G*(2**(n+i)-1)

    den=1
    for i in range(1,j+1): den*=2**i-1
    assert G%den==0; G//=den
    qZ=clo*F(1,2**(j*j))*F(2**(j*n),G)
    p=1-F(1,2**j)
    later=chi*sum(F(1,2**(l*l)) for l in range(j+1,12))+F(1,2**140)+F(1,2**61); t=later*32
    loss=F(1,32)+sum(F(2**l,2**n) for l in prev)          # total probability that is removed
    # R_60(K) as fixed-point upper bounds
    B=1<<(2*n+400)
    cur=[int(F(1,2**(i+2-1))*B*F(i,i+1)**n)+1 for i in range(1,61)]   # K = 0
    out=0; qi=int(qZ*B); ti=int(t*B)+1
    for K in range(n+1):
        g=F(max(0,(qi<<60)//(sum(cur)+60+ti+qi)-(1<<(60-j))),1<<60)
        out+=comb(n,K)*2*g.numerator**2*(2**60//g.denominator)**2
        cur=[(c*(i+2))//i+1 for i,c in zip(range(1,61),cur)]          # K -> K+1 multiplies by (1+a)/(1-a) = (i+2)/i
    EK=F(out,2**(n+120))
    cert=p*EK-2*loss                                       # D-bound <= 2 on the removed part
    print('j=%d k=%d n=%d: P(F1)>=%.4f, mean of the bound %.4f, certified R_n >= %.4f'%(j,k,n,float(p),float(EK),float(cert)))
run(3,4000,[300,900]); run(4,12000,[300,900,4000])
