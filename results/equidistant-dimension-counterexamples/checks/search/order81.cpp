// Path v_1..v_N plus one leaf u at v_j, n = N+1. Exact f(T) by exhaustive depth-first search (Lemma 5), no solver.
// Bound: the chosen positions after w, without v_j, contain no 3-term progression, so there are at most r(rest)+1 of them.
// Build: c++ -O2 -std=c++17 -o order81 order81.cpp ; run: ./order81 27 81
#include <cstdio>
#include <cstdlib>
#include <vector>
using namespace std;
static int rt[200];            // r(k)
// plain r(k): does [1..k] have a 3-AP-free subset of size target?
static bool ch[400];
static int K_, target_;
static bool goR(int i,int cnt){
    if(cnt>=target_) return true;
    if(i>K_) return false;
    {int len=K_-i+1; int b=(len==K_)?rt[K_-1]+1:rt[len]; if(cnt+b<target_) return false;}
    bool ok=true;
    for(int c=i-1;2*c-i>=1;c--) if(ch[c]&&ch[2*c-i]){ok=false;break;}
    if(ok){ch[i]=true; if(goR(i+1,cnt+1)){ch[i]=false;return true;} ch[i]=false;}
    return goR(i+1,cnt);
}
// tree search
static int N,J,PAR; static bool uin; static bool inA[400]; static long long nodes;
static int cntAfter[400]; // number of class positions > w
static int best_w[400], nb;
static bool go(int w,int cnt,int target){
    nodes++;
    if(cnt>=target) return true;
    while(w<=N && (w&1)!=PAR) w++;
    if(w>N) return false;
    int rem=cntAfter[w]+1;                  // class positions >= w
    int bound=rt[rem]+(( (J&1)==PAR && J>=w)?1:0);
    if(cnt+bound<target) return false;
    // try to add w
    bool ok=true;
    for(int c=w-1;c>=1&&ok;c--){
        if(!inA[c]||c==J) continue;         // centre must be in A and of degree 2 (v_J has degree 3)
        int x=2*c-w;
        if(x>=1&&inA[x]) ok=false;
        if(uin && c>J && x==J-1) ok=false;  // u is at distance c-J+1 from c
    }
    if(ok && uin && w<J){ int y=2*w-(J+1); if(y>=1&&inA[y]) ok=false; }  // w centre, u on the right
    if(ok){ inA[w]=true; if(go(w+1,cnt+1,target)){inA[w]=false; return true;} inA[w]=false; }
    return go(w+1,cnt,target);
}
static bool exists_tree(int n,int j,int target){   // any class
    N=n-1; J=j;
    for(PAR=0;PAR<2;PAR++){
        int c=0; for(int w=N;w>=1;w--){cntAfter[w]=c; if((w&1)==PAR)c++;}
        bool uclass=((J&1)!=PAR);
        for(int u=0;u<=(uclass?1:0);u++){
            uin=u; for(int i=0;i<=N+1;i++)inA[i]=false;
            if(go(1,u,target)) return true;
        }
    }
    return false;
}
int main(int argc,char**argv){
    rt[0]=0;
    for(int k=1;k<=60;k++){ K_=k; target_=rt[k-1]+1; rt[k]=goR(1,0)?rt[k-1]+1:rt[k-1]; }
    printf("r:"); for(int k=1;k<=60;k++)printf(" %d",rt[k]); printf("\n");
    for(int a=1;a<argc;a++){
        int n=atoi(argv[a]); int m=(n+1)/2; int target=rt[m];
        printf("n=%d eqdim(P_n)=%d target f=%d\n",n,n-target,target);
        vector<int> cex;
        for(int j=2;j<=(n-1)/2+0 && j<=n-2;j++){
            nodes=0; bool e=exists_tree(n,j,target);
            bool e2=exists_tree(n,j,target-1);
            printf("  j=%d f>=%d:%d f>=%d:%d eqdim=%d nodes=%lld\n",j,target,e,target-1,e2, e? n-target : (e2? n-target+1 : -1),nodes);
            fflush(stdout);
            if(!e) cex.push_back(j);
        }
        printf("n=%d counterexample j:",n); for(int j:cex)printf(" %d",j); printf("  (count %zu)\n",cex.size());
    }
}
