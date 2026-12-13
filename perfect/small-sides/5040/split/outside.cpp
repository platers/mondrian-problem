#include "larger.hpp"
#include <sstream>
int main(int argc,char**argv){
 auto q=make_unique<Screen>();auto&s=*q;
 s.start();
 M r,l;long long limit;
 long long n=0,failed3=0,failed5=0,passed=0,other=0;
 map<pair<int,int>,array<long long,2>> tally;
 while(cin>>r>>l>>limit){
    assert((r&l)==0&&bitcount(r|l)==42);
    auto a=s.bin(r,l,3),b=s.bin(l,r,3),u=s.bin(r,l,5),v=s.bin(l,r,5);
    bool p=s.can3(a)&&s.can3(b),t=s.can5(u)&&s.can5(v);
    n++;failed3+=!p;failed5+=!t;
    auto &z=tally[{min(bitcount(a),bitcount(b)),min(bitcount(u),bitcount(v))}];
    z[0]++;
    if(p&&t){cout<<r<<' '<<l<<' '<<limit<<'\n';passed++;z[1]++;}
    if(!p&&!t)other++;
 }
 assert(cin.eof()&&n-failed3-failed5+other==passed);
 for(auto a:tally)cerr<<a.first.first<<" "<<a.first.second<<" "<<a.second[0]<<" "<<a.second[1]<<endl;
 cerr<<"total "<<n<<" fail-3 "<<failed3<<" fail-5 "<<failed5<<" both "<<other<<" retained "<<passed<<endl;
}
