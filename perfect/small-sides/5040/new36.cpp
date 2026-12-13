#include "faster36.hpp"
struct Cover:Supports{
 vector<vector<Pair>> lookup;
 // Place the 7-free width on labels in a, and height on labels in b.
 void offer(M a,M b){
   M sel=a|b,r=sel&(F[7].rev^a),l=sel^r;
   ++which;
   lookup[code(r,l,true)].emplace_back(r,l);
 }
 bool smallSide(M a,M r,M l,int d){
   if(d){
     while(bitcount(a)>=d){
       M f=a&-a;a^=f;
       if(smallSide(a,r|f,l,d-1))return true;
       if(t[__builtin_ctzll(f)].first!=t[__builtin_ctzll(f)].second &&
          smallSide(a,r,l|f,d-1))return true;
     }
     return false;
   }
   if(vis++%parts!=part)return false;
   auto&bucket=lookup[code(r,l)];
   for(auto [u,v]:bucket){++paired;if(test(r|u,l|v))return true;}
   if(vis%1000000==part+1)log();
   return false;
 }
 void take21(M a,M z,int skip){
   if(!skip){offer(0,z|a);return;}
   while(bitcount(a)>=skip){
      M f=a&-a;a^=f;
      take21(a,z,skip-1);z|=f;
   }
 }
 bool completeCase(int n7){
   M rest=full^F[7].z;
   if(smallSide(rest,0,0,k-n7))return true;
   log();
   for(auto&v:lookup)v.clear();
   return false;
 }
 int mode;
 bool run(){
   lookup.resize(keys);
   auto z=F[7].z;
   assert(bitcount(z)==29 && m==48);
   if(mode==0)take21(z,0,8);
   if(mode==1)for(M v:large)for(M u:small)if(!(u&v))offer(u,v);
   if(mode<2)return completeCase(21);
   if(mode==2)for(M a=z;a;a&=a-1){
      M rest=z^(a&-a);offer(0,rest);
      for(M u:small)if((u&rest)==u)offer(u,rest^u);
   }
   if(mode==3){
     unordered_set<M> big(large.begin(),large.end());
     for(M u:large)for(M a=z^u;a;a&=a-1){
         M v=(z^u)^(a&-a);
         if(u<v&&big.count(v))offer(u,v);
     }
   }
   return completeCase(28);
 }
};
int main(int argc,char**argv){
 Cover s;s.n=5040;s.mode=atoi(argv[3]);s.k=36;s.A=705600;
 if(argc>2){s.part=atoi(argv[1]);s.parts=atoi(argv[2]);}
 s.prepare();s.cap=50000000000LL;
 bool f=s.run();s.log();
 cout<<s.n<<" "<<s.k<<" "<<s.part<<" "<<s.parts<<" "<<s.vis<<" "<<s.which<<" "<<s.nodes<<" "<<s.sets<<" "<<s.lines<<" "<<s.states<<" "<<s.pc<<" "<<(f?"open":"excluded")<<endl;
}
