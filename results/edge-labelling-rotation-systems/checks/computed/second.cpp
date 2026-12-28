// Second program for the searches of the paragraph "Computed", written by an AI referee separately from search.cpp.
// Inducedness is tested by a direct search for a labelling 1..m, not by Lemma 4. Log: second.txt
// Build: c++ -O2 -std=c++17 -o second second.cpp   Run: ./second A 7 13 part parts   (n, largest m, part of the list); ./second A 6 14 0 1
#include <cstdio>
#include <cstdlib>
#include <cstring>
#include <vector>
#include <algorithm>
#include <random>
#include <set>
using namespace std; typedef unsigned long long U;
struct G{int n,m; vector<int>a,b; vector<vector<int>> at;};
G mk(int n,const vector<pair<int,int>>&E){G g;g.n=n;g.m=E.size();g.at.resize(n);int i=0;for(auto&e:E){g.a.push_back(e.first);g.b.push_back(e.second);g.at[e.first].push_back(i);g.at[e.second].push_back(i);i++;}return g;}
int suc[10][40],pre[10][40]; U inc_[10];
int faces(const G&g){ // union of darts: dart (e,v)= edge e arriving at v
  bool s[80]={0};int f=0;for(int e=0;e<g.m;e++)for(int k=0;k<2;k++)if(!s[2*e+k]){f++;int x=e,v=k?g.b[e]:g.a[e];for(;;){int i=2*x+(v==g.b[x]);if(s[i])break;s[i]=1;x=suc[v][x];v=g.a[x]^g.b[x]^v;}}return f;}
vector<unsigned> stamp; unsigned cur=0; set<U> big;
bool okat(int v,int e,U S){U T=S&inc_[v];if(!T)return true;return (T>>pre[v][e])&1;} // e must follow the last labelled edge at v
bool go(const G&g,U S,int c){ if(c==g.m)return true;
  if(g.m<=22){if(stamp[S]==cur)return false;stamp[S]=cur;} else if(!big.insert(S).second)return false;
  for(int e=0;e<g.m;e++)if(!((S>>e)&1)&&okat(g.a[e],e,S)&&okat(g.b[e],e,S)&&go(g,S|(1ull<<e),c+1))return true;
  return false;}
bool induced(const G&g){cur++;big.clear();return go(g,1,1);}
void setrot(int v,const vector<int>&p){int d=p.size();for(int i=0;i<d;i++){suc[v][p[i]]=p[(i+1)%d];pre[v][p[(i+1)%d]]=p[i];}}
void prep(const G&g){if(g.m<=22&&stamp.size()<(1u<<g.m)){stamp.assign(1u<<g.m,0);cur=0;}for(int v=0;v<g.n;v++){inc_[v]=0;for(int e:g.at[v])inc_[v]|=1ull<<e;}}
U tot[60],bad[60]; int mn; bool all,fix0;
void en(const G&g,int v){ if(v==g.n){int f=faces(g);tot[f]++;if(!all&&f>mn)return;if(f<mn)mn=f;if(!induced(g))bad[f]++;return;}
  auto p=g.at[v];do{setrot(v,p);en(g,v+1);}while(!(v==0&&fix0)&&next_permutation(p.begin()+1,p.end()));}
void run(const G&g){memset(tot,0,sizeof tot);memset(bad,0,sizeof bad);mn=99;prep(g);en(g,0);}
int main(int c,char**a){ string md=a[1];
 if(md=="K"){int n=atoi(a[2]);all=atoi(a[3]);fix0=atoi(a[4]);int del=atoi(a[5]);vector<pair<int,int>>E;for(int i=0;i<n;i++)for(int j=i+1;j<n;j++)if(!(del&&i==n-2))E.push_back({i,j});G g=mk(n,E);run(g);
  for(int f=0;f<60;f++)if(tot[f])printf("F%d notinduced %llu total %llu\n",f,bad[f],tot[f]);printf("tested for F=%d%s\n",mn,all?" and all":"");}
 if(md=="A"){int n=atoi(a[2]),maxm=atoi(a[3]),part=atoi(a[4]),parts=atoi(a[5]);int P=n*(n-1)/2;vector<pair<int,int>>pr;int id[8][8];for(int i=0;i<n;i++)for(int j=i+1;j<n;j++){id[i][j]=id[j][i]=pr.size();pr.push_back({i,j});}
  vector<vector<int>>pm;vector<int>q(n);for(int i=0;i<n;i++)q[i]=i;do{vector<int>r;for(auto&e:pr)r.push_back(id[q[e.first]][q[e.second]]);pm.push_back(r);}while(next_permutation(q.begin(),q.end()));
  vector<char>seen(1u<<P,0);int k=0,cnt=0,conn=0;U sysm=0;
  for(unsigned S=0;S<(1u<<P);S++)if(!seen[S]){for(auto&r:pm){unsigned T=0;for(unsigned t=S;t;t&=t-1)T|=1u<<r[__builtin_ctz(t)];seen[T]=1;}
   vector<pair<int,int>>E;for(int i=0;i<P;i++)if((S>>i)&1)E.push_back(pr[i]);
   vector<int>cp(n);for(int i=0;i<n;i++)cp[i]=i;for(int z=0;z<n;z++)for(auto&e:E){int w=min(cp[e.first],cp[e.second]);cp[e.first]=cp[e.second]=w;}bool ok=true;for(int x:cp)if(x)ok=false;if(!ok)continue;conn++;
   if((int)E.size()>maxm)continue;G g=mk(n,E);int D=0;for(auto&x:g.at)D=max(D,(int)x.size());if(D<3)continue;cnt++;if(k++%parts!=part)continue;
   all=false;fix0=false;run(g);sysm+=tot[mn];if(bad[mn]){printf("NONINDUCED n=%d m=%d minF=%d bad %llu of %llu edges",n,g.m,mn,bad[mn],tot[mn]);for(auto&e:E)printf(" %d%d",e.first,e.second);puts("");}}
  printf("n=%d connected %d, in range with maxdeg>=3: %d, part %d/%d done, max genus systems tested %llu\n",n,conn,cnt,part,parts,sysm);}
 if(md=="S"){int n=atoi(a[2]);U N=atoll(a[3]);mt19937_64 r(987);vector<pair<int,int>>E;for(int i=0;i<n;i++)for(int j=i+1;j<n;j++)E.push_back({i,j});G g=mk(n,E);prep(g);int want=((n-1)*(n-2)/2)%2?2:1;U A=0,I=0;while(A<N){for(int v=0;v<n;v++){auto p=g.at[v];shuffle(p.begin(),p.end(),r);setrot(v,p);}if(faces(g)==want){A++;I+=induced(g);}}printf("K%d sample: induced %llu of %llu\n",n,I,A);}
}
