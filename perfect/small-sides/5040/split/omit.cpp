#include "tightlib.hpp"
#include <memory>
struct Split : Supports{
  M a[7]; int u[7];
  map<array<int,3>,long long> stat;
  vector<M> first[720];
  int key(M z, bool inv){
    int h=0;
    for(int i=0;i<7;i++){
        int p=i<4?2:i<6?3:5;
        int v=bitcount(z&a[i]);
        h=h*p+(inv?u[i]+p*8-v:v)%p;
    }
    return h;
  }
  int opts[1024]={};
  int extract(M m,M v){
    int t=0;for(int j=0;v;v&=v-1,j++)if(m&v&-v)t+=1<<j;return t;
  }
  M parity=0;long long odd=0; long long hits=0,p2=0,splits=0;
  void run(){
   n=5040;k=42;A=604800;prepare();
   assert(m==50&&F[7].z==full);
   int idx=0;
   for(auto g:G)if(g.p<7&&2*g.j<g.e){
      M z=g.a|g.b;a[idx]=z;
      assert(!g.res[0]&&!g.res[1]);u[idx++]=bitcount(z);
   }
   assert(idx==7);
   for(int i=0;i<m;i++){
      auto [x,y]=t[i];if(x%7==0)swap(x,y);
      if(x%16!=0)parity|=1ULL<<i;
   }
   for(M z=F[2].z;z;z=(z-1)&F[2].z){
     if(bitcount(z)%2)continue;
     for(M w=z;w;w=(w-1)&z){
       if(w<(z^w))break;
       if(testcycle(F[2].g,w)&&testcycle(F[2].g,z^w))opts[extract(z,F[2].z)]++;
     }
   }
   for(int i=0;i<50;i++)for(int j=0;j<i;j++)for(int k=0;k<j;k++)for(int l=0;l<k;l++){
      M z=(1ULL<<i)|(1ULL<<j)|(1ULL<<k)|(1ULL<<l);
      if(i<=45)first[key(z,false)].push_back(z);
      if(l<4)continue;
      for(M w:first[key(z,true)]){
         if(w>=1ULL<<l)break;
         ++hits;M keep=full^(z|w);
         if(bitcount(keep&parity)%2==0)continue;
         ++odd;
         int x=opts[extract(keep,F[2].z)];
         if(!x)continue;
         ++p2;splits+=x;
         int n2=bitcount(keep&F[2].z),n3=bitcount(keep&F[3].z),n5=bitcount(keep&F[5].z);
         stat[{n2,n3,n5}]++;cout<<keep<<"\n";
      }
   }
   cerr<<"total "<<hits<<" correct-parity "<<odd<<" valid-odd "<<p2<<" odd-splits "<<splits<<endl;
   for(auto e:stat)cerr<<e.first[0]<<" "<<e.first[1]<<" "<<e.first[2]<<" "<<e.second<<endl;
  }
};
int main(){ios::sync_with_stdio(false);auto t=make_unique<Split>();t->run();}
