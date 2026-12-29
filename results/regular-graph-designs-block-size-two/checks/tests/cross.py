"""Not part of the proof: tests of enum.cpp (after run_range.py). usage: cross.py a m1 m2 ... | cross.py b (a) all partition pairs in plain Python with no layer-1; the conjugate bound of the per-B prune is applied inside the test: survivors must equal the LEFT lines.
(b) the (B,A) sequences of the minimum cut of real graphs must occur in the dump."""
import sys,re,subprocess,random,numpy as np
import os; HERE=os.path.dirname(os.path.abspath(__file__)); os.chdir(os.path.join(HERE,'..')); sys.path.insert(0,'.')
from layer3 import load,N as TM,sq,conj,top_add
def parts(n,cap,k):
    if n==0: yield []; return
    if k==0: return
    for x in range(min(n,cap),0,-1):
        for r in parts(n-x,x,k-1): yield [x]+r
def pairs(m,M):
    for B in parts(M,m-2,m+1):
        cj=conj(B)
        for A in parts(M,M//2,m-2):
            if len(A)<A[0]+1: continue
            if all(sum(A[:i+1])<=sum(cj[:i+1]) for i in range(len(A))): yield B,A
def low(s,j):
    s=sorted(s); r=[]
    for x in s:
        if x>0 and j>0: x-=1;j-=1
        r.append(x)
    return r
def survive(m,tab,M,B,A):
    b=B+[0]*(m+1-len(B)); a=A+[0]*(m-1-len(A)); T=TM(tab,2*m*M,m*m-1); t=max(1,(m-2)*M-sq(A)-sq(B)); Tv=m+1+M//2
    s3=2*m*Tv+sum(max(0,(m-1-x)*(x+2)-(M-x)-Tv) for x in b); t=max(t,-(-s3//3)-(m*m-1))
    for i,y in enumerate(b):
        j=m-2-y; M0=M+m-2-2*y
        if M0<=0: return False
        T=min(T,TM(tab,2*M0,m)); t=max(t,1+(m-2)*M0-j*j-sq(top_add(b[:i]+b[i+1:],j))-min(sq(low(a,y)),sq(conj([z for z in b[:i]+b[i+1:] if z]))))
    for i,x in enumerate(a):
        j=m-2-x; M2=M+m-2-2*x
        if M2<=0: return False
        T=min(T,TM(tab,2*m*M2,m*m-4)); t=max(t,-3+(m-2)*M2-j*j-sq(top_add(a[:i]+a[i+1:],j))-sq(low(b,x)))
    return t<=T and m*M<=m*(m-2)+3*(T-1)
if sys.argv[1]=='a':
    left={}
    for l in open('out/enum.txt'):
        g=re.match(r'LEFT m=(\d+) (\w) M=\d+ B=([\d,]+), A=([\d,]+),',l)
        if g: left.setdefault((int(g[1]),g[2]),set()).add((g[3],g[4]))
    for m in map(int,sys.argv[2:]):
        for c in 'DA':
            tab=load(m,c); mm=m-2+3*(tab[-1][1]-1)//m; S=set(); n=0
            for M in range(2,mm+1,2):
                for B,A in pairs(m,M):
                    n+=1
                    if survive(m,tab,M,B,A): S.add((','.join(map(str,B)),','.join(map(str,A))))
            print(m,c,'M<=%d pairs %d survivors %d equal to enum.cpp: %s'%(mm,n,len(S),S==left.get((m,c),set())),flush=True)
else:
    random.seed(5)
    for m,cap in ((8,12),(10,12),(12,12)):
        D=set(subprocess.run(['out/enum','dump','A',str(m),str(cap)],capture_output=True,text=True).stdout.split('\n')); seen=set(); miss=0; n=0; N=2*m
        for rep in range(4000):
            A=np.zeros((N,N),int); A[:m-1,m-1:]=1
            for i in range(m+1): A[m-1+i,m-1+(i+1)%(m+1)]=1
            A|=A.T
            for _ in range(random.randint(1,5)):
                i,u=random.sample(range(N),2); j=random.choice(np.nonzero(A[i])[0]); v=random.choice(np.nonzero(A[u])[0])
                if len({i,j,u,v})==4 and not A[i,u] and not A[j,v]: A[i,j]=A[j,i]=A[u,v]=A[v,u]=0; A[i,u]=A[u,i]=A[j,v]=A[v,j]=1
            tv=((A@A)*A).sum(1); v=int(np.argmin(tv)); B=A[v]>0; X=(1-A)[np.ix_(B,~B)]; M=int(X.sum())
            if not 0<M<=cap: continue
            n+=1; k=' '.join(str(x) for x in sorted(X.sum(1),reverse=True) if x)+' | '+' '.join(str(x) for x in sorted(X.sum(0),reverse=True) if x)+' '
            seen.add(k); miss+=k not in D
        print('m',m,'dump size',len(D),'graphs',n,'distinct sequences',len(seen),'missing from dump',miss,flush=True)
