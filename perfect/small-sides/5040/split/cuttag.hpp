int Rg,Cg;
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
 struct Lock{int p,q;M mask;};
 vector<Lock> locks,used;
 vector<M> patterns,replacements[64],rare[64];
 M forced[5801],ready[5801],need[5801];
 M all,fit[5801];
 int minLen[64],limit[64]; M mustSplit[64];
 Bits reachable;
 // At a tie, enumerate replacements directly by their total width.
 // Process small widths first so the reachable prefix stays short.
 vector<M> joinOptions[64];
 uint64_t tab[44][82];
 int id [64];
 int scale;
 void recover(int j, int target,M mask,vector<M>&out){
   if(!target){out.push_back(mask);return;}
   while(j){
     int i=id[--j],a=target-x[i]/scale;
     if(a>=0&&(tab[j][a>>6]>>(a&63)&1))recover(j,a,mask|(M(1)<<i),out);
     if(!(tab[j][target>>6]>>(target&63)&1))return;
   }
 }
 int totalWidth(M m){
    int t=0;for(;m;m&=m-1)t+=x[__builtin_ctzll(m)];
    return t;
 }
 vector<M>&joinList(int depth,M available,M req,M drop){
   auto&out=joinOptions[depth];out.clear();
   int target=totalWidth(drop)-totalWidth(req);
   if(target<0)return out;
   if(!target){out.push_back(req);return out;}
   int j=0;
   scale=0;
   for(M a=available&~req;a;){
      int i=63-__builtin_clzll(a);a^=M(1)<<i;
      if(x[i]>target)continue;
      id[j++]=i;scale=gcd(scale,x[i]);
   }
   if(!scale||target%scale)return out;
   target/=scale;
   int top=target>>6;
   tab[0][0]=1;
   fill(tab[0]+1,tab[0]+top+1,0);
   for(int i=0;i<j;i++){
      auto r=tab[i],d=tab[i+1];
      int t=x[id[i]]/scale,b=t>>6,s=t&63;
      for(int h=0;h<b;h++)d[h]=r[h];
      if(s){
         d[b]=r[b]|(r[0]<<s);
         for(int h=b+1;h<=top;h++)d[h]=r[h]|(r[h-b]<<s)|(r[h-b-1]>>(64-s));
      }else for(int h=b;h<=top;h++)d[h]=r[h]|r[h-b];
   }
   if(tab[j][target>>6]>>(target&63)&1)recover(j,target,req,out);
   return out;
 }
 bool noFuture(int t,int i,M block,int *ends,M pat){
   if(t==n|| (t<=limit[i] && !(block&mustSplit[i])))return false;
   for(M a=pat^(M(1)<<i);a;a&=a-1){
      int j=__builtin_ctzll(a);
      int dt=t-ends[j];
      if(!dt || (dt>0 && (fit[dt]&~block) && !(need[dt]&block)))return false;
   }
   return true;
 }

 // All possible starts modulo 3 as a bitmask of colorings.
 // If many solutions exist just disable this condition.
 int label3[64],sign3[64],offset3[64],suffix3[65],sum3[3],num3,count3;
 M trio,phase3[3][64],chosen3[3];
 void color3(int d){
    if(count3>=64)return;
    if(d==num3){
       if(sum3[0]||sum3[1]||sum3[2])return;
       for(int j=0;j<3;j++)for(M a=chosen3[j];a;a&=a-1)
          phase3[j][__builtin_ctzll(a)]|=M(1)<<count3;
       count3++;return;
    }
    if(abs(sum3[0])+abs(sum3[1])+abs(sum3[2])>suffix3[d])return;
    for(int j=0;j<3;j++){
       int v=(j+offset3[d])%3;
       sum3[v]-=sign3[d];chosen3[j]|=M(1)<<label3[d];
       color3(d+1);
       sum3[v]+=sign3[d];chosen3[j]^=M(1)<<label3[d];
    }
 }
 bool coloring(){
   num3=0;trio=0;count3=0;
   if(n%3)return true;
   int w=0;
   for(int j=0;j<k;j++)if(y[j]%3){
      label3[num3]=j;
      for(int v=0;v<3;v++)phase3[v][j]=0;
      trio|=M(1)<<j;
      sign3[num3]=y[j]%3==1?x[j]:-x[j];
      w+=sign3[num3];
      offset3[num3++]=y[j]%3==1?0:2;
   }
   if(num3>12||!num3){trio=0;return true;}
   if(w%3)return false;
   for(int j=0;j<3;j++)sum3[j]=w/3,chosen3[j]=0;
   suffix3[num3]=0;
   for(int j=num3-1;j>=0;j--)suffix3[j]=suffix3[j+1]+abs(sign3[j]);
   color3(0);
   if(count3>=64)trio=0;
   return count3>0;
 }
 // Additional cyclic samples. Omit heights divisible by m, pin the
 // first remaining start by symmetry, then restore every translate.
 struct Cycle {
   M options[8][64],kind;
   int m,g,size,labels[64],w[64],h[64],left[65],delta[8],r[64],count;
   void fill(int j,int cost){
      if(count>=64||cost>2*left[j])return;
      if(j==size){
         if(cost)return;
         for(int shift=0;shift<m;shift++){
            if(count>=64)return;
            for(int i=0;i<size;i++)
                options[(r[i]+shift)%m][labels[i]]|=M(1)<<count;
            count++;
         }
         return;
      }
      for(int i=0;i<(j?m:1);i++){
         int v=(i+h[j])%m;
         int z=cost-abs(delta[i])-abs(delta[v]);
         r[j]=i;delta[i]+=w[j];delta[v]-=w[j];
         fill(j+1,z+abs(delta[i])+abs(delta[v]));
         delta[i]-=w[j];delta[v]+=w[j];
         if(count>=64)return;
      }
   }
   bool build(int q,int d,int n,int k,int*x,int*y,int limit){
      m=q;g=d;kind=0;size=0;count=0;
      if(n%(q*d))return true;
      for(int i=0;i<k;i++){
         assert(y[i]%g==0);
         if((y[i]/g)%m){
            w[size]=x[i];h[size]=(y[i]/g)%m;
            labels[size++]=i;
         }
      }
      if(!size||size>limit)return true;
      if(w[0]<w[size-1]){
         reverse(w,w+size);reverse(h,h+size);reverse(labels,labels+size);
      }
      for(int i=0;i<m;i++)delta[i]=0;
      left[size]=0;
      for(int i=size-1;i>=0;i--){
          left[i]=left[i+1]+w[i];
          kind|=M(1)<<labels[i];
          for(int j=0;j<m;j++)options[j][labels[i]]=0;
      }
      fill(0,0);
      if(count>=64)kind=0;
      return count>0;
   }
   M extend(M a,M start,int where)const{
      M b=start&kind;
      if(b){
         auto *row=options[(where/g)%m];
         for(;b;b&=b-1)a&=row[__builtin_ctzll(b)];
      }
      return a;
   }
 }pow2,fifth;
 int orbitCounts[9][13]={};Cycle sideways;
 M tag[64];
 bool horizontal(){
    int d=n;
    fill(tag,tag+k,0);
    for(int i=0;i<k;i++)d=gcd(d,x[i]);
    M seed=0x19f5bac32ca12fd7ULL;
    for(int m:{2,3,4,5,7,8}){
       int cutoff=m==2?12:m==3?12:m==4?12:m==5?10:7;
       if(!sideways.build(m,d,n,k,y,x,cutoff))return false;
       auto &u=sideways;
       if(u.kind)orbitCounts[m][min(12,u.count/m)]++;else orbitCounts[m][0]++;
       if(!u.kind)continue;
       // Each cut of the residue circle gives two disjoint sets of labels.
       // Every row meets both sets equally often. Keep common cuts.
       auto random64=[&](){seed^=seed<<13;seed^=seed>>7;seed^=seed<<17;return seed;};
       M plus[8]={},minus[8]={};
       struct Cut {M a,b;};
       Cut cuts[128];int len=0;
       for(int z=0;z<u.count;z+=m){
          for(int y=0;y<m;y++)plus[y]=minus[y]=0;
          for(int a=0;a<u.size;a++){
             int j=u.labels[a];
             for(int v=0;v<m;v++)if((u.options[v][j]>>z)&1){
                plus[v]|=M(1)<<j;minus[(v+x[j]/d)%m]|=M(1)<<j;
             }
          }
          if(!z){
             for(int set=1;set<(1<<(m-1));set++){
                M a=0,b=0;
                for(int v=set;v;v&=v-1){
                   a|=plus[__builtin_ctz(v)];b|=minus[__builtin_ctz(v)];
                }
                cuts[len++]={a&~b,b&~a};
             }
          }else{
             int next=0;
             for(int j=0;j<len;j++){
                M p=cuts[j].a,q=cuts[j].b;
                // A cut is preserved if an assignment of 0 and 1 to vertices
                // can give all label differences. Propagate equalities between
                // nodes along the other edges.
                M marked=p|q;
                M pos=0,neg=0;
                for(int v=0;v<m;v++){
                  if((p&plus[v])||(q&minus[v]))pos|=1<<v;
                  if((q&plus[v])||(p&minus[v]))neg|=1<<v;
                }
                if(pos&neg)continue;
                for(;;){
                   M a=pos,b=0;
                   for(int u=a;u;u&=u-1)b|=plus[__builtin_ctz(u)]|minus[__builtin_ctz(u)];
                   b&=~marked;
                   for(int v=0;v<m;v++)if(b&(plus[v]|minus[v]))pos|=1<<v;
                   if(a==pos||pos&neg)break;
                }
                if(!(pos&neg))cuts[next++]=cuts[j];
             }
             len=next;
             if(!len)break;
          }
       }
       for(int j=0;j<len;j++){
          M t=random64();
          for(M b=cuts[j].a;b;b&=b-1)tag[__builtin_ctzll(b)]+=t;
          for(M b=cuts[j].b;b;b&=b-1)tag[__builtin_ctzll(b)]-=t;
       }
    }
    return true;
 }
 M tags(M z){
    M a=0;
    for(;z;z&=z-1)a+=tag[__builtin_ctzll(z)];
    return a;
 }
 bool projections(){
    int d=n;
    for(int i=0;i<k;i++)d=gcd(d,y[i]);
    if(!pow2.build(8,d,n,k,x,y,7))return false;
    if(!pow2.kind&&!pow2.build(4,d,n,k,x,y,12))return false;
    if(!pow2.kind&&!pow2.build(2,d,n,k,x,y,16))return false;
    return fifth.build(5,d,n,k,x,y,10);
 }
 bool dfs(int level,M retired,M active,int *ends,M drop,M chosen=~M(0),M ps=~M(0),M fs=~M(0)){
   if(++pc>cap)return true;
   if(level==n)return true;
   M placed=active|retired,left=all^placed;
   if(forced[level]&left)return false;
   M allowed=left&ready[level];
   for(auto lock:used){
      M past=placed&lock.mask;
      if(past && (ends[__builtin_ctzll(past)]-level)%lock.q!=0)allowed&=~lock.mask;
   }
   int soon=n;M gone=0;
   for(M a=active;a;a&=a-1){
      int t=ends[__builtin_ctzll(a)];
      if(t<soon)gone=0,soon=t;
      if(t==soon)gone|=a&-a;
   }
   if(!allowed)return false;
   if(drop&&!(drop&(drop-1))){
      int i=__builtin_ctzll(drop);
      allowed&=(~M(0)<<(i+1));
      if(!allowed)return false;
   }
   int first=level+minLen[__builtin_ctzll(allowed)];
   if(drop&&!(drop&(drop-1)))first=max(first,level+y[__builtin_ctzll(drop)]+1);
   M req=left&forced[min(first,soon)];
   if(!level&&x[0]==n)req|=1;
   if(req&~allowed)return false;
   static const vector<M> justOne={1};
   const vector<M>* opt=(!level&&x[0]==n)?&justOne:&patterns;
   M ban=~allowed,required=req;
   if(drop&&!(drop&(drop-1)))opt=&replacements[__builtin_ctzll(drop)];
   M always=0, oldCover=0;
   for(M a=active;a;a&=a-1)oldCover|=fit[n-ends[__builtin_ctzll(a)]];
   for(M a=active;a;a&=a-1)always|=need[n-ends[__builtin_ctzll(a)]];
   if(always&req)return false;
   ban|=always;
   if(drop&&(drop&(drop-1))){
      auto &pool=joinList(bitcount(placed),allowed&~always,req,drop);
      M val=tags(drop);
      pool.erase(remove_if(pool.begin(),pool.end(),[&](M m){return tags(m)!=val;}),pool.end());
      opt=&pool;
      required=req;ban=(~allowed)|always;
   }
   for(M raw:*opt){

      if((raw&ban)||(raw&required)!=required)continue;
      M start=raw;
      if(!start)continue;
      M activeColors=chosen;
      for(M a=start&trio;a;a&=a-1)activeColors&=phase3[level%3][__builtin_ctzll(a)];
      if(!activeColors)continue;
      M pNext=pow2.extend(ps,start,level);
      if(!pNext)continue;
      M fNext=fifth.extend(fs,start,level);
      if(!fNext)continue;
      int u=__builtin_ctzll(start);
      int t=level+y[u];
      M endmask=t<soon?(start&-start):t==soon?(gone|(start&-start)):gone;
      int next=min(soon,t);
      if(forced[next]&left&~start)continue;
      // If just one label ends next, all of its successors have to be new.
      if(next<n&&!(endmask&(endmask-1))){
          auto& pool=replacements[__builtin_ctzll(endmask)];
          M free1=left&~start&ready[next];bool viable=false;
          if(pool.size()<=100){
            for(M z:pool)if(!(z&~free1)){viable=true;break;}
            if(!viable)continue;
          }
      }
      M later=0,cover=oldCover;
      for(M a=start;a;a&=a-1){
         int j=__builtin_ctzll(a);
         ends[j]=level+y[j];
         int h=n-ends[j];
         later|=need[h];
         cover|=fit[h];
      }
      if((later&(placed|start))||(left&~(start|cover)))continue;
      bool bad=false;
      for(M a=active|start;a;a&=a-1){
        int j=__builtin_ctzll(a);
        if(noFuture(ends[j],j,placed|start,ends,active|start)){bad=true;break;}
      }
      if(bad)continue;
      if(dfs(next,retired|endmask,(active|start)^endmask,ends,endmask,activeColors,pNext,fNext))return true;
   }
   return false;
 }
 // Number of lines through each tile. Divide the subset polynomial by
 // (1+z^w) up to the target coefficient, alternating along a progression.
 long long counts[5802]; // at most 2^42
 long long tally(int *w,long long *freq){
    fill(counts,counts+n+1,0);counts[0]=1;
    for(int i=0;i<k;i++)for(int j=n;j>=w[i];j--)counts[j]+=counts[j-w[i]];
    for(int i=0;i<k;i++){
       int v=w[i],s=1;freq[i]=0;
       for(int j=n-v;j>=0;j-=v){freq[i]+=counts[j]*s;s=-s;}
       assert(freq[i]>0);
    }
    return counts[n];
 }
 // A line of the other axis must meet this one once, and all labels
 // must occur on lines of the other axis that do so.
 bool possible(M fixed,int*w){
    int c=0,d[64];
    M free=all^fixed;
    b[0].reset();b[0][0]=true;
    for(M a=free;a;a&=a-1){
       d[c]=w[__builtin_ctzll(a)];b[c+1]=b[c]|(b[c]<<d[c]);++c;
    }
    Bits after;
    for(M a=fixed;a;a&=a-1){
       int j=n-w[__builtin_ctzll(a)];
       if(!b[c][j])return false;
       after.set(j);
    }
    for(int j=c-1;j>=0;j--){
      Bits z=after>>d[j];
      if((z&b[j]).none())return false;
      after|=z;
    }
    return true;
 }
 bool probe(int i,int*w,int*v){
     int d[64];copy(w,w+k,d);
     d[i]=n+1; // exclude i
     b[0].reset();b[0][0]=true;
     for(int j=0;j<k;j++)b[j+1]=b[j]|(b[j]<<d[j]);
     vector<M> out;
     pats(d,k,n-w[i],M(1)<<i,out);
     for(M pat:out)if(possible(pat,v))return true;
     return false;
 }
 struct Entry{ M mask,code; };
 vector<Entry> low[B];
 static constexpr int mid=28;
 void table(int j,int total,M mask,M code){
    if(j<=0){low[total].push_back({mask,code});return;}
    table(j-1,total,mask,code);
    if(total+x[j-1]<=n)table(j-1,total+x[j-1],mask|(M(1)<<(j-1)),code+tag[j-1]);
 }
 void collect(int j,int need,M mask,M code,vector<M>&v){
    if(!b[j][need])return;
    if(j==mid){
       for(auto z:low[need])if(z.code==code)v.push_back(z.mask|mask);
       return;
    }
    collect(j-1,need,mask,code,v);
    if(need>=x[j-1])collect(j-1,need-x[j-1],mask|(M(1)<<(j-1)),code-tag[j-1],v);
 }
 bool check(M r,M l){
   sets++;
   int j=0;
   for(M a=r|l;a;a&=a-1){
     int i=__builtin_ctzll(a);auto [u,v]=t[i];if((l>>i)&1)swap(u,v);x[j]=u;y[j++]=v;
   }
   if(!complete(x)||!complete(y))return false;
   lines++;all=(M(1)<<k)-1;
   long long fx[64],fy[64];
   auto nx=tally(x,fx),ny=tally(y,fy);
   for(int i=0;i<k;i++){
      if(fx[i]<=12&&!probe(i,x,y))return false;
      if(fy[i]<=12&&!probe(i,y,x))return false;
   }
   for(int i=0;i<k;i++){
      if(y[i]==n)nx=fx[i];if(x[i]==n)ny=fy[i];
   }
   if(getenv("REVERSE") ? nx<=ny : nx>ny)for(int i=0;i<k;i++)swap(x[i],y[i]);
   vector<int> ord(k);iota(ord.begin(),ord.end(),0);
   sort(ord.begin(),ord.end(),[&](int i,int j){return y[i]<y[j];});
   used.clear();
   for(auto z:locks){
      if(x[__builtin_ctzll(z.mask)]%z.p==0)continue;
      M a=0;
      for(int i=0;i<k;i++)if((z.mask>>ord[i])&1)a|=M(1)<<i;
      used.push_back({z.p,z.q,a});
   }
   int X[64],Y[64];for(int i=0;i<k;i++){X[i]=x[ord[i]];Y[i]=y[ord[i]];}
   copy(X,X+k,x);copy(Y,Y+k,y);copy(Y,Y+k,minLen);
   for(int i=1;i<k;i++)assert(y[i-1]<y[i]);
   if(!horizontal())return false;
   complete(x);patterns.clear();
   for(int i=0;i<=n;i++)low[i].clear();
   table(mid,0,0,0);
   int cutLast=k-(y[k-1]==n);
   if(y[k-1]==n)collect(k-1,n-x[k-1],M(1)<<(k-1),-tag[k-1],patterns);
   else collect(k,n,0,0,patterns);
   if(patterns.empty())return false;
   for(int i=0;i<k;i++){
      auto &v=replacements[i];v.clear();
      if(x[i]<n)collect(cutLast,x[i],0,tag[i],v);else v=patterns;
      v.erase(remove_if(v.begin(),v.end(),[&](M m){return m>>(i)&1||y[63-__builtin_clzll(m)]+y[i]>n;}),v.end());
      limit[i]=0;mustSplit[i]=all;
      for(M m:v)if(!((m>>i)&1)){
         int longest=63-__builtin_clzll(m);
         limit[i]=max(limit[i],n-y[longest]);
         mustSplit[i]&=m;
      }
      rare[i].clear();
   }
   fill(fit,fit+n+1,0);fill(forced,forced+n+1,0);fill(ready,ready+n+1,0);fill(need,need+n+1,0);
   const int cut=(x[0]==n ? y[0] : 0);
   for(int i=0;i<k;i++){
      if(cut && !i){ready[0]=1; continue;}
      Bits z;z.set(0);M e=M(1)<<i;
      for(int j=(cut!=0);j<k;j++)if(j!=i)z|=z<<y[j];
      for(int j=cut;j<=n-y[i];j++)if(z[j-cut]&&z[n-y[i]-j])ready[j]|=e;
      for(int j=0;j<=n;j++)if(!z[j])need[j]|=e;
      for(int j=y[i];j<=n;j++)if(z[j-y[i]])fit[j]|=e;
   }
   M ok=0;
   for(int j=n;j>=0;j--){ok|=ready[j];forced[j]=all^ok;}
   reachable.reset();reachable.set(0);for(int i=0;i<k;i++)reachable|=reachable<<y[i];
   if(!coloring()||!projections())return false;states++;
   int ends[64]={};return dfs(0,0,0,ends,0);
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
