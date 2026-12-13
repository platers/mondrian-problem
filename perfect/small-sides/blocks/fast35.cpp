#include "supfast.hpp"
struct Cover: Supports{
 vector<vector<M>> lookup;
 // An omitted shape would otherwise have placed its 7-free side horizontally.
 void holes(M a,M z,int d){
   if(d){
     while(bitcount(a)>=d){M f=a&-a;a^=f;holes(a,z|f,d-1);}
     return;
   }
   ++vis;
   M r=(~F[7].rev)&z;
   lookup[code(r,z^r)].push_back(z);
 }
 bool use(M z){
   if(which++%parts!=part)return false;
   M r=F[7].rev^z;
   int key=0;
   for(auto &d:digits){
     int cnt=bitcount((r&d.a)|(~r&d.b));
     key+=d.base*((cnt+d.p-d.need)%d.p);
   }
   for(M omit:lookup[key])if(!(omit&z)){
      ++paired;
      if(test(r&~omit,(full^r)&~omit))return true;
   }
   if(which%(parts*5000)==part+1)log();
   return false;
 }
 bool run(){
   lookup.resize(keys);holes(full,0,m-k);
   // rev = 7-free height with smaller dimension first. Begin with
   // 7-free widths, so the r-mask is its complement on this axis.
   F[7].rev=full^F[7].rev;
   if(use(0))return true;
   for(M z:small)if(use(z))return true;
   for(M z:large)if(use(z))return true;
   return false;
 }
};
int main(int argc,char**argv){
 Cover s;s.n=4200;s.k=35;s.A=504000;
 if(argc>2){s.part=atoi(argv[1]);s.parts=atoi(argv[2]);}
 s.prepare();
 bool f=s.run();s.log();
 cout<<s.n<<" "<<s.k<<" "<<s.part<<" "<<s.parts<<" "<<s.vis<<" "<<s.which<<" "<<s.nodes<<" "<<s.sets<<" "<<s.lines<<" "<<s.states<<" "<<s.pc<<" "<<(f?"open":"excluded")<<endl;
}
