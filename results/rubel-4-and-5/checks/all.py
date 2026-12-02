"""All computations that PROOF.md uses. Plain Python (integers and Fractions; floats only where the margin is stated). Run: python3 checks/all.py"""
from fractions import Fraction as F
from math import isqrt, gcd, log, sqrt
f=lambda x: x**3+35*x**2-900
FF=lambda X,Z: X**4+7200*X*Z**3+126000*Z**4
GG=lambda X,Z: 4*Z*(X**3+35*X*X*Z-900*Z**3)
def sq(q): q=F(q); return q>=0 and isqrt(q.numerator)**2==q.numerator and isqrt(q.denominator)**2==q.denominator
def rt(q): q=F(q); return F(isqrt(q.numerator),isqrt(q.denominator))
def add(P,Q):
    if P is None: return Q
    if Q is None: return P
    if P[0]==Q[0]:
        if P[1]+Q[1]==0: return None
        l=(3*P[0]**2+70*P[0])/(2*P[1])
    else: l=(Q[1]-P[1])/(Q[0]-P[0])
    x=l*l-35-P[0]-Q[0]; return (x,l*(P[0]-x)-P[1])
neg=lambda P: None if P is None else (P[0],-P[1])
def mul(n,P):
    if n<0: return mul(-n,neg(P))
    R=None
    for _ in range(n): R=add(R,P)
    return R
G1,G2=(F(-10),F(40)),(F(-30),F(-60))
assert all(p[1]**2==f(p[0]) for p in (G1,G2))
# ---- step 3 constants
C1=(log(2**10*9*25)-log(0.85))/3; C2=log(12.75)/3
W=2*log(34.24/5.52*120)/3+log(34.24/16)
assert 4.170<C1<4.171 and 0.848<C2<0.849 and W<5.170
e=(W+C1+C2)/2; B=9*e
assert B<45.86; print(f'c1={C1:.5f} c2={C2:.5f} W={W:.5f} e={e:.5f} 9e={B:.5f}')
lH=lambda x: log(max(abs(x.numerator),16*x.denominator))
def hh(P,k=7):                       # interval for the canonical height
    x=P[0]
    for _ in range(k): x=F(FF(x.numerator,x.denominator),GG(x.numerator,x.denominator))
    v=lH(x); return ((v-C1)/4**k,(v+C2)/4**k)
# sanity: gcd and size claims on many points
pts=[p for m in range(-9,10) for n in range(-9,10) if (p:=add(mul(m,G1),mul(n,G2)))]
gs=set()
for x,_ in pts:
    X,Z=x.numerator,x.denominator; g=gcd(FF(X,Z),GG(X,Z)); gs.add(g); assert (2**10*225)%g==0
    r=F(max(abs(FF(X,Z)),16*abs(GG(X,Z))),max(abs(X),16*Z)**4); assert F(85,100)<=r<=F(1275,100)
print('C0 sanity: gcds that occur',sorted(gs))
# ---- C1: all points with H(x)=max(|X|,16Z)<=78
tab=[]
for d in (1,2):
    for X in range(-78,79):
        if gcd(X,d)==1 and max(abs(X),16*d*d)<=78 and sq(f(F(X,d*d))): tab.append(F(X,d*d))
name={}
for m in range(-9,10):
    for n in range(-9,10):
        p=add(mul(m,G1),mul(n,G2))
        if p and (p[0] not in name): name[p[0]]=(m,n)
print('C1: limit exp(0.19+c1) =',2.718281828459045**(0.19+C1)); 
for x in tab: print('   x =',x,' y = +-',rt(f(x)),' (m,n) = +-',name[x],' hh in [%.4f, %.4f]'%hh((x,0)))
assert {x:tuple(v*(1 if name[x]>(0,0) else -1) for v in name[x]) for x in tab}=={F(-34):(3,0),F(-30):(0,1),F(-26):(1,2),F(-15):(2,-1),F(-10):(1,0),F(-6):(2,1),F(5):(2,2),F(6):(1,-1),F(10):(2,0),F(30):(1,1),F(50):(0,2),F(74):(2,-2),F(-75,4):(4,1),F(-51,4):(0,3)}
# ---- C2: heights
h1,h2,h12=hh(G1,9),hh(G2,9),hh(add(G1,G2),9)
I=((h12[0]-h1[1]-h2[1])/2,(h12[1]-h1[0]-h2[0])/2)
print('C2: hh(G1)',h1,'hh(G2)',h2,'<G1,G2>',I)
rl=h1[0]*h2[0]-max(t*t for t in I); rh=h1[1]*h2[1]
print('   Reg >=',rl,' hh(G1)hh(G2) <=',rh,' index^2 <=',rh/(0.75*0.19**2)); assert rh/(0.75*0.19**2)<4
M=int(sqrt((B+0.1)*h2[1]/rl)); N=int(sqrt((B+0.1)*h1[1]/rl)); print('   box |m|<=',M,'|n|<=',N)
# ---- C3: enumeration
assert (M,N)==(15,10) and 0.19708<h1[0]<h1[1]<0.19711 and 0.43562<h2[0]<h2[1]<0.43565 and -0.07422<I[0]<I[1]<-0.07418 and rl>0.0803 and rh<0.0859; M,N=23,16              # larger than the box above: it also covers the first version of the proof (bound 92)
cnt=0; hits=[]; R={m:mul(m,G1) for m in range(-M,M+1)}; S={n:mul(n,G2) for n in range(-N,N+1)}
for m in R:
    for n in S:
        P=add(R[m],S[n])
        if P is None: assert m==n==0; continue
        cnt+=1
        if sq(f(-P[0])): hits.append((m,n,P[0]))
print('C3: points',cnt,'hits',len(hits)); assert cnt==1550 and len(hits)==12 and {abs(x) for _,_,x in hits}=={6,10,30}; roots=set()
for m,n,x in hits:
    s=60/x; a,b=rt(140-s*s+240/s),rt(140-s*s-240/s)
    r=tuple(sorted([(s+a)/2,(s-a)/2,(-s+b)/2,(-s-b)/2])); roots.add(r)
    print('  ',m,n,'x',x,'s',s)
print('   root sets',[[str(t) for t in r] for r in roots]); assert roots=={(-7,-3,1,9)}
