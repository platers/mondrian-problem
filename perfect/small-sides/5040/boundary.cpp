#include "lines.hpp"
int main(int argc,char**argv){
 int n,k,A,m;
 while(cin>>n>>k>>A>>m){
  Solver s;s.n=n;s.k=k;s.A=A;s.cap=atoll(argv[1]);if(argc>3){s.part=atoi(argv[2]);s.parts=atoi(argv[3]);}s.init();assert(s.m==m);
  bool f=s.choose(s.full,0,m-k);
  cout<<n<<" "<<k<<" "<<s.part<<" "<<s.parts<<" "<<s.vis<<" "<<s.which<<" "<<s.nodes<<" "<<s.sets<<" "<<s.lines<<" "<<s.states<<" "<<s.pc<<" "<<(f?"open":"excluded")<<endl;
 }
}
