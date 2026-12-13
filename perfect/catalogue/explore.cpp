#include <algorithm>
#include <numeric>
#include <map>
#include <iostream>
#include <string>
#include <vector>
#include <cmath>
#include <cassert>
#include <set>
using namespace std;
using L=long long;using I=__int128_t;
constexpr L B=100000000000000000;
struct Q{
 L a,b;
 Q(L x=0):a(x),b(1){}
 Q(I n,I d){if(!d)throw 1; if(d<0){n=-n;d=-d;}I u=n<0?-n:n,v=d;while(v){I z=u%v;u=v;v=z;}n/=u;d/=u;if(d>B||n>B||n< -B)throw 1;a=n;b=d;}
 bool operator<(Q y)const{return I(a)*y.b<I(y.a)*b;}
 bool operator==(Q y)const{return a==y.a&&b==y.b;}
 Q operator+(Q y)const{return Q(I(a)*y.b+I(b)*y.a,I(b)*y.b);}
 Q operator-(Q y)const{return Q(I(a)*y.b-I(b)*y.a,I(b)*y.b);}
 Q operator*(Q y)const{return Q(I(a)*y.a,I(b)*y.b);}
 Q operator/(Q y)const{return Q(I(a)*y.b,I(b)*y.a);}
 double val()const{return double(a)/b;}
};
using Key=pair<Q,Q>;
struct S{ Q t,v; vector<double> h; string path; };
int cap, limit;
map<Key,vector<int>> idx;
vector<S>D;
bool repeat(vector<double>& h){
 sort(h.begin(),h.end());
 if(h[0]<1./limit-1e-10)return true;
 for(int i=1;i<h.size();i++)if(h[i]-h[i-1]<1e-13)return true;
 return false;
}
void insert(Q t,Q v,vector<double>h,string path){
 Q w=v*(Q(1)-t)/t;
 if(max({v.b,t.b,w.b})>cap || h.size()+3>limit || repeat(h))return;
 Key key={t,v},rev={Q(1)-t,Q()-w};
 if(rev<key){swap(key,rev);t=key.first;v=key.second;w=Q()-rev.second;path+='r';}
 auto &bucket=idx[key];
 for(int j:bucket)if(h.size()==D[j].h.size()&&equal(h.begin(),h.end(),D[j].h.begin(),[](double x,double y){return abs(x-y)<1e-13;}))return;
 for(int mask=0;mask<4;mask++){
   vector<double>a=h;
   Q need=Q()-v;
   if(mask&1){a.push_back(t.val());need=need-Q(1);}
   if(mask&2){a.push_back(1-t.val());need=need+t/(Q(1)-t);}
   if(repeat(a))continue;
   if(need.a==0)cout<<a.size()<<" "<<path<<" nil "<<mask<<endl;
   auto test=[&](Key x,bool flip){
     auto p=idx.find(x);if(p==idx.end())return;
     for(int j:p->second){
       auto &z=D[j];if(a.size()+z.h.size()>limit)continue;
       vector<double>q=a;q.insert(q.end(),z.h.begin(),z.h.end());if(repeat(q))continue;
       cout<<q.size()<<" "<<path<<" "<<z.path<<(flip?"r":"")<<" "<<mask<<endl;
     }
   };
   test({t,need},false);test({Q(1)-t,Q()-need*(Q(1)-t)/t},true);
 }
 bucket.push_back(D.size());D.push_back({t,v,move(h),path});
}
void expand(S c,int i,int mask){
 Q t=c.t,v=c.v,w=v*(Q(1)-t)/t,m(c.h.size());
 Q x[3]={0,t,1},f[3]={Q()-m-w,v+w,m-v};
 int r=0;
 for(int j=0;j<3;j++)if(i!=j&&((mask>>(r++))&1)){
  Q diff=x[i]-x[j],z=Q(1)/diff;c.h.push_back(abs(diff.val()));f[i]=f[i]+z;f[j]=f[j]-z;
 }
 if(!f[i].a)return;
 Q delta=Q(1)/f[i];
 c.h.push_back(abs(delta.val()));x[i]=x[i]+delta;
 int a=0,b=1,d=2;
 if(x[b]<x[a])swap(a,b);
 if(x[d]<x[b])swap(d,b);
 if(x[b]<x[a])swap(a,b);
 if(x[a]==x[b]||x[b]==x[d])return;
 Q scale=x[d]-x[a];
 for(double&u:c.h)u/=scale.val();
 insert((x[b]-x[a])/scale,(x[b]-x[a])*f[b],move(c.h),c.path+char('A'+4*i+mask));
}
int main(int argc,char**argv){
 cap=atoi(argv[1]);limit=atoi(argv[2]);int seeds=atoi(argv[3]);int depth=atoi(argv[4]);
 for(int q=2;q<=seeds;q++)for(int p=1;p<q;p++)if(gcd(p,q)==1){
 Q a=Q(1,q)+Q(1,p+q),b=Q(1,p)+Q(1,p+q);
 insert(a/b,a*Q(q),{(Q(1,p+q)/b).val(),(Q(1,q)/b).val(),(Q(1,p)/b).val()},to_string(p)+":"+to_string(q)+":");
 }
 int lo=0;
 for(int l=0;l<depth && lo<D.size();l++){
  int hi=D.size();cerr<<l<<" "<<hi<<endl;
  for(int j=lo;j<hi;j++)for(int i=0;i<3;i++)for(int z=0;z<4;z++)
   try{expand(D[j],i,z);}catch(int){}
  lo=hi;
 }
}
