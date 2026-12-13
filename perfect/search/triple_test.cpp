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
// Either 3 signed differences or 3 signed reciprocals sum to zero.
// Their smallest integral triple up to permutation and sign is
// (a,b,-a-b). In lowest terms a,b,a+b are pairwise coprime.
constexpr int D=4;
struct Triple { int i,j,h; bool reciprocal; };
Triple tests[64];int nt;
vector<pair<L,L>> stars;
vector<pair<int,int>> primes;
int maxPrime=61;
int tablePrime=0;
vector<uint8_t> allowed[64][D+1];
int qr[64][D+1];
void build(I a,I b,int i){
 if(i==primes.size()){
   if(a>=b||a+b>k*a)return;
   I c=a+b;
   for(auto [p,e]:primes)for(int j=0;j<e&&c%p==0;j++)c/=p;
   if(c==1)stars.emplace_back(L(a),L(b));
   return;
 }
 auto [p,e]=primes[i];
 build(a,b,i+1);
 for(L q=p;e--;q*=p){
    build(a*q,b,i+1);
    build(a,b*q,i+1);
 }
}
void prepare(){
 static int done=0;if(done){assert(done==k);return;}done=k;
 // Bound sizes a,b by (a+b)/a <= k and a*b*(a+b) <= 23!
 // at a leaf. Generate assignments of prime powers before testing
 // a+b. The recursion uses 128 bit integers for partial products.
 for(int p=2;p<k;p++){
    int d=2;while(p%d)d++;
    int e=0;if(d==p){
      for(int z=k-1;z;z/=p)e+=z/p;
      primes.emplace_back(p,e);
    }
 }
 build(1,1,0);
 assert(!stars.empty());
}
L reduce(L x,L q){x%=q;return x<0?x+q:x;}
L invert(L x,L q){
  x=reduce(x,q);L a=q,b=x,u=0,v=1;
  while(b){
    L t=a/b;a-=t*b;swap(a,b);u-=t*v;swap(u,v);
  }
  assert(a==1);
  return reduce(u,q);
}
void tables(){
 if(qr[P][D])return;
 int q=1;
 for(int i=1;i<=D;i++){
   q*=P;qr[P][i]=q;allowed[P][i].resize(q,0);
   for(auto [a,b]:stars){
     L w[3]={a,b,-(a+b)};
     for(int r=0;r<3;r++)for(int s=0;s<3;s++)if(r!=s)
       allowed[P][i][reduce(w[r]*invert(w[s],q),q)]=1;
   }
 }
}
void triples(){
 nt=0;
 for(int i=0;i<n;i++){
   if(i!=s&&i!=t&&countb(adj[i])==3){
     int a=first(adj[i]),b=first(adj[i]^bit(a));
     tests[nt++]={i,a,b,true};
   }
   EACH(j,adj[i])if(j>i)EACH(h,(adj[i]&adj[j]))if(h>j){
     int m=bit(i)|bit(j)|bit(h);
     if((m&bit(s))&&(m&bit(t)))continue;
     tests[nt++]={i,j,h,false};
   }
 }
 assert(nt>0&&nt<64);
}
bool matches(L x[],int d){
 int q=qr[P][d];
 for(int f=0;f<nt;f++){
   auto [i,j,h,r]=tests[f];
   L a=x[i]-x[j],b=r?x[i]-x[h]:x[j]-x[h];
   // Inversion of the ratio just reverses the order of the pair.
   if(!allowed[P][d][reduce(a*invert(b,q),q)])return false;
 }
 return true;
}
bool attempt(){
 ++nLifts;
 tables();
 L x[N];for(int i=0;i<n;i++)x[i]=color[i];
 if(!matches(x,1))return false;
 // Work directly in coordinates of the unit square. Compute the
 // residual anew after each lift, with no factorial grid or inverse cache.
 int J[N][2*N];
 if(!inverseJacobian(J)){++nSings;return true;}
 for(int d=2;d<=D;d++){
    int q=qr[P][d-1],u=q*P;
    int rhs[N]={};
    for(int i=0;i<n;i++)if(i!=s&&i!=t){
       L z=0;EACH(j,adj[i])z+=invert(x[i]-x[j],u);
       assert(z%q==0);
       rhs[i]=mod(-int(z/q));
    }
    for(int i=0;i<n;i++){
       int z=0;for(int j=0;j<n;j++)z+=J[i][j+n]*rhs[j];
       x[i]+=L(q)*mod(z);
    }
    if(!matches(x,d))return false;
 }
 return true;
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
 plan(mask);
 for(int r=2;r<n;r++){
   auto& z=plans[mask];
   int v=z.next,u=z.by;
   assert(z.stamp==nGraphs&&!(mask&bit(v))&&(u<0||((mask&bit(u))&&(adj[u]&~mask)==bit(v))));
   mask|=bit(v);ord[r]=v;fixBy[r]=u;checkAt[r]=0;
   EACH(j,(adj[v]|bit(v))&mask)if(!(adj[j]&~mask)&&j!=u)checkAt[r]|=bit(j);
 }
}
int main(int argc,char **argv){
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
  k=m/2-1;assert(23<=k && k<=24);
  F=1;for(int i=2;i<=k;i++)if(i!=k-1)F*=i;prepare();
  full=(1<<n)-1; nGraphs++;
  for(s=0;s<n;s++)for(t=s+1;t<n;t++)if(adj[s]&bit(t)){
   nRoots++;
   color[s]=0;color[t]=1;makeOrder();triples();
   bool open=true;
   for(int prime:{7,11,13,17,19,23,29,31,37,41,43,47,53,59,61}){
    if(prime<start||prime<=k||F%prime==0)continue;
    P=prime; assert(F%k==0);
    static int done=0;
    if(done!=P){
       inv[1]=1;
       for(int a=2;a<P;a++)inv[a]=P-(P/a)*inv[P%a]%P;
       done=P;
    }
    ++nTries;
    if(!visit(2,bit(s)|bit(t))){open=false;break;}
   }
   if(open){nUnknown++;cout<<"UNRESOLVED "<<dataLine<<" "<<s<<" "<<t<<endl;}
  }
 }
 cerr<<"graphs "<<nGraphs<<" roots "<<nRoots<<" primes "<<nTries<<" lifts "<<nLifts<<" singular "<<nSings<<" unresolved "<<nUnknown<<" triples "<<stars.size()<<"\n";
}
