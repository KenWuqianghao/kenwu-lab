"""8<=m<=125, t>=1: interval tables, exact enumeration, leftover configurations. Writes tab/ and out/. usage: run_range.py [processes]"""
import sys,os,re,subprocess,time,shutil
from concurrent.futures import ThreadPoolExecutor
os.chdir(os.path.dirname(os.path.abspath(__file__))); PY=sys.executable
def sh(cmd,inp=None): r=subprocess.run(cmd,input=inp,capture_output=True,text=True); assert r.returncode==0,(cmd,r.stdout[-500:],r.stderr[-2000:]); return r.stdout
def main(P):
    shutil.rmtree('tab',ignore_errors=True); os.makedirs('tab'); os.makedirs('out',exist_ok=True); t0=time.time()
    cxx=[shutil.which('g++')] if shutil.which('g++') else [PY,'-m','ziglang','c++']
    sh(cxx+['-O2','-o','out/enum','enum.cpp'])
    par=lambda m:('1.003','4') if m<=26 else ('1.01','2')
    grp=[g for r in (range(8,27),range(27,126)) for i in range(2*P) if (g:=list(r)[i::2*P])]
    with ThreadPoolExecutor(P) as ex: log=list(ex.map(lambda g:sh([PY,'need_arb.py',*par(g[0]),*map(str,g)]),reversed(grp)))
    open('out/need.txt','w').write('\n'.join(sorted(''.join(log).strip().split('\n'),key=lambda l:int(l.split()[0])))+'\n'); t1=time.time()
    jobs=[(m,c) for m in range(8,126) for c in 'DA']
    with ThreadPoolExecutor(P) as ex: en=list(ex.map(lambda j:sh(['out/enum','2',j[1],str(j[0])]),jobs))
    open('out/enum.txt','w').write(''.join(en)); t2=time.time(); ok=True; left=[]
    for (m,c),o in zip(jobs,en):
        L=o.strip().split('\n'); g=re.fullmatch(rf'm={m} {c} Mmax=\d+ states=\d+ layer1_left=(\d+) B_kept=\d+ pairs=\d+ layer2_left=(\d+)',L[-1])
        assert g and int(g[2])==len(L)-1 and all(x.startswith(f'LEFT m={m} {c} ') for x in L[:-1]); left+=L[:-1]
    ms=sorted({l.split()[1]+' '+l.split()[2] for l in left}); print('enumeration: criteria D and A, m=8..125, configurations left:',len(left),'in',ms)
    l3=sh([PY,'layer3.py'],'\n'.join(left)+'\n'); open('out/layer3.txt','w').write(l3); print(l3.strip().split('\n')[-1])
    op=[re.match(r'm=(\d+) (\w) M=\d+ b=([\d,]+) a=([\d,]+) t>=\d+ N=(\d+) : OPEN',x) for x in l3.split('\n')]; op=[g for g in op if g]
    assert all(g[1]=='8' and g[2]=='A' and g[5]=='8' for g in op)
    d8=sh([PY,'direct8.py']+[g[3]+'|'+g[4] for g in op]); open('out/direct8.txt','w').write(d8); print(d8.strip()); t3=time.time()
    rows=d8.strip().split('\n'); ok=len(rows)==len(op) and all(r.endswith('not beaten by G0: 0') for r in rows)
    print(f'range 8<=m<=125: tables {t1-t0:.1f} s, enumeration {t2-t1:.1f} s, leftovers {t3-t2:.1f} s, {P} processes ->','PASS' if ok else 'FAIL',flush=True); return ok
if __name__=='__main__': sys.exit(not main(int(sys.argv[1]) if len(sys.argv)>1 else 3))
