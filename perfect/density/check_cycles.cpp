#include <iostream>
// Compare the list join to full signed sums on short lists.
#define main original_main
#include "prefix.cpp"
#undef main
#include <random>
int main(){
 mt19937 gen(551);int count=0;
 for(int p:{2,3,5,7,11,13})for(int t=0;t<30;t++){
    int n=t==0?13:p+gen()%(14-p);
    Key a={};int top=1;
    for(int j=0;j<n;j++){
       a[j+2]= (t%3?1:2200000000LL)+gen()%100;
       top*=3;
    }
    int direct=0;
    for(int i=1;i<top;i++){
       int m=0,size=0,j=0; L s=0;
       for(int z=i;z;z/=3,j++)if(z%3){
          s+=(z%3==1?a[j+2]:-a[j+2]);size++;m|=1<<j;
       }
       if(!s&&size>=3&&size<=n-n%p&&(p!=2||size%2==0))direct|=m;
    }
    assert(signedMasks(a,p,n)==direct);count++;
 }
 cout<<count<<" signed-mask comparisons passed.\n";
}
