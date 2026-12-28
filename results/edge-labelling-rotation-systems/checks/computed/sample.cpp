// all (or sampled) rotation systems: faces, inducedness. Input: n m, edges. argv: part parts [samples seed]; vertex 0 rotation fixed.
#include <cstdio>
#include <cstdlib>
#include <cstring>
#include <iostream>
#include <vector>
#include <map>
#include <array>
#include <algorithm>
#include <random>
using namespace std; typedef unsigned long long u64;
int n,m,U[64],V[64]; vector<int> inc[16]; vector<vector<vector<int>>> R; int nxt[16][64];
int rot[16][16],deg_[16];
int faces(){ // dart 2e: U->V, 2e+1: V->U
 static unsigned char s[128]; memset(s,0,2*m); int f=0;
 for(int d=0;d<2*m;d++) if(!s[d]){f++;int x=d;do{s[x]=1;int e=x>>1;int h=(x&1)?U[e]:V[e];int g=nxt[h][e];x=2*g+(U[g]==h?0:1);}while(x!=d);}
 return f;}
// inducedness: edge 0 can be given label 1 (cyclic shift). choose first edge at each vertex; keep transitive reach masks
u64 adj[64];
bool acyc(){ // Kahn on adj
 u64 alive=(m==64)?~0ull:((1ull<<m)-1); 
 while(alive){u64 has=0;for(u64 a=alive;a;a&=a-1)has|=adj[__builtin_ctzll(a)];u64 src=alive&~has;if(!src)return false;alive&=~src;} return true;}
bool rec(int v){ if(v==n) return true; int d=deg_[v];
 if(d<=1) return rec(v+1);
 int only=-1; if(U[0]==v||V[0]==v){for(int i=0;i<d;i++)if(rot[v][i]==0)only=i;}
 for(int s=0;s<d;s++){ if(only>=0&&s!=only)continue;
  for(int i=0;i+1<d;i++) adj[rot[v][(s+i)%d]]|=1ull<<rot[v][(s+i+1)%d];
  bool ok=acyc()&&rec(v+1);
  for(int i=0;i+1<d;i++) adj[rot[v][(s+i)%d]]&=~(1ull<<rot[v][(s+i+1)%d]);
  if(ok)return true;} return false;}
void setv(int v,const vector<int>&p){int d=p.size();for(int i=0;i<d;i++){rot[v][i]=p[i];nxt[v][p[i]]=p[(i+1)%d];}}
int main(int c,char**a){ u64 part=atoll(a[1]),parts=atoll(a[2]);u64 samples=c>3?atoll(a[3]):0; mt19937_64 rng(c>4?atoll(a[4]):1);
 cin>>n>>m; for(int i=0;i<m;i++){cin>>U[i]>>V[i];inc[U[i]].push_back(i);inc[V[i]].push_back(i);}
 R.resize(n);u64 tot=1; for(int v=0;v<n;v++){deg_[v]=inc[v].size(); if(!samples){auto p=inc[v];do{R[v].push_back(p);}while(v>0&&next_permutation(p.begin()+1,p.end()));tot*=R[v].size();}}
 map<int,array<u64,2>> res; 
 u64 lo=samples?0:tot*part/parts,hi=samples?samples:tot*(part+1)/parts;
 for(u64 x=lo;x<hi;x++){ u64 y=x; for(int v=0;v<n;v++){ if(samples){auto p=inc[v];shuffle(p.begin()+1,p.end(),rng);setv(v,p);} else {setv(v,R[v][y%R[v].size()]);y/=R[v].size();}}
  int f=faces(); bool ind=rec(0); res[f][0]++; res[f][1]+=ind; }
 for(auto&[f,q]:res) printf("%d %llu %llu\n",f,q[0],q[1]);
}
