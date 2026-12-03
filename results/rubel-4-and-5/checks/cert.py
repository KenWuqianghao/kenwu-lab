"""Rubel(5), p=x(x^2-4)(x^2-25). 2-isogeny descent with explicit local obstructions (exhaustive residues only), torsion by #E(F_p).
Upper bound only: every excluded d has a prime p and a precision k such that no primitive (M,e) mod p^k gives a value that can be a square."""
import itertools
from math import gcd
from sympy import factorint, primerange
A=3125; 
def red(a,b):
    for p in factorint(gcd(a,b)):
        while a%p**2==0 and b%p**4==0: a//=p**2; b//=p**4
    return a,b
import sympy as sp
x,t=sp.symbols('x t'); P=sp.Poly(sp.discriminant(sp.expand(x*(x*x-4)*(x*x-25)-t),x),t); c=[int(v) for v in P.all_coeffs()]
assert c[0]==A and c[1]==0 and c[3]==0
B,C=c[2],c[4]; a,b=red(B,A*C); print('disc(p-t) =',A,'t^4 +',B,'t^2 +',C,"  E': Y^2=X(X^2+%d X+%d)"%(a,b))
def val(n,p):
    k=0
    while n%p==0: n//=p; k+=1
    return k
def leaf_ok(c,x0,k,p):
    """can f(x0+p^k*y) (y in Z_p) be a square in Q_p? c = integer coefficients of f in powers of y after the shift (c[0]=f(x0)).
    Exact: if the value is f(x0)+p^L*(anything) with L = min valuation of the varying terms, then the answer is fixed if v(f(x0)) < L."""
    c0=c[0]; L=min((k*i+val(ci,p) if ci else 10**9) for i,ci in enumerate(c) if i>0)
    if c0==0 or val(c0,p)>=L: return None
    v=val(c0,p); r=L-v; u=c0//p**v
    if v%2: return False
    if p==2:
        if r>=3: return u%8==1
        if r==2: return False if u%4!=1 else None
        return None
    return pow(u%p,(p-1)//2,p)==1 if r>=1 else None
def shift(f,x0):
    from math import comb
    n=len(f)-1; return [sum(f[n-j]*comb(j,i)*x0**(j-i) for j in range(i,n+1)) for i in range(n+1)]
def tree(f,x0,k,p,depth):
    """True = no point in the ball x0+p^k Z_p gives a square"""
    c=[ci for ci in shift(f,x0)]; r=leaf_ok(c,x0,k,p)
    if r is False: return True
    if r is True or depth==0: return False
    return all(tree(f,x0+i*p**k,k+1,p,depth-1) for i in range(p))
def obstruct(d,a,b,p,kmax):
    """f(M)=d M^4+a M^2+b/d on the chart e=1 (M in Z_p), and g(e)=b/d e^4+a e^2+d on e in pZ_p"""
    q=b//d
    if tree([d,0,a,0,q],0,0,p,kmax) and all(tree([q,0,a,0,d],p*i,1,p,kmax) for i in range(1)) : return kmax
    return None
def obstruct_inf(d,a,b):
    return d<0 and (b//d)<0 and not (a>0 and a*a-4*b>0)  # crude; negative definite
def sel(a,b,name):
    out=[]; primes=sorted(set(factorint(abs(2*b*(a*a-4*b))))); ds=list(factorint(abs(b)))
    print(name,'a,b =',a,b,'primes',primes)
    for r in range(len(ds)+1):
        for T in itertools.combinations(ds,r):
            for s in (1,-1):
                d=s
                for p in T: d*=p
                if b%d: continue
                if obstruct_inf(d,a,b): print('  d=%d: no real point'%d); continue
                for p in primes:
                    k=obstruct(d,a,b,p,9 if p==2 else 6 if p<40 else 2)
                    if k: print('  d=%d: excluded at p=%d (tree depth limit %d)'%(d,p,k)); break
                else: out.append(d)
    print('  surviving d:',out); return out
S1=sel(a,b,"E'"); S2=sel(-2*a,a*a-4*b,"E''")
assert S1==[1,5] and S2==[1,5569]
print('product',len(S1)*len(S2),'=> rank <=',sp.log(sp.Integer(len(S1)*len(S2)),2)-2)
g=0; cnts=[]
for p in primerange(7,60):
    if (2*b*(a*a-4*b))%p==0: continue
    n=p+1+sum(0 if (v:=(X*(X*X+a*X+b))%p)==0 else (1 if pow(v,(p-1)//2,p)==1 else -1) for X in range(p)); g=gcd(g,n); cnts.append((p,n))
print("#E'(F_p):",cnts,'gcd',g); assert g==2
