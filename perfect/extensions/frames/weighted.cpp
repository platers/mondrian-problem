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
int a,b,B;
int wt(int i,int j){return ((i==a&&j==b)||(i==b&&j==a))?B:1;}
bool attempt(){return true;}
int sumKnown(int i,int mask){
 // The omitted boundary edge has coefficient -k.
 int val=i==s?k:i==t?-k:0;
 EACH(j,mask&adj[i]){
  if((i==s&&j==t)||(i==t&&j==s))continue;
  int a=color[i]-color[j];
  if(a<0)a+=P;
  val+=wt(i,j)*inv[a];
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
  vs &= 1ULL<<((color[u]+wt(u,i)*inv[z])%P);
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
  int r=m/2-2;
  full=(1<<n)-1;nGraphs++;
  for(s=0;s<n;s++)for(t=s+1;t<n;t++)if(adj[s]&bit(t)){
    color[s]=0;color[t]=1;makeOrder();
    for(a=0;a<n;a++)for(b=a+1;b<n;b++)if((adj[a]&bit(b))&&!(s==a&&t==b)){
#ifdef SMALL_BLOCK
     for(B=max(24,41-r);B+r<=start&&B<27;B++){
#else
     for(B=max(27,41-r);B+r<=start;B++){
#endif
       k=B+r;nRoots++;
       bool open=true;
       for(int prime:{29,31,37,41,43,47,53,59,61}){
         if(prime<=k)continue;
         P=prime;inv[1]=1;
         for(int j=2;j<P;j++)inv[j]=P-(P/j)*inv[P%j]%P;
         if(!visit(2,bit(s)|bit(t))){open=false;break;}
       }
       if(open){
         nUnknown++;
         cout<<dataLine<<" "<<s<<" "<<t<<" "<<a<<" "<<b<<" "<<B<<" "<<k<<endl;
       }
     }
    }
  }
 }
 cerr<<"graphs "<<nGraphs<<" choices "<<nRoots<<" retained "<<nUnknown<<endl;
}
