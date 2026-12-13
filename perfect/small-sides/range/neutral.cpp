// Optional refinement for p < k < 2p. Use the output of prune as input.
#include "prune_base.hpp"
#include <functional>
bool neutral(int j){
  int q=p[j],s=k-q,d=1;
  for(int i=0;i<e[j];i++)d*=q;
  assert(f[j]==2*e[j]&&q<k&&k<2*q);
  int M=n/d;
  // Largest prime fixed in prepare(). The exceptional widths are q-free.
  auto &rule=rules.front();
  assert(rule.q==q);
  auto &inner=rule.classes[e[j]].tiles;
  vector<int> coins;
  for(auto t:inner){
     auto a=pool[t.i];
     if(dom[t.i]&1)coins.push_back(a.b/d);
     if(dom[t.i]&2)coins.push_back(a.a/d);
  }
  if(d>4096)return true;
  // Unbounded walks along a column in units of d. Keep extra possibilities.
  vector<int> dist(d,s+1);dist[0]=0;
  vector<int> todo={0};
  for(int i=0;i<todo.size();i++){
     int x=todo[i];if(dist[x]==s)break;
     for(int h:coins){
         int y=(x+h)%d;
         if(dist[y]>s){dist[y]=dist[x]+1;todo.push_back(y);}
     }
  }
  if(dist[M%d]>s)return false;
  vector<int> widths;
  for(auto t:inner){
     auto a=pool[t.i];
     if(dist[(M-a.b/d)%d]>=s)dom[t.i]&=~1;
     if(dist[(M-a.a/d)%d]>=s)dom[t.i]&=~2;
     if(!dom[t.i])return false;
     if(dom[t.i]&1)widths.push_back(a.a/d);
     if(dom[t.i]&2)widths.push_back(a.b/d);
  }
  // A horizontal row avoids all q-free widths. Allow both turns of a tile.
  sort(widths.begin(),widths.end(),greater<int>());
  int budget=5000;
  auto row=[&](auto&&self,int from,int count,int remain)->bool{
     if(!remain||--budget<0)return true;
     if(!count)return false;
     for(int i=from;i<widths.size();i++){
       if(widths[i]>remain)continue;
       if(L(count)*widths[i]<remain)return false;
       if(self(self,i+1,count-1,remain-widths[i]))return true;
     }
     return false;
  };
  return row(row,0,s,M)&&test(true);
}
int main(){
 int h,applied=0,cases=0,best=0,prev=0;
 while(scanf("%d%d%d",&n,&k,&h)==3){
   prepare();assert(h==pool.size()&&test(true));
   int q=p[m-1];
   if(q<k&&k<2*q){
      applied++;
      if(!neutral(m-1))continue;
   }
   cases++;best+=n!=prev;prev=n;
   printf("%d %d %d\n",n,k,h);
 }
 fprintf(stderr,"tested %d still possible %d sides %d\n",applied,cases,best);
}
