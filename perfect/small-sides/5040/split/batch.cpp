#include "projectlib.hpp"
#include <memory>
#include <sstream>
int main(int argc,char**argv){
 if(argc<5)return 2;
 long long cap=atoll(argv[3]);
 int part=atoi(argv[1]), parts=atoi(argv[2]);
 assert(part>=0&&part<parts&&parts>0&&cap>0);
 auto holder=make_unique<Supports>();auto&s=*holder;
 s.n=5040;s.k=42;s.A=604800;s.prepare();
 s.cap=cap;
 long long todo=0,open=0,any=0,late=0,allNodes=0;
 ifstream in(argv[4],ios::binary);assert(in);M r,l;
 auto report=[&](){
   cerr<<part<<" "<<parts<<" "<<todo<<" "<<s.sets<<" "<<s.lines<<" "<<s.states<<" "<<open<<" "<<any<<" "<<late<<" "<<allNodes<<" "<<double(clock())/CLOCKS_PER_SEC<<endl;
 };
 long long seq=0;
 while(in.read((char*)&r,sizeof r)){
    in.read((char*)&l,sizeof l);assert(in);
    if(seq++%parts!=part)continue;
    todo++;assert(!(r&l)&&bitcount(r|l)==42&&!((r|l)&~s.full));
    s.pc=0;
    if(s.test(r,l)){
       if(s.pc>cap)late++;else any++;
       open++;cout<<r<<" "<<l<<" "<<s.pc<<"\n";
    }
    allNodes+=s.pc;
    if(todo%2000==0)report();
 }
 assert(in.eof()&&in.gcount()==0);
 report();
 cerr<<"done "<<seq<<endl;
}
