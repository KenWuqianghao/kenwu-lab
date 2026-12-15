// All posets up to isomorphism, n<=NMAX-1, by adding a maximal element; canonical form; max eta for each n (last level: no dedupe).
#include <bits/stdc++.h>
using namespace std; typedef unsigned long long u64;
struct P{ int n; int d[12]; };
static u64 pack(const P&p,const int*pos,const int*inv){ u64 k=0; for(int a=1;a<p.n;a++)for(int b=0;b<a;b++)k=k<<1|(p.d[inv[a]]>>inv[b]&1); return k; }
struct Canon{ const P&p;int n;int up[12];u64 best=~0ull; Canon(const P&q):p(q),n(q.n){for(int i=0;i<n;i++){up[i]=0;for(int j=0;j<n;j++)if(p.d[j]>>i&1)up[i]|=1<<j;}}
 void refine(vector<int>&c){ for(;;){ vector<pair<vector<int>,int>> s(n); for(int i=0;i<n;i++){vector<int> a{c[i]},x,y; for(int j=0;j<n;j++){if(p.d[i]>>j&1)x.push_back(c[j]);if(up[i]>>j&1)y.push_back(c[j]);} sort(x.begin(),x.end());sort(y.begin(),y.end()); a.push_back(x.size());a.insert(a.end(),x.begin(),x.end());a.insert(a.end(),y.begin(),y.end());s[i]={a,i};}
   sort(s.begin(),s.end()); vector<int> e(n); int k=0,cl=0; for(int t=0;t<n;t++){ if(t&&s[t].first!=s[t-1].first){k=t;cl++;} e[s[t].second]=k;} set<int> o(c.begin(),c.end()); bool same=(int)o.size()==cl+1; c=e; if(same)return; } }
 void go(vector<int> c){ refine(c); vector<vector<int>> cell(n); for(int i=0;i<n;i++)cell[c[i]].push_back(i); int t=-1; for(int k=0;k<n;k++)if(cell[k].size()>1){t=k;break;}
   if(t<0){int inv[12];for(int i=0;i<n;i++)inv[c[i]]=i;best=min(best,pack(p,0,inv));return;}
   vector<int> tried; for(int x:cell[t]){bool tw=false;for(int y:tried)if(p.d[x]==p.d[y]&&up[x]==up[y])tw=true;if(tw)continue;tried.push_back(x);vector<int> e=c;for(int y:cell[t])if(y!=x)e[y]=t+1;go(e);} }
 u64 run(){vector<int> c(n);for(int i=0;i<n;i++)c[i]=__builtin_popcount(p.d[i]);go(c);return best;} };
static P unpack(u64 k,int n){P p;p.n=n;for(int a=0;a<n;a++)p.d[a]=0;int t=n*(n-1)/2;for(int a=1;a<n;a++)for(int b=0;b<a;b++){t--;if(k>>t&1)p.d[a]|=1<<b;}return p;}
static long C[4096],Uu[4096];
// returns gap numerator and e
static void eta(const P&p,long&g,long&e){int n=p.n,F=(1<<n)-1;static int L[4096];int m=0;fill(C,C+F+1,0);C[0]=1;for(int s=0;s<=F;s++)if(C[s]){L[m++]=s;for(int j=0;j<n;j++)if(!(s>>j&1)&&!(p.d[j]&~s))C[s|1<<j]+=C[s];}
 long H[12]={0};Uu[F]=1;e=C[F];for(int t=m-1;t>=0;t--){int s=L[t];if(s!=F){long u=0;for(int j=0;j<n;j++)if(!(s>>j&1)&&!(p.d[j]&~s))u+=Uu[s|1<<j];Uu[s]=u;}long w=C[s]*Uu[s];for(int j=0;j<n;j++)if(!(s>>j&1))H[j]+=w;}
 g=-1;for(int j=0;j<n;j++)for(int i=0;i<j;i++)if(!(p.d[j]>>i&1)&&!(p.d[i]>>j&1)){long x=labs(H[i]-H[j]);if(g<0||x<g)g=x;}}
int main(int c,char**v){int N=atoi(v[1]);int part=c>2?atoi(v[2]):0,parts=c>3?atoi(v[3]):1;vector<u64> cur{0};for(int n=2;n<=N;n++){vector<u64> nx;long bg=0,be=1;P bp;long cnt=0,above=0;for(size_t q=0;q<cur.size();q++){ if(n==N&&(int)(q%parts)!=part)continue; P p=unpack(cur[q],n-1);int F=1<<(n-1);for(int s=0;s<F;s++){bool ok=true;for(int j=0;j<n-1&&ok;j++)if(s>>j&1)ok=!(p.d[j]&~s);if(!ok)continue;P r=p;r.n=n;r.d[n-1]=s;cnt++;
   if(n<N)nx.push_back(Canon(r).run()); else {long g,e;eta(r,g,e);if(g>0&&(__int128)g*be>(__int128)bg*e){bg=g;be=e;bp=r;}}}}
  if(n<N){sort(nx.begin(),nx.end());nx.erase(unique(nx.begin(),nx.end()),nx.end());cur=nx;for(u64 k:cur){P r=unpack(k,n);long g,e;eta(r,g,e);if(g>0&&(__int128)g*be>(__int128)bg*e){bg=g;be=e;bp=r;}}cnt=cur.size();}
  printf("n=%d count=%ld max eta=%ld/%ld=%.9f down:",n,cnt,bg,be,(double)bg/be);if(bg>0)for(int j=0;j<n;j++){int red=bp.d[j];for(int t=red;t;t&=t-1)red&=~bp.d[__builtin_ctz(t)];printf(" %d:{",j);for(int t=red;t;t&=t-1)printf("%d ",__builtin_ctz(t));printf("}");}puts("");fflush(stdout);}}
