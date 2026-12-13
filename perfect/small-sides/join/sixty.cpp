#include "advance.hpp"
#include <memory>
#include <cassert>
M low(M a){return a&-a;}
struct Join:Solver{
 M a7=0,b7=0,a11=0,b11=0,s7=0,other=0;
 vector<M> small,large;
 unordered_map<M,vector<M>> common;
 vector<vector<M>> bucket;
 vector<int> width[2];
 vector<M> row,col;
 vector<int> mod;
 int states0=1;
 void setup(){
   n=6930;k=33;A=n*n/k;init();assert(m==50);
   for(auto g:G)if(!g.j){
      if(g.p==7)a7=g.a,b7=g.b;
      if(g.p==11)a11=g.a,b11=g.b;
   }
   assert((a11|b11)==full&&!(a11&b11));
   s7=a7|b7;other=full^s7;assert(bitcount(s7)==30);
   fillmask(7,7);fillmask(7,14);
   for(auto q:good[7])(bitcount(q.first)==7?small:large).push_back(q.first);
   sort(small.begin(),small.end());sort(large.begin(),large.end());
   vector<M> single;
   for(int x=11;x<=n;x+=11)if(A%x==0 && A/x<=n){
      int y=A/x;
      int i=find(t.begin(),t.end(),T{min(x,y),max(x,y)})-t.begin();
      assert(i<m);single.push_back(M(1)<<i);
   }
   assert(single.size()==50);
   ifstream f("q6930-33-11");M u;assert(f);common[0].push_back(0);
   while(f>>u){
      M v=0;
      for(;u;u&=u-1)v|=single.at(__builtin_ctzll(u));
      assert(bitcount(v)==11);
      common[v&s7].push_back(v&other);
   }
   assert(f.eof());
   for(int p:{2,3,5}){
      int e=val(A,p);
      for(int i=0;i<=e;i++){
         if(i==(p==3?3:1))continue;
         M a=0,b=0;
         for(int j=0;j<m;j++){
            if(val(t[j].first,p)==i)a|=M(1)<<j;
            if(val(t[j].second,p)==i)b|=M(1)<<j;
         }
         row.push_back(a);col.push_back(b);mod.push_back(p);states0*=p;
      }
   }
   assert(states0==2700);
   bucket.resize(21*states0);
   // Outside the group at seven, every label outside the fixed eleven
   // is either absent or has its orientation prescribed by eleven.
   for(M z=other;;z=(z-1)&other){
      int j=key(z&b11,z&a11,false);bucket[j].push_back(z);
      if(!z)break;
   }
   fillmask(3,3);fillmask(3,6);fillmask(3,9);
   fillmask(5,5);fillmask(5,10);
   cerr<<"ready "<<common.size()<<" "<<small.size()<<" "<<large.size()<<endl;
 }
 int key(M r,M l,bool want){
   int count=bitcount(r|l);if(want)count=k-count;
   if(count<0||count>20)return -1;
   for(int i=0;i<mod.size();i++){
      int a=bitcount((r&row[i])|(l&col[i]));
      int p=mod[i];if(want)a=60-a;
      count=count*p+a%p;
   }
   return count;
 }
 long long ng,no,nc,nm,n3,n5;
 bool accept(int p,M r,M l){
   auto g=G[0];for(auto &h:G)if(h.p==p&&!h.j)g=h;
   M x=(r&g.a)|(l&g.b), y=(r&g.b)|(l&g.a);
   int cap=p==5?10:9;
   if(x&&bitcount(x)<=cap&&!good[p].count(x))return false;
   if(y&&bitcount(y)<=cap&&!good[p].count(y))return false;
   return true;
 }
 void match(M u,M v){
   ++ng;
   M r=(u&a7)|(v&b7),l=(u&b7)|(v&a7);
   for(int d=0;d<2;d++,swap(r,l)){
     M z=(r&a11)|(l&b11);
     if(bitcount(z)>11)continue;
     auto it=common.find(z);if(it==common.end())continue;
     ++no;
     for(M f:it->second){
        ++nc;
        M R=r|(f&a11),L=l|(f&b11);
        int idx=key(R,L,true);if(idx<0)continue;
        for(M a:bucket[idx]){
           if(a&f)continue;
           nm++;
           M s=R|(a&b11),t=L|(a&a11);
           if(!accept(3,s,t))continue;
           ++n3;
           if(!accept(5,s,t))continue;
           ++n5;
           assert(!(s&t)&&bitcount(s|t)==33);
           cout<<s<<" "<<t<<"\n";
        }
     }
   }
 }
 void sub(M a,M taken,int left,M u){
    if(!left){match(u,(s7^u)^taken);return;}
    while(bitcount(a)>=left){
        M f=low(a);a^=f;sub(a,taken|f,left-1,u);
    }
 }
 void run(int x,int y){
    ng=no=nc=nm=n3=n5=0;
    if(x==0&&y==14){for(M v:large)match(0,v);}
    if(x==0&&y>14)sub(s7,0,30-y,0);
    if(x==7)for(M u:small){
        if(y==21)sub(s7^u,0,2,u);
        if(y==14)for(M v:large)if(!(u&v))match(u,v);
        if(y==7)for(M v:small)if(u<v&&!(u&v))match(u,v);
    }
    if(x==14)for(M u:large){
       M rest=s7^u;
       for(M z=rest;z;z-=low(z))for(M a=z^low(z);a;a-=low(a)){
          M v=rest^low(z)^low(a);
          if(u<v&&good[7].count(v))match(u,v);
       }
    }
    cerr<<x<<" "<<y<<" "<<ng<<" "<<no<<" "<<nc<<" "<<nm<<" "<<n3<<" "<<n5<<endl;
 }
};
int main(){
 ios::sync_with_stdio(false);cin.tie(nullptr);
 auto t=make_unique<Join>();t->setup();
 for(int n:{14,21,28})for(int i=0;i<=n/2;i+=7)t->run(i,n-i);
}
