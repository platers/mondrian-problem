// Compile against a Screen with both axes and the main function disabled.
#include <random>
#include "screen.hpp"
int main(){
  std::mt19937 gen(23512);
  Screen s;
  int ok=0;
  while(ok<4000){
    // A mixture of straight cuts and five-tile windmills
    // in smaller squares. Side divisible by 144, areas can differ.
    int n=144;
    vector<pair<int,int>> t{{n,n}};
    while(t.size()<42){
      unsigned i=gen()%t.size();
      auto [w,h]=t[i];
      if(t.size()<=38&&w>=3&&h>=3&&gen()%2){
        int a=1+gen()%(w-2),b=a+1+gen()%(w-a-1);
        int c=1+gen()%(h-2),d=c+1+gen()%(h-c-1);
        t[i]={b,c};
        for(auto z:vector<pair<int,int>>{{w-b,d},{w-a,h-d},{a,h-c},{b-a,d-c}})t.push_back(z);
      }else if(w>1&&(h==1||gen()%2)){
        int x=1+gen()%(w-1); t[i]={x,h};t.emplace_back(w-x,h);
      }else if(h>1){
        int y=1+gen()%(h-1);t[i]={w,y};t.emplace_back(w,h-y);
      }
    }
    shuffle(t.begin(),t.end(),gen);
    int area=0;
    for(int i=0;i<42;i++){
       s.x[i]=t[i].first;s.y[i]=t[i].second;
       area+=s.x[i]*s.y[i];
    }
    assert(area==n*n);
    assert(s.evaluate(30000,4,false)==0);
    assert(s.evaluate(30000,4,true)==0);ok++;
  }
  cout<<ok<<" valid subdivisions retained across both checks, "<<s.timeout<<" calls at limit\n";
}
