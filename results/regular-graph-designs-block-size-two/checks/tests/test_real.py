"""Not part of the proof: tests of each lemma on real (m+1)-regular graphs. argv: 'g6' m  (complements on stdin)  or 'rand' seed number m1 m2 ...
Every violated inequality is counted under its name; slack minima show that a test is not vacuous."""
import sys,time,random,numpy as np
from itertools import combinations
import os; sys.path.insert(0,os.path.join(os.path.dirname(os.path.abspath(__file__)),'..'))
def f(l,c,cr):
    if cr=='A': return l**4/(c-l)
    u=l/c; return c**3*(-np.log1p(np.maximum(-u,-.999999))-u-u*u/2-u**3/3)
def fp(l,c,cr):
    if cr=='A': return 4*l**3/(c-l)+l**4/(c-l)**2
    u=l/c; return c*c*(1/(1-u)-1-u-u*u)
from layer3 import sq,conj,top_add,joint
viol={}; slack={}; n=0; EPS=1e-7
def chk(name,s):
    slack[name]=min(slack.get(name,1e9),s)
    if s<-EPS: viol[name]=viol.get(name,0)+1
def low(s,j):
    s=sorted(s); r=[]
    for x in s:
        if x>0 and j>0: x-=1;j-=1
        r.append(x)
    assert j==0; return r
def test(A,m):
    global n; n+=1; q=m-1; d=m+1; N=2*m; w_,U=np.linalg.eigh(A.astype(float)); mu=-w_[0]; dl=q-mu
    A2=A@A; tv=(A2*A).sum(1)//2; T=tv.sum()//3; t=T-m*m+1; chk('t>=0',t); chk('delta>=0',dl); chk('mu>=1',mu-1)
    # identity (2)
    te=(A2*A); X=0
    for a,b,c in ((a,b,c) for a in range(N) for b in range(a+1,N) if A[a,b] for c in range(b+1,N) if A[a,c] and A[b,c]):
        k=A[a]+A[b]+A[c]; X+=int((k==0).sum()+(k==3).sum())
    iu=np.triu(A)>0; chk('(2)',-abs(int(((te[iu]-2)*(m-1-te[iu])).sum())+X-2*m*t))
    def cut(Aset,k):
        S=np.zeros(N,bool); S[list(Aset)]=True; C=1-A; mA=C[np.ix_(S,~S)].sum(1); mB=C[np.ix_(~S,S)].sum(1); M=int(mA.sum())
        chk('(4) k=%d'%k,t-(1-k*k+(m-2)*M-(mA**2).sum()-(mB**2).sum())); chk('(5) k=%d'%k,2*m*M/(m*m-k*k)-dl); return mA,mB,M
    # eigenvector cut
    z=U[:,0]; v=int(np.argmax(abs(z))); z=z/z[v]; Bm=A[v]>0
    chk('(3)A',-abs((1-z[~Bm]).sum()-dl)); chk('(3)B',-abs((1+z[Bm]).sum()-2-dl))
    ms=((1-A)*(Bm[:,None]!=Bm[None,:])).sum(1)
    for u in range(N): chk('(6)B' if Bm[u] else '(6)A',(dl+(mu-1)*(1+z[u])/2 if Bm[u] else 1+dl+(mu-1)*(1-z[u])/2)-ms[u])
    cut(np.nonzero(~Bm)[0],1)
    # minimum cut
    v=int(np.argmin(tv)); Bm=A[v]>0; Bs=np.nonzero(Bm)[0]; As=np.nonzero(~Bm)[0]; mA,mB,M=cut(As,1); sA=sorted(mA.tolist(),reverse=True); sB=sorted(mB.tolist(),reverse=True)
    chk('M even',-(M%2)); chk('T(v)',-abs(tv[v]-(m+1+M//2))); chk('M<=m-2+3(t-1)/m',m-2+3*(t-1)/m-M); chk('M>=2a',M-2*sA[0]); chk('nA>=a+1',sum(x>0 for x in sA)-(sA[0]+1 if M else 0)); chk('v has miss 0',-sA[-1])
    for i,y in enumerate(Bs): chk('T(y)',tv[y]-((m-1-mB[i])*(mB[i]+2)-(M-mB[i])))
    s=2*m*tv[v]+sum(max(0,(m-1-x)*(x+2)-(M-x)-tv[v]) for x in mB); chk('3T bound',3*T-s)
    if M==0: return
    nzA=[x for x in sA if x]; nz=sorted(nzA); e=sum(max(0,sum(nz[:x])-M//2) for x in sB); chk('E',t-((m-2)*M-sq(sA)-sq(sB)+e))
    for i,y in enumerate(Bs):
        b=int(mB[i]); j=m-2-b; M0=M+m-2-2*b; oB=[int(x) for k,x in enumerate(mB) if k!=i]
        S=sq(top_add(oB,j))+j*j+sq(low(sA,b)); chk('move y t',t-(1+(m-2)*M0-S)); chk('move y D',2*M0/m-dl)
        S2=sq(top_add(oB,j))+j*j+sq(conj([x for x in oB if x])); chk('move y conj',t-(1+(m-2)*M0-S2)); chk('move y M0',-abs(cut(list(As)+[y],0)[2]-M0))
    for i,x in enumerate(As):
        a=int(mA[i]); j=m-2-a; M2=M+m-2-2*a; oA=[int(z) for k,z in enumerate(mA) if k!=i]
        S=sq(top_add(oA,j))+j*j+sq(low(sB,a)); chk('move x t',t-(-3+(m-2)*M2-S)); chk('move x D',2*m*M2/(m*m-4)-dl); chk('move x M2',-abs(cut([u for u in As if u!=x],2)[2]-M2))
    for i,j in combinations(range(m+1),2):
        ep=int(A[Bs[i],Bs[j]]); n1,n2=m-3-mB[i]+ep,m-3-mB[j]+ep; M1=int(M-mB[i]-mB[j]+n1+n2); r=[int(mB[u]) for u in range(m+1) if u not in(i,j)]
        S=n1*n1+n2*n2+sq(top_add(top_add(r,n1),n2))+sq(conj([x for x in r if x])); chk('P t',t-((m-2)*M1-S)); chk('P D',2*m*M1/(m*m-1)-dl)
        if i==0 and j<3: chk('P M',-abs(cut(list(As)+[Bs[i],Bs[j]],-1)[2]-M1))
    if n%5==0:
      for i in range(0,m+1,3):
        for j in range(0,m-1,3):
            nn=int(1-A[Bs[i],As[j]]); s,a=int(mB[i]),int(mA[j]); M3=M-2*s-2*a+2*nn+2*(m-2); y,x=m-2-s+nn,m-2-a+nn
            S=y*y+x*x+joint([int(z) for u,z in enumerate(mB) if u!=i],a-nn,m-2-s)+joint([int(z) for u,z in enumerate(mA) if u!=j],s-nn,m-2-a)
            chk('W t',t-((m-2)*M3-S)); chk('W D',2*m*M3/(m*m-1)-dl); chk('W M',-abs(cut([u for u in As if u!=As[j]]+[Bs[i]],1)[2]-M3))
    # analytic: W >= quadratic-minorant bound; t >= cubic bound; (7),(8)
    l=np.delete(w_,[0,N-1]); S=m*m-1-mu*mu; NN=2*m-2; nu=min(mu,S**.5); mean=-(2+dl)/NN; p=(S/NN+nu*mean)/(mean+nu)
    chk('moments',-abs(l.sum()+2+dl)-abs((l*l).sum()-S)); chk('rest>=-nu',l.min()+nu)
    def lb(g,gp): a2=(g(-nu)-g(p)+gp(p)*(p+nu))/(p+nu)**2; return NN*g(p)+gp(p)*NN*(mean-p)+a2*(S-2*p*NN*mean+NN*p*p)
    chk('cubic',(l**3).sum()-lb(lambda z:z**3,lambda z:3*z*z)); co=2*np.cos(2*np.pi*np.arange(1,m+1)/(m+1))
    for cr,w in (('D',2.),('A',6.)):
        for x in (0,1,5):
            c=d+2*m*x
            if l.max()>c-1e-6: continue
            E=f(co,c,cr).sum(); W=w*t+f(-mu,c,cr)+f(l,c,cr).sum()-f(-float(q),c,cr)-E
            H=lambda z:f(z,c,cr)+w/6*z**3; W1=(H(w_[:-1]).sum()-H(-float(q))-H(co).sum()); chk('(1) two forms of W',-abs(W-W1)/max(1,abs(W))); chk('W>=0 '+cr,W)
            c0=float(d); chk('(7)',W-(w*t-(f(-float(q),c0,cr)-f(-mu,c0,cr)+f(co,c0,cr).sum())))
            for th in (0,.25,.5,.75,1):
                g=lambda z:f(z,c,cr)+th*w/6*z**3; gp=lambda z:fp(z,c,cr)+th*w/2*z*z
                if gp(-nu)+gp(p)-2*(g(p)-g(-nu))/(p+nu)<0: continue
                chk('minorant th=%g'%th,(g(l).sum()-lb(g,gp))/max(1,abs(W)))
def fin():
    print(sys.argv[1:],'graphs',n,'violations',viol or 'none'); print('  min slack:',', '.join(f'{k}={v:.3g}' for k,v in slack.items()))
if sys.argv[1]=='g6':
    m=int(sys.argv[2]); N=2*m
    for line in sys.stdin:
        b=[(ord(ch)-63)>>k&1 for ch in line.strip()[1:] for k in (5,4,3,2,1,0)]; A=1-np.eye(N,dtype=int); k=0
        for j in range(1,N):
            for i in range(j):
                if b[k]: A[i,j]=A[j,i]=0
                k+=1
        test(A,m)
else:
    random.seed(int(sys.argv[2])); ms=list(map(int,sys.argv[4:])); number=int(sys.argv[3])
    while n<number:
        m=random.choice(ms); N=2*m; k=random.choice([0,1,1,1,2]); A=np.zeros((N,N),int); a=m-k; A[:a,a:]=1
        if k==0:
            for i in range(0,m-m%2,2): A[i,i+1]=1; A[m+i,m+i+1]=1
            if m%2: continue
        else:
            for off,sz,dg in ((a,m+k,1+k),):
                for h in range(1,dg//2+1):
                    for i in range(sz): A[off+i,off+(i+h)%sz]=1
                if dg%2:
                    if sz%2: break
                    for i in range(sz//2): A[off+i,off+i+sz//2]=1
        A=A|A.T
        if k==2:   # A side has inner degree -1: take a perfect-ish removal by switching instead
            continue
        if not (A.sum(1)==m+1).all(): continue
        for _ in range(random.choice([1,2,3,4,6,10,30])):
            e=[(i,j) for i in range(N) for j in range(N) if A[i,j]]; (i,j),(u,v)=random.sample(e,2)
            if len({i,j,u,v})==4 and not A[i,u] and not A[j,v]: A[i,j]=A[j,i]=A[u,v]=A[v,u]=0; A[i,u]=A[u,i]=A[j,v]=A[v,j]=1
        test(A,m)
fin()
