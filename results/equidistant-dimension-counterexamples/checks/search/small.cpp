// Usage: geng -cq 9 | ./small               Log: small.log
// graph6 on stdin: test psi <= dim+eqdim for each connected graph; own code from the definitions
#include <iostream>
#include <cstdio>
#include <string>
#include <vector>
#include <map>
#include <algorithm>
using namespace std; typedef unsigned U;
int main(){string s;long N=0,bad=0,eq=0;vector<vector<U>> byk;int pn=0;
 while(getline(cin,s)){int n=s[0]-63;if(n!=pn){pn=n;byk.assign(n+1,{});for(U b=0;b<(1u<<n);b++)byk[__builtin_popcount(b)].push_back(b);}
  int d[12][12];for(int i=0;i<n;i++)for(int j=0;j<n;j++)d[i][j]=i==j?0:99;
  int k=0;for(int j=1;j<n;j++)for(int i=0;i<j;i++,k++)if((s[1+k/6]-63)>>(5-k%6)&1)d[i][j]=d[j][i]=1;
  for(int k=0;k<n;k++)for(int i=0;i<n;i++)for(int j=0;j<n;j++)d[i][j]=min(d[i][j],d[i][k]+d[k][j]);
  vector<U> A,B,C;for(int x=0;x<n;x++)for(int y=x+1;y<n;y++){U a=0,b=(1u<<x)|(1u<<y);map<int,U> c;for(int u=0;u<n;u++){int f=d[u][x]-d[u][y];if(f)a|=1u<<u;else b|=1u<<u;c[f]|=1u<<u;}
   A.push_back(a);B.push_back(b);for(auto&p:c)C.push_back(((1u<<n)-1)&~p.second);}
  auto mn=[&](vector<U>&R){sort(R.begin(),R.end(),[](U a,U b){return __builtin_popcount(a)<__builtin_popcount(b);});R.erase(unique(R.begin(),R.end()),R.end());
   for(int k=1;k<=n;k++)for(U b:byk[k]){bool o=1;for(U r:R)if(!(r&b)){o=0;break;}if(o)return k;}return n+1;};
  int p=mn(C),a=mn(A),b=mn(B);N++;if(p>a+b){bad++;cout<<"BAD "<<s<<" "<<a<<b<<p<<"\n";}if(p==a+b)eq++;}
 printf("graphs %ld counterexamples %ld equality %ld\n",N,bad,eq);}
