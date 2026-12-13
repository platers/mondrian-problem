#include "tightlib.hpp"
#include <memory>
#include <sstream>
int main(int argc,char**argv){
 if(argc!=4)return 2;
 auto holder=make_unique<Supports>();auto&s=*holder;
 s.n=5040;s.k=42;s.A=604800;s.prepare();s.cap=atoll(argv[3]);
 int part=atoi(argv[1]),parts=atoi(argv[2]);
 assert(part>=0&&part<parts&&s.cap>0);
 M r,l;long long prev,total=0,todo=0,any=0,late=0,nodes=0;
 auto log=[&](){
  cerr<<part<<" "<<parts<<" "<<total<<" "<<todo<<" "<<s.states<<" "<<any<<" "<<late<<" "<<nodes<<" "<<double(clock())/CLOCKS_PER_SEC<<endl;
 };
 while(cin>>r>>l>>prev){
   if(total++%parts!=part)continue;
   assert(!(r&l)&&bitcount(r|l)==42&&!((r|l)&~s.full));
   ++todo;s.pc=0;
   if(s.test(r,l)){
     if(s.pc>s.cap)++late;else ++any;
     cout<<r<<" "<<l<<" "<<s.pc<<endl;
   }
   nodes+=s.pc;
   if(todo%250==0)log();
 }
 assert(cin.eof()&&s.states==todo);
 log();
 cerr<<"done "<<total<<" "<<todo<<" "<<any<<" "<<late<<endl;
}
