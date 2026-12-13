#include "l42.hpp"
#include "bloom.hpp"
#include <memory>
int main(){
 auto pt=make_unique<Supports>();auto&s=*pt;
 s.n=5040;s.k=42;s.A=604800;s.prepare();Bloom b;
 ifstream f("sets42-7-14");
 M x;long long n=0;
 while(f>>x){
   assert(bitcount(x)==14);
   b.scan(s.F[7].convert(x),true);
   ++n;
 }
 assert(f.eof()&&n==74828437);
 for(M x:s.small)for(M y:s.small)if(x<y&&!(x&y))b.scan(x|y,true);
 ofstream out("bloom14",ios::binary);
 out.write((char*)b.bits.data(),b.bits.size()*8);out.close();assert(out);
 cerr<<n<<" individual blocks plus all disjoint pairs of sevens\n";
}
