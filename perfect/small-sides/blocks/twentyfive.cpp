#include "supports.hpp"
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
 bool run(){
   lookup.resize(keys);
   for(M v:small)offer(0,v);
   if(completeCase(7))return true;
   for(M v:large)offer(0,v);
   for(M u:small)for(M v:small)if(u<v&&!(u&v))offer(u,v);
   if(completeCase(14))return true;
   take21(F[7].z,0,bitcount(F[7].z)-21);
   for(M v:large)for(M u:small)if(!(u&v))offer(u,v);
   return completeCase(21);
 }
};
int main(int argc,char**argv){
 Cover s;s.n=4200;s.k=25;s.A=705600;
 if(argc>2){s.part=atoi(argv[1]);s.parts=atoi(argv[2]);}
 s.prepare();
 bool f=s.run();s.log();
 cout<<s.n<<" "<<s.k<<" "<<s.part<<" "<<s.parts<<" "<<s.vis<<" "<<s.which<<" "<<s.nodes<<" "<<s.sets<<" "<<s.lines<<" "<<s.states<<" "<<s.pc<<" "<<(f?"open":"excluded")<<endl;
}
