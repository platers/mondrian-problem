#include <algorithm>
#include <array>
#include <set>
#include <vector>
#include <iostream>
#include <cassert>
#include <numeric>
#include <cstdint>
#include <string>
using namespace std;
using M=uint64_t;
int n,k;
constexpr int P=PRIME,H=SIDE,A=H*H/TILES;
constexpr int factor(){int p=1;while(A%(p*P)==0)p*=P;return p;}
constexpr int Q=factor(),L=H/Q,C=A/Q;
static_assert(H%P==0 && Q>1 && H*H%TILES==0);
int d[60],h[60],id[2*L+3],iv[P];
vector<int> moves[P];
int r[16],pos[16],par[16],ord[16];
bool seen[16];
vector<int> G[16];
long long probes=0,ms=0,draw=0,good=0,exact=0;
set<M> survivors;
int imax[16];
void walk(int s,int lo,int hi,M mask){
 ++probes;
 if(s==n){
   ++draw;
   int j=0,t[16],delta[16]={};
   for(int i=0;i<n;i++){
     t[i]=i;
     for(int v:G[i]){int x=pos[v]-pos[i];delta[i]+=(x<0?-1:1)*h[id[abs(x)]];}
     assert(delta[i]%P==0);
   }
   sort(t,t+n,[](int a,int b){return pos[a]<pos[b];});
   int height=0;
   for(int i=0;i<n;i++){
     height+=delta[t[i]];
     if(i+1<n&&pos[t[i+1]]!=pos[t[i]]&&height>H)return;
   }
   ++good;
   survivors.insert(mask);
   return;
 }
 int u=ord[s],v=par[u],z=(r[u]-r[v]+P)%P;
 for(int x:moves[z]){
   int next=pos[v]+x;
   int a=min(lo,next),b=max(hi,next);
   if(b-a>L)continue;
   M m=mask;bool ok=true;
   int up=0,down=0;
   for(int w:G[u])if(seen[w]){
     int t=next-pos[w],i=id[abs(t)];
     if(i<0 || ((m>>i)&1)){ok=false;break;}
     m|=M(1)<<i;
     if(t>0)up+=h[i];else down+=h[i];
   }
   if(!ok||max(up,down)>H)continue;
   pos[u]=next;seen[u]=true;
   walk(s+1,a,b,m);
   seen[u]=false;
 }
}
void arrange(){
 int freq[P]={};
 for(int i=0;i<n;i++)for(int v:G[i])if(v<i){
   int a=abs(r[i]-r[v]);a=min(a,P-a);
   if(++freq[a]>(int)moves[a].size())return;
 }
 ++ms;
 fill(seen,seen+n,false);
 ord[0]=0;seen[0]=true;
 for(int i=1;i<n;i++){
   int best=-1,u=-1;
   for(int j=0;j<n;j++)if(!seen[j]){
     int score=0,v=-1;
     for(int w:G[j])if(seen[w])v=w,score+=100;
     if(v<0)continue;
     score+=G[j].size();
     if(score>best)u=j,best=score,par[j]=v;
   }
   assert(u>=0);ord[i]=u;seen[u]=true;
 }
 fill(seen+1,seen+n,false);pos[0]=0;
 walk(1,0,0,0);
}
void dfs(int c){
 int forced=-1, z=-1, rank=-1;
 for(int i=0;i<n;i++)if(r[i]>=0){
   int count=0,u=-1,v=0;
   for(int j:G[i]){
     if(r[j]<0)count++,u=j;
     else if(r[i]==r[j])return;
     else v+=iv[(r[i]-r[j]+P)%P];
   }
   v%=P;
   if(!count&&v)return;
   if(count==1){
     if(!v)return;
     forced=u;z=(r[i]+iv[v])%P;
   }
 }
 if(c==n){
   ++exact;
   int original[16];copy(r,r+n,original);
   for(int a=1;a<=P/2;a++){
     for(int i=0;i<n;i++)r[i]=original[i]*a%P;
     arrange();
   }
   copy(original,original+n,r);return;
 }
 if(forced>=0){r[forced]=z;dfs(c+1);r[forced]=-1;return;}
 for(int i=0;i<n;i++)if(r[i]<0){
   int weight=0;
   for(int j:G[i])if(r[j]>=0)weight+=100-(int)G[j].size();
   if(weight>rank)rank=weight,forced=i;
 }
 for(int a=0;a<P;a++){r[forced]=a;dfs(c+1);}
 r[forced]=-1;
}
int main(){
 for(int x=1;x<P;x++)for(int y=1;y<P;y++)if(x*y%P==1)iv[x]=y;
 fill(id,id+2*L+3,-1);
 for(int l=1;l<=L;l++)if(C%l==0&&C/l<=H){
    d[k]=l;h[k]=C/l;id[l]=k++;
    moves[l%P].push_back(l);moves[P-l%P].push_back(-l);
 }
 assert(k>0&&k<60);
 string code;int ct=0;
 while(cin>>n>>code){
   for(int i=0;i<n;i++)G[i].clear();
   int t=0;for(char x:code){if(x==',')t++;else G[t].push_back(x-'a');}
   assert(t+1==n&&n<=14);
   fill(r,r+n,-1);r[0]=0;r[G[0][0]]=1;
   dfs(2);
   if(++ct%20==0)cerr<<ct<<" "<<n<<" "<<exact<<" "<<ms<<" "<<probes<<" "<<draw<<" "<<good<<" "<<survivors.size()<<endl;
 }
 cerr<<ct<<" "<<n<<" "<<exact<<" "<<ms<<" "<<probes<<" "<<draw<<" "<<good<<" "<<survivors.size()<<endl;
 for(M mask:survivors)cout<<mask<<"\n";
}
