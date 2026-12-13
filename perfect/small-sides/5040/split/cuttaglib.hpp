#include "bloom.hpp"
#include "cuttag.hpp"
#include <fstream>
#include <unordered_set>
#include <array>
#include <cassert>
using Pair=pair<M,M>;
struct Supports : Solver{
 struct Family{
   int p,q,g;
   M z,rev;
   vector<M> one;
   unordered_set<M> big;
   M convert(M mask){
      M z=0;assert(!(mask>>one.size()));
      for(M a=mask;a;a-=a&-a)z|=one[__builtin_ctzll(a)];
      return z;
   }
   void assign(Supports &s,int i){
     auto &b=s.G[i];p=b.p;g=i;z=b.a|b.b;rev=b.b;
     q=1;while(s.A%(q*p)==0)q*=p;
     if(q==1)return;
     for(int u=1;u<=s.n/q;u++)if(s.A%(q*u)==0&&s.A/(q*u)<=s.n){
       int x=q*u,y=s.A/x;
       auto j=find(s.t.begin(),s.t.end(),T{min(x,y),max(x,y)})-s.t.begin();
       assert(j<s.m&&x%p==0&&y%p!=0);
       one.push_back(M(1)<<j);
     }
     assert(bitcount(z)==int(one.size()));
   }
   vector<M> read(string file,int count){
     ifstream f(file);assert(f);vector<M> a;M j;
     while(f>>j){assert(bitcount(j)==count);a.push_back(convert(j));}
     assert(f.eof());return a;
   }
   vector<M> combine(vector<M> a,vector<M> b){
     for(M i:a)for(M j:a)if(i<j&&!(i&j))b.push_back(i|j);
     sort(b.begin(),b.end());
     b.erase(unique(b.begin(),b.end()),b.end());return b;
   }
   void index(const vector<M>&a,const vector<M>&b){
     for(M v:a)big.insert(v);
     for(M v:b)big.insert(v);
   }
   bool can(M s){
     return !s||bitcount(s)>2*p||big.count(s);
   }
 };
 Family F[16];
 vector<M> small,large;
 struct Digit {M a,b;int p,base,need;};
 int keys=1;
 vector<Digit> digits;
 int code(M r,M l,bool complement=false){
    int key=0;
    for(const auto &d:digits){
       int v=bitcount((d.a&r)|(d.b&l));
       key+=d.base*((complement?d.need+64*d.p-v:v)%d.p);
    }
    return key;
 }
 Bloom possible14;
 vector<unsigned char> can12;
 int convert3[64]={};
 int pack3(M m){
   int key=0;
   for(M a=m;a;a&=a-1)key|=convert3[__builtin_ctzll(a)];
   return key;
 }
 void prepare(){
   init();assert(n==5040 && m<60 && val(A,2)>=3);
   for(int i=0;i<(int)G.size();i++)if(!G[i].j)F[G[i].p].assign(*this,i);
   for(int p:{2,3,5}){
     for(int e=0;e<val(A,p);e++){
       Digit g{0,0,p,keys,(e==val(n,p)?k%p:0)};
       for(int j=0;j<m;j++){
         auto [a,b]=t[j];
         if(val(a,p)==e)g.a|=M(1)<<j;
         if(val(b,p)==e)g.b|=M(1)<<j;
       }
       keys*=p;digits.push_back(g);
     }
   }
   string key="sets"+to_string(k)+"-";
   auto &t3=F[3];
   auto t0=t3.read(key+"3-3",3),t1=t3.combine(t0,t3.read(key+"3-6",6));
   t3.index(t0,t1);
   for(M a:t3.read(key+"3-9",9))t3.big.insert(a);
   for(M a:t0)for(M b:t1)if(!(a&b))t3.big.insert(a|b);
   possible14.load();
   int pos=1;for(M m:t3.one){convert3[__builtin_ctzll(m)]=pos;pos*=2;}
   can12.resize(1<<23);
   for(M x:t3.read("d42-3-12",12))can12[pack3(x)]=1;
   for(M x:t0)for(M y:t3.big)if(bitcount(y)==9&&!(x&y))can12[pack3(x|y)]=1;
   for(M x:t1)for(M y:t1)if(!(x&y))can12[pack3(x|y)]=1;
   auto &f=F[5];
   auto a=f.read(key+"5-5",5);
   auto b=f.combine(a,f.read(key+"5-10",10));
   f.index(a,b);
   auto &u=F[7];small=u.read(key+"7-7",7);
   u.index(small,{});
   if(k!=42)large=u.combine(small,u.read(key+"7-14",14));
   cerr<<"block sets "<<small.size()<<" "<<large.size()<<" five "<<a.size()<<" "<<b.size()<<" keys "<<keys<<endl;
 }
 unordered_map<M,bool> pw[20];
 bool power(M z,int q){
   if(!z||bitcount(z)>8)return true;
   if(auto it=pw[q].find(z);it!=pw[q].end())return it->second;
   bool b=hasCycle(z,q,0);
   if(pw[q].size()<250000)pw[q][z]=b;
   return b;
 }
 long long paired=0,pass2=0,pass5=0,pass3=0;
 bool test(M r,M l){
   ++nodes;
   auto bin=[&](int p){
      auto&b=G[F[p].g];
      return Pair{(b.a&r)|(b.b&l),(b.b&r)|(b.a&l)};
   };
   auto [a,b]=bin(2);
   if(!(a|b)||!testcycle(F[2].g,a)||!testcycle(F[2].g,b))return false;
   ++pass2;
   auto [u,v]=bin(5);
   if(!(u|v)||!F[5].can(u)||!F[5].can(v))return false;
   ++pass5;
   auto [c,d]=bin(3);
   auto ok3=[&](M z){return !z||bitcount(z)>9||F[3].big.count(z);};
   if(!(c|d)||!ok3(c)||!ok3(d))return false;
   // The group at 2-adic valuation one follows the odd group in G.
   auto&g=G[F[2].g+1];assert(g.p==2&&g.j==1);
   for(int p:{2,3}){
      M x=0,y=0;
      int j=0;
      for(int q=p;q<= (p==2?16:9)&&q*q<=n;q*=p,j++){
         auto h=G[F[p].g+j];if(h.p!=p||h.j*2>=h.e)break;
         x|=h.a;y|=h.b;if(q==p)continue;
         if(!power((x&r)|(y&l),q)||!power((x&l)|(y&r),q))return false;
      }
   }
   ++pass3;
   assert(!(r&l)&&bitcount(r|l)==k);
   for(auto &g:G){
      M w=(g.a&r)|(g.b&l),h=(g.b&r)|(g.a&l);
      if(g.j*2==g.e)w=h=(g.a|g.b)&(r|l);
      assert(bitcount(w)%g.p==g.res[0]&&bitcount(h)%g.p==g.res[0]);
   }
   auto connect=[&](int p,M mask){
     int c=bitcount(mask);
     if(!mask|| (p==2?c>10:p==3?c>15:p==5?c>15:c>21))return;
     M part[64]={mask};int np=1;
     auto allow=[&](M m){
        if(p==2)return bitcount(m)>=4&&testcycle(F[2].g,m);
        if(p==3&&bitcount(m)==12)return can12[pack3(m)]!=0;
        return F[p].big.count(m)!=0;
     };
     int index[64],num=0;
     for(M a=r|l;a;a&=a-1)index[__builtin_ctzll(a)]=num++;
     auto cut=[&](M s){
       for(int j=np-1;j>=0;j--){
          M a=part[j]&s,b=part[j]^a;
          if(a&&b){part[j]=a;part[np++]=b;}
       }
     };
     if(p==7){
        if(c>=14)for(M s:small){
           if(s&~mask)continue;
           if((c==21&&possible14.scan(mask^s))||(c==14&&allow(mask^s)))cut(s);
        }
     }else{
        for(M s=(mask-1)&mask;s;s=(s-1)&mask){
           if(s<(mask^s))break;
           if(bitcount(s)%p||!allow(s)||!allow(mask^s))continue;
           cut(s);
        }
     }
     for(int i=0;i<np;i++)if(bitcount(part[i])>1){
       M w=0;
       for(M a=part[i];a;a&=a-1)w|=M(1)<<index[__builtin_ctzll(a)];
       locks.push_back({p,F[p].q,w});
     }
   };
   locks.clear();
   for(int p:{2,3,5,7}){auto [x,y]=bin(p);connect(p,x);connect(p,y);}
   return check(r,l);
 }
 void log(){
   cerr<<part<<" "<<vis<<" "<<which<<" "<<paired<<" "<<nodes<<" "<<pass2<<" "<<pass5<<" "<<pass3<<" "<<lines<<" "<<states<<" "<<pc<<endl;
 }
};
