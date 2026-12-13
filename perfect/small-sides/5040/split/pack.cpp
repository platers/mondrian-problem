// Side 5040, 42 pieces. Split 14 + 28 at prime 7. Preindex by
// exact valuation counts and by the ten shapes with an odd dimension.
#include "l42.hpp"
#include <immintrin.h>
#include <memory>
using ull=unsigned long long;
int indexOf(M z,M sub){return int(_pext_u64(z,sub));}
struct Fourteen : Supports {
 M base,odd,mod3;
 struct Group{int y;vector<M> tiles;};
 vector<vector<Group>> groups;
 vector<vector<M>> omit;
 vector<unsigned char> good3;
 bool good2[1024];
 long long oddPairs=0,disjoint=0,passed=0,totalgroups=0;
 int modes=0;
 // Build buckets. Every possible flipped group of 14 is assigned
 // the valuation signature required of the omitted shapes.
 int signature(M g){
   M r=base^g;
   int key=0;
   for(auto &d:digits){
     int count=bitcount((r&d.a)|(~r&d.b));
     key+=d.base*((count+d.p-d.need)%d.p);
   }
   return key;
 }
 void setup(){
   prepare();
   assert(k==42&&m==50&&F[7].z==full);
   base=full^F[7].rev;odd=F[2].z;mod3=F[3].z;
   assert(bitcount(odd)==10&&bitcount(mod3)==23);
   for(int i=0;i<1024;i++)good2[i]=testcycle(F[2].g,_pdep_u64(i,odd));
   good3.resize(1<<23);good3[0]=1;
   for(M u:F[3].big)good3[indexOf(u,mod3)]=1;
   groups.resize(keys);omit.resize(keys);
   unordered_set<M> paired;
   for(M i:small)for(M j:small)if(i<j&&!(i&j))paired.insert(i|j);
   vector<vector<int>> idx(keys);
   auto add=[&](M z){
     int key=signature(z),y=indexOf(z,odd);
     auto &tab=idx[key];
     auto &v=groups[key];
     if(tab.empty()){tab.resize(1024,-1);modes++;}
     if(tab[y]<0){tab[y]=int(v.size());v.push_back({y,{}});}
     v[tab[y]].tiles.push_back(z);
     totalgroups++;
   };
   string file="sets42-7-14";
   ifstream f(file);assert(f);
   M mask;
   while(f>>mask){
     assert(bitcount(mask)==14);
     M u=F[7].convert(mask);
     paired.erase(u);add(u);which++;
   }
   assert(f.eof()&&which==74828437);
   for(M u:paired)add(u);
   cerr<<"direct "<<which<<" all "<<totalgroups<<" signatures "<<modes<<endl;
   holes(full,0,8);
   for(auto &a:groups)for(auto&b:a)sort(b.tiles.begin(),b.tiles.end());
   cerr<<"omissions "<<vis<<" matching "<<retained<<endl;
 }
 long long retained=0;
 void holes(M a,M z,int d){
   if(d){
     while(bitcount(a)>=d){M f=a&-a;a^=f;holes(a,z|f,d-1);}
     return;
   }
   ++vis;
   int key=code(z&base,z&~base);
   if(!groups[key].empty()){omit[key].push_back(z);retained++;}
 }
 bool process(int key,M z,bool census){
   int drop=indexOf(z,odd),avail=1023^drop;
   int X=indexOf(base^F[2].rev,odd);
   int r3=indexOf(base^F[3].rev,mod3),z3=indexOf(z,mod3);
   if(!avail)return false;
   for(auto &b:groups[key]){
     if(b.y&drop)continue;
     int x=(X^b.y)&avail;
     if(!good2[x]||!good2[x^avail])continue;
     oddPairs+=b.tiles.size();
     for(M g:b.tiles){
       if(z&g)continue;
       disjoint++;
       int a=(r3^indexOf(g,mod3))&~z3;
       int c=a^((1<<23)-1)^z3;
       if((bitcount(a)<12&&!good3[a])||(bitcount(c)<12&&!good3[c]))continue;
       M w=(base^g)&~z,h=(full^z)^w;
       auto &d=G[F[5].g];
       M t=(w&d.a)|(h&d.b),u=(w&d.b)|(h&d.a);
       if(!F[5].can(t)||!F[5].can(u))continue;
       ++passed;
       if(census){
          cout.write((char*)&w, sizeof(M));
          cout.write((char*)&h, sizeof(M));
       } else if(test(w,h)){
          cerr<<"candidate "<<w<<" "<<h<<endl;return true;
       }
     }
   }
   return false;
 }
 // Partition the list of 8-shape omission masks, leaving the
 // signature and odd-shape tests identical across runs.
 bool run(int part,int parts,bool census){
   M ctr=0;
   for(int i=0;i<keys;i++)for(M z:omit[i]){
     if(ctr++%parts!=part)continue;
     ++paired;
     if(paired%500==1)status();
     if(process(i,z,census))return true;
   }
   assert(ctr==retained);return false;
 }
 void status(){
    cerr<<"at "<<paired<<" pairs "<<oddPairs<<" disjoint "<<disjoint<<" kept "<<passed<<" sets "<<sets<<" lines "<<lines<<" sweeps "<<states<<" nodes "<<pc<<" t "<<double(clock())/CLOCKS_PER_SEC<<endl;
 }
};
int main(int argc,char**argv){
 auto b=make_unique<Fourteen>();auto &s=*b;
 s.n=5040;s.k=42;s.A=604800;
 s.part=atoi(argv[1]);s.parts=atoi(argv[2]);
 bool census=argc>3;
 s.setup();
 bool f=s.run(s.part,s.parts,census);s.status();
 cerr<<s.n<<" "<<s.k<<" "<<s.part<<" "<<s.parts<<" "<<s.vis<<" "<<s.totalgroups<<" "<<s.nodes<<" "<<s.sets<<" "<<s.lines<<" "<<s.states<<" "<<s.pc<<" "<<(census?"pilot":f?"open":"excluded")<<endl;
}
