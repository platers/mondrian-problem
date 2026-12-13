#include "fast.hpp"
#include <random>
int main(){
 Solver s;
 mt19937_64 gen(301442);
 int trials=0, yes=0;
 for(int k=5;k<61;k++){
   s.k=k;
   M all=(M(1)<<k)-1;
   for(int i=0;i<200;i++){
     vector<M> v,a;
     int m=1+gen()%k,h=1+gen()%k;
     for(int j=0;j<100;j++){
       M z=0;
       for(int t=0;t<m;t++)z|=M(1)<<(gen()%k);
       a.push_back(z);
     }
     int count=95+gen()%400;
     for(int j=0;j<count;j++){
       M z=0;
       for(int t=0;t<h;t++)z|=M(1)<<(gen()%k);
       v.push_back(z);
     }
     vector<M>b=a;
     bool f=s.filter(a,v);
     if(s.basic(b,v)!=f || a!=b)return 1;
     yes+=f;trials++;
   }
 }
 cout<<trials<<" tests, "<<yes<<" positive. Both implementations agree."<<endl;
}
