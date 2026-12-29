"""Runs all checks of the paper except the case m=7 (m7.sh). usage: python check.py [processes]. Needs python-flint, pynauty, numpy, and g++ or ziglang."""
import os,subprocess,sys,time
os.chdir(os.path.dirname(os.path.abspath(__file__))); t0=time.time(); PY=sys.executable; ok=True
def go(cmd,inp=None):
    global ok
    r=subprocess.run([PY]+cmd,stdin=open(inp) if inp else None,capture_output=True,text=True); print(r.stdout,end='',flush=True)
    if r.returncode: ok=False; print(r.stderr[-2000:])
go(['hand.py'])
for m,f in ((4,'reg2_8'),(5,'reg3_10'),(6,'reg4_12')): go(['small_exact.py',str(m)],f'data/{f}.g6')
go(['run_range.py',sys.argv[1] if len(sys.argv)>1 else '3'])
print(f'total {time.time()-t0:.0f} s'); print('ALL PASS' if ok else 'SOME CHECK FAILED'); sys.exit(not ok)
