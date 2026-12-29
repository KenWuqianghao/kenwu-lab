"""Constants and polynomial inequalities of the hand proof (sections on E_c, m=4, m>=121). Exact rationals; arb balls only for E_d."""
import sys
from fractions import Fraction as F
from math import isqrt
from flint import arb, ctx, fmpq_poly, fmpq
ctx.prec=128; bad=0
def ck(name,ok,info=''):
    global bad; bad+=not ok; print(('ok   ' if ok else 'FAIL ')+name,info)
def sup(x,n=6):   # rational upper bound for sqrt(x), n decimals
    s=10**n; k=isqrt(x.numerator*s*s//x.denominator)+1; r=F(k,s); assert r*r>=x; return r
q0=F(120); r0=F(10954,1000); ck('10.954^2 <= 120',r0*r0<=q0)
# E_d
def pw(n,k):      # sum of (2cos(2 pi j/n))^k over j=1..n-1, from binomial coefficients
    from math import comb
    return n*sum(comb(k,i) for i in range(k+1) if (k-2*i)%n==0)-2**k
ck('power sums 3..6 of 2cos for 7<=n<=126',all((pw(n,3),pw(n,4),pw(n,5),pw(n,6))==(-8,6*n-16,-32,20*n-64) for n in range(7,127)))
A=lambda d:F(6*d-16,d)-F(32,d*d)+F(20*d-64,d*d*(d-2)); D=lambda d:F(6*d-16,4*d)-F(32,5*d*d)+F(20*d-64,6*d*d*(d-2))
ck('closed forms of the bounds for E_d (d=7..200)',all(A(d)==6-F(4*(4*d-5),d*(d-2)) and D(d)==F(3,2)-F(2*(30*d*d-37*d-16),15*d*d*(d-2)) for d in range(7,201)),'(a rational identity of low degree)')
def E(m,crit):
    d=m+1; t=arb(0)
    for j in range(1,m+1):
        l=2*(2*arb.pi()*j/(m+1)).cos(); u=l/d
        t+=l**4/(d-l) if crit=='A' else arb(d)**3*(-(1-u).log()-u-u*u/2-u**3/3)
    return t
for crit,w in (('D',2),('A',6)):
    v=[E(m,crit)/w for m in range(5,126)]; ck(f'E_d < w for 5<=m<=125, {crit}',all(x<1 for x in v),'max E_d/w = '+max(v,key=lambda x:float(x.mid())).str(6))
# m=4: products over one cycle C_a of (s+l), l=2cos(2 pi j/a), as polynomials in s=z+1/z
Z=[fmpq_poly([2]),fmpq_poly([0,1])]
for k in range(2,9): Z.append(Z[1]*Z[-1]-Z[-2])
P0=(Z[3]+2)*(Z[5]+2); P1=Z[8]-2; P2=(Z[4]-2)**2
ck('m=4: P0-P1 = Z2+2Z3+2Z5+6',P0-P1==Z[2]+2*Z[3]+2*Z[5]+6); ck('m=4: P0-P2 = Z2+2Z3+4Z4+2Z5-2',P0-P2==Z[2]+2*Z[3]+4*Z[4]+2*Z[5]-2)
s6=fmpq_poly([6,1])
for nm,Pi in (('C8',P1),('C4+C4',P2)):
    d1=(P0-Pi)(s6); d2=(Pi.derivative()*P0-P0.derivative()*Pi)(s6); ck(f'm=4: {nm}, D and A, all coefficients in s-6 positive',all(c>0 for c in d1.coeffs()) and all(c>0 for c in d2.coeffs()))
# m>=121, step 1.  delta^2 < K(1+delta) => delta < d if d^2 >= K(1+d) (the quadratic is increasing at its positive root)
r1=lambda K,d: d*d>=K*(1+d)
d1=F(16958,10000); ck('step 1: delta < 1.6958',r1(F(128)/q0,d1))
nu=F(21197,100000); ck('step 1: nu/q <= .21197',2*(1+d1)/q0<=nu*nu); mu=1-d1/q0; ck('step 1: mu/q >= .98586',mu>=F(98586,100000)); mu=F(98586,100000)
br=mu*mu+(1+mu)*(1-nu); ck('step 1: bracket >= 2.5368 q^2',br>=F(25368,10000),float(br)); d2=F(4985,10000); ck('step 1: delta < .4985',r1(128/F(25368,10000)**2/q0,d2),float(128/F(25368,10000)**2))
# step 2: delta < phi(delta) = (2(1+delta))^(3/2)/(r(5/4-3delta/q)); squares are compared
ch=[d2]+[F(x,10000) for x in (3828,3385,3221,3161,3140)]
for a,b in zip(ch,ch[1:]): ck(f'step 2: phi({float(a)}) <= {float(b)}',(2*(1+a))**3<=b*b*q0*(F(5,4)-3*a/q0)**2,'phi = %.6f'%(float((2*(1+a))**3/q0)**.5/float(F(5,4)-3*a/q0)))
a=ch[-1]; ck('step 2: delta r <= 3.43',(2*(1+a))**3<=F(343,100)**2*(F(5,4)-3*a/q0)**2,'%.6f'%(float((2*(1+a))**3)**.5/float(F(5,4)-3*a/q0)))
ck('step 2: 3.43/2 (1+1/q) <= 1.7293',F(343,200)*(1+1/q0)<=F(17293,10000),float(F(343,200)*(1+1/q0))); ck('step 2: 7/24*3.43 <= 1.0005',F(7,24)*F(343,100)<=F(10005,10000),float(F(7,24)*F(343,100)))
# step 3: polynomials in r; r=10.954+y, all coefficients in y positive
r=fmpq_poly([0,1]); q=lambda a,b: fmpq(a,b); R=q(10005,10000)*r**3; Zz=1+q(32293,10000)*r; X=2+q(49586,10000)*r; sh=fmpq_poly([q(10954,1000),1])
ck('1.5+1.7293=3.2293, 2*1.7293+1.5=4.9586',F(3,2)+F(17293,10000)==F(32293,10000) and 2*F(17293,10000)+F(3,2)==F(49586,10000))
for nm,p in {'(i)   1.5r(r^2-2-3.2293r) - 1 - 1.0005r^3':q(3,2)*r*(r**2-2-q(32293,10000)*r)-1-R,
 '(i)   (r^2-2-1.7293r) - 3r (interval not empty)':r**2-2-q(47293,10000)*r,
 '(ii)  (5/12)r^2 - 3 - 3.2293r':q(5,12)*r**2-3-q(32293,10000)*r,
 '(iii) r^2-4-8.1879r':r**2-4-q(81879,10000)*r,
 '(iii) 2r(r^2-2-5.2293r) - 1.0005r^3':2*r*(r**2-2-q(52293,10000)*r)-R,
 '(iii) (2+4.9586r)(r^2-4-8.1879r) - 1.0005r^3':X*(r**2-4-q(81879,10000)*r)-R,
 '(iii) r^2-2-5.2293r':r**2-2-q(52293,10000)*r,
 '(iii) 1.5r(r^2-1-3.5r) - 1.0005r^3':q(3,2)*r*(r**2-1-q(7,2)*r)-R,
 '(iii) (1+3.2293r)(r^2-2-5.2293r) - 1.0005r^3':Zz*(r**2-2-q(52293,10000)*r)-R,
 '(iii) (5/12)r^2 - 1 - 3.5r':q(5,12)*r**2-1-q(7,2)*r}.items():
    c=p(sh).coeffs(); ck('step 3 '+nm+' > 0',all(x>0 for x in c),'value at 10.954: %.4f'%(int(c[0].p)/int(c[0].q)))
print('hand proof constants ->','PASS' if not bad else 'FAIL'); sys.exit(bad>0)
