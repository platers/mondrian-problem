#include "advance.hpp"
#include <memory>
struct Filter:Solver{
 vector<M> big;
 M a=0,b0=0;
 int id[64];
 void start(){
    n=6720;k=32;A=1411200;init();
    int ct=0;
    for(int l=1;l<=n/25;l++)if(A%(25*l)==0&&A/(25*l)<=n){
       int x=25*l,y=A/x;
       int pos=find(t.begin(),t.end(),T{min(x,y),max(x,y)})-t.begin();
       assert(pos<m);id[pos]=ct++;
       (x<y?a:b0)|=M(1)<<pos;
    }
    assert(ct==30);
    big.resize(1u<<24);
    ifstream raw("set15",ios::binary);
    raw.read((char*)big.data(),big.size()*8);
    assert(raw&&raw.peek()==EOF);
    fillmask(5,5);fillmask(5,10);
    vector<M> f,h;
    for(auto q:good[5])(bitcount(q.first)==5?f:h).push_back(q.first);
    for(auto u:f)for(auto v:h)if(!(u&v)){
       M z=pack(u|v);
       big[z>>6]|=M(1)<<(z%64);
    }
    long long count=0;
    for(M x:big)count+=bitcount(x);
    cerr<<"fifteen "<<count<<endl;
 }
 M pack(M z){
    M u=0;
    for(;z;z&=z-1)u|=M(1)<<id[__builtin_ctzll(z)];
    return u;
 }
 bool possible15(M m){
    if(bitcount(m)!=15)return true;
    M u=pack(m);
    return (big[u>>6]>>(u%64))&1;
 }
};
int main(){
 ios::sync_with_stdio(false);cin.tie(nullptr);
 auto p=make_unique<Filter>();auto&s=*p;s.start();
 long long total=0,kept=0;M r,l;
 while(cin>>r>>l){
    ++total;
    if(s.possible15((r&s.a)|(l&s.b0))&&s.possible15((r&s.b0)|(l&s.a))){
       cout<<r<<" "<<l<<"\n";++kept;
    }
 }
 assert(cin.eof());cerr<<total<<" "<<kept<<endl;
}
