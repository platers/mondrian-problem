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
#include <gmpxx.h>
using Z=mpz_class;
bool attempt();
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
 __uint128_t vs=(__uint128_t(1)<<P)-1;
 EACH(j,adj[i]&mask)vs&=~(__uint128_t(1)<<color[j]);
 if(u>=0){
  int z=sumKnown(u,mask);
  assert(z>=0 && z<P); if(!z)return false;
  // 1/(u-i) = -z, so i = u+1/z
  vs &= __uint128_t(1)<<((color[u]+wt(u,i)*inv[z])%P);
 }
 int nm=mask|bit(i);
 while(vs){
  color[i]=(uint64_t)vs?__builtin_ctzll((uint64_t)vs):64+__builtin_ctzll((uint64_t)(vs>>64));vs&=vs-1;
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
// On each modular solution lift the interior potentials on a k! grid.
// A singular solution causes the entire graph to be retried at a new prime.
using V=vector<Z>;
struct Edge{int i,j,w;};
vector<Edge>E;
Z grid;
bool singular,kept;
int idx[N],inner[N],rnk,rankm[N][2*N];
long long cases,lifts,retries,answers,unfinished,modsol;
int rem(const Z&v){return mpz_fdiv_ui(v.get_mpz_t(),P);}
bool attempt(){
  ++modsol;
  V v(n);
  for(int i=0;i<n;i++)v[i]=color[i]*rem(grid)%P;
  v[t]=grid;
  for(int i=0;i<rnk;i++)for(int j=0;j<2*rnk;j++)rankm[i][j]=int(j==i+rnk);
  for(auto e:E){
    int z=rem(v[e.i]-v[e.j]);
    assert(z);
    int f=e.w*inv[z]*inv[z]%P;
    int i=idx[e.i],j=idx[e.j];
    if(i>=0)rankm[i][i]+=f;
    if(j>=0)rankm[j][j]+=f;
    if(i>=0&&j>=0){rankm[i][j]-=f;rankm[j][i]-=f;}
  }
  for(int i=0;i<rnk;i++){
     int j=i;
     while(j<rnk&&!mod(rankm[j][i]))j++;
     if(j==rnk){singular=true;return true;}
     if(j!=i)swap(rankm[j],rankm[i]);
     int z=inv[mod(rankm[i][i])];
     for(int u=i;u<2*rnk;u++)rankm[i][u]=mod(z*rankm[i][u]);
     for(j=0;j<rnk;j++)if(j!=i){
        int h=mod(rankm[j][i]);
        for(int u=i;u<2*rnk;u++)rankm[j][u]=mod(rankm[j][u]-h*rankm[i][u]);
     }
  }
  ++lifts;
  Z q=P;
  V rhs(n);
  int val[N];
  while(q<=grid){
     Z w=q*P;
     fill(rhs.begin(),rhs.end(),0);
     for(auto e:E){
        Z d=v[e.i]-v[e.j],iv;
        int ok=mpz_invert(iv.get_mpz_t(),d.get_mpz_t(),w.get_mpz_t());
        assert(ok);
        rhs[e.i]+=iv*e.w;rhs[e.j]-=iv*e.w;
     }
     for(int j=0;j<rnk;j++){
       auto &h=rhs[inner[j]];
       assert(h%q==0);
       val[j]=rem(h/q);
     }
     for(int j=0;j<rnk;j++){
        int c=0;
        for(int l=0;l<rnk;l++)c+=val[l]*rankm[j][rnk+l];
        v[inner[j]]+=q*mod(c);
     }
     q=w;
  }
  // Now every genuine coordinate has its unique representative.
  if(*max_element(v.begin(),v.end())>grid)return false;
  V lengths;
  fill(rhs.begin(),rhs.end(),0);
  Z area=grid*grid/k;
  for(auto e:E){
     Z d=v[e.i]-v[e.j],w=e.w*area;
     if(d==0||w%d!=0)return false;
     Z other=w/d;
     if(abs(other)>grid)return false;
     if(e.w==1){
       if(find(lengths.begin(),lengths.end(),abs(d))!=lengths.end())return false;
       lengths.push_back(abs(d));
     }
     rhs[e.i]+=other;rhs[e.j]-=other;
  }
  for(int i=0;i<n;i++)if(i!=s&&i!=t&&rhs[i]!=0)return false;
  kept=true;
  return true;
}
int main(){
 costof[0]=1;for(int i=1;i<16;i++)costof[i]=costof[i-1]*(i<=10?23:1);
 ios::sync_with_stdio(false);cin.tie(nullptr);
 while(getline(cin,dataLine)){
  istringstream f(dataLine);
  string line;f>>n>>line>>s>>t>>a>>b>>B>>k;
  assert(f&&n>=4&&n<N&&k>=41&&k<=42);
  grid=1;for(int i=2;i<=k;i++)grid*=i;
  int i=0;
  fill(adj,adj+n,0);
  for(char c:line){
   if(c==','){i++;continue;}
   assert(c>='a'&&c<'a'+n);
   adj[i]|=bit(c-'a');
  }
  assert(i==n-1);assert(adj[s]&bit(t));assert(adj[a]&bit(b));
  E.clear();rnk=0;
  for(i=0;i<n;i++){
     idx[i]=-1;if(i!=s&&i!=t){idx[i]=rnk;inner[rnk++]=i;}
     for(int j=i+1;j<n;j++)if((adj[i]&bit(j))&&!(i==s&&j==t))
        E.push_back({i,j,wt(i,j)});
  }
  assert(int(E.size())==k-B+1);
  full=(1<<n)-1;nGraphs++;
  color[s]=0;color[t]=1;makeOrder();
  bool done=false;kept=false;
  for(int prime:{43,47,53,59,61,67,71,73,79,83,89,97,101,103,107,109,113,127}){
     P=prime;assert(P>k);inv[1]=1;
     for(int j=2;j<P;j++)inv[j]=P-(P/j)*inv[P%j]%P;
     singular=false;
     visit(2,bit(s)|bit(t));
     if(kept||!singular){done=true;break;}
     retries++;
  }
  if(!done){unfinished++;cout<<"unresolved "<<dataLine<<endl;}
  else if(kept){answers++;cout<<"hit "<<dataLine<<endl;}
  cases++;
 }
 assert(cin.eof());
 cerr<<"cases "<<cases<<" modular "<<modsol<<" lifts "<<lifts<<" retries "<<retries<<" hits "<<answers<<" unresolved "<<unfinished<<endl;
}
