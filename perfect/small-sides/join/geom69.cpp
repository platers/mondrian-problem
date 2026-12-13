#ifdef CACHE
#include "cache32.hpp"
#else
#include "advance.hpp"
#endif
#include <memory>
int main(int argc,char**argv){
 auto h=make_unique<Solver>();auto&s=*h;
 s.n=6930;s.k=33;s.A=1455300;
 s.init();s.cap=atoll(argv[1]);s.pc=0;
 M r,l; long long seen=0,total=0,left=0;
 ios::sync_with_stdio(false);cin.tie(nullptr);
 auto report=[&](){cerr<<seen<<" "<<s.lines<<" "<<s.states<<" "<<total<<" "<<left<<" "<<double(clock())/CLOCKS_PER_SEC<<endl;};
 while(cin>>r>>l){
    ++seen;assert(!(r&l)&&bitcount(r|l)==33&&!((r|l)>>50));
    s.pc=0;
    if(s.check(r,l)){++left;cout<<r<<" "<<l<<'\n';}
    total+=s.pc;
    if(seen%10000==0)report();
 }
 assert(cin.eof());report();
}
