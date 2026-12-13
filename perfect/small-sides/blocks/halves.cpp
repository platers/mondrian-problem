#include "lines.hpp"
#include <array>
#include <set>
constexpr int P=PRIME;
struct Mixed:Solver{
 M widthP=0,ix[64];int prod=1;
 struct Bin{M a,b;int p,f,want;};
 vector<Bin> bins;

 vector<M> groups;
 long long holes=0,comb=0,admitted=0;
 void build(){
   init();
   int ix0=0;
   for(int u=1;u<=n/P;u++)if(A%(P*u)==0&&A/(P*u)<=n){
     int a=P*u,b=A/a;
     int j=find(t.begin(),t.end(),T{min(a,b),max(a,b)})-t.begin();
     assert(j<m);
     ix[ix0++]=M(1)<<j;
     if(a<b)widthP|=M(1)<<j;
   }
   assert(ix0==m);
   for(int p:pr)if(p!=P){
     // One digit per exact exponent except the highest, forced by the total.
     for(int e=0;e<val(A,p);e++){
        Bin g{0,0,p,prod,(e==val(n,p)?k%p:0)};
        for(int j=0;j<m;j++){
           auto [a,b]=t[j];if((widthP>>j)&1)swap(a,b);
           // a avoids P, b contains P
           assert(a%P&&b%P==0);
           if(val(a,p)==e)g.a|=M(1)<<j;
           if(val(b,p)==e)g.b|=M(1)<<j;
        }
        bins.push_back(g);prod*=p;
     }
   }
   groups.push_back(0);
   M z;
   while(cin>>z){
     M g=0;assert(bitcount(z)==P && !(z&~full));
     for(;z;z&=z-1)g|=ix[__builtin_ctzll(z)];
     groups.push_back(g);
   }

 }
 int required(M g){
   int s=0;
   for(auto &b:bins)s+=b.f*((bitcount(b.a&~g)+bitcount(b.b&g)-b.want+b.p)%b.p);
   return s;
 }
 bool confirm(M g,M omit){
    M r=(~(widthP^g))&(full^omit),l=(full^omit)^r;
    ++nodes;
    for(int j=0;j<(int)G.size();j++){
      auto& b=G[j];
      M w=(b.a&r)|(b.b&l),h=(b.a&l)|(b.b&r);
      if(b.j*2==b.e)h=w=(b.a|b.b)&(r|l);
      assert(bitcount(w)%b.p==b.res[0] && bitcount(h)%b.p==b.res[0]);
      if(b.j==0&&b.p!=P){
         if((w|h)==0)return false;
         if(!testcycle(j,w)||!testcycle(j,h))return false;
      }
    }
    return check(r,l);
 }
 vector<vector<M>> table;
 // Split unused shapes in half. Match the required residue vector on every
 // exponent bin and the exact number of omitted shapes.
 int key(M z){
    int s=0;
    for(const auto& b:bins)s+=b.f*(bitcount(z&b.a)%b.p);
    return bitcount(z)*prod+s;
 }
 bool run(){
   if(k==2*P){
     // When both groups have P shapes each, both must be single blocks.
     for(size_t i=1;i<groups.size();i++)for(size_t j=i+1;j<groups.size();j++){
       M a=groups[i],b=groups[j];if(a&b)continue;
       M omit=full^(a|b);
       if(key(omit)!=(m-k)*prod+required(a))continue;
       ++comb;
       if(part==0&&confirm(a,omit))return true;
     }
     groups.resize(1);
   }
   int cut=m/2;
   M left=(M(1)<<cut)-1,right=full^left;
   int holesNeeded=m-k;
   table.resize((holesNeeded+1)*prod);
   for(M t=right;;t=(t-1)&right){
     if(bitcount(t)<=holesNeeded){table[key(t)].push_back(t);++holes;}
     if(!t)break;
   }
   for(M a:groups){
      if(which++%parts!=part)continue;
      M available=left&~a;
      M unflipped=full^a;
      int counts[32];
      for(size_t i=0;i<bins.size();i++){
         auto &b=bins[i];
         counts[i]=bitcount(unflipped&b.a)+bitcount(a&b.b)+b.p-b.want;
      }
      for(M t=available;;t=(t-1)&available){
         int m2=holesNeeded-bitcount(t);
         if(m2>=0){
           int s=m2*prod;
           for(size_t i=0;i<bins.size();i++){
              auto &b=bins[i];
              s+=b.f*((counts[i]-bitcount(t&b.a))%b.p);
           }
           for(M u:table[s])if(!(u&a)){
              ++comb;
              if(confirm(a,t|u))return true;
           }
         }
         if(t==0)break;
      }
      if(which%100==part+1)cerr<<part<<" "<<which<<" "<<comb<<" "<<nodes<<" "<<sets<<" "<<lines<<" "<<states<<" "<<pc<<endl;
   }
   return false;
 }
};
int main(int argc,char**argv){
 Mixed s;s.n=SIDE;s.k=TILES;s.A=s.n*s.n/s.k;assert(s.k==2*P||s.k==3*P);
 if(argc>2){s.part=atoi(argv[1]);s.parts=atoi(argv[2]);}
 s.build();cerr<<"groups "<<s.groups.size()<<endl;
 bool f=s.run();
 cout<<s.n<<" "<<s.k<<" "<<s.part<<" "<<s.parts<<" "<<s.holes<<" "<<s.comb<<" "<<s.nodes<<" "<<s.sets<<" "<<s.lines<<" "<<s.states<<" "<<s.pc<<" "<<(f?"open":"excluded")<<endl;
}
