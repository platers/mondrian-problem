#include "dual.hpp"
struct Join:Supports{
 M sign7;
 vector<vector<M>> table;
 vector<M> valid(int p,M z){
    auto &f=F[p];
    M pool=f.z&~z;
    z&=f.z;
    vector<M> out;
    for(M y=pool;;y=(y-1)&pool){
       if((y|z)&&bitcount(y|z)%p==0){
         M r=(sign7&z)|(y&~sign7),l=(y|z)^r;
         auto &g=G[f.g];
         M left=(g.a&r)|(g.b&l),right=(g.b&r)|(g.a&l);
         auto ok=[&](M group){
           if(!group)return true;
           if(bitcount(group)%p)return false;
           if(p==3)return bitcount(group)>9||f.big.count(group);
           return testcycle(f.g,group);
         };
         if(ok(left)&&ok(right))out.push_back(y);
       }
       if(!y)break;
    }
    return out;
 }
 bool withSmall(M z){
   if(which++%parts!=part)return false;
   auto x2=valid(2,z),x3=valid(3,z);M joint=F[2].z&F[3].z;
   for(M y2:x2)for(M y3:x3){
      if((y2^y3)&joint)continue;
      M y=y2|y3;
      int need=k-bitcount(z|y);
      if(need<0||need>25)continue;
      M r=(sign7&z)|(y&~sign7),l=(y|z)^r;
      ++paired;
      for(M v:table[need*keys+code(r,l,true)]){
        if(v&z)continue;
        if(test(r|(v&~sign7),l|(v&sign7)))return true;
      }
   }
   if(which%20==1)log();
   return false;
 }
 bool split(){
    M free=full^(F[2].z|F[3].z);
    assert(bitcount(free)==25);
    table.resize(keys*26);
    for(M y=free;;y=(y-1)&free){
       ++vis;
       table[keys*bitcount(y)+code(y&~sign7,y&sign7)].push_back(y);
       if(!y)break;
    }
    if(withSmall(0))return true;
    for(M z:small)if(withSmall(z))return true;
    return false;
 }
 bool both(){
   table.resize(keys);
   for(M y:large){
      ++vis;
      table[code(y&~sign7,y&sign7)].push_back(y);
   }
   for(M z:large){
      if(which++%parts!=part)continue;
      M r=z&sign7,l=z^r;
      for(M v:table[code(r,l,true)]){
        if(v<=z||v&z)continue;
        ++paired;
        if(test(r|(v&~sign7),l|(v&sign7)))return true;
      }
      if(which%100000==1)log();
   }
   return false;
 }
};
int main(int argc,char**argv){
 bool balanced=atoi(argv[1]);
 Join s;s.n=5040;s.k=28;s.A=907200;
 s.prepare(balanced);assert(s.m==48);
 s.sign7=s.F[7].rev;
 bool f=balanced?s.both():s.split();s.log();
 cout<<s.n<<" "<<s.k<<" "<<int(balanced)<<" 2 "<<s.vis<<" "<<s.which<<" "<<s.nodes<<" "<<s.sets<<" "<<s.lines<<" "<<s.states<<" "<<s.pc<<" "<<(f?"open":"excluded")<<endl;
}
