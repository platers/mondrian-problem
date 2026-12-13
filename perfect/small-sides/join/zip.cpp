#include "advance.hpp"
#include <memory>
#include <set>
// Compress 49 shape labels into disjoint families at 7, 2, and the rest.
using Pair=pair<M,M>;
M one(M a){return a&-a;}
struct Join:Solver{
 M A7,B7,A2,B2,T7,T2,rest;
 vector<M> a7,a14;
 vector<Pair> odd[16384];
 int address(M r,M l){
    int u=0; for(M z=T2&T7;z;z-=one(z))u=u*3+!!(one(z)&r)+2*!!(one(z)&l);
    return u;
 }
 void setup(){
    n=6720;k=32;A=1411200;init();assert(m==49);
    for(auto g:G)if(!g.j){
       if(g.p==7)A7=g.a,B7=g.b;
       if(g.p==2)A2=g.a,B2=g.b;
    }
    T7=A7|B7;T2=A2|B2;rest=full^(T7|T2);
    assert(bitcount(T7)==29&&bitcount(T2)==10&&bitcount(rest)==17);
    fillmask(7,7);fillmask(7,14);
    for(auto q:good[7]) (bitcount(q.first)==7?a7:a14).push_back(q.first);
    sort(a7.begin(),a7.end());sort(a14.begin(),a14.end());
    vector<M> cand={0};
    for(M u=T2;u;u=(u-1)&T2)if(!(bitcount(u)%2)&&hasCycle(u,2,0))cand.push_back(u);
    int cnt=0;
    for(M u:cand)for(M v:cand)if((u|v)&&!(u&v)){
       M r=(u&A2)|(v&B2),l=(u&B2)|(v&A2);
       odd[address(r,l)].emplace_back(r&~T7,l&~T7);
       cnt++;
    }
    cerr<<a7.size()<<" "<<a14.size()<<" "<<cnt<<endl;
 }
 // Signature of a partial input. Number of shapes, then width counts of
 // valuations 1..6 at 2, and 0 and 2 at 3 and 5.
 static constexpr int D=64*9*25;
 int xmask[6]={};M tw[7]={},th[7]={},p3,q3,p5,q5;
 int key(M r,M l,bool want){
    M a=r|l;
    int s=want?k-bitcount(a):bitcount(a);
    if(s<0||s>17)return -1;
    for(int j=1;j<=6;j++)s=2*s+(bitcount((r&tw[j])|(l&th[j]))&1);
    int x=bitcount((r&p3)|(l&q3)),y=bitcount((l&p3)|(r&q3));
    int z=bitcount((r&p5)|(l&q5)),w=bitcount((l&p5)|(r&q5));
    if(want)x=33-x,y=33-y,z=35-z,w=35-w;
    return (((s*3+x%3)*3+y%3)*5+z%5)*5+w%5;
 }
 vector<long long> freq;
 void index(){
    for(int i=0;i<m;i++){
       auto [x,y]=t[i];M f=M(1)<<i;
       if(val(x,2)<7)tw[val(x,2)]|=f;
       if(val(y,2)<7)th[val(y,2)]|=f;
       if(x%3)p3|=f;if(y%3)q3|=f;if(x%5)p5|=f;if(y%5)q5|=f;
    }
    freq.resize(D*18);
    freq[0]=1;
    for(M z=rest;z;z-=one(z)){
       M f=one(z);
       auto tmp=freq;
       for(int a:{key(f,0,false),key(0,f,false)}){
          for(int i=0;i<D*17;i++)if(freq[i]){
             int x=(a/225)^(i/225%64);
             int j=(i/D)*D+x*225+(a/75%3+i/75%3)%3*75+(a/25%3+i/25%3)%3*25+(a/5%5+i/5%5)%5*5+(a%5+i%5)%5;
             tmp[j]+=freq[i];
          }
       }
       freq.swap(tmp);
    }
    assert(accumulate(freq.begin(),freq.end(),0LL)==129140163);
 }

 struct Hash {
   vector<M> store;
   void add(M u){
     size_t j=(u*0x9e3779b97f4a7c15ULL)>>43;
     while(store[j]&&store[j]!=u)j=(j+1)&(store.size()-1);
     store[j]=u;
   }
   bool has(M u)const{
     if(!u)return true;
     size_t j=(u*0x9e3779b97f4a7c15ULL)>>43;
     while(store[j]){if(store[j]==u)return true;j=(j+1)&(store.size()-1);}
     return false;
   }
 } h;
 vector<Pair> u9,u8;
 vector<vector<unsigned>> bucket;
 void partial(M z,M r,M l,vector<Pair>& v){
    if(!z){v.push_back({r,l});return;}
    M f=one(z);
    partial(z^f,r,l,v);
    partial(z^f,r|f,l,v);
    partial(z^f,r,l|f,v);
 }
 void tables(){
    fillmask(5,5);fillmask(5,10);
    fillmask(3,3);fillmask(3,6);fillmask(3,9);
    h.store.resize(1<<21);
    for(int p:{3,5})for(auto &a:good[p])h.add(a.first);
    M z=rest;for(int i=0;i<9;i++)z^=one(z);
    partial(rest^z,0,0,u9);
    partial(z,0,0,u8);
    bucket.resize(freq.size());
    for(int i=0;i<(int)freq.size();i++)bucket[i].reserve(freq[i]);
    for(int i=0;i<int(u9.size());i++)for(int j=0;j<int(u8.size());j++){
       int idx=key(u9[i].first|u8[j].first,u9[i].second|u8[j].second,false);
       bucket[idx].push_back(i<<16|j);
    }
    for(int i=0;i<(int)freq.size();i++)assert(freq[i]==bucket[i].size());
    cerr<<"ready "<<clock()/double(CLOCKS_PER_SEC)<<endl;
 }
 long long ng=0,no=0,nm=0,n5=0,n3=0,keep=0;
 long long distribution[7][7]={};
 void match(M u,M v){
    ++ng;
    M r=(u&A7)|(v&B7),l=(u&B7)|(v&A7);
    for(auto [a,b]:odd[address(r,l)]){
        ++no;
        int i=key(r|a,l|b,true);
        if(i<0||no%parts!=part)continue;
        nm+=freq[i];
        M first=r|a,second=l|b;
        for(auto code:bucket[i]){
           M R=first|u9[code>>16].first|u8[code&65535].first;
           M L=second|u9[code>>16].second|u8[code&65535].second;
           M x=(R&p5)|(L&q5),y=(R&q5)|(L&p5);
           if(bitcount(x)<=10&&!h.has(x))continue;
           if(bitcount(y)<=10&&!h.has(y))continue;
           n5++;
           M c=(R&p3)|(L&q3),d=(R&q3)|(L&p3);
           if(bitcount(c)<=9&&!h.has(c))continue;
           if(bitcount(d)<=9&&!h.has(d))continue;
           ++n3;
           assert(bitcount(R|L)==32 && !(R&L));
           assert(!(bitcount(x)%5||bitcount(y)%5||bitcount(c)%3||bitcount(d)%3));
           // A shared hash can only admit extras. Recheck exact prime membership.
           if((x&&bitcount(x)<=10&&!good[5].count(x))||(y&&bitcount(y)<=10&&!good[5].count(y)))continue;
           if((c&&bitcount(c)<=9&&!good[3].count(c))||(d&&bitcount(d)<=9&&!good[3].count(d)))continue;
           ++keep;
           distribution[min(bitcount(c),bitcount(d))/3][min(bitcount(x),bitcount(y))/5]++;
           cout<<R<<" "<<L<<"\n";
        }
    }
 }
 void sub(M a,M taken,int left,M u){
    if(!left){match(u,(T7^u)^taken);return;}
    while(bitcount(a)>=left){
        M f=one(a);a^=f;sub(a,taken|f,left-1,u);
    }
 }
 void run(int x,int y){
    ng=no=nm=n5=n3=keep=0;
    if(x==0&&y==14){for(M v:a14)match(0,v);}
    if(x==0&&y>14)sub(T7,0,29-y,0);
    if(x==7)for(M u:a7){
        if(y==21)sub(T7^u,0,1,u);
        if(y==14)for(M v:a14)if(!(u&v))match(u,v);
        if(y==7)for(M v:a7)if(u<v&&!(u&v))match(u,v);
    }
    if(x==14)for(M u:a14){
       M rest=T7^u;
       for(M z=rest;z;z-=one(z)){
          M v=rest^one(z);
          if(u<v&&good[7].count(v))match(u,v);
       }
    }
    cerr<<x<<" "<<y<<" "<<ng<<" "<<no<<" "<<nm<<" "<<n5<<" "<<n3<<" "<<keep<<" "<<clock()/double(CLOCKS_PER_SEC)<<endl;
 }
};
int main(int argc,char**argv){
 ios::sync_with_stdio(false);
 auto t=make_unique<Join>();t->setup();t->index();t->tables();t->part=atoi(argv[1]);t->parts=atoi(argv[2]);
 for(int n:{14,21,28})for(int i=0;i<=n/2;i+=7)t->run(i,n-i);
 for(int i=0;i<7;i++)for(int j=0;j<7;j++)if(t->distribution[i][j])cerr<<"freq "<<i*3<<" "<<j*5<<" "<<t->distribution[i][j]<<endl;
}
