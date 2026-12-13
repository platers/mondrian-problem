#include "screen.hpp"
int main(){
  ios::sync_with_stdio(false);cin.tie(nullptr);
  Screen a,b;M r,l,v;
  long long total=0,two[3]={},three[3]={};
  while(cin>>r>>l>>v){
     total++;a.make(r,l);
     int k=a.evaluate(30000,4,false);
     two[k]++;
     if(k)continue;
     b.make(r,l);k=b.evaluate(30000,4,true);
     three[k]++;
     if(!k)cout<<r<<" "<<l<<" "<<v<<"\n";
  }
  assert(cin.eof());
  cerr<<"initial "<<total<<"\n";
  auto report=[](long long *t,Screen&s){
    cerr<<"excluded "<<t[1]<<" + "<<t[2]<<" retained "<<t[0]<<" including "<<s.timeout<<" at limit\n";
  };
  report(two,a);report(three,b);
}
