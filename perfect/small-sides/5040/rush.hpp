#include <array>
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
constexpr int B=5801;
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
 struct Flow {
  static constexpr int R=8;
  int q,n,d[R],w[R],budget;
  // Track only vertices with nonzero imbalance, merging equal positions.
  struct State {
    int m=0,lo=0,hi=0,x[16]={},r[16]={};
    void add(int a,int v,int q){
       lo=min(lo,a);hi=max(hi,a);
       for(int i=0;i<m;i++)if(x[i]==a){
          r[i]=(r[i]+v+q)%q;
          if(!r[i]){--m;x[i]=x[m];r[i]=r[m];}
          return;
       }
       assert(m<16);x[m]=a;r[m++]=(v+q)%q;
    }
  };
  bool solve(State s,int left){
    if(!left)return !s.m;
    if(s.m>2*__builtin_popcount(left))return false;
    if(--budget<0)return true; // inconclusive, so retain
    if(!s.m){
       // The used edges already balance. The remaining ones must do
       // so independently. Translate an endpoint to zero.
       int i=__builtin_ctz(left);State fresh;
       fresh.add(0,w[i],q);fresh.add(d[i],-w[i],q);
       return solve(fresh,left^(1<<i));
    }
    int u=s.m-1,x=s.x[u],need=(q-s.r[u])%q;
    --s.m;
    return incident(s,left,left,x,need);
  }
  // Enumerate every possible set of remaining edges incident to x,
  // in increasing index order, with either end at x.
  bool incident(const State &s,int left,int available,int x,int need){
    if(--budget<0)return true;
    if(need==0 && solve(s,left))return true;
    while(available){
       int i=__builtin_ctz(available);available^=1<<i;
       for(int sign:{-1,1}){
          int y=x+sign*d[i],z=(need-sign*w[i]+q)%q;
          if(!available&&z)continue;
          if(max(s.hi,y)-min(s.lo,y)>n)continue;
          State t=s;t.add(y,-sign*w[i],q);
          if(t.m>2*__builtin_popcount(left^(1<<i)))continue;
          if(incident(t,left^(1<<i),available,x,z))return true;
       }
    }
    return false;
  }
  bool possible(int side,int mod,int count,int*d0,int*h0){
    n=side;q=mod;budget=35000;assert(count<=R);
    for(int i=0;i<count;i++){
       d[i]=d0[i];w[i]=h0[i]%q;assert(w[i]&&0<d[i]&&d[i]<=n);
    }
    if(q==2){
       int t=0;for(int i=0;i<count;i++)t+=d[i];
       for(int z=0;z<(1<<(count-1));z++){
          int a=0;for(int b=z;b;b&=b-1)a+=d[__builtin_ctz(b)];
          if(2*a==t)return true;
       }
       return false;
    }
    return solve(State{},(1<<count)-1);
  }
 } flow;
 bool hasCycle(M mask,int p,int flip){
    if(!mask)return true;
    int cnt=bitcount(mask);if(cnt<3)return false;
    int d[64],h[64],m=0;
    for(M b=mask;b;b&=b-1){
       auto [x,y]=t[__builtin_ctzll(b)];
       if(y%p==0)swap(x,y);
       d[m]=x;h[m++]=y;
    }
    if(cnt<=8)return flow.possible(n,p,cnt,d,h);
    if(p==2){
       int g=0,sum=0;
       for(int i=0;i<cnt;i++)g=gcd(g,d[i]),sum+=d[i];
       if(sum%(2*g))return false;
       if(sum/g<8192){
          bitset<4096> b;b[0]=true;
          for(int i=0;i<cnt;i++)b|=b<<(d[i]/g);
          if(!b[sum/(2*g)])return false;
       }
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
 // Index the opposite lines in groups of 64. In one word, a bit in one
 // means that the corresponding pattern meets the row exactly once.
 bool filter(vector<M>&u,const vector<M>&v){
  if(v.size()<96||u.size()<40)return basic(u,v);
  M all=(M(1)<<k)-1,any=0;int q=0;
  size_t b=(v.size()+63)/64;
  vector<array<M,64>> idx(b);
  for(size_t j=0;j<v.size();++j){
    for(M a=v[j];a;a&=a-1)idx[j/64][__builtin_ctzll(a)]|=M(1)<<(j%64);
  }
  // Check the rarest opposite labels first.
  int freq[64]={},order[64];
  for(M v0:v)for(M a=v0;a;a&=a-1)++freq[__builtin_ctzll(a)];
  iota(order,order+k,0);
  sort(order,order+k,[&](int i,int j){return freq[i]<freq[j];});
  M scarce=0;
  for(int i=0;i<k&&freq[order[i]]<=min(60,3*(int)b);i++)scarce|=M(1)<<order[i];
  int msc=bitcount(scarce);
  vector<M> vault[64];
  for(M v0:v)for(M a=v0&scarce;a;a&=a-1)vault[__builtin_ctzll(a)].push_back(v0);
  for(M r:u){
    M missing=all;
    bool ok=true;
    for(int i=0;i<msc;i++){
       if(!(missing>>order[i]&1))continue;
       bool good=false;
       for(M w:vault[order[i]]){
          M e=w&r;if(e&&!(e&(e-1))){good=true;missing&=~w;break;}
       }
       if(!good){ok=false;break;}
    }
    if(!ok)continue;
    for(size_t j=0;j<b&&missing;j++){
      M zero=~M(0),one=0;
      auto &block=idx[j];
      for(M a=r;a;a&=a-1){
        M tiles=block[__builtin_ctzll(a)];
        one=(one&~tiles)|(zero&tiles);zero&=~tiles;
      }
      if(!one)continue;
      if(__builtin_popcountll(missing)<__builtin_popcountll(one)){
        for(M a=missing;a;a&=a-1){
          int i=__builtin_ctzll(a);if(block[i]&one)missing^=M(1)<<i;
        }
      }else{
        for(M a=one;a&&missing;a&=a-1)missing&=~v[j*64+__builtin_ctzll(a)];
      }
    }
    if(!missing)u[q++]=r,any|=r;
  }
  u.resize(q);return any==all;
 }
 bool basic(vector<M>&u,const vector<M>&v){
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
 M must[2][5802];
 vector<M> indexed[2][64];
 vector<M> split[2][64];
 M canStart[2][5802], required[2][5802], ban[2][5802];
 int cut[2][64];
 void before(){
    for(int axis=0;axis<2;axis++){
       const auto&ps=axis?ver:hor;
       for(int i=0;i<k;i++)indexed[axis][i].clear();
       for(M pat:ps)for(M a=pat;a;a&=a-1)indexed[axis][__builtin_ctzll(a)].push_back(pat);
       fill(must[axis],must[axis]+n+1,0);
       int*len=axis?x:y;
       for(int j=0;j<k;j++)must[axis][n-len[j]+1]|=M(1)<<j;
       for(int i=1;i<=n;i++)must[axis][i]|=must[axis][i-1];
       int*wid=axis?y:x;
       complete(wid);
       for(int i=0;i<k;i++){
          auto &v=split[axis][i];v.clear();pats(wid,k,wid[i],0,v);
       }
       fill(canStart[axis],canStart[axis]+n+1,0);
       fill(required[axis],required[axis]+n+1,0);
       fill(ban[axis],ban[axis]+n+1,0);
       for(int i=0;i<k;i++){
         Bits z;z.set(0);
         for(int j=0;j<k;j++)if(j!=i)z|=z<<len[j];
         for(int j=0;j<=n-len[i];j++)if(z[j]&&z[n-len[i]-j])canStart[axis][j]|=M(1)<<i;
         for(int j=0;j<=n;j++)if(!z[j])required[axis][j]|=M(1)<<i;
       }
       // If a tile covering a row has residual height m, some tiles
       // must be left over to fill m. Also require a future start
       // position strictly after this level for every remaining tile.
       M avail=0;
       for(int j=n;j>=0;j--){
         ban[axis][j]=~avail;
         avail|=canStart[axis][j];
       }
    }
 }
 bool sweep(int level,M retired,M active,int*ends,bool axis,M drop=0) {
  if(++pc>50000000000LL)return true;
  if(level==n){
    if(axis)return true;
    int tmp[64]={};
    return sweep(0,0,0,tmp,true);
  }
  const auto &patterns=axis?ver:hor;
  const int*lengths=axis?x:y;
  M placed=active|retired;
  if(must[axis][level]&~placed)return false;
  int soon=n;
  for(M a=active;a;a&=a-1)soon=min(soon,ends[__builtin_ctzll(a)]);
  for(M a=((M(1)<<k)-1)^placed;a;a&=a-1)soon=min(soon,level+lengths[__builtin_ctzll(a)]);
  M need=active|(must[axis][soon]&~retired);
  const vector<M>*opts=&patterns;
  for(M a=need;a;a&=a-1){
    auto&z=indexed[axis][__builtin_ctzll(a)];if(z.size()<opts->size())opts=&z;
  }
  M allowed=canStart[axis][level]&~placed;
  if((need&~active)&~allowed)return false;
  M add=0;
  if(drop&&!(drop&(drop-1))){
     auto& list=split[axis][__builtin_ctzll(drop)];
     if(list.size()<opts->size()){opts=&list;add=active;}
  }
  for(M raw:*opts){
    if(raw&placed&add)continue;
    M pat=raw|add;
    if(pat&~(active|allowed))continue;
    if((pat&need)!=need)continue;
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
    if(!fits||(must[axis][next]&~(pat|retired)))continue;
    M block=pat|retired;
    if((ban[axis][next-1]&~block)&((M(1)<<k)-1))continue;
    for(M a=pat;a;a&=a-1)if(required[axis][n-ends[__builtin_ctzll(a)]]&block){fits=false;break;}
    if(!fits)continue;
    if(!axis)chosen.push_back(pat);
    if(sweep(next,retired|gone,pat^gone,ends,axis,gone))return true;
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
  before();int ends[64]={};return sweep(0,0,0,ends,false);
 }
 // For the p-free shapes, cache the ways to meet modular balance on
 // both axes. Each item is a submask contributing its p-free width.
 unordered_map<M,vector<M>> options[64];
 vector<M>& choices(int gi,M set){
    auto&tab=options[gi];auto [it,fresh]=tab.emplace(set,vector<M>{});
    auto &a=it->second;
    if(!fresh)return a;
    int p=G[gi].p;
    if(testcycle(gi,set)){a.push_back(set);a.push_back(0);}
    for(M c=(set-1)&set;c;c=(c-1)&set){
       if(c<(set^c))break;
       int m=bitcount(c),l=bitcount(set)-m;
       if(m%p||l%p||min(m,l)<3)continue;
       if(testcycle(gi,c)&&testcycle(gi,set^c)){
         a.push_back(c);a.push_back(c^set);
       }
    }
    return a;
 }
 bool orient(M a,M r,M l){
  if(++nodes>cap)return true;
  if(nodes%100000000==0)cerr<<part<<" "<<which<<" "<<nodes<<" "<<sets<<" "<<lines<<" "<<states<<" "<<pc<<endl;
  M forceR=0,forceL=0;int best=1000;M idx=a;
  int quality=10000000;int by=-1;
  for(int i=0;i<int(G.size());i++){
   auto &g=G[i];if(g.j*2==g.e)continue;
   M rem=(g.a|g.b)&a,sel=(g.a&r)|(g.b&l),rev=(g.b&r)|(g.a&l);
   int left=bitcount(rem),need=(g.res[0]+k*g.p-bitcount(sel))%g.p;
   if(left<need)return false;
   if(!left){
    if(g.j==0 && (!testcycle(i,sel)||!testcycle(i,rev)))return false;
   }else if(left==need||(!need&&left<g.p)){
    M f=rem&(left==need?g.a:g.b);forceR|=f;forceL|=rem^f;
   }else{
    int cost=left-(g.j==0?10:0)-g.p;
    if(cost<best)best=cost,idx=rem;
    M u=rem|sel|rev;int sz=bitcount(u);
    if(g.j==0&&sz<=15&&left>=3&&options[i].size()<25000){
       auto &z=choices(i,u);
       if(z.empty())return false;
       int val=z.size()*100/left;
       if(val<quality && z.size()<min(1200,1<<(left-1)))quality=val,by=i;
    }
   }
  }
  if(!a)return check(r,l);
  if(forceR&forceL)return false;
  if(forceR||forceL)return orient(a^(forceR|forceL),r|forceR,l|forceL);
  if(by>=0){
    auto &g=G[by];
    M rem=(g.a|g.b)&a,sel=(g.a&r)|(g.b&l),rev=(g.b&r)|(g.a&l);
    auto &z=choices(by,rem|sel|rev);
    for(M sub:z){
      if((sel&~sub)||(rev&sub))continue;
      M f=(g.b^sub)&rem;
      if(orient(a^rem,r|f,l|(rem^f)))return true;
    }
    return false;
  }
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
   if(g.j==0)low=max(low,(g.p==2&&g.e?4:g.p)-u);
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
