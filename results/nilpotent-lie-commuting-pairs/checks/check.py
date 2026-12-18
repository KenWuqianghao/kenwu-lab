"""Checks for "Commuting pairs in finite nilpotent Lie algebras" (A. Mann 1999, Question L).
Standard library, exact arithmetic. Run from the result folder: python3 -I checks/check.py"""
import itertools, random
from fractions import Fraction as F
def rank(M,p):
    M=[r[:] for r in M]; r=0; n=len(M[0]) if M else 0
    for k in range(n):
        s=next((i for i in range(r,len(M)) if M[i][k]%p),None)
        if s is None: continue
        M[r],M[s]=M[s],M[r]; iv=pow(M[r][k],-1,p); M[r]=[a*iv%p for a in M[r]]
        for i in range(r+1,len(M)):
            c=M[i][k]
            if c: M[i]=[(a-c*b)%p for a,b in zip(M[i],M[r])]
        r+=1
    return r
def struct(n,br,p):
    c=[[[0]*n for _ in range(n)] for _ in range(n)]
    for (i,j),v in br.items():
        for k,a in v.items(): c[i][j][k]=a%p; c[j][i][k]=-a%p
    return c
def mul(c,u,v,p):
    n=len(c); r=[0]*n
    for i in range(n):
        if u[i]:
            for j in range(n):
                if v[j]:
                    m=u[i]*v[j]
                    for k in range(n): r[k]+=m*c[i][j][k]
    return [t%p for t in r]
def lie_ok(c,p):
    n=len(c); e=[[int(i==j) for j in range(n)] for i in range(n)]
    for i,j,k in itertools.product(range(n),repeat=3):
        s=[mul(c,c[i][j],e[k],p),mul(c,c[j][k],e[i],p),mul(c,c[k][i],e[j],p)]
        if any(sum(t)%p for t in zip(*s)): return False
    return all(not any(c[i][i]) for i in range(n))
def nclass(c,p):
    n=len(c); e=[[int(i==j) for j in range(n)] for i in range(n)]; cur=e; k=0
    while cur:
        k+=1; new=[]
        for u in cur:
            for v in e:
                w=mul(c,u,v,p)
                if any(w) and rank(new+[w],p)>len(new): new.append(w)
        cur=new
        if k>n: return None
    return k
def cm_direct(c,p):
    n=len(c); t=0
    for x in itertools.product(range(p),repeat=n):
        M=[[sum(x[i]*c[i][j][k] for i in range(n) if x[i])%p for k in range(n)] for j in range(n)]
        t+=p**(n-rank(M,p))
    return t
def q_dual(c,p):
    n=len(c); used=sorted({k for i in range(n) for j in range(n) for k in range(n) if c[i][j][k]}); s=F(0)
    for f in itertools.product(range(p),repeat=len(used)):
        M=[[sum(a*c[i][j][k] for a,k in zip(f,used) if a)%p for j in range(n)] for i in range(n)]
        s+=F(1,p**rank(M,p))
    return s*p**(n-len(used))
def fam(p):
    x=0; a=lambda i:1+i; b=lambda i:1+p+i; c1=2*p+1; c2=2*p+2; br={}
    for i in range(p-1): br[x,a(i)]={a(i+1):1}; br[x,b(i)]={b(i+1):1}
    br[x,c1]={c2:1}
    for i in range(p): br[a(i),b(p-1-i)]={c1:(-1)**i}
    for i in range(1,p): br[a(i),b(p-i)]={c2:(-1)**(i+1)*i}
    return struct(2*p+3,br,p)
def free_nil(d,cl,p):
    """free nilpotent Lie algebra inside the free associative algebra; structure constants in a graded basis"""
    W=[w for l in range(1,cl+1) for w in itertools.product(range(d),repeat=l)]; ix={w:i for i,w in enumerate(W)}
    def com(u,v):
        r={}
        for s,a in u.items():
            for t,b in v.items():
                if len(s)+len(t)<=cl:
                    r[s+t]=(r.get(s+t,0)+a*b)%p; r[t+s]=(r.get(t+s,0)-a*b)%p
        return {k:z for k,z in r.items() if z}
    basis=[]; piv=[]   # reduced rows with coordinates in the basis
    def reduce(u):
        u=dict(u); co={}
        for idx,(pw,row) in enumerate(piv):
            z=u.get(pw,0)
            if z:
                co[idx]=z
                for k,a in row.items():
                    t=(u.get(k,0)-z*a)%p
                    if t: u[k]=t
                    else: u.pop(k,None)
        return u,co
    def add(u):
        r,_=reduce(u)
        if r:
            pw=min(r,key=lambda w:ix[w]); iv=pow(r[pw],-1,p); piv.append((pw,{k:a*iv%p for k,a in r.items()})); basis.append(piv[-1][1]); return True
    gens=[{(i,):1} for i in range(d)]; layers=[]
    for g in gens: add(g)
    layers.append(list(range(d))); 
    for l in range(2,cl+1):
        st=len(basis)
        for g in gens:
            for i in layers[-1]: add(com(g,basis[i]))
        layers.append(list(range(st,len(basis))))
    n=len(basis); c=[[[0]*n for _ in range(n)] for _ in range(n)]
    for i in range(n):
        for j in range(n):
            r,co=reduce(com(basis[i],basis[j])); assert not r
            for k,a in co.items(): c[i][j][k]=a
    return c,layers
def quotient(c,layers,keep,p,rng):
    """quotient by a random central ideal: keep `keep` random functionals on the top layer"""
    top=layers[-1]; low=top[0]; n=len(c)
    while True:
        Q=[[rng.randrange(p) for _ in top] for _ in range(keep)]
        if rank(Q,p)==keep: break
    m=low+keep; d=[[[0]*m for _ in range(m)] for _ in range(m)]
    for i in range(low):
        for j in range(low):
            for k in range(low): d[i][j][k]=c[i][j][k]
            for r in range(keep): d[i][j][low+r]=sum(Q[r][t]*c[i][j][top[t]] for t in range(len(top)))%p
    return d
ok=True
def T(name,v):
    global ok; ok&=bool(v); print('ok  ' if v else 'BAD ',name)
small=struct(7,{(0,1):{3:1},(0,2):{4:1},(1,4):{5:1},(2,3):{5:1},(0,5):{6:1},(3,4):{6:1}},2)
T('p=2 example: Lie algebra of class 4, cm=2368=18.5*128',lie_ok(small,2) and nclass(small,2)==4 and cm_direct(small,2)==2368)
for p in (2,3,5,7):
    c=fam(p); T(f'L_{p}: dim {2*p+3}, Jacobi, class {p+2}',lie_ok(c,p) and nclass(c,p)==p+2)
    pred=p**(2*p-1)+p**3+2*p*p-2*p-2+F(1,p); T(f'L_{p}: formula {pred} is not an integer',pred.denominator==p)
    if p<=3:
        v=F(cm_direct(c,p),p**(2*p+3)); T(f'L_{p}: direct count cm/|L| = {v}',v==pred); T(f'L_{p}: dual sum agrees',q_dual(c,p)==v)
rng=random.Random(1)
for p,d,keeps,rep in ((2,3,(1,2,3,4),12),(3,2,(1,2,3),4)):
    c,lay=free_nil(d,p+1,p); n=len(c)
    good=lie_ok(c,p) and nclass(c,p)==p+1 and q_dual(c,p).denominator==1
    for k in keeps:
        for _ in range(rep):
            e=quotient(c,lay,k,p,rng); good&=lie_ok(e,p) and nclass(e,p)==p+1 and q_dual(e,p).denominator==1
    T(f'part (b), p={p}: free class-{p+1} algebra on {d} generators (dim {n}) and random quotients give integers',good)

# --- the orbit of the proof of Theorem 2, p = 2 and p = 3 ---
def ad(c,x,p):
    n=len(c); return [[sum(x[i]*c[i][j][k] for i in range(n) if x[i])%p for k in range(n)] for j in range(n)]   # row j = [x,e_j]
def mm(A,B,p): return [[sum(a*B[i][k] for i,a in enumerate(r) if a)%p for k in range(len(B[0]))] for r in A]
def Ex(c,x,p):   # rows = images of the basis; sum_{i<p} D^i/i!
    n=len(c); D=ad(c,x,p); P=[[int(i==j) for j in range(n)] for i in range(n)]; E=[r[:] for r in P]; f=1
    for i in range(1,p):
        P=mm(P,D,p); f=f*i%p; iv=pow(f,-1,p); E=[[(a+iv*b)%p for a,b in zip(r,s)] for r,s in zip(E,P)]
    return E
def comp(f,M,p): return tuple(sum(a*b for a,b in zip(f,r))%p for r in M)          # f o M
def orbit_test(c,w,p,rng,reps):
    """c graded with weights w, class p+1. Checks (i) E_x automorphism, (ii) E_x E_y = E_K + r, r: L -> L_{p+1}, r(L_2) = 0,
    (iii) the orbit O = {f o E_x} + V has |V| |L:W'| >= |L:R_f| elements and is closed under the group."""
    n=len(c); top=[i for i in range(n) if w[i]==p+1]; one=[i for i in range(n) if w[i]==1]
    for _ in range(40):
        x=[rng.randrange(p) for _ in range(n)]; y=[rng.randrange(p) for _ in range(n)]; A=Ex(c,x,p); B=Ex(c,y,p)
        u=[rng.randrange(p) for _ in range(n)]; v=[rng.randrange(p) for _ in range(n)]; im=lambda z,M:[sum(a*M[i][k] for i,a in enumerate(z))%p for k in range(n)]
        if im(mul(c,u,v,p),A)!=mul(c,im(u,A),im(v,A),p): return False
        K=[(a+b)%p for a,b in zip(x,y)]
        if p==3: K=[(a+pow(2,-1,p)*b)%p for a,b in zip(K,mul(c,x,y,p))]
        G=Ex(c,K,p); r=[[(a-b)%p for a,b in zip(s,t)] for s,t in zip(mm(B,A,p),G)]       # E_x E_y: first E_y, then E_x
        if any(r[j][k] for j in range(n) for k in range(n) if w[j]>1 or w[k]<p+1): return False
    for _ in range(reps):
        f=tuple(rng.randrange(p) for _ in range(n))
        span=any(f[k] for k in top)                       # f o Hom(L/L_2, L_{p+1}) = all functionals on weight 1, or 0
        Vn=p**len(one) if span else 1
        key=(lambda g:tuple(g[i] for i in range(n) if w[i]>1)) if span else (lambda g:g)
        reps_={}; 
        for x in itertools.product(range(p),repeat=n-len(top)):   # L_{p+1} is central, so E_x depends on x mod L_{p+1}
            g=comp(f,Ex(c,list(x)+[0]*len(top),p),p); reps_[key(g)]=g
        size=Vn*len(reps_); idx=p**rank([[sum(a*b for a,b in zip(f,c[i][j]))%p for j in range(n)] for i in range(n)],p)
        if size<idx or size%idx: return False
        W=0                                               # w mod L_{p+1} with f o D_w in V; (eq. (2)): the same as f o E_w in f + V
        for x in itertools.product(range(p),repeat=n-len(top)):
            x=list(x)+[0]*len(top); g=comp(f,ad(c,x,p),p); inW=not any(key(g)); W+=inW
            if inW!=(key(comp(f,Ex(c,x,p),p))==key(f)): return False
        if size*W!=Vn*p**(n-len(top)): return False       # |orbit| = |V| |L:W|
        gs=list(reps_.values())
        for _ in range(60):
            if key(comp(rng.choice(gs),Ex(c,[rng.randrange(p) for _ in range(n)],p),p)) not in reps_: return False
    return True
for p,d,keep,reps in ((2,2,None,8),(2,3,2,4),(3,2,None,3)):
    c,lay=free_nil(d,p+1,p)
    if keep: c=quotient(c,lay,keep,p,rng); lay=lay[:-1]+[lay[-1][:keep]]
    w=[0]*len(c)
    for k,l in enumerate(lay):
        for i in l: w[i]=k+1
    T(f'proof of Theorem 2, p={p}, {d} generators, dim {len(c)}: E_x automorphism, product formula, orbit closed, |orbit| a multiple of |L:R_f|',orbit_test(c,w,p,rng,reps))
# --- all nilpotent Lie algebras over F_2 of dimension <= 6, as iterated central extensions (with repeats) ---
def basis(vs):
    B=[]
    for v in vs:
        for b in B: v=min(v,v^b)
        if v: B=[min(b,b^v) for b in B]+[v]; B.sort(reverse=True)
    return B
def nilpotent_f2(D):
    """brackets b[i][j] = bitmask. Each nilpotent algebra of dimension n+1 is an extension of one of dimension n by a 2-cocycle w
    (an alternating form with w([x,y],z)+w([y,z],x)+w([z,x],y)=0); w matters only modulo coboundaries g([x,y])."""
    level=[((0,),)]
    for n in range(1,D+1):
        yield n,level
        if n==D: return
        prs=list(itertools.combinations(range(n),2)); ix={}
        for k,(i,j) in enumerate(prs): ix[i,j]=ix[j,i]=1<<k
        nxt=[]
        for b in level:
            eq=[]
            for x,y,z in itertools.combinations(range(n),3):
                e=0
                for u,v,t in ((x,y,z),(y,z,x),(z,x,y)):
                    for k in range(n):
                        if b[u][v]>>k&1 and k!=t: e^=ix[k,t]
                eq.append(e)
            eq=basis(eq); piv=[e.bit_length()-1 for e in eq]; free=[k for k in range(len(prs)) if k not in piv]
            ker=[]                                        # cocycles: kernel of the equations (eq is fully reduced)
            for k in free: ker.append((1<<k)|sum(1<<q for e,q in zip(eq,piv) if e>>k&1))
            cb=basis([sum(ix[i,j] for i,j in prs if b[i][j]>>g&1) for g in range(n)])
            H=[]; B=cb
            for v in ker:
                B2=basis(B+[v])
                if len(B2)>len(B): H.append(v); B=B2
            for m in range(1<<len(H)):
                w=0
                for k,h in enumerate(H):
                    if m>>k&1: w^=h
                nxt.append(tuple(tuple((b[i][j]|((w&ix[i,j]!=0)<<n)) if i!=j else 0 for j in range(n)) +(0,) for i in range(n))+((0,)*(n+1),))
        level=nxt
def rank2(M):
    r=0; M=list(M)
    while M:
        v=M.pop()
        if v: r+=1; b=v&-v; M=[m^v if m&b else m for m in M]
    return r
def integral(b,n):
    return sum(1<<(n-rank2([sum((bin(f&b[i][j]).count('1')&1)<<j for j in range(n)) for i in range(n)])) for f in range(1<<n))%(1<<n)==0
for n,level in nilpotent_f2(6):
    T(f'all nilpotent Lie algebras over F_2 of dimension {n} ({len(level)} extensions): the quotient is an integer',all(integral(b,n) for b in level))
print('PASS' if ok else 'FAIL'); raise SystemExit(not ok)
