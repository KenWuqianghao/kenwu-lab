// Exhaustive test: for each rotation system of a graph, count faces and test "induced by an edge labelling".
// input: lines "name n m u1 v1 ... um vm". arg1: mode 0 = test only minimum-face rotations, 1 = test all.
#include <cstdio>
#include <cstdlib>
#include <cstring>
#include <vector>
#include <algorithm>
#include <map>
using namespace std;
typedef unsigned int u32;
int n,m; int eu[40],ev[40];
vector<int> inc[12];          // incident edge ids at v (base order)
int rot[12][12];              // current rotation at v: edge ids
int deg[12];
// induced test
u32 adjm[40];
int ord[12],no;
static inline bool acyclic(){
    u32 R=(m==32)?0xffffffffu:((1u<<m)-1);
    for(;;){ u32 rem=0; for(u32 t=R;t;t&=t-1){int e=__builtin_ctz(t); if(!(adjm[e]&R)) rem|=1u<<e;}
        if(!rem) return R==0; R&=~rem; if(!R) return true; }
}
bool rec(int k){
    if(k==no) return true;
    int v=ord[k],d=deg[v];
    u32 save[12];
    for(int j=0;j<d;j++) save[j]=adjm[rot[v][j]];
    for(int c=0;c<d;c++){ // cut between position c-1 and c: linear order starts at c
        for(int j=0;j<d-1;j++){ int a=rot[v][(c+j)%d], b=rot[v][(c+j+1)%d]; adjm[a]|=1u<<b; }
        if(acyclic() && rec(k+1)) { for(int j=0;j<d;j++) adjm[rot[v][j]]=save[j]; return true; }
        for(int j=0;j<d;j++) adjm[rot[v][j]]=save[j];
    }
    return false;
}
bool induced(){ memset(adjm,0,sizeof adjm); return rec(0); }
int faces(){
    // dart 2e: eu->ev, 2e+1: ev->eu. next dart after arriving at head h along edge e: successor of e in rot[h]
    static int pos[12][40]; 
    for(int v=0;v<n;v++) for(int j=0;j<deg[v];j++) pos[v][rot[v][j]]=j;
    u32 seen[2]={0,0}; int f=0; 
    bool sn[80]; memset(sn,0,sizeof sn);
    for(int d0=0;d0<2*m;d0++) if(!sn[d0]){ f++; int d=d0; while(!sn[d]){ sn[d]=1; int e=d>>1; int h=(d&1)?eu[e]:ev[e];
        int e2=rot[h][(pos[h][e]+1)%deg[h]]; d=2*e2+((eu[e2]==h)?0:1); } }
    (void)seen; return f;
}
int mode; long long tot[64],tested[64],bad[64]; int minF; int firstbad[64][12][12]; bool hasbad[64];
void leaf(){
    int f=faces(); tot[f]++;
    if(mode==0){ if(f>minF) return; if(f<minF){ minF=f; } }
    tested[f]++;
    if(!induced()){ if(!hasbad[f]){hasbad[f]=1; memcpy(firstbad[f],rot,sizeof rot);} bad[f]++; }
}
void en(int v){
    if(v==n){ leaf(); return; }
    int d=deg[v];
    if(d<=2){ for(int j=0;j<d;j++) rot[v][j]=inc[v][j]; en(v+1); return; }
    vector<int> p(inc[v].begin()+1,inc[v].end());
    sort(p.begin(),p.end());
    rot[v][0]=inc[v][0];
    if(v==0&&getenv("FIX0")){ for(int j=1;j<d;j++) rot[v][j]=p[j-1]; en(v+1); return; }
    do{ for(int j=1;j<d;j++) rot[v][j]=p[j-1]; en(v+1); }while(next_permutation(p.begin(),p.end()));
}
int main(int argc,char**argv){
    mode=argc>1?atoi(argv[1]):0; char name[64];
    while(scanf("%63s %d %d",name,&n,&m)==3){
        for(int v=0;v<12;v++) inc[v].clear();
        for(int e=0;e<m;e++){ scanf("%d %d",&eu[e],&ev[e]); inc[eu[e]].push_back(e); inc[ev[e]].push_back(e);} 
        no=0; for(int v=0;v<n;v++){deg[v]=inc[v].size(); if(deg[v]>=3) ord[no++]=v;}
        sort(ord,ord+no,[](int a,int b){return deg[a]>deg[b];});
        memset(tot,0,sizeof tot);memset(tested,0,sizeof tested);memset(bad,0,sizeof bad);memset(hasbad,0,sizeof hasbad); minF=1000;
        en(0);
        int mf=0; while(!tot[mf]) mf++;
        printf("%s n=%d m=%d deg=",name,n,m); for(int v=0;v<n;v++) printf("%d",deg[v]);
        printf(" minF=%d |",mf);
        for(int f=0;f<64;f++) if(tot[f]){ if(mode==1||f==mf) printf(" F%d:%lld/%lld",f,bad[f],tot[f]); else printf(" F%d:?/%lld",f,tot[f]); }
        if(mode==0? bad[mf]>0 : true){ for(int f=0;f<64;f++) if((mode==1||f==mf)&&hasbad[f]){ printf(" | BAD F=%d rot:",f);
            for(int v=0;v<n;v++){ printf(" %d:(",v); for(int j=0;j<deg[v];j++){int e=firstbad[f][v][j]; printf("%d%s",eu[e]==v?ev[e]:eu[e],j+1<deg[v]?" ":"");} printf(")"); } if(mode==0)break; } }
        printf("\n"); fflush(stdout);
    }
}
