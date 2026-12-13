#include "tightlib.hpp"
#include <memory>
#include <string>
struct Screen:Supports {
 using U=uint32_t;
 vector<unsigned char> three;
 vector<M> five;
 U cross[8][64]={};
 U compressed(M z,int p){
    U a=0;
    for(;z;z&=z-1)a|=cross[p][__builtin_ctzll(z)];
    return a;
 }
 bool can3(U mask)const{
    return !mask||__builtin_popcount(mask)>12||three[mask];
 }
 bool can5(U mask)const{
    return !mask||__builtin_popcount(mask)>15||((five[mask>>6]>>(mask&63))&1);
 }
 void start(){
    n=5040;k=42;A=604800;
    prepare();
    for(int p:{2,3,5}){
       int j=0;
       for(auto x:F[p].one)cross[p][__builtin_ctzll(x)]=1u<<j++;
    }
    assert(F[3].one.size()==23&&F[5].one.size()==31);
    three.resize(1<<23);
    auto add3=[&](M m){three[compressed(m,3)]=1;};
    for(M m:F[3].big)add3(m);
    for(M m:F[3].read("d42-3-12",12))add3(m);
    auto join=[&](int p,auto add){
       vector<M> sm[11];
       for(M m:F[p].big)sm[bitcount(m)].push_back(m);
       if(p==3){
          for(M i:sm[3])for(M j:sm[9])if(!(i&j))add(i|j);
          for(M i:sm[6])for(M j:sm[6])if(i<j&&!(i&j))add(i|j);
       }else for(M i:sm[5])for(M j:sm[10])if(!(i&j))add(i|j);
    };
    join(3,add3);
    five.resize(1u<<25);
    ifstream f("d42-5-15.bin",ios::binary);assert(f);
    f.read((char*)five.data(),five.size()*8);assert(f&&f.peek()==EOF);
    auto add5=[&](M m){U a=compressed(m,5);five[a>>6]|=M(1)<<(a&63);};
    for(M m:F[5].big)add5(m);
    join(5,add5);
    size_t r=0,y=0;
    for(auto c:three)r+=c;
    for(auto c:five)y+=bitcount(c);
    cerr<<"through 12: "<<r<<" including "<<r-F[3].big.size()<<" of size 12, through 15: "<<y<<" including "<<y-F[5].big.size()<<" of size 15"<<endl;
 }
 U bin(M r,M l,int p){
   auto &g=G[F[p].g];
   return compressed((g.a&r)|(g.b&l),p);
 }
};
