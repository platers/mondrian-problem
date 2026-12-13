#include "phaselib.hpp"
#include <memory>
int main(int argc,char**argv){
  auto holder=make_unique<Supports>();auto&s=*holder;
  s.n=5040;s.k=42;s.A=604800;s.prepare();s.cap=atoll(argv[1]);
  int part=atoi(argv[2]),parts=atoi(argv[3]);
  M r,l;long long prev,seen=0,used=0,calls=0,late=0,early=0;
  ios::sync_with_stdio(false);cin.tie(nullptr);
  auto report=[&](){cerr<<seen<<" "<<used<<" "<<s.sets<<" "<<s.lines<<" "<<s.states<<" "<<calls<<" "<<early<<" "<<late<<" "<<double(clock())/CLOCKS_PER_SEC<<endl;};
  while(cin>>r>>l>>prev){
     if(seen++%parts!=part)continue;
     ++used;s.pc=0;
     if(s.test(r,l)){
         if(s.pc>s.cap)late++;else early++;
         cout<<r<<" "<<l<<" "<<s.pc<<"\n";
     }
     calls+=s.pc;
     if(used%20000==0)report();
  }
  assert(cin.eof());
  report();
}
