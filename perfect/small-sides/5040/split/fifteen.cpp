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
#include <unordered_set>
struct Move{int l;M mask;};
vector<Move> choices[P][16];
vector<M> match[P][16][2*L+1];
struct Path{int a,b,z,t;bool close;};
Path todo[16];
int nt;
struct MaskSet {
  vector<M> bits=vector<M>(1u<<25);
  long long nmasks=0;
  void insert(M m){
    assert(m<(1ULL<<31));
    M &a=bits[m>>6];M b=M(1)<<(m%64);
    nmasks+=!(a&b);
    a|=b;
  }
  long long size()const{return nmasks;}
} found;
void makeChoices(){
 for(int z=1;z<P;z++){
    auto &v=moves[z];
    assert(v.size()<22);
    for(unsigned u=1;u<(1u<<v.size());u++){
       int t=__builtin_popcount(u);if(t>15)continue;
       int len=0;M mask=0;
       for(unsigned a=u;a;a&=a-1){
          int x=v[__builtin_ctz(a)];
          len+=x;mask|=M(1)<<id[abs(x)];
       }
       if(abs(len)>L)continue;
       choices[z][t].push_back({len,mask});
       match[z][t][L+len].push_back(mask);
    }
 }
}
void walk(int s,int lo,int hi,M mask){
 ++probes;
 if(s==nt){++draw;found.insert(mask);return;}
 auto &e=todo[s];
 if(e.close){
    int v=pos[e.b]-pos[e.a];
    for(M a:match[e.z][e.t][L+v])if(!(mask&a))walk(s+1,lo,hi,mask|a);
 }else{
    for(auto &q:choices[e.z][e.t]){
      if(mask&q.mask)continue;
      int v=pos[e.a]+q.l;
      int a=min(v,lo),b=max(v,hi);
      if(b-a>L)continue;
      pos[e.b]=v;
      walk(s+1,a,b,mask|q.mask);
    }
 }
}
void arrange(){
 int freq[P]={};
 for(int i=0;i<n;i++)for(int v:G[i])if(v<i){
   int a=abs(r[i]-r[v]);a=min(a,P-a);
   if(++freq[a]>(int)moves[a].size())return;
 }
 ++ms;
 vector<Path> paths;
 for(int i=0;i<n;i++)if(G[i].size()>2)for(int j:G[i]){
   int a=i,b=j,t=1,z=(r[j]-r[i]+P)%P;
   while(G[b].size()==2){
      int c=G[b][0]==a?G[b][1]:G[b][0];
      assert((r[c]-r[b]+P)%P==z);
      a=b;b=c;t++;
   }
   assert(i!=b);
   if(i<b)paths.push_back({i,b,z,t,false});
 }
 if(paths.empty()){
    int z=(r[G[0][0]]-r[0]+P)%P;
    for(M m:match[z][n][L])found.insert(m);
    return;
 }
 int len=0;
 for(auto e:paths)len+=e.t;
 int edges=0;for(int i=0;i<n;i++)edges+=G[i].size();
 assert(2*len==edges);
 nt=0;
 fill(seen,seen+n,false);
 while(!paths.empty()){
    int score=1000000000,ix=-1;
    for(int i=0;i<(int)paths.size();i++){
       auto e=paths[i];
       int cnt=int(seen[e.a])+int(seen[e.b]);
       if(nt&&!cnt)continue;
       int cost=(int)choices[e.z][e.t].size()*100;
       if(cnt==2)cost-=200000000;
       else {
          for(auto f:paths)if((f.a==e.a&&f.b==e.b)||
               (!seen[e.a]&&((f.a==e.a&&seen[f.b])||(f.b==e.a&&seen[f.a])))||
               (!seen[e.b]&&((f.a==e.b&&seen[f.b])||(f.b==e.b&&seen[f.a]))))
             cost-=6000/(f.t*f.t);
          cost-=G[e.a].size()+G[e.b].size();
       }
       if(score>cost)ix=i,score=cost;
    }
    assert(ix>=0);
    Path e=paths[ix];paths.erase(paths.begin()+ix);
    if(!nt){pos[e.a]=0;seen[e.a]=true;}
    if(!seen[e.a])swap(e.a,e.b),e.z=P-e.z;
    assert(seen[e.a]);e.close=seen[e.b];seen[e.b]=true;todo[nt++]=e;
 }
 walk(0,0,0,0);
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
 makeChoices();string code;int ct=0;
 while(cin>>n>>code){
   for(int i=0;i<n;i++)G[i].clear();
   int t=0;for(char x:code){if(x==',')t++;else G[t].push_back(x-'a');}
   assert(t+1==n&&n<=15);
   fill(r,r+n,-1);r[0]=0;r[G[0][0]]=1;
   dfs(2);
   if(++ct%50==0)cerr<<ct<<" "<<n<<" "<<exact<<" "<<ms<<" "<<probes<<" "<<draw<<" "<<good<<" "<<found.size()<<endl;
 }
 cerr<<ct<<" "<<n<<" "<<exact<<" "<<ms<<" "<<probes<<" "<<draw<<" "<<good<<" "<<found.size()<<endl;
 assert(k==31);cout.write((char*)found.bits.data(),found.bits.size()*8);
}
