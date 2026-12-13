// Equal-area L-shaped patches on their smallest pair of integer axes.
#include <algorithm>
#include <array>
#include <cassert>
#include <cmath>
#include <cstdint>
#include <numeric>
#include <iostream>
#include <unordered_map>
#include <unordered_set>
#include <string>
#include <vector>
using namespace std;
using L=long long;using I=__int128_t;using U=uint64_t;
L cap;int K,peak,seed,flags;L tot=0,generated=0,seen=0;
constexpr int Max=160;
U mix(U x){x^=x>>30;x*=0xbf58476d1ce4e5b9ULL;x^=x>>27;x*=0x94d049bb133111ebULL;return x^(x>>31);}
L gd(L a,L b){while(b){L z=a%b;a=b;b=z;}return a;}
bool isSmooth[150000];
struct Tag{L a,b,h,d; bool operator==(const Tag&z)const{return a==z.a&&b==z.b&&h==z.h&&d==z.d;} };
struct Hash{U operator()(Tag x)const{return mix(x.a)^mix(U(x.b)<<1)^mix(x.h)^mix(U(x.d)<<2);}};
struct Item{string path;int m;L w;int prev;};
unordered_map<Tag,int,Hash> lookup;
unordered_set<U> hit;
vector<Item> bucket;
L areaLimit=1,primes[120]; int np=0;
bool smooth(L x){
 if(x<150000)return isSmooth[x];
 for(int j=0;j<np;j++){while(x%primes[j]==0)x/=primes[j];if(x<150000)return isSmooth[x];}
 return x==1;
}
const int maxside=2402400;
struct Board {int n,k;};
vector<Board> all[2402401];
int high[2402401];
unordered_map<L,int> roots;
int basis(L a){
 auto it=roots.find(a);if(it!=roots.end())return it->second;
 L b=a,d=1;
 for(int j=0;j<np&&b>1;j++){
    int p=primes[j];
    if(b%p)continue;
    do{b/=p;d*=p;if(b%p==0)b/=p;}while(b%p==0);
    if(d>maxside)break;
 }
 if(b!=1||d>maxside||!high[d])d=0;
 if(roots.size()<2000000)roots.emplace(a,d);return d;
}
bool check(L a){return basis(a)!=0;}
void stock(){
 int n,k,ct;
 while(cin>>n>>k>>ct)if(k<=K && n<=maxside){
   vector<int> u={1};int a=n;
   for(int j=0;j<np&&a>1;j++){
      int p=primes[j];int z=u.size(),m=1;
      while(a%p==0){a/=p;m*=p;for(int i=0;i<z;i++)u.push_back(u[i]*m);}
   }
   for(int g:u){
      if(g<200)continue;
      all[g].push_back({n,k});high[g]=max(high[g],k);
   }
   for(int g:u)if(g<200)high[g]=max(high[g],k);
 }
 for(int g=200;g<=maxside;g++)if(high[g])
   sort(all[g].begin(),all[g].end(),[](Board a,Board b){return a.k>b.k;});
}
bool viable(L a,L x,L y,int m){
 if(x>maxside||y>maxside)return false;
 int d=basis(a);if(!d||high[d]<m)return false;
 L low=max<L>(m,(x*y+a-1)/a);if(high[d]<low)return false;
 if(d<200)return true;
 for(auto b:all[d]){
    if(b.k<low)return false;
    if(b.n<x||b.n<y)continue;
    L ratio=L(b.n)*b.n/b.k;
    if(ratio%a)continue;
    L z=ratio/a;
    L u=b.n/x,v=b.n/y;
    if(u*v<z)continue;
    if(min(u,v)>128)return true;
    L h=min(u,v),l=(z+max(u,v)-1)/max(u,v);
    for(L j=l;j<=h;j++)if(z%j==0)return true;
 }
 return false;
}
struct S{
 L a,b,p,q,A;
 int m;
 L W[Max]; // each positive, sorted
 void flip(){swap(a,b);swap(p,q);}
 void dual(){
    assert(p!=q);
    if(p<q)flip();
    L x=a,y=b;
    a=q;b=p-q;p=x+y;q=x;
    for(int i=0;i<m;i++)W[i]=A/W[i];
    reverse(W,W+m);
 }
 Tag key()const{
    L u=gd(a,b),v=gd(a+b,A),z=gd(abs(p-q),A/v);
    return {a/u,b/u,((p-q)/z)*((a+b)/v),A/v/z};
 }
 bool insert(L width){
    if(width<W[m-1] && (I)width*K<W[m-1])return false;
    if((I)W[0]*K<width)return false;
    auto it=lower_bound(W,W+m,width);if(it!=W+m&&*it==width)return false;
    move_backward(it,W+m,W+m+1);*it=width;++m;
    return true;
 }
 bool add(int op){
    // Add a direct edge, growing vertical scale if necessary.
    auto width=op==0?a:op==1?b:a+b;
    L z=width/gd(width,A);
    if((I)z*A>cap||!smooth(z))return false;
    if(!insert(width))return false;
    A*=z;p*=z;q*=z;
    if(op!=1)p+=A/width;
    if(op!=0)q+=A/width;
    return true;
 }
 bool stub(int idx){
    L h=idx==0?p:idx==1?abs(p-q):q;if(!h)return false;
    L z=h/gd(h,A);
    if((I)z*A>cap||!smooth(z))return false;
    A*=z;a*=z;b*=z;
    if(z!=1)for(int i=0;i<m;i++)W[i]*=z;
    L width=A/h;
    if(!insert(width))return false;
    if(!idx)a+=width;
    else if(idx==2)b+=width;
    else{
       if(p<q)flip();
       a+=width;b-=width;
       if(!b)return false;
       if(b<0){a+=b;b=-b;q=p-q;}
    }
    return true;
 }
 bool ok()const{
    if((I)(a+b)*W[m-1]>I(K)*A*W[m-1])return false;
    if(a+b>K*W[0]||(I)max(p,q)*W[m-1]>I(K)*A)return false;
    if((I)(a+b)*max(p,q)>I(K)*A)return false;
    return true;
 }
};
struct Pack {L a,b,p,q,A; vector<L> W;string path;};
vector<Pack> family;
struct Attach {int id;int e;int prev;};
vector<Attach> pos,neg;
unordered_map<U,int> posidx,negidx;
int cutoff;
long long fused=0,probed=0;
L X(const Pack &s,int i){return i==0?0:i==1?s.a:s.a+s.b;}
L J(const Pack &s,int i){return i==0?-s.p:i==1?s.p-s.q:s.q;}
L Gi(I a,L b){return gd((L)(a%b),b);}
U angle(const Pack&z,int i,int j){
   I h=I(J(z,i))*(X(z,j)-X(z,i));
   if(h<0)h=-h;
   L g=Gi(h,z.A);
   return mix(U(h/g))^mix(U(z.A/g)*17);
}
bool route(S,string,int);
void glue(const Pack& x,int i,int j,const Pack& y,int u,int v){
   int k=x.W.size()+y.W.size();
   if(k>K)return;
   ++probed;
   L r=X(x,j)-X(x,i),s=X(y,v)-X(y,u);
   L g=gd(abs(r),abs(s)),l=abs(s)/g,m=abs(r)/g;
   if(l>maxside/(x.a+x.b)||m>maxside/(y.a+y.b))return;
   if((I)x.A*l>cap||(I)y.A*m>cap)return;
   L h=x.A*l,b=y.A*m,t=gd(h,b);
   if(I(h/t)*b>cap)return;
   L A=h/t*b; if(!check(A))return;
   L M=s<0?-m:m,Lx=r<0?-l:l;
   L sy=M<0?-(A/b):(A/b),sx=Lx<0?-(A/h):(A/h);
   if(abs(sx)>maxside/max(x.p,x.q)||abs(sy)>maxside/max(y.p,y.q))return;
   if(J(x,i)*sx+J(y,u)*sy!=0)return;
   S z;
   z.m=0;z.A=A;
   for(L w:x.W)z.W[z.m++]=l*w;
   for(L w:y.W)if(!z.insert(w*m))return;
   L d=abs(r)*l;
   pair<L,L> V[3]={{d,J(x,j)*sx+J(y,v)*sy},
     {(X(x,3-i-j)-X(x,i))*Lx,J(x,3-i-j)*sx},
     {(X(y,3-u-v)-X(y,u))*M,J(y,3-u-v)*sy}};
   sort(V,V+3);
   z.a=V[1].first-V[0].first;
   z.b=V[2].first-V[1].first;
   z.p=-V[0].second;z.q=V[2].second;
   if(!z.a||!z.b||z.p<=0||z.q<=0)return;
   ++fused;
   route(z,"("+x.path+","+char('0'+i)+char('0'+j)+","+y.path+","+char('0'+u)+char('0'+v)+")",7);
}
void attach(int h){
   auto x=family[h];if(x.p==x.q)return;
   for(int i=0;i<3;i++)for(int j=0;j<3;j++)if(i!=j){
      bool positive=(J(x,i)>0)==(j>i);
      U r=angle(x,i,j);
      auto &idx=positive?negidx:posidx;
      auto it=idx.find(r);
      if(it!=idx.end()){
         auto& z=positive?neg:pos;
         for(int c=it->second;c>=0;c=z[c].prev){
            auto y=z[c];
            glue(x,i,j,family[y.id],y.e/3,y.e%3);
         }
      }
      auto& table=positive?posidx:negidx;
      auto& data=positive?pos:neg;
      auto [z,f]=table.emplace(r,-1);
      data.push_back({h,i*3+j,z->second});z->second=data.size()-1;
   }
}
void join(const S& x,const string& path){
 if(x.m<=cutoff)family.push_back({x.a,x.b,x.p,x.q,x.A,vector<L>(x.W,x.W+x.m),path});
 if(x.p==x.q){
    if(I((x.a+x.b)/gd(x.a+x.b,x.p))*x.p<=maxside)cout<<x.m<<" "<<path<<" -"<<endl;return;
 }
 Tag t=x.key();
 for(int i=0;i<2;i++){
    t.h=-t.h;
    auto it=lookup.find(t);if(it!=lookup.end())for(int j=it->second;j>=0;j=bucket[j].prev){
       auto& y=bucket[j];
       int k=x.m+y.m;if(k>K)continue;
       L a=x.a+x.b,b=y.w;
       L z=gd(a,b);if((I)(a/z)*b>maxside)continue;
       cout<<k<<" "<<path<<" "<<y.path<<(i?"r":"")<<endl;
    }
    swap(t.a,t.b);
 }
 if(x.m<=K-3){
    auto [it,ok]=lookup.emplace(x.key(),-1);
    bucket.push_back({path,x.m,x.a+x.b,it->second});it->second=bucket.size()-1;
 }
}
L counts[Max];
struct State {int p,q;string path;};
bool route(S x,string path,int parent){
 ++generated;
 if(x.m>K||!x.ok())return false;
 if(x.a>x.b||(x.a==x.b&&x.p<x.q)){x.flip();path+="r";}
 if(x.A>1 && !check(x.A))return false;
 if(!viable(x.A,x.a+x.b,max({x.p,x.q,x.A/x.W[0]}),x.m))return false;
 assert((I)x.p*x.a+(I)x.q*x.b==(I)x.m*x.A);
 U h=mix(x.a)^(mix(x.b)<<2)^mix(x.p)^(mix(x.q)<<4)^mix(x.A);
 for(int i=0;i<x.m;i++)h=mix(h^x.W[i]);
 if(!hit.insert(h).second)return false;
 ++counts[x.m];seen++;
 join(x,path);
 if(x.p==x.q||x.m>=K||seen>=peak)return true;
 if((flags&1)&&parent!=6){
    S y=x;y.dual();route(y,path+"T",6);
 }
 for(int op=0;op<6;op++){
    S y=x;
    if(op<3?y.add(op):y.stub(op-3))route(y,path+char('A'+op),op);
 }
 return true;
}
constexpr L P=1000000007;
L md(I x){x%=P;return x<0?L(x+P):L(x);}
L powmod(L a){
    L n=P-2,x=1;while(n){if(n&1)x=x*a%P;n>>=1;a=a*a%P;}return x;
}
struct Piece{int id,i,j,m,next;L a,b,r,ri,h;};
I gi(I a,I b){while(b){I c=a%b;a=b;b=c;}return a;}
I mag(I x){return x<0?-x:x;}
long long tried=0,tapped=0,kept=0;
void three(const Piece&u,const Piece&v,const Piece&w){
 ++tapped;
 I m=I(v.a)*w.a,n=I(u.b)*w.a,p=I(u.b)*v.b;
 I d=gi(gi(mag(m),mag(n)),mag(p));m/=d;n/=d;p/=d;
 if(max({mag(m),mag(n),mag(p)})>cap)return;
 if(I(w.b)*p!=I(u.a)*m)return;
 if((m<0)!=(u.a<0)){m=-m;n=-n;p=-p;} L Ls[3]={L(m),L(n),L(p)};
 Piece V[3]={u,v,w};
 L A=1;
 for(int i=0;i<3;i++){
   auto &f=family[V[i].id];
   I x=I(f.A)*abs(Ls[i]);if(x>cap||I(f.a+f.b)*abs(Ls[i])>maxside)return;
   I t=I(A/gd(A,L(x)))*x;if(t>cap)return;
   A=L(t);
 }
 if(!check(A))return;
 S z;z.m=0;z.A=A;
 pair<L,L> at[3]={};I balance=0;
 for(int i=0;i<3;i++){
    auto &f=family[V[i].id];L b=Ls[i];
    for(L x:f.W)if(z.m==0)z.W[z.m++]=x*abs(b);else if(!z.insert(x*abs(b)))return;
    L q=A/(f.A*b);
    if(abs(q)>maxside/max(f.p,f.q))return;balance+=I(q)*J(f,V[i].i);
    at[i].first=b*V[i].a;
    at[i].second+=q*J(f,V[i].j);
    at[(i+1)%3].second+=q*J(f,3-V[i].i-V[i].j);
 }
 if(balance)return;
 sort(at,at+3);
 z.a=at[1].first-at[0].first;z.b=at[2].first-at[1].first;
 z.p=-at[0].second;z.q=at[2].second;
 if(!z.a||!z.b||z.p<=0||z.q<=0)return;
 ++kept;
 string code="[";
 for(int i=0;i<3;i++){
    if(i)code+=",";
    code+=family[V[i].id].path+","+char('0'+V[i].i)+char('0'+V[i].j);
 }
 route(z,code+"]",8);
}
void tri(int budget,int outSize,int span){
  vector<Piece> list;
  unordered_map<L,int> tbl;
  L grid=1;
  for(int l=0;l<family.size();l++){
     auto &f=family[l];
     int k=f.W.size();if(k>outSize||f.p==f.q)continue;
     for(int i=0;i<3;i++)for(int j=0;j<3;j++)if(i!=j){
       L a=X(f,j)-X(f,i),b=X(f,3-i-j)-X(f,i);
       if(!(a%P)||!(b%P))continue;
       L h=md(I(a)*J(f,i))*powmod(f.A%P)%P,r=md(b)*powmod(md(a))%P;
       list.push_back({l,i,j,k,-1,a,b,r,powmod(r),h});
     }
  }
  stable_sort(list.begin(),list.end(),[](const Piece&u,const Piece&v){return u.m<v.m;});
  int limit=0;
  for(int j=0;j<list.size();j++){
     Piece&x=list[j];auto [it,unused]=tbl.emplace(x.r*P+x.h,-1);
     x.next=it->second;it->second=j;
     if(x.m<=budget)limit=j+1;
  }
  cerr<<"triple "<<limit<<" / "<<list.size()<<endl;
  for(int i=0;i<limit&&seen<peak;i++){
      auto &u=list[i];
      L h=u.h*u.r%P;
      if(i%5000==0)cerr<<"at "<<i<<" probes "<<tried<<" matched "<<tapped<<" accepted "<<kept<<endl;
      int first=i;while(first&&list[first-1].m==u.m)first--;
      for(int j=first;j<limit;j++){
         auto&v=list[j];
         if(u.m+v.m+3>K||u.m+v.m>span)break;
         ++tried;
         L rot=u.ri*v.ri%P;
         L want=(P-((h+v.h)*v.r%P))%P;
         auto f=tbl.find(rot*P+want);if(f==tbl.end())continue;
         for(int t=f->second;t>=0;t=list[t].next){
             auto&w=list[t];if(w.m<v.m||w.m+u.m+v.m>K)continue;
             three(u,v,w);
         }
      }
  }
  cerr<<"tried "<<tried<<" matched "<<tapped<<" kept "<<kept<<endl;
}

int main(int argc,char**argv){
 cutoff=atoi(argv[6]);cap=atoll(argv[1]);K=atoi(argv[2]);seed=atoi(argv[3]);flags=atoi(argv[4]);peak=atoi(argv[5]);
 assert(cap<=100000000000000000LL&&K<=150);
 isSmooth[1]=true;
 for(int p=2;p<=K;p++)if(!isSmooth[p]){
    primes[np++]=p;
    for(int j=1;p*j<150000;j++)if(isSmooth[j])isSmooth[p*j]=true;

 }
 stock();for(int j=2;j<=seed;j++)for(int i=1;i<j;i++)if(gd(i,j)==1){
    L p=i,q=j;
    S x={p*(p+2*q),q*q-p*p,p+q,p,p*q*(p+q),3,{p*q,p*(p+q),q*(p+q)}};
    if(x.A<=cap)route(x,to_string(i)+":"+to_string(j)+":",-1);
 }
 cerr<<"before "<<family.size()<<" "<<seen<<endl;
 for(int j=0;j<family.size()&&seen<peak;j++){
   if(j%10000==0)cerr<<j<<" "<<family.size()<<" probe "<<probed<<" fuse "<<fused<<" seen "<<seen<<endl;
   attach(j);
 }
 int offset=family.size();
 tri(atoi(argv[7]),atoi(argv[8]),atoi(argv[9]));
 for(int j=offset;j<family.size()&&seen<peak;j++)attach(j);
 cerr<<"states "<<seen<<" stored "<<bucket.size()<<" generated "<<generated<<endl;
 for(int i=3;i<=K;i++)cerr<<i<<" "<<counts[i]<<endl;
}
