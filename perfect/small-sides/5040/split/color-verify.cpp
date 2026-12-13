// Validate the column-color condition on every row of 20,000 random tilings.
#include "cuttag.hpp"
#include <random>
#include <memory>
int main(){
 struct Tile{int w,h,x,y;};
 mt19937 rng(93876);
 auto heap=make_unique<Solver>();Solver&s=*heap;
 int limited=0,rows=0;
 for(int it=0;it<20000;it++){
   int base=1+rng()%6,n=840*base;
   vector<Tile> v{{n,n,0,0}};
   int k=4+rng()%14;
   while(v.size()<k){
      int i=rng()%v.size();
      auto [w,h,x,y]=v[i];
      if(w>=2*base&&(h==base||rng()%2)){
         int a=base*(1+rng()%(w/base-1));
         v[i].w=a;v.push_back({w-a,h,x+a,y});
      }else if(h>=2*base){
         int a=base*(1+rng()%(h/base-1));
         v[i].h=a;v.push_back({w,h-a,x,y+a});
      }
   }
   shuffle(v.begin(),v.end(),rng);
   for(int j=0;j<2;j++){
      s.n=n;s.k=k;
      for(int i=0;i<k;i++)s.x[i]=v[i].w,s.y[i]=v[i].h;
      assert(s.horizontal());
      bool nonzero=false;for(int i=0;i<k;i++)nonzero|=s.tag[i]!=0;
      limited+=nonzero;
      for(auto &a:v){
         M r=0;
         for(int i=0;i<k;i++)if(v[i].y<=a.y&&a.y<v[i].y+v[i].h)r|=M(1)<<i;
         assert(s.tags(r)==0);++rows;
      }
      for(auto&z:v)swap(z.h,z.w),swap(z.x,z.y);
   }
 }
 cout<<limited<<" constrained orientations, "<<rows<<" row checks passed\n";
}
