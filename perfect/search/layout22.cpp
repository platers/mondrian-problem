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
  if(q>=1000000000000000000LL) {
   // Each ordinary difference is a divisor of F*(F/k). If no integer
   // in the residue class works, this branch is excluded. Inconclusive
   // branches force a restart of the entire root with another prime.
   vector<I> forced;
   for(int i=0;i<n;i++)EACH(j,adj[i])if(i<j && !(i==s && j==t)){
     I a=(x[i]-x[j])%q; if(a<0)a+=q;
     I fixed=0;
     for(int sign : {1,-1}) {
       for(I v=(sign==1?a:q-a);v<=F;v+=q){
         if(v<F/k)continue;
         I l=v,r=F; while(r){I next=l%r;l=r;r=next;}
         if((F/k)%(v/l)==0){if(!fixed) fixed=v; else if(fixed!=v)fixed=-1;}
       }

     }
     if(!fixed)return false;
     if(fixed>0){
       if(find(forced.begin(),forced.end(),fixed)!=forced.end())return false;
       forced.push_back(fixed);
     }
   }
   return true;
  }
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
// Greedily arrange for a vertex with just one unknown neighbour
// to determine the next variable, whenever possible.
void makeOrder(){
 ord[0]=s;ord[1]=t;
 int mask=bit(s)|bit(t);
 for(int r=2;r<n;r++){
  int best=-1,v=-1,u=-1;
  EACH(i,((1<<n)-1)^mask){
   int score=countb(adj[i]&mask),by=-1;
   EACH(j,adj[i]&mask){
    int m=countb(adj[j]&~mask);
    if(m==1)by=j;
    score+=m==1?100:m==2?10:m==3?3:0;
   }
   if(score>best)best=score,v=i,u=by;
  }
  mask|=bit(v);ord[r]=v;fixBy[r]=u;checkAt[r]=0;
  EACH(j,(adj[v]|bit(v))&mask)if(!(adj[j]&~mask) && j!=u)checkAt[r]|=bit(j);
 }
}
int main(int argc,char **argv){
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
  k=m/2-1;assert(k==22);
  F=1;for(int i=2;i<=k;i++)if(i!=21)F*=i;
  nGraphs++;
  for(s=0;s<n;s++)for(t=s+1;t<n;t++)if(adj[s]&bit(t)){
   nRoots++;
   color[s]=0;color[t]=1;makeOrder();
   bool open=true;
   for(int prime:{7,11,13,17,19,23,29,31,37,41,43,47,53,59,61}){
    if(prime<=k||prime<start)continue;
    P=prime; assert(F==I(5352384417988608000LL)*10);
    for(int a=1;a<P;a++)for(int b=1;b<P;b++)if(a*b%P==1)inv[a]=b;
    ++nTries;
    if(!visit(2,bit(s)|bit(t))){open=false;break;}
   }
   if(open){nUnknown++;cout<<"UNRESOLVED "<<dataLine<<" "<<s<<" "<<t<<endl;}
  }
 }
 cerr<<"graphs "<<nGraphs<<" roots "<<nRoots<<" primes "<<nTries<<" lifts "<<nLifts<<" singular "<<nSings<<" unresolved "<<nUnknown<<"\n";
}
