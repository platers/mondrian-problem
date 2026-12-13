#include "multi.hpp"
#include <memory>
int main(){
 auto p=make_unique<Solver>();auto&s=*p;
 s.n=5040;s.A=604800;s.k=42;s.init();s.cap=20000000;
 M r,l,other;long long total=0,count=0;
 while(cin>>r>>l>>other){
  s.pc=0;if(s.check(r,l))cout<<r<<" "<<l<<" "<<s.pc<<"\n";
  total+=s.pc;count++;
  if(count%100==0)cerr<<count<<" "<<total<<"\n";
 }
 assert(cin.eof());cerr<<count<<" "<<total<<endl;
}
