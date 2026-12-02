"""Independent check of the 2-isogeny descent of Theorem 2 (standard library only). Written by a verifier, separately from cert.py."""
from fractions import Fraction as F
from itertools import product,combinations
from math import isqrt,gcd
def det(M):
    M=[[F(x) for x in r] for r in M];n=len(M);s=F(1)
    for i in range(n):
        j=next((j for j in range(i,n) if M[j][i]),None)
        if j is None:return F(0)
        if j!=i:M[i],M[j]=M[j],M[i];s=-s
        s*=M[i][i]
        for k in range(i+1,n):
            q=M[k][i]/M[i][i]
            for l in range(i,n):M[k][l]-=q*M[i][l]
    return s
def disc_t(t):  # Sylvester resultant of p-t and p'
    f=[1,0,-29,0,100,-t];g=[5,0,-87,0,100]
    M=[[0]*i+f+[0]*(3-i) for i in range(4)]+[[0]*i+g+[0]*(4-i) for i in range(5)]
    return det(M)     # (-1)^(5*4/2)=+1, monic
A,B,C=3125,-600194092,3111696000000
assert all(disc_t(t)==A*t**4+B*t*t+C for t in range(-5,6)); print("D(t) ok at 11 points (degree 4 in t)")
roots=[0,2,-2,5,-5];pr=1
for x,y in combinations(roots,2):pr*=(x-y)**2
assert pr==C
a,b=F(B,4),F(A*C,16);assert a.denominator==b.denominator==1;a,b=int(a),int(b)
a2,b2=-2*a,a*a-4*b
def fac(n):
    n=abs(n);r={};p=2
    while p*p<=n:
        while n%p==0:r[p]=r.get(p,0)+1;n//=p
        p+=1
    if n>1:r[n]=1
    return r
print("a,b",a,b,fac(b),"b''",b2,fac(b2))
bad=sorted(set(fac(2*b*b2)));print("bad",bad)
def val(n,p):
    k=0
    while n%p==0:n//=p;k+=1
    return k
def hilb(x,y,p):
    if p=='inf':return -1 if x<0 and y<0 else 1
    i,j=val(x,p),val(y,p);u,v=x//p**i,y//p**j
    if p==2:
        e=lambda w:((w-1)//2)%2
        o=lambda w:((w*w-1)//8)%2
        return -1 if (e(u)*e(v)+i*o(v)+j*o(u))%2 else 1
    leg=lambda w:1 if pow(w%p,(p-1)//2,p)==1 else -1
    r=1
    if i%2 and j%2:r*=leg(-1)
    if i%2:r*=leg(v)
    if j%2:r*=leg(u)
    return r
def issq(n,p):
    if n==0:return None
    if p=='inf':return n>0
    i=val(n,p);u=n//p**i
    if i%2:return False
    return u%8==1 if p==2 else pow(u%p,(p-1)//2,p)==1
def gens(p):
    if p=='inf':return [-1]
    if p==2:return [-1,2,5]
    n=next(n for n in range(2,p) if pow(n,(p-1)//2,p)!=1);return [n,p]
def vec(n,p): # coordinate vector of class of n, via Hilbert symbols with generators (nondegenerate)
    return tuple(hilb(n,g,p) for g in gens(p))
import random
random.seed(5)
def local_image(aa,bb,p,cap):
    """lower bound by exhibited local points x=num/den; returns {class: exhibited integer x-class}"""
    im={vec(1,p):1, vec(bb,p):bb}
    tries=0
    while tries<cap:
        tries+=1
        if p=='inf':
            num=random.choice([1,-1])*random.randint(1,10**random.randint(1,18));den=1
        else:
            num=random.choice([1,-1])*random.randint(1,10**12)*p**random.randint(0,14);den=p**random.randint(0,6)
        # x=num/den ; x(x^2+aa x+bb)= num(num^2+aa num den+bb den^2)/den^3 ; square class = num*den*(...)
        v=num*den*(num*num+aa*num*den+bb*den*den)
        if v and issq(v,p):
            im.setdefault(vec(num*den,p),num*den)
    # close under group law: classes multiply (image is a subgroup)
    ch=True
    while ch:
        ch=False
        for x,y in product(list(im.values()),repeat=2):
            if vec(x*y,p) not in im:im[vec(x*y,p)]=x*y;ch=True
    return im
ims={}
for p in ['inf']+bad:
    I1=local_image(a,b,p,60000);I2=local_image(a2,b2,p,60000)
    tot=2**len(gens(p));orth=all(hilb(x,y,p)==1 for x in I1.values() for y in I2.values())
    ims[p]=(I1,I2)
    print(p,"|im|",len(I1),"|im''|",len(I2),"product",len(I1)*len(I2),"|Qp*/sq|",tot,"orthogonal",orth, "EXACT" if len(I1)*len(I2)==tot and orth else "NOT EXACT")
    print("    reps",sorted(I1.values(),key=abs),sorted(I2.values(),key=abs))
# Selmer: d squarefree supported on ALL bad primes (not only those dividing b)
def selmer(which,places,show=False,exc=None):
    S=[]
    for s in (1,-1):
        for r in range(len(bad)+1):
            for T in combinations(bad,r):
                d=s
                for q in T:d*=q
                w=[]
                for p in places:
                    other=ims[p][1-which]
                    y=next((y for y in other.values() if hilb(d,y,p)==-1),None)
                    if y is not None:w.append((p,y))
                if not w:S.append(d)
                elif show:print("   d=%d excluded by symbol (d,y)_v=-1 at"%d,w[:2])
    return S
pl=['inf']+bad
s1,s2=selmer(0,pl),selmer(1,pl);print("Sel E' (all 2^8 d on all bad primes):",s1," Sel E'':",s2);assert s1==[1,5] and s2==[1,5569]
# --- second own method: pure brute force mod p^K of N^2 = dM^4+aM^2e^2+(b/d)e^4
def brute(d,aa,bb,p,K):
    """True if there is NO primitive solution mod p^K (exhaustive)"""
    m=p**K;q=bb//d;sq={i*i%m for i in range(m)}
    return not any((d*pow(x,4,m)+aa*x*x+q)%m in sq for x in range(m)) and not any((d+aa*e*e+q*pow(e,4,m))%m in sq for e in range(0,m,p))
def run(aa,bb,name):
    surv=[];ps=list(fac(bb))
    for r in range(len(ps)+1):
        for T in combinations(ps,r):
            for s in(1,-1):
                d=s
                for q in T:d*=q
                if aa<0 and bb>0 and d<0:continue   # negative definite
                for p in bad:
                    Ks={2:[4,8,12],3:[3,6,8],5:[3,6],7:[2,4,5],11:[2,4],31:[2,3]}.get(p,[1])
                    K=next((K for K in Ks if brute(d,aa,bb,p,K)),None)
                    if K:print("  ",name,"d=%d no solution mod %d^%d"%(d,p,K));break
                else:surv.append(d)
    print(name,"survivors",surv);return surv
assert run(a,b,"E'")==[1,5] and run(a2,b2,"E''")==[1,5569]
