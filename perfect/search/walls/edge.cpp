// Input: simple polyhedral graphs in plantri -a format, one per line.
// An edge st represents the boundary. Other edges represent the tiles.
// Search for distinct differences satisfying reciprocal balance, exactly.
#include <algorithm>
#include <cassert>
#include <cmath>
#include <cstdint>
#include <cstdlib>
#include <iostream>
#include <string>
#include <sstream>
#include <vector>
#include <numeric>
#include <limits>
using namespace std;
using I = __int128_t;
using L = int64_t;
constexpr int N=16;
int n,k,s,t,P,adj[N],d[N],color[N],inv[128],ord[N],fixBy[N],checkAt[N];
long long nGraphs,nRoots,nTries,nSings,nRejected,nSolved,nUnknown,nLifts;
I F; // factorial
using U=uint64_t;
int K=27;
string dataLine;
int bit(int j){ return 1<<j; }
int first(int m){return __builtin_ctz(m);}
int countb(int m){return __builtin_popcount(m);}
#define EACH(j,m) for(int j##mask=(m),j; j##mask && ((j=first(j##mask)),true); j##mask&=j##mask-1)
int mod(int a){a%=P;return a<0?a+P:a;}
int recip(int a){return inv[mod(a)];}
// Solve the linearized equations at a solution mod P. Return false if
// the matrix is singular. Never discard a graph for a singular solution.
bool inverseJacobian(int J[][2*N]){
 for(int i=0;i<n;i++){
  for(int j=0;j<2*n;j++) J[i][j]=0;
  J[i][n+i]=1;
  if(i==s || i==t){J[i][i]=1;continue;}
  EACH(j,adj[i]){
   int c=recip(color[i]-color[j]);assert(c);
   J[i][j]=mod(c*c);J[i][i]=mod(J[i][i]-c*c);
  }
 }
 for(int i=0;i<n;i++){
  int z=i;
  while(z<n && !J[z][i])z++;
  if(z==n)return false;
  swap(J[z],J[i]);
  int a=inv[J[i][i]];
  for(int j=0;j<2*n;j++)J[i][j]=mod(J[i][j]*a);
  for(int r=0;r<n;r++)if(r!=i){
   int c=J[r][i];
   if(c)for(int j=0;j<2*n;j++)J[r][j]=mod(J[r][j]-c*J[i][j]);
  }
 }
 return true;
}
// For a fixed tile count precompute all divisors v of F*(F/k)
// with F/k <= v <= F without ever materializing the product.
// One table per lifting prime. Equal residues up to sign are adjacent.
vector<I> lengths;
vector<pair<int,int>> powers;
vector<L> residue[64];
int count_grid;
L power7(int p){L u=1;for(int i=0;i<7;i++)u*=p;return u;}
void lengths_rec(I v,int i){
 if(i==powers.size()){
   if(v>=F/k)lengths.push_back(v);
   return;
 }
 auto [p,e]=powers[i];
 for(int j=0;j<=e && v<=F;j++,v*=p)lengths_rec(v,i+1);
}
void prepare(){
 if(count_grid){assert(k==count_grid);return;}
 count_grid=k;
 I u=F,v=F/k;
 for(int p=2;p<=k;p++){
   int e=0;
   while(u%p==0){u/=p;e++;}
   while(v%p==0){v/=p;e++;}
   if(e)powers.emplace_back(p,e);
 }
 assert(u==1&&v==1);
 lengths_rec(1,0);
 assert(!lengths.empty());
}
struct Table {
 static constexpr int B=1<<21;
 vector<int> start;
 vector<L> sorted;
 int key(L r){return int((U(r)*U(0x9e3779b97f4a7c15ULL))>>43);}
 void setup(L q){
    start.resize(B+1,0);
    sorted.resize(lengths.size());
    vector<int> off(B);
    for(I v:lengths){
       L r=v%q;
       start[key(min(r,q-r))+1]++;
    }
    for(int i=0;i<B;i++){
       off[i]=start[i];
       start[i+1]+=start[i];
    }
    for(I v:lengths){
       L r=v%q;r=min(r,q-r);
       sorted[off[key(r)]++]=r;
    }
 }
 int count(L r){
    int z=key(r),a=0;
    for(int i=start[z];i<start[z+1];i++)a+=sorted[i]==r;
    return a;
 }
};
Table table[64];
bool possible(L x[],L q){
 auto &u=table[P];if(u.start.empty())u.setup(q);
 L forced[35];int z=0;
 L norm=F%q;
 for(int i=0;i<n;i++)EACH(j,adj[i])if(i<j&&!(i==s&&j==t)){
    L a=I(x[i]-x[j])*norm%q;if(a<0)a+=q;a=min(a,q-a);
    int c=u.count(a);if(!c)return false;
    if(c==1){
       for(int h=0;h<z;h++)if(forced[h]==a)return false;
       forced[z++]=a;
    }
 }
 return true;
}
// Normalize the marked edge before lifting, regardless of which
// edge was pinned in the residue search. All differences are units.
template<int prime> bool lift(const int *C){
 int p=prime?prime:P;
 ++nLifts;
 int J[N][2*N]={};
 int diff=C[t]-C[s];int a=inv[(diff+p)%p];assert(a);
 for(int i=0;i<n;i++)color[i]=(C[i]+p-C[s])*a%p;
 if(!inverseJacobian(J)){++nSings;return true;}
 L x[N]; for(int i=0;i<n;i++)x[i]=color[i];
 // Keep one orientation of each ordinary edge. Its inverse is stored
 // as a signed representative, with both endpoints in [0,q).
 struct E { int i,j,base,digit; L w; } edge[32];
 int nedge=0;
 for(int i=0;i<n;i++)EACH(j,adj[i])if(i<j && !(i==s&&j==t)){
    int w=inv[(color[i]+p-color[j])%p];assert(w);
    edge[nedge++]={i,j,w,0,w};
 }
 L q=p;
 U invp=p;
 for(int j=0;j<6;j++)invp*=2-U(p)*invp;
 U iq=invp;
 for(int round=1;round<7;round++){
    L total[N]={};int rhs[N]={},dx[N]={};
    for(int z=0;z<nedge;z++){
      auto& e=edge[z];
      // Exact quotient (difference * cached inverse - 1) / q.
      // q is odd and the signed quotient is strictly within int64.
      L digit=L((U(x[e.i]-x[e.j])*U(e.w)-1)*iq);
#ifdef CHECK
      assert(I(digit)*q==I(x[e.i]-x[e.j])*e.w-1);
#endif
      e.digit=(p-int(digit%p))*e.base%p;
      L v=e.w+q*e.digit;total[e.i]+=v;total[e.j]-=v;
    }
    for(int i=0;i<n;i++)if(i!=s&&i!=t){
       L div=L(U(total[i])*iq);
       assert(div*q==total[i]);
       rhs[i]=int((p-div%p)%p);
    }
    for(int i=0;i<n;i++)if(i!=s&&i!=t){
       int u=0;for(int j=0;j<n;j++)u+=J[i][j+n]*rhs[j];
       dx[i]=u%p;x[i]+=q*dx[i];
    }
    for(int z=0;z<nedge;z++){
       auto& e=edge[z];
       int inc=(e.digit+(p+dx[e.j]-dx[e.i])*e.base*e.base)%p;
       e.w+=q*inc;
    }
    q*=p;iq*=invp;
#ifdef CHECK
    for(int z=0;z<nedge;z++){
       auto& e=edge[z];assert((I(x[e.i]-x[e.j])*e.w-1)%q==0);
    }
    for(int i=0;i<n;i++)if(i!=s&&i!=t){
       L v=0;for(int z=0;z<nedge;z++){auto&e=edge[z];v+=((i==e.i)-(i==e.j))*e.w;}assert(v%q==0);
    }
#endif
 }
 return possible(x,q);
}
// The first two assigned vertices set the origin and unit. They need
// only be adjacent. The distinguished edge carries weight -k.
int X[N];
struct Step{int i,u,neighbors,next,known,check;};
Step step[16];
int lastFree;
inline bool special(int i,int j){return (i==s&&j==t)||(i==t&&j==s);}
template<int prime> inline int known(int i,int mask){
 int p=prime?prime:P;
 int z=0;
 EACH(j,adj[i]&mask){
    int h=inv[(X[i]+p-X[j])%p];
    z+=special(i,j)?(p-k)*h:h;
 }
 return z%p;
}
// One lane per choice of the last free residue at 29.
#if defined(__aarch64__)
#include <arm_neon.h>
struct V { uint8x16_t a,b; };
inline V vc(int x){auto t=vdupq_n_u8(x);return {t,t};}
inline V add(V x,V y){return {vaddq_u8(x.a,y.a),vaddq_u8(x.b,y.b)};}
inline V sub(V x,V y){return {vsubq_u8(x.a,y.a),vsubq_u8(x.b,y.b)};}
inline V eq(V x,V y){return {vceqq_u8(x.a,y.a),vceqq_u8(x.b,y.b)};}
inline V keep(V x,V y){return {vandq_u8(x.a,y.a),vandq_u8(x.b,y.b)};}
inline V removeMask(V x,V y){return {vbicq_u8(x.a,y.a),vbicq_u8(x.b,y.b)};}
inline V vmin(V x,V y){return {vminq_u8(x.a,y.a),vminq_u8(x.b,y.b)};}
inline V bytes(unsigned char*p){return {vld1q_u8(p),vld1q_u8(p+16)};}
inline V lookup(V x,V a){uint8x16x2_t z={a.a,a.b};return {vqtbl2q_u8(z,x.a),vqtbl2q_u8(z,x.b)};}
inline bool emptyMask(V x){return vmaxvq_u8(vorrq_u8(x.a,x.b))==0;}
#else
#include <immintrin.h>
using V=__m256i;
inline V vc(int x){return _mm256_set1_epi8(x);}
inline V add(V x,V y){return _mm256_add_epi8(x,y);}
inline V sub(V x,V y){return _mm256_sub_epi8(x,y);}
inline V eq(V x,V y){return _mm256_cmpeq_epi8(x,y);}
inline V keep(V x,V y){return _mm256_and_si256(x,y);}
inline V removeMask(V x,V y){return _mm256_andnot_si256(y,x);}
inline V vmin(V x,V y){return _mm256_min_epu8(x,y);}
inline V bytes(unsigned char*p){return _mm256_loadu_si256((V*)p);}
inline V lookup(V x,V a){
  V lo=_mm256_permute2x128_si256(a,a,0),hi=_mm256_permute2x128_si256(a,a,17);
  return _mm256_blendv_epi8(_mm256_shuffle_epi8(lo,x),_mm256_shuffle_epi8(hi,x),_mm256_cmpgt_epi8(x,vc(15)));
}
inline bool emptyMask(V x){return !_mm256_movemask_epi8(x);}
#endif
V table29[2],choices29,valid29;
inline V plus29(V a,V b){V c=add(a,b);return vmin(c,sub(c,vc(29)));}
inline V minus29(V a,V b){V c=sub(a,b);return vmin(c,add(c,vc(29)));}
void init29(){
 unsigned char a[32]={},b[32]={},c[32]={},d[32]={};
 for(int i=0;i<29;i++){
    c[i]=i;d[i]=255;
    for(int j=1;j<29;j++)if(i*j%29==1)a[i]=j;
    b[i]=(29-K)*a[i]%29;
 }
 table29[0]=bytes(a);table29[1]=bytes(b);choices29=bytes(c);valid29=bytes(d);
}
int edgeTag[N];
inline V sumByte(int i,int known,const V* Y){
 V val=vc(0);
 EACH(j,adj[i]&known){
   V delta=minus29(Y[i],Y[j]);
   val=plus29(val,lookup(delta,table29[edgeTag[i]==j]));
 }
 return val;
}
bool finish(int r){
 V Y[N],ok=valid29;
 for(int i=0;i<r;i++)Y[ord[i]]=vc(X[ord[i]]);
 for(int i=r;i<n;i++){
   auto &z=step[i];int v=z.i,u=z.u;
   V a;
   if(i==r)a=choices29;
   else {
      assert(u>=0);
      V h=sumByte(u,z.known,Y);
      ok=removeMask(ok,eq(h,vc(0)));
      a=plus29(Y[u],lookup(h,table29[edgeTag[u]==v]));
   }
   Y[v]=a;
   EACH(j,z.neighbors)ok=removeMask(ok,eq(a,Y[j]));
   EACH(j,z.check)ok=keep(ok,eq(sumByte(j,z.next,Y),vc(0)));
   if(emptyMask(ok))return false;
 }
 for(int a=0;a<29;a++)if(((unsigned char*)&ok)[a]){
   for(int j=r;j<n;j++)X[ord[j]]=((unsigned char*)&Y[ord[j]])[a];
   for(int j=0;j<n;j++)assert(!known<29>(j,(1<<n)-1));
   if(lift<29>(X))return true;
 }
 return false;
}

template<int prime> bool go(int r){
 if constexpr(prime==29)if(r==lastFree)return finish(r);
 int p=prime?prime:P;
 if(r==n)return lift<prime>(X);
 const auto& z=step[r];int v=z.i,u=z.u;
 if(u>=0){
    int a=known<prime>(u,z.known);
    if(!a)return false;
    int val=(X[u]+inv[a]*(special(u,v)?p-k:1))%p;
    EACH(j,z.neighbors)if(val==X[j])return false;
    X[v]=val;
    EACH(j,z.check)if(known<prime>(j,z.next))return false;
    return go<prime>(r+1);
 }
 U vs=(U(1)<<p)-1;
 EACH(j,z.neighbors)vs&=~(U(1)<<X[j]);
 while(vs){
    X[v]=__builtin_ctzll(vs);vs&=vs-1;
    bool ok=true;
    EACH(j,z.check)if(known<prime>(j,z.next)){ok=false;break;}
    if(ok&&go<prime>(r+1))return true;
 }
 return false;
}
int full;
struct Plan { long long cost,stamp;int next,by; };
Plan plans[1<<N];
long long costof[16];
int maxFree;
long long stamp;
constexpr L INF=1LL<<61;
long long plan(int mask){
 if(mask==full)return 0;
 Plan&z=plans[mask];
 if(z.stamp==stamp)return z.cost;
 z.stamp=stamp;
 int cnt=0,by=-1,nxt=-1,nclose=0;
 int near=0,ce[16]={};
 EACH(j,mask){
    int a=adj[j]&~mask;
    if(a){
       cnt++;near|=a;
       if(!(a&(a-1))){
          int i=first(a);
          if(++ce[i]>nclose)by=j,nxt=i,nclose=ce[i];
       }
    }
 }
 if(nxt>=0){
    z.next=nxt;z.by=by;
    z.cost=costof[max(0,cnt-2)]+plan(mask|bit(nxt));
 }else{
    z.cost=INF;z.by=-1;
    if(cnt>maxFree+1)return INF;
    EACH(i,near){
       long long a=costof[max(0,cnt-2)+1]+plan(mask|bit(i));
       if(a<z.cost){z.cost=a;z.next=i;}
    }
 }
 return z.cost;
}
void makeOrder(int a,int b){
 ord[0]=a;ord[1]=b;
 int mask=bit(a)|bit(b);
 plan(mask);lastFree=-1;
 for(int r=2;r<n;r++){
   auto& z=plans[mask];
   int v=z.next,u=z.by;
   assert(z.stamp==stamp&&!(mask&bit(v))&&(u<0||((mask&bit(u))&&(adj[u]&~mask)==bit(v))));
   int old=mask;mask|=bit(v);ord[r]=v;fixBy[r]=u;checkAt[r]=0;
   EACH(j,(adj[v]|bit(v))&mask)if(!(adj[j]&~mask)&&j!=u)checkAt[r]|=bit(j);

   if(u<0)lastFree=r;step[r]={v,u,adj[v]&old,mask,old,checkAt[r]};
 }
}
// Prior to the first equation incident to a marked edge, the prefix
// calculation is shared. At that equation fork every newly relevant
// choice. The first prime can also run unshared for cross-checking.
struct Mark { int i,j; };
Mark todo[N][32];int num[N];
bool retry[N][N];int stopLevel;
void group(){
 int end[N];
 fill(num,num+N,0);
 for(int r=2;r<n;r++){
    auto &z=step[r];
    if(z.u>=0)end[z.u]=r;
    EACH(i,z.check)end[i]=r;
 }
 stopLevel=2;
 for(int i=0;i<n;i++)EACH(j,adj[i])if(i<j){
    int r=min({end[i],end[j],lastFree});
    assert(2<=r&&r<n);
    todo[r][num[r]++]={i,j};retry[i][j]=false;
    stopLevel=max(stopLevel,r);
 }
}
void forkAt(int r){
 for(int q=0;q<num[r];q++){
    s=todo[r][q].i;t=todo[r][q].j;
    if(retry[s][t])continue;
    edgeTag[s]=t;edgeTag[t]=s;
    if(go<29>(r))retry[s][t]=true;
    edgeTag[s]=edgeTag[t]=-1;
 }
 if(r==stopLevel)return;
 s=-1;t=-1;
 auto &z=step[r];int v=z.i,u=z.u;
 if(u>=0){
    int a=known<29>(u,z.known);
    if(!a)return;
    X[v]=(X[u]+inv[a])%29;
    EACH(j,z.neighbors)if(X[v]==X[j])return;
    EACH(j,z.check)if(known<29>(j,z.next))return;
    forkAt(r+1);
 }else{
    int vs=(1<<29)-1;
    EACH(j,z.neighbors)vs&=~bit(X[j]);
    while(vs){
      X[v]=first(vs);vs&=vs-1;
      bool ok=true;
      EACH(j,z.check)if(known<29>(j,z.next)){ok=false;break;}
      if(ok)forkAt(r+1);
    }
 }
}
void invTable(int p){
    P=p;inv[1]=1;
    for(int a=2;a<P;a++)inv[a]=P-(P/a)*inv[P%a]%P;
}

int main(int argc,char **argv){
 ios::sync_with_stdio(false);cin.tie(nullptr);
 costof[0]=1;for(int i=1;i<16;i++)costof[i]=costof[i-1]*(i<=10?18:1);
 int start=argc>1?atoi(argv[1]):0; if(argc>2)K=atoi(argv[2]);
 init29();fill(edgeTag,edgeTag+N,-1);
 while(getline(cin,dataLine)){
  istringstream f(dataLine);
  string line; f>>n>>line; assert(n>=4&&n<N);
  int i=0,m=0;
  fill(adj,adj+n,0);
  for(char c:line){
   if(c==','){i++;continue;}
   assert(c>='a'&&c<'a'+n);
   adj[i]|=bit(c-'a');m++;
  }
  assert(i==n-1&&m%2==0);
  k=m/2-1;assert(k==K&&k>=24&&k<=29);
  F=1;for(int i=2;i<=k;i++)F*=i;prepare();
  full=(1<<n)-1; nGraphs++;
  int left=0,right=1;
  long long best=INT64_MAX;
  for(maxFree=2;best>=INF;maxFree++){
  assert(maxFree<10);++stamp;
  for(int a=0;a<n;a++)EACH(b,adj[a])if(a<b){
      auto z=plan(bit(a)|bit(b));
      if(z<best)best=z,left=a,right=b;
  }
  }
  makeOrder(left,right);
  if(start<=29 && K<29){
    X[ord[0]]=0;X[ord[1]]=1;
    group();invTable(29);forkAt(2);
  }
  for(s=0;s<n;s++)for(t=s+1;t<n;t++)if(adj[s]&bit(t)){
   nRoots++;edgeTag[s]=t;edgeTag[t]=s;

   X[ord[0]]=0;X[ord[1]]=1;
   bool open=true;
   for(int prime:{7,11,13,17,19,23,29,31,37,41,43,47,53,59,61}){
    if(prime<start||F%prime==0)continue;
    ++nTries;
    if(prime==29){
       if(!retry[s][t]){open=false;break;}
       continue;
    }
    invTable(prime);
    if(!(go<0>(2))){open=false;break;}
   }
   edgeTag[s]=edgeTag[t]=-1;
   if(open){nUnknown++;cout<<"UNRESOLVED "<<dataLine<<" "<<s<<" "<<t<<endl;}
  }
 }
 cerr<<"graphs "<<nGraphs<<" roots "<<nRoots<<" primes "<<nTries<<" lifts "<<nLifts<<" singular "<<nSings<<" unresolved "<<nUnknown<<" lengths "<<lengths.size()<<"\n";
}
