#include <vector>
#include <cstdint>
#include <fstream>
#include <cassert>
struct Bloom {
 using Mask=uint64_t;
 std::vector<Mask> bits=std::vector<Mask>(1u<<24);
 bool scan(Mask m,bool add=false){
   Mask x=m;
   for(int i=0;i<5;i++){
      x+=0x9e3779b97f4a7c15ULL;
      auto t=x;
      t=(t^(t>>30))*0xbf58476d1ce4e5b9ULL;
      t=(t^(t>>27))*0x94d049bb133111ebULL;
      t^=t>>31;
      Mask &word=bits[(t>>6)&(bits.size()-1)],u=Mask(1)<<(t%64);
      if(add)word|=u;
      else if(!(word&u))return false;
   }
   return true;
 }
 void load(){
   std::ifstream f("bloom14",std::ios::binary);assert(f);
   f.read((char*)bits.data(),bits.size()*sizeof(Mask));
   assert(f&&f.peek()==EOF);
 }
};
