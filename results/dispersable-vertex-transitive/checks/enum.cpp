// For each m: all cubic bipartite H on the circle Z_{2m} such that K_{m,m}-H has a matching book embedding with m-3 pages.
// Full classes: a = m-3-b pages; the other b (0<=b<=6) pages + H fill the |T| = b+3 unused odd sum classes.
// A page has t>=3 boundary edges, total <= 2|T|, so t <= 2(b+3)-3(b-1) = 9-b. Prints H with girth >= G (edge list), and counts.
#include <cstdio>
#include <vector>
#include <algorithm>
#include <set>
#include <cstdlib>
#include <cstdint>
#include <array>
using namespace std; typedef array<uint64_t,5> B;
int m,N,G; vector<int> T; bool inT[64]; int idx[64][64]; vector<pair<int,int>> E; 
struct Pg{B b;int t;}; vector<vector<Pg>> grp; int maxt;
static bool dis(const B&a,const B&b){for(int i=0;i<5;i++)if(a[i]&b[i])return false;return true;}
static void add(B&a,const B&b){for(int i=0;i<5;i++)a[i]|=b[i];}
// enumerate perfect noncrossing matchings of stack of intervals
void gen(vector<pair<int,int>> st,B cur,int t,int first){
  while(!st.empty()&&st.back().first>st.back().second)st.pop_back();
  if(st.empty()){ if(t>=3)grp[first].push_back({cur,t}); return;}
  auto [l,r]=st.back(); st.pop_back();
  for(int k=l+1;k<=r;k+=2){ int id=idx[l][k]; if(id<0)continue; int nt=t+((k-l==1)||(k-l==N-1)); if(nt>maxt)continue;
    B c=cur; c[id>>6]|=1ull<<(id&63); auto s=st; s.push_back({k+1,r}); s.push_back({l+1,k-1}); gen(s,c,nt,l==0?id:first);}
}
long long nsol,ngirth; int bb; set<vector<int>> seen;
int girth(const vector<vector<int>>&a){int best=99;for(int s=0;s<N;s++){vector<int>d(N,-1),p(N,-1),q{s};d[s]=0;for(size_t i=0;i<q.size();i++){int v=q[i];for(int w:a[v]){if(d[w]<0){d[w]=d[v]+1;p[w]=v;q.push_back(w);}else if(p[v]!=w)best=min(best,d[v]+d[w]+1);}}}return best;}
void fin(const B&u){ nsol++; vector<vector<int>>a(N);vector<int>h; for(size_t i=0;i<E.size();i++)if(!(u[i>>6]>>(i&63)&1)){a[E[i].first].push_back(E[i].second);a[E[i].second].push_back(E[i].first);h.push_back(i);}
  for(auto&x:a)if(x.size()!=3){puts("DEGREE ERROR");exit(1);}
  if(girth(a)>=G){ngirth++; if(ngirth<=3||G<8){ if(seen.insert(h).second){printf("H");for(int i:h)printf(" %d-%d",E[i].first,E[i].second);puts("");}}}}
vector<int> at0;
void dfs(size_t g,int left,int tsum,const B&u){ if(left==0){fin(u);return;} if(g>=at0.size()||(int)(at0.size()-g)<left)return;
  dfs(g+1,left,tsum,u);
  for(auto&p:grp[at0[g]])if(tsum+p.t+3*(left-1)<=2*(bb+3)&&dis(p.b,u)){B w=u;add(w,p.b);dfs(g+1,left-1,tsum+p.t,w);} }
int main(int c,char**v){ m=atoi(v[1]);N=2*m;G=atoi(v[2]);int b0=c>3?atoi(v[3]):0,b1=c>4?atoi(v[4]):6;
 for(bb=b0;bb<=b1;bb++){ int k=bb+3; if(k>m)break; maxt=9-bb; long long nT=0,np=0;nsol=ngirth=0; vector<int> sel(m,0);fill(sel.begin(),sel.begin()+k,1);
  do{ T.clear();for(int i=0;i<m;i++)if(sel[i])T.push_back(i); bool ok=true; // canonical under rotation and reflection
    for(int s=0;s<m&&ok;s++)for(int e=-1;e<=1&&ok;e+=2){vector<int>t;for(int x:T)t.push_back(((e*x+s)%m+m)%m);sort(t.begin(),t.end());if(t<T)ok=false;}
    if(!ok)continue; nT++; for(int i=0;i<m;i++)inT[i]=sel[i]; E.clear();
    for(int i=0;i<N;i++)for(int j=i+1;j<N;j++){idx[i][j]=-1;if((i+j)&1&&inT[((i+j)%N-1)/2]){idx[i][j]=E.size();E.push_back({i,j});}}
    grp.assign(E.size(),{}); if(bb){gen({{0,N-1}},B{},0,-1);} at0.clear(); for(int j=1;j<N;j++)if(idx[0][j]>=0)at0.push_back(idx[0][j]); for(auto&g:grp)np+=g.size();
    dfs(0,bb,0,B{});
  }while(prev_permutation(sel.begin(),sel.end()));
  fprintf(stderr,"m=%d b=%d sets T=%lld pages=%lld layouts=%lld with girth>=%d: %lld\n",m,bb,nT,np,nsol,G,ngirth);fflush(stdout);} }
