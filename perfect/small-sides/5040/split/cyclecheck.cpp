// Build known valid tilings. Test the residue lookup along the actual
// sequence of starts in both directions. The areas need not agree.
#include "mods.hpp"
#include <random>
#include <memory>
int main(){
 struct Tile{int w,h,x,y;};
 mt19937 rng(432303);
 vector<int> periods={2,4,8,5};
 auto heap=make_unique<Solver>();Solver&s=*heap;
 int tested[9]={},skipped=0;
 for(int it=0;it<20000;it++){
   int d=1+rng()%15,n=40*d;
   vector<Tile> v{{n,n,0,0}};
   int k=4+rng()%10;
   while(v.size()<k){
     int i=rng()%v.size();
     auto [w,h,x,y]=v[i];
     if(w>=2*d&&(h==d||rng()%2)){
        int a=d*(1+rng()%(w/d-1));
        v[i].w=a;v.push_back({w-a,h,x+a,y});
     }else if(h>=2*d){
        int b=d*(1+rng()%(h/d-1));
        v[i].h=b;v.push_back({w,h-b,x,y+b});
     }
   }
   shuffle(v.begin(),v.end(),rng);
   for(int j=0;j<2;j++){
      int ord[20];
      for(int i=0;i<k;i++){
         s.x[i]=v[i].w;s.y[i]=v[i].h;ord[i]=i;
      }
      sort(ord,ord+k,[&](int a,int b){return v[a].y<v[b].y;});
      int q=periods[it%4];
      auto&c=s.pow2;
      assert(c.build(q,d,n,k,s.x,s.y,q==8?7:q==5?9:q==4?10:16));
      if(c.kind){
        M a=~M(0);
        for(int t=0;t<k;t++){
           int i=ord[t];a=c.extend(a,M(1)<<i,v[i].y);
           assert(a);
        }
        ++tested[q];
      }else skipped++;
      for(auto&z:v)swap(z.h,z.w),swap(z.x,z.y);
   }
 }
 for(int q:periods)cout<<q<<" colors "<<tested[q]<<" retained\n";
 cout<<skipped<<" unrestricted\n";
}
