#include <cstdint>
#include <vector>
#include <cassert>
#include <fstream>
#include <iostream>
using namespace std;
int main(){
 vector<uint64_t> table(1u<<25);
 ifstream f("d42-5-15.bin",ios::binary);assert(f.read((char*)table.data(),table.size()*8));
 long long cnt[31]={};int n=0;
 for(unsigned i=0;i<table.size();i++)for(uint64_t z=table[i];z;z&=z-1){
    unsigned s=i*64+__builtin_ctzll(z),v=0x7fffffffu^s;
    ++n;
    for(unsigned r=v;r;r&=r-1){
       unsigned u=v^(r&-r);
       if(s<u&&(table[u>>6]>>(u&63)&1))cnt[__builtin_ctz(r)]++;
    }
 }
 assert(n==23698868);
 long long total=0;for(auto v:cnt){cout<<v<<" ";total+=v;}
 cout<<"\n"<<total<<endl;
}
