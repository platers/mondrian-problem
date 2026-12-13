// Cross-check the 0 + 25 and 0 + 30 subcase without signature buckets.
#include "larger.hpp"
#include <memory>
using namespace std;
int main(){
 auto t=make_unique<Screen>();auto &s=*t;s.start();
 M sel;long long z=0,sample=0;map<M,vector<M>> states;
 while(cin>>sel){
    if(z++%16037)continue;
    M other=sel&~s.F[5].z,fix=sel&s.F[5].z&s.F[5].rev;
    auto &v=states[sel];sample++;
    for(M m=other;;m=(m-1)&other){
      M r=fix|m,l=sel^r;
      auto &g=s.G[s.F[7].g];
      if(bitcount((r&g.a)|(l&g.b))==21&&s.code(r,l,true)==0
         &&s.testcycle(s.F[2].g,(r&s.G[s.F[2].g].a)|(l&s.G[s.F[2].g].b))
         &&s.testcycle(s.F[2].g,(r&s.G[s.F[2].g].b)|(l&s.G[s.F[2].g].a))
         &&s.can3(s.bin(r,l,3))&&s.can3(s.bin(l,r,3)))v.push_back(r);
      if(!m)break;
    }
 }
 assert(z==2475816);
 ifstream f("z5list");assert(f);M r,l,unused;long long all=0,matched=0;
 while(f>>r>>l>>unused){
   all++;
   assert(s.bin(r,l,5)==0&&!(r&l));
   auto p=states.find(r|l);if(p==states.end())continue;
   auto&v=p->second;auto it=find(v.begin(),v.end(),r);assert(it!=v.end());v.erase(it);matched++;
 }
 assert(f.eof()&&all==4367575);
 for(auto &a:states)assert(a.second.empty());
 cout<<sample<<" sampled selections, "<<matched<<" exact orientation matches, no discrepancies.\n";
}
