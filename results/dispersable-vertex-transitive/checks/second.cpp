// Own method for A2: no loop over class sets T. List all noncrossing perfect matchings of 2m points with few ears and few sum classes;
// DFS over sets of b pairwise disjoint ones (first one = orbit representative of the smallest orbit in the set); H = rest of T.
#include <bitset>
#include <vector>
#include <map>
#include <set>
#include <unordered_map>
#include <functional>
#include <algorithm>
#include <cstdio>
#include <cstdlib>
#include <cstring>
using namespace std; typedef bitset<225> EB; typedef unsigned U;
int m,N,G,b; int P(int x){return __builtin_popcount(x);}
int eid(int i,int j){ if(i&1)swap(i,j); return (i/2)*m+(j/2);} // even i, odd j
int cls(int i,int j){return ((i+j)%N-1)/2;}
struct M{EB e;U c;int t;int orb;}; vector<M> L; int maxt,maxc;
vector<pair<int,int>> st; int mate[64];
void gen(vector<pair<int,int>> s,U c,int t){ while(!s.empty()&&s.back().first>s.back().second)s.pop_back();
 if(s.empty()){ if(t<3)return; M x;x.c=c;x.t=t;x.orb=-1;for(int i=0;i<N;i+=2)x.e.set(eid(i,mate[i]));L.push_back(x);return;}
 auto [l,r]=s.back();s.pop_back();
 for(int k=r;k>l;k-=2){int nt=t+(k==l+1)+(l==0&&k==N-1);U nc=c|1u<<cls(l,k); if(nt>maxt||P(nc)>maxc)continue; mate[l]=k;mate[k]=l; auto q=s;q.push_back({l+1,k-1});q.push_back({k+1,r});gen(q,nc,nt);} }
int g8(const EB&h){ // shortest cycle by BFS from all
 vector<int> a[64];for(int i=0;i<225;i++)if(h[i]){int x=2*(i/m),y=2*(i%m)+1;a[x].push_back(y);a[y].push_back(x);}
 for(int i=0;i<N;i++)if(a[i].size()!=3){puts("DEGREE");exit(1);}
 int best=99;for(int s=0;s<N;s+=2){int d[64],p[64];fill(d,d+64,-1);vector<int>q{s};d[s]=0;p[s]=-1;for(size_t i=0;i<q.size();i++){int v=q[i];for(int w:a[v])if(d[w]<0){d[w]=d[v]+1;p[w]=v;q.push_back(w);}else if(w!=p[v])best=min(best,d[v]+d[w]+1);}}return best;}
vector<EB> CE; vector<int> orbT; int excess; double W=0; long long leaf=0,hit=0; map<int,long long> gh; vector<int> osz;
void fin(const EB&u,U c,int o,int mu){ // all T superset of c, |T|=b+3
 int need=b+3-P(c); vector<int> fr;for(int i=0;i<m;i++)if(!(c>>i&1))fr.push_back(i);
 function<void(int,U,int)> r=[&](int i,U T,int n){ if(!n){EB h;for(int x=0;x<m;x++)if(T>>x&1)h|=CE[x];h&=~u;int g=g8(h);leaf++;gh[g]++;W+=(b?double(osz[o])/mu:1.0)/orbT[T];
   if(g>=G){hit++;if(hit<4){printf("HIT g=%d:",g);for(int i=0;i<225;i++)if(h[i])printf(" %d-%d",2*(i/m),2*(i%m)+1);puts("");}}return;}
  for(size_t j=i;j+n<=fr.size();j++)r(j+1,T|1u<<fr[j],n-1);}; r(0,c,need);}
void dfs(const vector<int>&cand,size_t from,int left,int ex,const EB&u,U c,int o,int mu){ if(!left){fin(u,c,o,mu);return;}
 for(size_t i=from;i<cand.size();i++){const M&x=L[cand[i]]; if(x.t-3+ex>excess||P(x.c|c)>b+3||(x.e&u).any())continue;
  if(left==1){fin(u|x.e,c|x.c,o,mu+(x.orb==o));continue;}
  vector<int> nc;U cc=c|x.c;for(size_t j=i+1;j<cand.size();j++){const M&y=L[cand[j]];if(P(y.c|cc)<=b+3&&(y.e&x.e).none())nc.push_back(cand[j]);}
  dfs(nc,0,left-1,ex+x.t-3,u|x.e,cc,o,mu+(x.orb==o));}}
int main(int a,char**v){m=atoi(v[1]);N=2*m;b=atoi(v[2]);G=atoi(v[3]);maxt=9-b;maxc=b+3;excess=6-b;CE.resize(m);
 for(int i=0;i<N;i+=2)for(int j=1;j<N;j+=2)CE[cls(i,j)].set(eid(i,j));
 orbT.assign(1u<<m,0);for(U T=0;T<(1u<<m);T++)if(P(T)==b+3){set<U> s;for(int r=0;r<m;r++)for(int z:{1,-1}){U q=0;for(int x=0;x<m;x++)if(T>>x&1)q|=1u<<(((z*x+r)%m+m)%m);s.insert(q);}orbT[T]=s.size();}
 if(b){gen({{0,N-1}},0,0);} auto less=[](const EB&x,const EB&y){for(int i=0;i<225;i++)if(x[i]!=y[i])return x[i]<y[i];return false;};
 stable_sort(L.begin(),L.end(),[](const M&x,const M&y){return x.t>y.t;});
 unordered_map<EB,int> ix;for(size_t i=0;i<L.size();i++)ix[L[i].e]=i; vector<int> rep;
 for(size_t i=0;i<L.size();i++)if(L[i].orb<0){int o=rep.size();rep.push_back(i);int c=0;for(int r=0;r<N;r++)for(int z:{1,-1}){EB e;for(int k=0;k<225;k++)if(L[i].e[k]){int x=((z*2*(k/m)+r)%N+N)%N,y=((z*(2*(k%m)+1)+r)%N+N)%N;e.set(eid(x,y));}auto it=ix.find(e);if(it==ix.end()){puts("ORBIT?");exit(1);}if(L[it->second].orb<0){L[it->second].orb=o;c++;}}osz.push_back(c);}
 fprintf(stderr,"m=%d b=%d matchings %zu orbits %zu\n",m,b,L.size(),rep.size());
 if(!b)fin(EB(),0,-1,0); else for(size_t o=0;o<rep.size();o++){const M&x=L[rep[o]];vector<int> c;for(size_t j=0;j<L.size();j++)if(L[j].orb>=(int)o&&(int)j!=rep[o]&&P(L[j].c|x.c)<=b+3&&L[j].t-3+x.t-3<=excess&&(L[j].e&x.e).none())c.push_back(j);
  dfs(c,0,b-1,x.t-3,x.e,x.c,o,1);}
 fprintf(stderr,"b=%d leaves %lld weighted count (over T orbits) %.4f girth>=%d: %lld; girth histogram",b,leaf,W,G,hit);for(auto&p:gh)fprintf(stderr," %d:%lld",p.first,p.second);fprintf(stderr,"\n");}
