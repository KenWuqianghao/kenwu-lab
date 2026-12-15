// Exact counts for a union of d<=4 chains with cross relations, modulo one prime.
// stdin: d; lengths; number of relations; lines p i q j meaning chain p element i < chain q element j (1-based); number of primes; primes < 2^31
// stdout per prime: "P prime e", then per chain: sum over linear extensions of position(element k), k=1..len
#include <cstdio>
#include <vector>
#include <cstdint>
using namespace std; typedef uint64_t u64; typedef uint32_t u32;
int main(){
  int d; if(scanf("%d",&d)!=1) return 1; vector<int> m(4,0); for(int i=0;i<d;i++) scanf("%d",&m[i]);
  int r; scanf("%d",&r); vector<int> P(r),I(r),Q(r),J(r); for(int i=0;i<r;i++) scanf("%d %d %d %d",&P[i],&I[i],&Q[i],&J[i]);
  size_t st[4]; size_t n=1; for(int i=3;i>=0;i--){ st[i]=n; n*=m[i]+1; }
  vector<bool> ok(n,true); { size_t s=0; int v[4];
    for(v[0]=0;v[0]<=m[0];v[0]++)for(v[1]=0;v[1]<=m[1];v[1]++)for(v[2]=0;v[2]<=m[2];v[2]++)for(v[3]=0;v[3]<=m[3];v[3]++,s++)
      for(int t=0;t<r;t++) if(v[Q[t]]>=J[t] && v[P[t]]<I[t]) { ok[s]=false; break; } }
  int np; scanf("%d",&np); vector<u32> N(n),U(n);
  while(np--){ u64 p; scanf("%lu",&p); int v[4]; size_t s=0;
    for(v[0]=0;v[0]<=m[0];v[0]++)for(v[1]=0;v[1]<=m[1];v[1]++)for(v[2]=0;v[2]<=m[2];v[2]++)for(v[3]=0;v[3]<=m[3];v[3]++,s++){
      if(!ok[s]){N[s]=0;continue;} if(!s){N[s]=1;continue;} u64 x=0; for(int c=0;c<d;c++) if(v[c]) x+=N[s-st[c]]; N[s]=x%p; }
    s=n; vector<vector<u64>> H(d); for(int c=0;c<d;c++) H[c].assign(m[c]+1,0);
    for(v[0]=m[0];v[0]>=0;v[0]--)for(v[1]=m[1];v[1]>=0;v[1]--)for(v[2]=m[2];v[2]>=0;v[2]--)for(v[3]=m[3];v[3]>=0;v[3]--){ s--;
      if(!ok[s]){U[s]=0;continue;} u64 x=0; if(s==n-1) x=1; else for(int c=0;c<d;c++) if(v[c]<m[c]) x+=U[s+st[c]]; x%=p; U[s]=x;
      u64 w=x*N[s]%p; for(int c=0;c<d;c++) H[c][v[c]]+=w; }
    printf("P %lu %u\n",p,N[n-1]);
    for(int c=0;c<d;c++){ u64 a=0; for(int k=0;k<m[c];k++){ a=(a+H[c][k])%p; printf("%lu ",a);} printf("\n"); }
    fflush(stdout);
  } }
