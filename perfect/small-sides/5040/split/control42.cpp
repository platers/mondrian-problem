// Test the line sweep in isolation. Subdivide a square repeatedly into
// five rectangles around a central tile, or add an outside strip first.
// Areas may differ. Widths and heights must each be distinct.
#include "project.hpp"
#include <random>
#include <memory>
#include <set>
using namespace std;
int main(){
 mt19937 gen(178);
 auto q=make_unique<Solver>();Solver&s=*q;
 s.cap=100000LL;
 int total=0,turned=0,through=0,delayed=0;
 for(int tries=0;total<3000&&tries<100000;tries++){
   int n=2300+gen()%2700;
   vector<T> pieces;
   int outer=gen()%2;
   if(outer){
     int x=1+gen()%(n/3);pieces={{x,n},{n-x,n}};
   }else pieces={{n,n}};
   int steps=1+gen()%5;
   bool ok=true;
   for(int j=0;j<steps;j++){
      int index=j?gen()%pieces.size():outer;
      auto [w,h]=pieces[index];
      if(w<5||h<5){ok=false;break;}
      int a=1+gen()%(w-2),b=a+1+gen()%(w-a-1);
      int c=1+gen()%(h-2),d=c+1+gen()%(h-c-1);
      pieces[index]={b,c};
      for(T z:vector<T>{{w-b,d},{w-a,h-d},{a,h-c},{b-a,d-c}})pieces.push_back(z);
   }
   if(!ok)continue;
   shuffle(pieces.begin(),pieces.end(),gen);
   bool flip=gen()%2;
   for(auto &z:pieces)if(flip)swap(z.first,z.second);
   auto distinct=[&](){
      set<int> X,Y;int area=0;
      for(auto [w,h]:pieces){X.insert(w);Y.insert(h);area+=w*h;}
      assert(area==n*n);
      return X.size()==pieces.size()&&Y.size()==pieces.size();
   };
   if(!distinct())continue;
   s.n=n;s.k=pieces.size();s.t=pieces;s.pc=0;
   assert(s.check((M(1)<<s.k)-1,0));
   assert(s.pc<=s.cap);
   total++;
   for(auto&z:pieces)if(gen()%2)swap(z.first,z.second);
   if(!distinct())continue;
   s.t=pieces;s.pc=0;
   if(s.check((M(1)<<s.k)-1,0))through++;
   if(s.pc>s.cap)delayed++;
   turned++;
 }
 assert(total==3000);
 cout<<total<<" known tilings passed, no timeouts. Of "<<turned<<" variants after rotations, "<<through<<" retained including "<<delayed<<" inconclusive.\n";
}
