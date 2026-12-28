// Trees as graph6 on stdin, one order per run. eqdim of each tree by Lemma 5 of the paper (minimum hitting set of the
// bad triples in each class). Argument: threshold; prints up to 5 trees with eqdim >= threshold. stderr: histogram eqdim:count.
// Usage: gentreeg -q 9 | copyg -gq | ./trees 6        Log: trees.log (threshold = eqdim(P_n)+1, orders 4..18)
#include <cstdio>
#include <cstdlib>
#include <cstdint>
#include <cstring>
#include <vector>
#include <map>
#include <string>
#include <algorithm>
using namespace std; typedef uint64_t u64;
#define pc __builtin_popcountll
static int best; static u64 bestS;
static void rec(vector<u64> cons,u64 S,int k,u64 forb){
  // cons: unhit sets, minus forb
  while(true){
    // unit / empties
    u64 unit=0; for(u64 c:cons){ if(!c) return; if(!(c&(c-1))) unit|=c;}
    if(!unit) break; S|=unit; k+=pc(unit); if(k>=best) return;
    size_t j=0; for(u64 c:cons) if(!(c&unit)) cons[j++]=c; cons.resize(j);
  }
  if(cons.empty()){ if(k<best){best=k;bestS=S;} return; }
  // disjoint-packing lower bound (greedy by size)
  sort(cons.begin(),cons.end(),[](u64 a,u64 b){int x=pc(a),y=pc(b);return x<y||(x==y&&a<b);});
  { u64 u=0;int l=0; for(u64 c:cons) if(!(c&u)){u|=c;l++;} if(k+l>=best) return; }
  // dominance: remove supersets (cheap for few)
  { vector<u64> r; for(u64 c:cons){bool ok=true; for(u64 d:r) if((d&c)==d){ok=false;break;} if(ok) r.push_back(c);} cons.swap(r);}
  // LP-ish bound: count / max cover
  int cnt[64]={0}; for(u64 c:cons){u64 t=c; while(t){cnt[__builtin_ctzll(t)]++;t&=t-1;}}
  int mx=0; for(int i=0;i<64;i++) mx=max(mx,cnt[i]);
  if(k+(int)((cons.size()+mx-1)/mx)>=best) return;
  // weighted bound: sum over constraints min over its elems? dual: y_c = 1/max cnt in c
  { double y=0; for(u64 c:cons){int m=0;u64 t=c;while(t){m=max(m,cnt[__builtin_ctzll(t)]);t&=t-1;} y+=1.0/m;} if(k+(int)(y-1e-9)+1>best-1+0 && k+y>best-1+1e-9) return; }
  // branch on smallest constraint, elements by cnt desc
  u64 c=cons[0]; int el[64],m=0; {u64 t=c;while(t){el[m++]=__builtin_ctzll(t);t&=t-1;}}
  sort(el,el+m,[&](int a,int b){return cnt[a]>cnt[b];});
  u64 ban=0;
  for(int i=0;i<m;i++){ u64 b=1ull<<el[i]; vector<u64> nc; for(u64 d:cons) if(!(d&b)) nc.push_back(d&~ban); rec(nc,S|b,k+1,forb|ban); ban|=b; }
}
int solve(int n,const vector<u64>&cons){ best=n+1; bestS=0; for(u64 c:cons) if(!c) return -1; rec(cons,0,0,0); return best; }

int main(int c,char**v){ char s[512]; map<int,long> H; long cnt=0; int n=0; int thr=atoi(v[1]),shown=0; 
 while(fgets(s,512,stdin)){ n=s[0]-63; u64 A[64]={0}; int k=0; const char*p=s+1; for(int j=1;j<n;j++)for(int i=0;i<j;i++){ if((p[k/6]-63)>>(5-k%6)&1){A[i]|=1ull<<j;A[j]|=1ull<<i;} k++; } s[strcspn(s,"\n")]=0; cnt++;
  static int d[64][64]; for(int r=0;r<n;r++){ u64 cur=1ull<<r,seen=cur;int k=0; while(cur){u64 nx=0; for(u64 t=cur;t;t&=t-1){int x=__builtin_ctzll(t); d[r][x]=k; nx|=A[x];} cur=nx&~seen; seen|=nx;k++;} }
 int bst=99; for(int cl=0;cl<2;cl++){ vector<u64> C; int X=0; for(int m=0;m<n;m++) if(d[0][m]%2==cl){ X++; if(pc(A[m])==2){ int l=__builtin_ctzll(A[m]),r=63-__builtin_clzll(A[m]); for(int x=0;x<n;x++) if(d[x][m]==d[x][l]+1&&d[x][m]%2==0) for(int y=0;y<n;y++) if(d[y][m]==d[x][m]&&d[y][m]==d[y][r]+1) C.push_back(1ull<<x|1ull<<m|1ull<<y); } } int h=solve(n,C); bst=min(bst,n-X+h);} 
  H[bst]++; bool path=true; for(int i=0;i<n;i++) if(pc(A[i])>2) path=false; if(path) fprintf(stderr,"path eqdim %d; ",bst); if(bst>=thr&&shown++<5) printf("%s n%d eqdim%d\n",s,n,bst); }
 fprintf(stderr,"n%d trees %ld:",n,cnt); for(auto&x:H) fprintf(stderr," %d:%ld",x.first,x.second); fprintf(stderr,"\n"); }
