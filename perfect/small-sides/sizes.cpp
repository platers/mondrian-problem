// For each square, enumerate ways of choosing k shapes and rotating each.
// Enforce the count of sides of each exact p-adic valuation on each axis.
#include <algorithm>
#include <cassert>
#include <cstdint>
#include <cstdlib>
#include <vector>
#include <iostream>
#include <numeric>
#include <map>
#include <bitset>
#include <unordered_map>
using namespace std;
using M=uint64_t;
using T=pair<int,int>;
int val(int v,int p){int z=0;while(v%p==0)++z,v/=p;return z;}
int bitcount(M a){return __builtin_popcountll(a);}
constexpr int B=3400;
using Bits=bitset<B>;
struct Group {
 int p,res[2],e,j;
 M a,b;
};
struct Solver{
 int n,k,A,m;
 vector<T> t;
 vector<Group> G;
 vector<int> pr;
 long long nodes=0,sets=0,lines=0,states=0,vis=0,cap;
 M full;
 void init(){
  assert(n<B&&A*k==n*n);
  for(int x=1;x*x<=A;x++)if(A%x==0&&A/x<=n)t.emplace_back(x,A/x);
  m=t.size();assert(m<63&&m>=k);full=(M(1)<<m)-1;
  int v=n;
  for(int p=2;p<=v;p++)if(v%p==0){
   pr.push_back(p);while(v%p==0)v/=p;
   int e=val(A,p),d=val(n,p);
   for(int j=0;j*2<=e;j++){
    Group g{p,{j==d?k%p:0,e-j==d?k%p:0},e,j,0,0};
    for(int i=0;i<m;i++){
     if(val(t[i].first,p)==j)g.a|=M(1)<<i;
     else if(val(t[i].second,p)==j)g.b|=M(1)<<i;
    }
    G.push_back(g);
   }
  }
 }
 // The graph of intervals along an axis, restricted to complementary
 // lengths with minimal p-adic valuation, has no bridges if that valuation
 // is below v_p(n). Each edge is then a signed sum of other edge lengths.
 unordered_map<M,bool> mem;
 bool hasCycle(M mask,int p,int flip){
  int d=0,total=0;vector<int> a;
  for(M y=mask;y;y&=y-1){int i=__builtin_ctzll(y);auto [w,h]=t[i];if(w%p)swap(w,h);a.push_back(w);d=gcd(d,w);}
  if(a.empty())return true;
  if(a.size()<3)return false;
  if(a.size()>12)return true;
  for(auto&v:a)v/=d,total+=v;
  if(total>=1024)return true;
  for(int i=0;i<(int)a.size();i++){
   bitset<2048> b;b[1024]=1;
   for(int j=0;j<(int)a.size();j++)if(i!=j)b=b|(b<<a[j])|(b>>a[j]);
   if(!b[1024+a[i]])return false;
  }
  return true;
 }
 unordered_map<M,bool> memo[100];
 bool testcycle(int gi,M mask){
  if(!mask)return true;
  auto &f=memo[gi];auto it=f.find(mask);if(it!=f.end())return it->second;
  bool ok=hasCycle(mask,G[gi].p,0);
  if(f.size()<500000)f.emplace(mask,ok);
  return ok;
 }
 long long pc=0,which=0,part=0,parts=1; int x[64],y[64],w[64];
 Bits b[65];
 bool complete(int *a){
  b[0].reset();b[0][0]=true;
  for(int i=0;i<k;i++)b[i+1]=b[i]|(b[i]<<a[i]);
  if(!b[k][n])return false;
  // A backward pass marks all suffix complements, so every length
  // must participate in a line of total n.
  Bits after;after[n]=true;
  for(int i=k-1;i>=0;i--){
   Bits z=after>>a[i];
   if((b[i]&z).none())return false;
   after|=z;
  }
  return true;
 }
 void pats(int*a,int j,int r,M mask,vector<M>&out){
  if(!r){out.push_back(mask);return;}
  if(!b[j][r])return;
  pats(a,j-1,r,mask,out);
  if(r>=a[j-1])pats(a,j-1,r-a[j-1],mask|(M(1)<<(j-1)),out);
 }
 bool filter(vector<M>&u,const vector<M>&v){
  M all=(M(1)<<k)-1,any=0;int q=0;
  for(M r:u){
   M z=0;
   for(M c:v){M h=r&c;if(h&&!(h&(h-1)))z|=c;if(z==all)break;}
   if(z==all)u[q++]=r,any|=r;
  }
  u.resize(q);return any==all;
 }
 // For a horizontal line through tile i, all compatible patterns
 // may force the same companion tile. Its height must exceed i's.
 bool durations(const vector<M>&r,int*dy){
  for(int i=0;i<k;i++){
   M both=~M(0);
   int sum=0;
   for(M pat:r)if((pat>>i)&1){
    both&=pat;int len=dy[i];
    for(M a=pat;a;a&=a-1)len=min(len,dy[__builtin_ctzll(a)]);
    sum+=len;
   }
   if(sum<dy[i])return false;
   for(M a=both;a;a&=a-1)if(dy[__builtin_ctzll(a)]<dy[i])return false;
  }
  return true;
 }
// Walk the actual row changes in increasing coordinate order.
 // At the next endpoint, retire every tile whose interval ends.
 // All other active labels persist, and no retired label may return.
 // Repeat perpendicular to the rows. Cross-check both interval orders
 // by requiring every pair of an actual row and column to meet once.
 vector<M> hor,ver,chosen;
 bool sweep(int level,M retired,M active,int*ends,bool axis) {
  if(++pc>50000000)return true;
  if(level==n){
    if(axis)return true;
    int tmp[64]={};
    return sweep(0,0,0,tmp,true);
  }
  const auto &patterns=axis?ver:hor;
  const int*lengths=axis?x:y;
  for(M pat:patterns){
    if((pat&active)!=active||(pat&retired))continue;
    M start=pat^active;
    if(!start)continue;
    if(axis){
       bool ok=true;
       for(M v:chosen)if(bitcount(v&pat)!=1){ok=false;break;}
       if(!ok)continue;
    }
    for(M a=start;a;a&=a-1){
      int i=__builtin_ctzll(a);ends[i]=level+lengths[i];
    }
    int next=n;M gone=0;bool fits=true;
    for(M a=pat;a;a&=a-1){
      int i=__builtin_ctzll(a);
      if(ends[i]>n){fits=false;break;}
      if(ends[i]<next)next=ends[i],gone=0;
      if(ends[i]==next)gone|=M(1)<<i;
    }
    if(!fits)continue;
    if(!axis)chosen.push_back(pat);
    if(sweep(next,retired|gone,pat^gone,ends,axis))return true;
    if(!axis)chosen.pop_back();
  }
  return false;
 }
 bool check(M r,M l){
  sets++;
  int j=0;
  for(M a=r|l;a;a&=a-1){
   int i=__builtin_ctzll(a);auto [u,v]=t[i];if((l>>i)&1)swap(u,v);x[j]=u;y[j++]=v;
  }
  assert(j==k);
  if(!complete(x)||!complete(y))return false;
  lines++;
  vector<M> R,C;pats(y,k,n,0,C);complete(x);pats(x,k,n,0,R);
  for(;;){
   auto count=R.size()+C.size();
   if(!filter(R,C)||!filter(C,R))return false;
   if(count==R.size()+C.size())break;
  }
  if(!durations(R,y)||!durations(C,x))return false; if(R.size()>C.size()){swap(R,C);for(int i=0;i<k;i++)swap(x[i],y[i]);} hor=R;ver=C;states++;
  int ends[64]={};return sweep(0,0,0,ends,false);
 }
 bool orient(M a,M r,M l){
  if(!((nodes+1)%50000000))cerr<<n<<" "<<k<<" "<<nodes<<" "<<sets<<" "<<lines<<" "<<states<<" "<<pc<<endl; if(++nodes>cap)return true;
  M forceR=0,forceL=0;int best=100;M idx=a;
  for(int i=0;i<int(G.size());i++){
   auto &g=G[i];if(g.j*2==g.e)continue;
   M rem=(g.a|g.b)&a,sel=(g.a&r)|(g.b&l);
   int left=bitcount(rem),need=(g.res[0]+k*g.p-bitcount(sel))%g.p;
   if(left<need)return false;
   if(!left){
    if(g.j==0 && (!testcycle(i,sel)||!testcycle(i,(g.a&l)|(g.b&r))))return false;
   }else if(left==need||(!need&&left<g.p)){
    M f=rem&(left==need?g.a:g.b);forceR|=f;forceL|=rem^f;
   }else if(left<best)best=left,idx=rem;
  }
  if(!a)return check(r,l);
  if(forceR&forceL)return false;
  if(forceR||forceL)return orient(a^(forceR|forceL),r|forceR,l|forceL);
  M f=idx&-idx;
  return orient(a^f,r|f,l)||orient(a^f,r,l|f);
 }
 bool choose(M a,M z,int d){
  if(++vis>cap)return true;
  if(d<0||d>bitcount(a))return false;
  if(!d)z|=a,a=0;
  else if(d==bitcount(a))a=0,d=0;
  M yes=0,no=0,idx=a;int best=100;
  for(auto &g:G){
   M oth=g.a|g.b,rem=oth&a;
   int u=bitcount(oth&z),v=bitcount(rem);
   int low=max(0,v-d),hi=min(v,bitcount(a)-d);
   if(g.j==0)low=max(low,g.p-u);
   int z0=g.res[0]+(g.j*2==g.e?0:g.res[1]);
   int Min=low+(z0+g.p*k-u-low)%g.p,Max=hi-(u+hi-z0+g.p)%g.p;
   if(Min>Max)return false;
   if(!Max)no|=rem;
   else if(Min==v)yes|=rem;
   else if(v<best)idx=rem,best=v;
  }
  if(!a){
   assert(bitcount(z)==k); if(which++%parts!=part)return false;
   M fix=0;
   for(int i=0;i<m;i++)if(t[i].first==t[i].second)fix|=z&(M(1)<<i);
   M others=z^fix;fix|=others&-others;
   return orient(z^fix,fix,0);
  }
  if(yes&no)return false;
  if(yes||no)return choose(a^(yes|no),z|yes,d-bitcount(no));
  M f=idx&-idx;
  return choose(a^f,z|f,d)||choose(a^f,z,d-1);
 }
};
int main(int argc,char**argv){
 int n,k,A,m;
 while(cin>>n>>k>>A>>m){
  Solver s;s.n=n;s.k=k;s.A=A;s.cap=atoll(argv[1]);if(argc>3){s.part=atoi(argv[2]);s.parts=atoi(argv[3]);}s.init();assert(s.m==m);
  bool f=s.choose(s.full,0,m-k);
  cout<<n<<" "<<k<<" "<<s.part<<" "<<s.parts<<" "<<s.vis<<" "<<s.nodes<<" "<<s.sets<<" "<<s.lines<<" "<<s.states<<" "<<s.pc<<" "<<(f?"open":"excluded")<<endl;
 }
}
