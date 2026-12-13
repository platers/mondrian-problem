// Compare the exact sum transition against direct subset enumeration.
#include "multi.hpp"
#include <memory>
#include <random>
using namespace std;
int main(){
 auto ptr=make_unique<Solver>();auto &s=*ptr;mt19937 gen(37);s.n=5040;s.k=42;
 int tests=0;long long emitted=0;
 for(int t=0;t<3000;t++){
    int g=1+gen()%12;
    for(int j=0;j<42;j++)s.x[j]=g*(1+gen()%200);
    int k=3+gen()%13,total=0;
    M mask=0;
    while(bitcount(mask)<k)mask|=M(1)<<(gen()%39);
    M req=mask&gen()&gen()&gen();
    M drop=M(3)<<40;
    int target=1+gen()%5040;
    if(t%2==0){
       M chosen=mask&gen();
       target=s.totalWidth(chosen|req);
       if(target<2||target>5040)target=5040;
    }
    s.x[40]=target/2;s.x[41]=target-s.x[40];
    auto out=s.joinList(0,mask,req,drop);
    vector<M> naive;
    for(M m=mask;m;m=(m-1)&mask)if((m&req)==req&&s.totalWidth(m)==target)naive.push_back(m);
    sort(out.begin(),out.end());sort(naive.begin(),naive.end());
    assert(out==naive);tests++;emitted+=out.size();
 }
 cout<<tests<<" comparisons, "<<emitted<<" replacement masks. All exact matches.\n";
}
