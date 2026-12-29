// Exact-integer enumeration for the minimum-triangle cut (k=1, B=N(v), T(v) minimal). Reads tab/<m>_<crit>.txt.
// Layer 1: states (M,b,nB). Layer 2: all partition pairs (B,A) with Gale-Ryser. mode "1", "2" or "dump".
#include <cstdio>
#include <cstdlib>
#include <cstring>
#include <vector>
#include <algorithm>
#include <functional>
using namespace std; typedef long long ll; typedef vector<int> V;
int m; vector<pair<ll,ll>> tab;
// Tmax for delta <= num/den
ll TM(ll num,ll den){ if(num<=0) return 0; for(auto&p:tab) if(((__int128)num<<30)<=(__int128)p.first*den) return p.second; return tab.back().second; }
// largest sum of squares of at least n parts, each in 1..cap, with sum M; -1 if impossible
ll G(ll M,ll cap,ll n){ if(M==0) return n==0?0:-1; if(cap<1||M<n) return -1; if(cap==1) return M;
  ll r=M-n,k=r/(cap-1),rem=r%(cap-1); if(k+(rem>0)<=n) return k*cap*cap+(rem?(rem+1)*(rem+1):0)+(n-k-(rem>0));
  k=M/cap; return k*cap*cap+(M%cap)*(M%cap); }
int main(int c,char**v){ const char*mode=v[1]; const char*crit=v[2]; m=atoi(v[3]); char fn[99]; sprintf(fn,"tab/%d_%s.txt",m,crit);
  FILE*f=fopen(fn,"r"); if(!f){puts("no table");return 1;} char line[200]; while(fgets(line,200,f)) if(line[0]!='#'){ll a,b;sscanf(line,"%lld %lld",&a,&b);tab.push_back({a,b});}
  ll Tall=tab.back().second, Mmax=m-2+3*(Tall>0?Tall-1:0)/m; ll states=0,left=0,pairs=0,leftp=0,bn=0; bool dump=!strcmp(mode,"dump");
  if(dump) Mmax=atoi(v[4]);
  for(ll M=2;M<=Mmax;M+=2){ ll T1=TM(2*m*M,(ll)m*m-1); if(!dump&&m*M>(ll)m*(m-2)+3*(T1-1)) continue; bool need2=dump;
    for(ll b=1;b<=min(M,(ll)m-2)&&!dump;b++){ ll M0=M+m-2-2*b; if(M0<=0) continue; ll T=min(T1,TM(2*M0,m)), j=m-2-b;
      vector<ll> H(M+2,-1); for(ll a=1;a<=M/2;a++) H[a]=max(H[a-1],G(M,a,max(b,a+1)));
      for(ll nB=(M+b-1)/b;nB<=min(M,(ll)m+1);nB++){ ll SB=G(M,b,nB); ll SA=H[min(nB,M/2)]; if(SB<0||SA<0) continue; states++;
        ll t1=(m-2)*M-SA-SB; ll SA0=(nB>1?G(M-b,nB-1,0):0)+j*j, SB0=SB-b*b+2*min(M-b,j*b)+j; ll t0=1+(m-2)*M0-SA0-SB0;
        if(max(1LL,max(t1,t0))<=T){ left++; need2=true; } } }
    if(!need2||mode[0]=='1') continue;
    // layer 2: every partition pair for this M
    V B,A; function<void(int,int)> recB,recA; V conj;
    auto check=[&](){ pairs++; if(dump){ for(int x:B)printf("%d ",x); printf("| "); for(int x:A)printf("%d ",x); puts(""); return; }
      ll SB=0,SA=0; for(int x:B)SB+=x*x; for(int x:A)SA+=x*x; ll T=T1,t=max(1LL,(m-2)*M-SA-SB); if(t>T) return;
      V BB=B; BB.resize(m+1,0); V AA=A; AA.resize(m-1,0);
      // triangles at every vertex of B
      { ll Tv=m+1+M/2, s=2*m*Tv; for(int x:BB) s+=max(0LL,(ll)(m-1-x)*(x+2)-(M-x)-Tv); ll t3=(s+2)/3-(ll)(m*m-1); t=max(t,t3); }
      for(size_t i=0;i<BB.size();i++){ if(i&&BB[i]==BB[i-1]) continue; ll b=BB[i],j=m-2-b,M0=M+m-2-2*b; if(M0<=0) return; T=min(T,TM(2*M0,m));
        ll s=0,r=j; for(size_t u=0;u<BB.size();u++) if(u!=i){ ll x=BB[u]; if(r>0){x++;r--;} s+=x*x; }
        ll sa=j*j; ll rr=b; for(int u=m-2;u>=0;u--){ ll x=AA[u]; if(x>0&&rr>0){x--;rr--;} sa+=x*x; } t=max(t,1+(m-2)*M0-s-sa); if(t>T) return; }
      for(size_t i=0;i<AA.size();i++){ if(i&&AA[i]==AA[i-1]) continue; ll a=AA[i],j=m-2-a,M2=M+m-2-2*a; if(M2<=0) return; T=min(T,TM(2*m*M2,(ll)m*m-4));
        ll s=j*j,r=j; for(size_t u=0;u<AA.size();u++) if(u!=i){ ll x=AA[u]; if(r>0){x++;r--;} s+=x*x; }
        ll rr=a; for(int u=m;u>=0;u--){ ll x=BB[u]; if(x>0&&rr>0){x--;rr--;} s+=x*x; } t=max(t,-3+(m-2)*M2-s); if(t>T) return; }
      if(m*M>(ll)m*(m-2)+3*(T-1)) return;
      leftp++; printf("LEFT m=%d %s M=%lld B=",m,crit,M); for(int x:B)printf("%d,",x); printf(" A="); for(int x:A)printf("%d,",x); printf(" t>=%lld T=%lld\n",t,T); };
    recA=[&](int rest,int cap){ if(!rest){ if((int)A.size()>=A[0]+1) check(); return; } if((int)A.size()>=m-2) return;
      int pre=0,cp=0; for(size_t i=0;i<=A.size();i++) cp+=i<conj.size()?conj[i]:0; for(int x:A)pre+=x;
      for(int x=min(min(rest,cap),cp-pre);x>=1;x--){ A.push_back(x); recA(rest-x,x); A.pop_back(); } };
    recB=[&](int rest,int cap){ if(!rest){ conj.assign(B[0],0); for(int x:B) for(int i=0;i<x;i++)conj[i]++;
      if(!dump){ // A is majorised by conj(B); after moving y, A minus y is majorised by conj(B minus y)
        ll s=0; for(int x:B)s+=x*x; for(int x:conj)s+=x*x; ll T=T1,t=max(1LL,(m-2)*M-s); bool dead=t>T;
        for(size_t i=0;i<B.size()&&!dead;i++){ if(i&&B[i]==B[i-1]) continue; ll b=B[i],j=m-2-b,M0=M+m-2-2*b; if(M0<=0){dead=true;break;} T=min(T,TM(2*M0,m));
          ll z=j*j,r=j; for(int u=0;u<m+1;u++) if(u!=(int)i){ ll x=u<(int)B.size()?B[u]:0; if(r>0){x++;r--;} z+=x*x; }
          for(int u=0;u<(int)conj.size();u++){ ll x=conj[u]-(u<b); z+=x*x; } t=max(t,1+(m-2)*M0-z); dead=t>T; }
        if(dead) return; bn++; }
      recA(M,M/2); return; } if((int)B.size()>=m+1) return;
      for(int x=min(rest,cap);x>=1;x--){ B.push_back(x); recB(rest-x,x); B.pop_back(); } };
    recB(M,min(M,(ll)m-2)); }
  if(!dump) printf("m=%d %s Mmax=%lld states=%lld layer1_left=%lld B_kept=%lld pairs=%lld layer2_left=%lld\n",m,crit,Mmax,states,left,bn,pairs,leftp); }
