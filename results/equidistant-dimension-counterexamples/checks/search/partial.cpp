// Usage: geng -cq 11 18:18 | ./partial      Logs: partial11.log, partial12.log ('trivial': dim+eqdim >= n, no violation possible)
// stdin graph6 (n<=16). For each graph: dim, eqdim, then search a doubly resolving set of size dim+eqdim. Prints violations.
#include <cstdio>
#include <cstdlib>
#include <cstdint>
#include <cstring>
#include <vector>
using namespace std; typedef uint32_t u32;
#define pc __builtin_popcount
int n; int8_t d[16][16]; u32 eqm[120],pr[120]; int px[120],py[120],np; vector<u32> B[17];
static u32 lv[120][32]; static int nl[120];
int main(){ char s[64]; int last=0; long tot=0,bad=0,H[40]={0}; int hd=0,he=0; 
 while(fgets(s,64,stdin)){ n=s[0]-63; if(n!=last){ for(auto&b:B)b.clear(); for(u32 D=1;D<(1u<<n);D++) B[pc(D)].push_back(D); last=n; hd=he=0; np=0; for(int x=0;x<n;x++)for(int y=0;y<x;y++){px[np]=x;py[np]=y;pr[np++]=1u<<x|1u<<y;} }
  u32 A[16]={0}; int k=0; const char*p=s+1; for(int j=1;j<n;j++)for(int i=0;i<j;i++){ if((p[k/6]-63)>>(5-k%6)&1){A[i]|=1u<<j;A[j]|=1u<<i;} k++; }
  u32 seen; for(int r=0;r<n;r++){ u32 cur=1u<<r;seen=cur;int k=0; while(cur){u32 nx=0; for(u32 t=cur;t;t&=t-1){int x=__builtin_ctz(t); d[r][x]=k; nx|=A[x];} cur=nx&~seen; seen|=nx;k++;} }
  if(seen!=(1u<<n)-1) continue; tot++;
  for(int i=0;i<np;i++){ u32 m=0; for(int u=0;u<n;u++) if(d[px[i]][u]==d[py[i]][u]) m|=1u<<u; eqm[i]=m; nl[i]=-1; }
  int dim=n,eq=n; for(int k=1;k<n&&dim==n;k++) for(u32 D:B[k]){ if(!(D&~eqm[hd])) continue; bool ok=true; for(int i=0;i<np;i++) if(!(D&~eqm[i])){ok=false;hd=i;break;} if(ok){dim=k;break;} }
  for(int k=1;k<n&&eq==n;k++) for(u32 D:B[k]){ if(!(D&(eqm[he]|pr[he]))) continue; bool ok=true; for(int i=0;i<np;i++) if(!(D&(eqm[i]|pr[i]))){ok=false;he=i;break;} if(ok){eq=k;break;} }
  int q=dim+eq; if(q>=n){H[0]++;continue;}
  auto fail=[&](u32 D,int i){ if(nl[i]<0){ u32 t[32]={0}; for(int u=0;u<n;u++) t[d[px[i]][u]-d[py[i]][u]+16]|=1u<<u; nl[i]=0; for(int c=0;c<32;c++) if(t[c]) lv[i][nl[i]++]=t[c]; } for(int j=0;j<nl[i];j++) if(!(D&~lv[i][j])) return true; return false; };
  int hh[4]={0,1,2,3}; bool f=false; for(u32 D:B[q]){ bool ok=true; for(int z=0;z<4;z++) if(fail(D,hh[z])){ok=false;break;} if(!ok) continue; for(int i=0;i<np;i++) if(fail(D,i)){ok=false;for(int z=3;z;z--)hh[z]=hh[z-1];hh[0]=i;break;} if(ok){f=true;break;} }
  if(!f){ bad++; s[strcspn(s,"\n")]=0; printf("VIOL %s n%d dim%d eq%d\n",s,n,dim,eq); fflush(stdout); }
 }
 fprintf(stderr,"tot %ld viol %ld trivial %ld\n",tot,bad,H[0]); }
