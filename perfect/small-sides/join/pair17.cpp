#include "advance.hpp"
#include <memory>
struct PairSearch:Solver{
 M a=0,b0=0;
 vector<M> group;
 struct Slot{M w,h;int p,goal;};
 vector<Slot> slots;
 vector<vector<M>> bucket;
 long long probes=0,kept=0;
 int key(M r,M l,bool target){
    int code=0;
    for(auto& d:slots){
       int y=bitcount((r&d.w)|(l&d.h));
       if(target)y=d.goal+40*d.p-y;
       code=code*d.p+y%d.p;
    }
    return code;
 }
 void prepare(){
   n=7140;k=34;A=n*n/k;init();assert(A==1499400&&m==49);
   for(auto d:G)if(d.p==17&&!d.j)a=d.a,b0=d.b;
   assert((a|b0)==full);
   int size=1;
   for(int p:{7,5,3,2}){
      int e=val(A,p);
      for(int j=0;j<e;j++){
         M w=0,h=0;
         for(int i=0;i<m;i++){
           if(val(t[i].first,p)==j)w|=M(1)<<i;
           if(val(t[i].second,p)==j)h|=M(1)<<i;
         }
         slots.push_back({w,h,p,j==val(n,p)?k%p:0});size*=p;
      }
   }
   assert(size==88200);bucket.resize(size);
 }
 void take(M r,M l){
   assert(!(r&l)&&bitcount(r|l)==34);
   ++probes;
   for(auto &d:G){
      M w=(r&d.a)|(l&d.b),h=(r&d.b)|(l&d.a);
      if(d.j*2==d.e)w=h=(r|l)&(d.a|d.b);
      assert(bitcount(w)%d.p==d.res[0]&&bitcount(h)%d.p==d.res[0]);
      if(!d.j&&d.p<=7){
         if((!(d.p==3&&bitcount(w)==12)&&!testcycle(idx(d),w))||(!(d.p==3&&bitcount(h)==12)&&!testcycle(idx(d),h)))return;
      }
   }
   ++kept;
   cout<<r<<" "<<l<<"\n";
 }
 int idx(Group& d){return &d-G.data();}
 void paired(){
   vector<M> ix;
   for(int w=17;w<=n;w+=17)if(A%w==0&&A/w<=n){
      int h=A/w;int j=find(t.begin(),t.end(),T{min(w,h),max(w,h)})-t.begin();
      assert(j<m);ix.push_back(M(1)<<j);
   }
   assert(ix.size()==49);
   M u;
   while(cin>>u){
       M z=0;
       for(;u;u&=u-1)z|=ix.at(__builtin_ctzll(u));
       assert(bitcount(z)==17);
       bucket[key(z&b0,z&a,false)].push_back(z);
       group.push_back(z);
   }
   assert(cin.eof()&&group.size());
   long long matched=0;
   for(M z:group){
       auto&r=bucket[key(z&a,z&b0,true)];
       matched+=r.size();
       for(M q:r)if(q>z&&!(q&z))take((z&a)|(q&b0),(z&b0)|(q&a));
   }
   cerr<<"paired "<<group.size()<<" "<<matched<<" "<<probes<<" "<<kept<<endl;
 }
 void chooseSeven(M in,M set,int num,M extra){
    if(!num){
        int need=k-bitcount(set);
        if(need<0||need>20)return;
        int goal=key(set&a,set&b0,true);
        for(M z:bucket[goal])if(bitcount(z)==need)take((z|set)&a,(z|set)&b0);
        return;
    }
    while(bitcount(in)>=num){
        M f=in&-in;in^=f;
        chooseSeven(in,set|f,num-1,extra);
    }
 }
 void one(){
   probes=kept=0;
   for(auto&v:bucket)v.clear();
   M x=0,y=0;
   for(auto g:G)if(!g.j&&g.p==7)x=(a&g.a)|(b0&g.b),y=(a&g.b)|(b0&g.a);
   assert(bitcount(x)==7&&bitcount(y)==22);
   M d=full^(x|y);
   for(M z=d;;z=(z-1)&d){
      bucket[key(z&a,z&b0,false)].push_back(z);
      if(!z)break;
   }
   for(M u:{M(0),x})for(int k0:{7,14,21})if(k0+bitcount(u)>=14)
      chooseSeven(y,u,k0,d);
   cerr<<"single "<<probes<<" "<<kept<<endl;
 }
};
int main(){
 ios::sync_with_stdio(false);cin.tie(nullptr);
 auto h=make_unique<PairSearch>();auto&s=*h;
 s.prepare();
 for(int j:{3,6,9})s.fillmask(3,j);
 // testcycle uses the lookup through size 12, so allow 12 separately below.
 for(int j:{5,10})s.fillmask(5,j);
 for(int j:{7,14})s.fillmask(7,j);
 s.paired();s.one();
}
