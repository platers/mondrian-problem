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
// Find the next digit of an inverse given the previous digits.
I stepInv(I x,I v,I q){
 I r=(I)x*v-1;
 assert(r%q==0);
 int dig=mod(-int((r/q)%P)*recip(x%P));
 return v+dig*q;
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
bool possible(I x[],L q){
 auto& table=residue[P];
 if(table.empty()){
    table.reserve(lengths.size());
    for(I v:lengths){L r=v%q;table.push_back(min(r,q-r));}
    sort(table.begin(),table.end());
 }
 L forced[35];int z=0;
 for(int i=0;i<n;i++)EACH(j,adj[i])if(i<j&&!(i==s&&j==t)){
   L a=(x[i]-x[j])%q;if(a<0)a+=q;a=min(a,q-a);
   auto it=lower_bound(table.begin(),table.end(),a);
   if(it==table.end()||*it!=a)return false;
   if(it+1==table.end()||*(it+1)!=a){
      for(int h=0;h<z;h++)if(forced[h]==a)return false;
      forced[z++]=a;
   }
 }
 return true;
}
bool attempt(){
 ++nLifts;
 int J[N][2*N]={};
 if(!inverseJacobian(J)){++nSings;return true;}
 // Coordinates are intervals of length 1/F. We use integer potentials in
 // [0,F] and keep both endpoint potentials exact throughout.
 I x[N]; I w[N][N];
 for(int i=0;i<n;i++)x[i]=(F%P)*color[i]%P;
 x[t]=F;
 for(int i=0;i<n;i++)EACH(j,adj[i])w[i][j]=recip((x[i]-x[j])%P);
 int fx2=(F%P)*(F%P)%P;
 for(I q=P; ;q*=P){
  if(q==power7(P))return possible(x,L(q));
  int rhs[N]={},dx[N]={};
  for(int i=0;i<n;i++)if(i!=s && i!=t){
   I total=0;
   EACH(j,adj[i]){
    w[i][j]=stepInv(x[i]-x[j],w[i][j],q);
    total+=w[i][j];
   }
   assert(total%q==0);
   rhs[i]=mod(-int((total/q)%P)*fx2);
  }
  for(int i=0;i<n;i++){
   for(int j=0;j<n;j++)dx[i]+=J[i][j+n]*rhs[j];
   dx[i]=mod(dx[i]); I next=x[i]+q*dx[i];
   if(next>F)return false; x[i]=next;
  }
  // Correct stored inverses after the potential correction.
  for(int i=0;i<n;i++)if(i!=s && i!=t)EACH(j,adj[i]){
   int a=w[i][j]%P;
   int b=mod((w[i][j]/q)%P-(dx[i]-dx[j])*a*a);
   w[i][j]=w[i][j]%q+b*q;
  }
 }
}
int sumKnown(int i,int mask){
 // The omitted boundary edge has coefficient -k.
 int val=i==s?k:i==t?-k:0;
 EACH(j,mask&adj[i]){
  if((i==s&&j==t)||(i==t&&j==s))continue;
  int a=color[i]-color[j];
  if(a<0)a+=P;
  val+=inv[a];
 }
 return mod(val);
}
bool visit(int r,int mask){
 if(r==n)return attempt();
 int i=ord[r],u=fixBy[r];
 uint64_t vs=(1ULL<<P)-1;
 EACH(j,adj[i]&mask)vs&=~(1ULL<<color[j]);
 if(u>=0){
  int z=sumKnown(u,mask);
  assert(z>=0 && z<P); if(!z)return false;
  // 1/(u-i) = -z, so i = u+1/z
  vs &= 1ULL<<((color[u]+inv[z])%P);
 }
 int nm=mask|bit(i);
 while(vs){
  color[i]=__builtin_ctzll(vs);vs&=vs-1;
  bool ok=true;
  EACH(j,checkAt[r])if(sumKnown(j,nm)){ok=false;break;}
  if(ok && visit(r+1,nm))return true;
 }
 return false;
}
// Cost heuristic for the elimination order. The order never removes
// candidates. The same table works for all boundary edges of a graph.
// After a set S of potentials is assigned, a vertex in S that has
// exactly one unknown neighbor forces that neighbor. Otherwise we try
// all choices of the next potential. Minimize estimated residual search.
// First prime only. The ordinary search is used unchanged on retries.
int inv29[64],lt[64][64];
struct Step{int i,u,neighbors,next,known,check;};
Step step[16];
inline int sum29(int i,int mask){
 int val=i==s?26:i==t?3:0;
 const int *v=inv29+29+color[i];
 if(i==s||i==t)mask&=~(bit(s)|bit(t));
 EACH(j,adj[i]&mask)val+=v[-color[j]];
 return val%29;
}
// Solve the last free variable in parallel, one residue per byte.
// All later variables are forced. Only lanes 0..28 are used.
#include <immintrin.h>
using V=__m256i;
static inline V vc(int i){return _mm256_set1_epi8(char(i));}
static inline V plus29(V a,V b){
 V c=_mm256_add_epi8(a,b);
 return _mm256_min_epu8(c,_mm256_sub_epi8(c,vc(29)));
}
static inline V minus29(V a,V b){
 V c=_mm256_sub_epi8(a,b);
 return _mm256_min_epu8(c,_mm256_add_epi8(c,vc(29)));
}
alignas(32) unsigned char los[32],his[32],lanes[32];
void initByte(){
 for(int i=0;i<32;i++){
    los[i]=inv29[i%16];his[i]=i%16+16<29?inv29[i%16+16]:0;
    lanes[i]=i%29;
 }
}
inline V invByte(V a){
 V lo=_mm256_shuffle_epi8(_mm256_load_si256((V*)los),a);
 V hi=_mm256_shuffle_epi8(_mm256_load_si256((V*)his),a);
 return _mm256_blendv_epi8(lo,hi,_mm256_cmpgt_epi8(a,vc(15)));
}
inline V sumByte(int i,int mask,V* X){
 V val=vc(i==s?26:i==t?3:0);
 if(i==s||i==t)mask&=~(bit(s)|bit(t));
 EACH(j,adj[i]&mask)val=plus29(val,invByte(minus29(X[i],X[j])));
 return val;
}
int lastFree;
bool vectorFinish(int r){
 V X[N],valid=vc(-1);
 for(int i=0;i<r;i++)X[ord[i]]=vc(color[ord[i]]);
 for(int i=r;i<n;i++){
   const auto &z=step[i];int v=z.i,u=z.u;
   V a;
   if(i==r)a=_mm256_load_si256((V*)lanes);
   else {
     assert(u>=0);
     V h=sumByte(u,z.known,X);
     valid=_mm256_andnot_si256(_mm256_cmpeq_epi8(h,vc(0)),valid);
     a=plus29(X[u],invByte(h));
   }
   X[v]=a;
   EACH(j,z.neighbors)valid=_mm256_andnot_si256(_mm256_cmpeq_epi8(a,X[j]),valid);
   EACH(j,z.check)valid=_mm256_and_si256(_mm256_cmpeq_epi8(sumByte(j,z.next,X),vc(0)),valid);
   if(!(_mm256_movemask_epi8(valid)&((1<<29)-1)))return false;
 }
 unsigned ok=_mm256_movemask_epi8(valid)&((1<<29)-1);
 while(ok){
   int lane=first(ok);ok&=ok-1;
   for(int i=r;i<n;i++)color[ord[i]]=((unsigned char*)&X[ord[i]])[lane];
   for(int i=0;i<n;i++)assert(!sumKnown(i,(1<<n)-1));
   if(attempt())return true;
 }
 return false;
}

bool next29(int r){
 if(r==lastFree)return vectorFinish(r);
 if(r==n)return attempt();
 const auto&z=step[r];
 int v=z.i,u=z.u;
 if(u>=0){
    int sum=sum29(u,z.known);
    if(!sum)return false;
    int a=lt[color[u]][sum];
    EACH(j,z.neighbors)if(color[j]==a)return false;
    color[v]=a;
    EACH(j,z.check)if(sum29(j,z.next))return false;
    return next29(r+1);
 }
 int vs=(1<<29)-1;
 EACH(j,z.neighbors)vs&=~bit(color[j]);
 while(vs){
   color[v]=first(vs);vs&=vs-1;
   bool ok=true;
   EACH(j,z.check)if(sum29(j,z.next)){ok=false;break;}
   if(ok&&next29(r+1))return true;
 }
 return false;
}
void init29(){
 for(int i=1;i<29;i++)for(int j=1;j<29;j++)if(i*j%29==1)inv29[i]=inv29[i+29]=j;
 for(int i=0;i<29;i++)for(int j=1;j<29;j++)lt[i][j]=(i+inv29[j])%29;
}
int full;
struct Plan { long long cost,stamp;int next,by; };
Plan plans[1<<N];
long long costof[16];
long long plan(int mask){
 if(mask==full)return 0;
 Plan&z=plans[mask];
 if(z.stamp==nGraphs)return z.cost;
 z.stamp=nGraphs;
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
    z.cost=std::numeric_limits<long long>::max();z.by=-1;
    EACH(i,near){
       long long a=costof[max(0,cnt-2)+1]+plan(mask|bit(i));
       if(a<z.cost){z.cost=a;z.next=i;}
    }
 }
 return z.cost;
}
void makeOrder(){
 ord[0]=s;ord[1]=t;
 int mask=bit(s)|bit(t);
 plan(mask);lastFree=-1;
 for(int r=2;r<n;r++){
   auto& z=plans[mask];
   int v=z.next,u=z.by;
   assert(z.stamp==nGraphs&&!(mask&bit(v))&&(u<0||((mask&bit(u))&&(adj[u]&~mask)==bit(v))));
   int old=mask;mask|=bit(v);ord[r]=v;fixBy[r]=u;checkAt[r]=0;
   EACH(j,(adj[v]|bit(v))&mask)if(!(adj[j]&~mask)&&j!=u)checkAt[r]|=bit(j);
   int rootpair=bit(s)|bit(t);
   if(u<0)lastFree=r;step[r]={v,u,adj[v]&old,mask,(u==s||u==t)?(old&~rootpair):old,checkAt[r]};
 }
}
int main(int argc,char **argv){
 init29();initByte();ios::sync_with_stdio(false);cin.tie(nullptr);
 costof[0]=1;for(int i=1;i<16;i++)costof[i]=costof[i-1]*(i<=10?23:1);
 int start=argc>1?atoi(argv[1]):0;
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
  k=m/2-1;assert(k==26);
  F=1;for(int i=2;i<=k;i++)if(i!=k-1)F*=i;prepare();
  full=(1<<n)-1; nGraphs++;
  for(s=0;s<n;s++)for(t=s+1;t<n;t++)if(adj[s]&bit(t)){
   nRoots++;
   color[s]=0;color[t]=1;makeOrder();
   bool open=true;
   for(int prime:{7,11,13,17,19,23,29,31,37,41,43,47,53,59,61}){
    if(prime<start||F%prime==0)continue;
    P=prime; assert(F%k==0);
    static int done=0;
    if(done!=P){
       inv[1]=1;
       for(int a=2;a<P;a++)inv[a]=P-(P/a)*inv[P%a]%P;
       done=P;
    }
    ++nTries;
    if(!(P==29?next29(2):visit(2,bit(s)|bit(t)))){open=false;break;}
   }
   if(open){nUnknown++;cout<<"UNRESOLVED "<<dataLine<<" "<<s<<" "<<t<<endl;}
  }
 }
 cerr<<"graphs "<<nGraphs<<" roots "<<nRoots<<" primes "<<nTries<<" lifts "<<nLifts<<" singular "<<nSings<<" unresolved "<<nUnknown<<" lengths "<<lengths.size()<<"\n";
}
