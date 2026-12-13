// Differential test of the interval filter. Enumerate every selection of
// distinct lengths on a tiny board with arbitrary nonzero modular weights.
// At each balanced placement, the fast necessary test must accept.
#define main solver_main
#include "flow2.cpp"
#undef main
int x0[12],v0[12],r0[12],N,Q;long long total,zero;
Solver::Flow test;
void run(int d,int k){
 if(d>N){
    total++;
    if(k==0)return;
    for(int i=0;i<=N;i++)if(r0[i]%Q)return;
    zero++;assert(test.possible(N,Q,k,x0,v0));return;
 }
 run(d+1,k);
 for(int x=0;x+d<=N;x++)for(int t=1;t<Q;t++){
    r0[x]+=t;r0[x+d]-=t;
    x0[k]=d;v0[k]=t;
    run(d+1,k+1);
    r0[x]-=t;r0[x+d]+=t;
 }
}
int main(){
 for(N=3;N<=6;N++)for(Q=2;Q<=6;Q++)run(1,0);
 cout<<total<<" tested, "<<zero<<" balanced nonempty placements, all retained"<<endl;
}
