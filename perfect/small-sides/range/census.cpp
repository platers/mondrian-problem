#include <algorithm>
#include <numeric>
#include <cmath>
#include <cstdint>
#include <cstdio>
#include <cassert>
#include <vector>
using namespace std;
using L=long long;
constexpr int hi=2402400;
int spf[hi+5];
int n,k,m,p[12],e[12],f[12],g[12],countk;L sq,A;
long long cases=0,admit=0;
struct D {int a,b;};
vector<D> pool;
void lengths(int j,L x) {
 if(x>n||x*x>A)return;
 if(j==m){if(A<=x*n)pool.push_back({int(x),int(A/x)});return;}
 for(int z=0;z<=f[j]&&x<=n;z++,x*=p[j])lengths(j+1,x);
}
int vp(L x,int q){int t=0;while(x%q==0)x/=q,t++;return t;}
int cumulative[25000];
void check(){
 A=sq/k;int areaPrimes=0;
 int cnt=1;
 for(int j=0;j<m;j++){
   cnt*=1+f[j];areaPrimes+=f[j]>0;
 }
 if(cnt<2*k-1||areaPrimes<3)return;
 pool.clear();lengths(0,1);
 int h=pool.size();if(h<k)return;
 ++cases;
 int strict=1;
 for(int j=m-1;j>=0;j--){
   int q=p[j],z=f[j],c[50]={};
   for(auto t:pool)c[vp(t.a,q)]++;
   int limit=0;
   for(int v=0;v*2<=z;v++){
      int w=z-v,r=q;
      int remain=(v==e[j]?k%q:0);
      int num=c[v];
      if(v!=w){num+=c[w];remain+=(w==e[j]?k%q:0);}
      if(v==0)remain=max(remain,q==2?4:q);
      if(num<remain)return;
      limit+=num-(num-remain)%r;
   }
   if(limit<k)return;
 }
 if(k<27)return;
 ++countk;++admit;
 printf("%d %d %d\n",n,k,h);
}
void choices(int j,int bound){
 if(j==m){if(k>=max(27,p[m-1]))check();return;}
 int old=k;
 for(int b=0;b<=2*e[j];b++){
   f[j]=2*e[j]-b;
   choices(j+1,bound);
   if(bound/k<p[j])break;
   k*=p[j];
 }
 k=old;
}
int main(){
 for(int i=2;i<hi;i++)if(!spf[i])for(int j=i;j<hi;j+=i)if(!spf[j])spf[j]=i;
 int u=0,peak=0;
 for(n=5040;n<hi;n+=2){
   int a=n;m=0;int tau=1,om=0;
   while(a!=1){
     int q=spf[a];p[m]=q;e[m]=0;
     while(a%q==0){e[m]++;om++;a/=q;}
     tau*=2*e[m]+1;m++;
   }
   if(m<3||om<6||(m==3&&om<10)||(m==4&&om<7))continue;
   if(tau/(2*e[m-1]+1)<2*p[m-1]-1)continue;
   k=1;countk=0;sq=L(n)*n;choices(0,(tau+1)/2);
   if(countk){++u;peak=max(peak,countk);}
 }
 fprintf(stderr,"tested %lld cases %lld sides %d peak %d\n",cases,admit,u,peak);
 return 0;
}
