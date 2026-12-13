#pragma once
#include <cstdint>
#include <cstdlib>
#include <vector>
#include <algorithm>
#include <bitset>
#include <numeric>
#include <cassert>
#include <iostream>
#include <map>
using namespace std;
using M=uint64_t;
using RowBits=bitset<4097>;
struct Screen {
 int x[42],y[42];vector<pair<int,int>> T;
 long long calls=0,leaf=0,tries=0,timeout=0;
 int budget;bool aborted=false;
 struct State{
    int w[42],id[42],m;
    RowBits bits[43];
    int a[42],b[42];
 } level[5];
 Screen(){
    for(int i=120;i<=777;i++)if(604800%i==0)T.emplace_back(i,604800/i);
 }
 void make(M r,M l){
    assert(!(r&l) && ((r|l)>>50)==0 && __builtin_popcountll(r|l)==42);
    int j=0;
    for(M z=r|l;z;z&=z-1){
        auto [u,v]=T[__builtin_ctzll(z)];if(z&-z&l)swap(u,v);
        x[j]=u;y[j++]=v;
    }
    assert(j==42);
 }
 // Three classes. Length 1 mod 3 adds one extra copy at one class.
 // Length 2 mod 3 misses one copy at one class.
 int weight[42],neg[43],want[3];
 bitset<32769> possible[43];
 bool assign3(int j){
    if(aborted||--budget<0){aborted=true;return true;}
    if(j==0)return !want[0]&&!want[1]&&!want[2];
    int l=j-1,z=weight[l],miss=0;
    for(int i=0;i<3;i++){
       int t=want[i]+neg[l];
       if(t<0||t>32768||!possible[l][t])miss|=1<<i;
    }
    if(miss&&(miss&(miss-1)))return false;
    for(int i=0;i<3;i++){
       if(miss&&miss!=(1<<i))continue;
       if((i>0&&want[i]==want[0])||(i>1&&want[i]==want[1]))continue;
       int t=want[i]-z+neg[l];
       if(t<0||t>32768||!possible[l][t])continue;
       want[i]-=z;
       if(assign3(l))return true;
       want[i]+=z;
    }
    return false;
 }
 bool thirds(int*h){
    int m=0,g=0,sum=0;
    for(int i=0;i<42;i++)if(h[i]%3){
       g=gcd(g,x[i]);
       weight[m++]=h[i]%3==1?x[i]:-x[i];
    }
    if(m==0||m>19)return true;
    int range=0;
    for(int j=0;j<m;j++){weight[j]/=g;sum+=weight[j];range+=abs(weight[j]);}
    if(sum%3)return false;
    if(range>32768)return true;
    sort(weight,weight+m,[](int a,int b){return abs(a)<abs(b);});
    possible[0].reset();possible[0][0]=true;
    neg[0]=0;
    for(int j=0;j<m;j++){
       neg[j+1]=neg[j]+max(-weight[j],0);
       possible[j+1]=possible[j]|(possible[j]<<abs(weight[j]));
    }
    for(auto&v:want)v=sum/3;
    return assign3(m);
 }
 bool recover(int k,int j,int z){
   if(aborted)return true;
   State &s=level[k];
   if(j==0){
      assert(z==0);tries++;
      return test(k-1,s.a)&&test(k-1,s.b);
   }
   --j;int i=s.id[j];
   if(s.bits[j][z]&&recover(k,j,z))return true;
   int t=z-s.w[j];
   if(t>=0&&s.bits[j][t]){
     s.a[i]++;s.b[i]--;
     bool b=recover(k,j,t);
     s.a[i]--;s.b[i]++;
     if(b)return true;
   }
   return false;
 }
 bool test(int k,int*h){
    calls++;if(aborted||--budget<0){aborted=true;return true;}
    int g=0,sum=0;
    State&s=level[k];s.m=0;
    for(int i=0;i<42;i++)if(h[i]&1){
       g=gcd(g,x[i]);sum+=x[i];s.id[s.m++]=i;
    }
    if(!s.m){
       if(!thirds(h))return false;
       if(k==1)return true;
       for(int i=0;i<42;i++)s.a[i]=h[i]/2;
       return test(k-1,s.a);
    }
    if(sum%(2*g))return false;
    int target=sum/(2*g);if(target>=4097)return true;
    if(k==1){
       leaf++;RowBits z;z[0]=true;
       for(int j=0;j<s.m;j++)z|=z<<(x[s.id[j]]/g);
       return z[target]&&thirds(h);
    }
    for(int i=0;i<42;i++)s.a[i]=h[i]/2,s.b[i]=(h[i]+1)/2;
    s.bits[0].reset();s.bits[0][0]=true;
    for(int j=0;j<s.m-1;j++){
       s.w[j]=x[s.id[j]]/g;
       s.bits[j+1]=s.bits[j]|(s.bits[j]<<s.w[j]);
    }
    return s.bits[s.m-1][target] && thirds(h) && recover(k,s.m-1,target);
 }
 // Enumerate assignments of single and double extra copies at the first split
 // in three, and require the dyadic test in all descendants concurrently.
 // Symmetry can only identify classes with equal *histories*.
 int weights[42],labels[42],negBefore[43],target3[3],children[3][42];
 bitset<32769> prefix3[43];
 bool search3(int j,int used,int depth){
    if(aborted||--budget<0){aborted=true;return true;}
    if(!j){
       if(target3[0]||target3[1]||target3[2])return false;
       for(int u=0;u<3;u++)if(!test(depth,children[u]))return false;
       return true;
    }
    int l=j-1,z=weights[l],miss=0;
    for(int u=0;u<3;u++){
       int t=target3[u]+negBefore[l];
       if(t<0||t>32768||!prefix3[l][t])miss|=1<<u;
    }
    if(miss&&(miss&(miss-1)))return false;
    for(int u=0;u<3&&u<=used;u++){
       if(miss&&miss!=(1<<u))continue;
       int t=target3[u]-z+negBefore[l];
       if(t<0||t>32768||!prefix3[l][t])continue;
       int i=labels[l],dir=z>0?1:-1;
       children[u][i]+=dir;target3[u]-=z;
       if(search3(l,max(used,u+1),depth))return true;
       children[u][i]-=dir;target3[u]+=z;
    }
    return false;
 }
 bool first3(int*h,int depth){
    int m=0,g=0,sum=0;
    for(int i=0;i<42;i++){
       for(auto &c:children)c[i]=(h[i]+1)/3;
       if(h[i]%3)g=gcd(g,x[i]),labels[m++]=i;
    }
    if(!m)return test(depth,children[0]);
    int range=0;
    sort(labels,labels+m,[&](int a,int b){return x[a]<x[b]||(x[a]==x[b]&&a<b);});
    for(int j=0;j<m;j++){
       int i=labels[j];
       weights[j]=h[i]%3==1?x[i]/g:-x[i]/g;
       sum+=weights[j];range+=abs(weights[j]);
    }
    if(sum%3)return false;
    if(range>32768)return true;
    prefix3[0].reset();prefix3[0][0]=true;negBefore[0]=0;
    for(int j=0;j<m;j++){
       negBefore[j+1]=negBefore[j]+max(-weights[j],0);
       prefix3[j+1]=prefix3[j]|(prefix3[j]<<abs(weights[j]));
    }
    for(auto&v:target3)v=sum/3;
    return search3(m,0,depth);
 }
 int evaluate(int cap,int depth,bool triples){
    budget=cap;aborted=false;
    if(!(triples ? first3(y,depth) : test(depth,y)))return 1;
    for(int j=0;j<42;j++)swap(x[j],y[j]);
    if(!(triples ? first3(y,depth) : test(depth,y)))return 2;
    if(aborted)timeout++;
    return 0;
 }
};
