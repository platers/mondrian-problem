#ifdef FULL
#include "ordinary.hpp"
#else
#include "advance.hpp"
#endif
int main(int argc,char**argv){
 assert(argc==5);
 Solver s;s.n=atoi(argv[1]);s.k=atoi(argv[2]);s.A=s.n*s.n/s.k;
 s.part=atoi(argv[3]);s.parts=atoi(argv[4]);assert(s.part>=0&&s.part<s.parts);
 s.prep();s.cap=50000000000LL;
 bool open=s.choose(s.full,0,s.m-s.k);
 cout<<s.n<<" "<<s.k<<" "<<s.part<<" "<<s.parts<<" "<<s.which<<" "<<s.nodes<<" "<<s.sets<<" "<<s.lines<<" "<<s.states<<" "<<s.pc<<" "<<(open?"open":"excluded")<<endl;
}
