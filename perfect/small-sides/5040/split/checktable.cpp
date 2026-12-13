// Check the cached list against an independently enumerated list for
// each full row and every possible one-tile replacement, on both axes.
#include "cache.hpp"
#include <memory>
int main(int argc,char**argv){
 assert(argc==2);
 auto engine=make_unique<Solver>();auto&s=*engine;
 s.n=5040;s.k=42;s.A=604800;s.init();
 long long cases=0,lists=0,tried=0,kept=0;
 M r,l,prev;
 while(cases<atoi(argv[1])&&cin>>r>>l>>prev){
   assert(!(r&l)&&bitcount(r|l)==42);
   cases++;
   for(int turn=0;turn<2;turn++){
     vector<T> tiles;
     for(M a=r|l;a;a&=a-1){
        int i=__builtin_ctzll(a);auto [x,y]=s.t[i];
        if((l>>i&1)^turn)swap(x,y);
        tiles.emplace_back(y,x);
     }
     sort(tiles.begin(),tiles.end());
     int k=s.k,n=s.n;
     for(int j=0;j<k;j++)s.y[j]=tiles[j].first,s.x[j]=tiles[j].second;
     assert(s.horizontal());assert(s.complete(s.x));
     for(int j=0;j<=n;j++)s.low[j].clear();
     s.table(s.mid,0,0,0);
     int stop=k-(s.y[k-1]==n);
     for(int j=-1;j<k;j++){
       M tag=j<0?0:s.tag[j];
       int target=j<0?n:s.x[j];
       M fixed=j<0&&stop<k?M(1)<<(k-1):0;
       vector<M> reference,test;
       s.pats(s.x,k,target,0,reference);
       tried+=reference.size();
       reference.erase(remove_if(reference.begin(),reference.end(),[&](M m){
         if(j<0&&(m&fixed)!=fixed)return true;
         if(j>=0&&m>>stop)return true;
         return s.tags(m)!=tag;
       }),reference.end());
       s.collect(stop,target-(fixed?s.x[k-1]:0),fixed,tag-s.tags(fixed),test);
       assert(test==reference);
       kept+=test.size();lists++;
     }
   }
 }
 assert(cases==atoi(argv[1]));
 cout<<cases<<" cases, "<<lists<<" lists, "<<tried<<" masks, "<<kept<<" retained, exact match\n";
}
