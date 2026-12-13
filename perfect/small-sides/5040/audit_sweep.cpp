// Check the accelerated geometric sweep against the original one.
// Geometry only. These tests deliberately allow different areas.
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
#include <array>
#include <random>
#include <memory>
namespace Original {
#include "../blocks/lines.hpp"
}
namespace Faster {
#include "rush.hpp"
}
using namespace std;
using Tile = pair<int,int>;
int main(){
  auto old=make_unique<Original::Solver>();
  auto fast=make_unique<Faster::Solver>();
  mt19937 gen(217);
  int positive=0, yes=0, no=0;
  for(int run=0;run<3000;run++){
    int n=11+gen()%41;
    vector<Tile> pieces;
    if(run%2)pieces.push_back({n,n});
    else{
       // Four outer rectangles around a central one. No full cut.
       int a=1+gen()%(n-3),b=a+1+gen()%(n-a-1);
       int c=1+gen()%(n-3),d=c+1+gen()%(n-c-1);
       pieces={{b,c},{n-b,d},{n-a,n-d},{a,n-c},{b-a,d-c}};
    }
    int count=5+gen()%10;
    while(pieces.size()<count){
       int j=gen()%pieces.size();auto [w,h]=pieces[j];
       if(gen()%2&&w>1){
         int u=1+gen()%(w-1);
         pieces[j]={u,h};pieces.push_back({w-u,h});
       }else if(h>1){
         int v=1+gen()%(h-1);
         pieces[j]={w,v};pieces.push_back({w,h-v});
       }
    }
    for(int trial=0;trial<3;trial++){
       if(trial==1){
         int i=gen()%count;
         swap(pieces[i].first,pieces[i].second);
       }
       if(trial==2){
         for(auto &t:pieces)if(gen()%2)swap(t.first,t.second);
       }
       int area=0;
       for(auto [w,h]:pieces)area+=w*h;
       assert(area==n*n);
       auto runTest=[&](auto &s) {
          s.n=n;s.k=count;s.t=pieces;s.pc=0;s.chosen.clear();
          auto result=s.check((1ULL<<count)-1,0);
          assert(s.pc<=50000000LL);
          return result;
       };
       bool reference=runTest(*old),actual=runTest(*fast);
       if(trial==0){assert(reference&&actual);positive++;}
       assert(reference==actual);
       actual?++yes:++no;
    }
  }
  cout<<positive<<" known tilings retained, "<<yes+no<<" comparisons, "<<yes<<" yes, "<<no<<" no.\n";
}
