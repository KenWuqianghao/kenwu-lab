"""Exact heights of long chains with cross relations: driver of chains.cpp, with the Chinese remainder theorem. Integers only.
Build: c++ -O3 -std=c++17 chains.cpp -o chains.bin     Run: python3 chains.py two|three|clock M [M ...]"""
import subprocess, sys, os, math
from fractions import Fraction as Fr
HERE=os.path.dirname(os.path.abspath(__file__))
def isp(n):
    d,s=n-1,0
    while d%2==0: d//=2; s+=1
    for a in (2,3,5,7):
        x=pow(a,d,n)
        if x in (1,n-1): continue
        for _ in range(s-1):
            x=x*x%n
            if x==n-1: break
        else: return False
    return True
def primes(bits):
    out=[];p=2**31-1;t=0
    while t<bits+2:
        if isp(p): out.append(p); t+=30.99
        p-=2
    return out
def heights(m,rel):
    """m: chain lengths; rel: (p,i,q,j) means element i of chain p < element j of chain q. Returns e and e*h lists."""
    n=sum(m); mult=math.factorial(n)
    for x in m: mult//=math.factorial(x)
    ps=primes((mult*n).bit_length())
    inp=f"{len(m)}\n{' '.join(map(str,m))}\n{len(rel)}\n"+''.join('%d %d %d %d\n'%r for r in rel)+f"{len(ps)}\n"+' '.join(map(str,ps))+'\n'
    out=subprocess.run([HERE+'/chains.bin'],input=inp,capture_output=True,text=True,check=True).stdout.split('\n')
    w=len(m)+1; Mod=1; acc=None
    for t,p in enumerate(ps):
        L=out[t*w:(t+1)*w]; vals=[int(L[0].split()[2])]+[int(x) for l in L[1:] for x in l.split()]
        if acc is None: acc=vals; Mod=p; continue
        inv=pow(Mod,-1,p); acc=[a+Mod*((v-a)*inv%p) for a,v in zip(acc,vals)]; Mod*=p
    e=acc[0]; assert 0<e<=mult; h=[];k=1
    for x in m: h.append(acc[k:k+x]); k+=x
    assert sum(map(sum,h))==e*n*(n+1)//2
    for c in h: assert all(b-a>=e for a,b in zip(c,c[1:]))
    return e,h
def eta(m,rel):
    """min |h(x)-h(y)| over incomparable pairs. Valid as 'minimum over successive heights' if that minimum is < 1."""
    e,h=heights(m,rel); a=sorted(x for c in h for x in c); g=min(y-x for x,y in zip(a,a[1:])); assert g<e
    return Fr(g,e),e,h

def family(kind, M):
    if kind == 'two': bottom, m, sw = [(1,1,0,2),(0,2,1,8)], [M,M], (1,0)
    elif kind == 'three': bottom, m, sw = [(0,1,2,1),(0,1,1,9),(1,1,2,3),(1,1,0,7),(2,1,0,4),(2,1,1,4),(1,2,2,12),(1,3,2,13)], [M]*3, (2,1,0)
    else: bottom, m, sw = [(0,1,1,1),(0,1,2,1),(1,1,3,1),(3,1,0,3)], [3*M-1,M,M,(M+1)//2], (0,2,1,3)      # M odd
    return m, bottom+[(sw[q],m[sw[q]]+1-j,sw[p],m[sw[p]]+1-i) for p,i,q,j in bottom]
LIMIT = {'two': Fr(335,374), 'three': Fr(9507679,9713650)}
CLOCK = [[Fr(2,11),Fr(27413,36729),Fr(48148,36729)],[Fr(2428,5247)],[Fr(13,11)],[Fr(31054,36729)]]      # tip means, from check.py
if __name__ == '__main__':
    kind = sys.argv[1]
    for M in map(int, sys.argv[2:]):
        m, rel = family(kind, M); v, e, h = eta(m, rel); n = sum(m); line = f"{kind} M={M} n={n} eta={float(v):.9f}"
        if kind != 'clock': line += f" M*(limit-eta)={float(M*(LIMIT[kind]-v)):.5f}"
        else:
            err = Fr(0); sw = (0,2,1,3)
            for c in range(4):
                a, b = CLOCK[c], [M-x for x in CLOCK[sw[c]]]; s, t = len(a), m[c]+1-len(b)
                for k in range(1, m[c]+1):
                    want = a[k-1] if k <= s else b[m[c]-k] if k >= t else a[-1]+(b[-1]-a[-1])*Fr(k-s, t-s)
                    err = max(err, abs(Fr(M*h[c][k-1], e*(n+1))-want))
            line += f" M*error={float(M*err):.5f}"
        print(line, flush=True)
