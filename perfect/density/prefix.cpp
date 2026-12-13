// Upper bound on the density of sides whose least successful divisor
// has largest prime <= B. Integer rounding always favors the upper bound.
#include <cstdio>
#include <map>
#include <cstdlib>
#include <algorithm>
#include <cassert>
#include <vector>
#include <numeric>
using namespace std;
using L=long long;
using I=__int128_t;
constexpr L scale=1000000000000000LL;
L M,B;
L seen,possible;
vector<int> ps,f,ex;
vector<L> divs;
vector<bool> keep;
void rec(L z,int i,L up){
 if(z>up)return;
 if(i==int(f.size())){divs.push_back(z);return;}
 for(int j=0;j<=2*ex[i]&&z<=up;j++,z*=f[i])rec(z,i+1,up);
}
// No very large lists are needed. For the rare highly composite cases
// we are free to give up on filtering and count them toward the bound.
// Project each possible p-free class to the opposite lengths.
// For small lists find the union of the supports of signed relations.
#include <array>
#include <unordered_map>
constexpr int limit=13;
using Key=array<L,limit+2>;
struct Hash {
 size_t operator()(const Key& k)const{
    size_t r=0;for(L a:k){if(!a)break;r=r*1315423911u+unsigned(a);}return r;
 }
};
unordered_map<Key,int,Hash> cache;
struct Signs{L sum;int mask,size;};
int generate(Signs q[],int i,int end,Key &k){
 q[0]={0,0,0};
 int len=1;
 for(int j=i;j<end;j++){
   for(int t=0;t<len;t++){
      auto z=q[t];
      q[t+len]={z.sum+k[j+2],z.mask|(1<<j),z.size+1};
      q[t+2*len]={z.sum-k[j+2],z.mask|(1<<j),z.size+1};
   }
   len*=3;
 }
 return len;
}
int signedMasks(Key&k,int p,int n){
 k[0]=p;k[1]=n;
 auto it=cache.find(k);if(it!=cache.end())return it->second;
 Signs left[729],right[2187];
 int l=generate(left,0,n/2,k),r=generate(right,n/2,n,k),out=0;
 auto less=[](Signs a,Signs b){return a.sum<b.sum;};
 sort(left,left+l,less);sort(right,right+r,less);
 for(int i=0,j=0;i<l&&out<(1<<n)-1;i++){
   while(j<r&&right[j].sum<left[i].sum)j++;
   for(int a=j;a<r&&right[a].sum==left[i].sum;a++){
     int c=left[i].size+right[a].size;
     if(c<3||c>n-n%p||(p==2&&c%2))continue;
     out|=left[i].mask|right[a].mask;
   }
 }
 if(cache.size()<120000)cache.emplace(k,out);
 return out;
}
bool cycleTest(L n,L k,L a,int hits,int *hi,int *num,L *widths){
 int count=f.size();
 int removed=0;bool gone[852]={};
 for(int i=0;i<count;i++){
   if(!hi[i]||num[i]>limit)continue;
   int p=f[i],c=0,idx[limit];
   Key key={};
   L g=0;
   for(int j=0;j<hits;j++){
     L w=widths[j],h=a/w;
     if(w%p&&h%p)assert(false);
     if(w%p||h%p){
       assert(c<limit);
       idx[c]=j;
       L d=(w%p?h:w);
       g=gcd(g,d);
       key[c+2]=d;c++;
     }
   }
   assert(c==num[i]);
   for(int j=0;j<c;j++)key[j+2]/=g;
   int ok=signedMasks(key,p,c);
   if(__builtin_popcount(ok)<p)return false;
   for(int j=0;j<c;j++)if(!(ok>>j&1)&&!gone[idx[j]]){
     gone[idx[j]]=true;++removed;
   }
 }
 if(hits-removed<k)return false;
 for(int i=0;i<count&&removed;i++){
    int p=f[i],avail=num[i];
    for(int j=0;j<hits;j++)if(gone[j]&&(widths[j]%p||a/widths[j]%p))avail--;
    if(avail<(p==2?4:p))return false;
 }
 return true;
}

bool eligible(L n,L d){
 if(d>1700)return true;
 divs.clear();rec(1,0,n);
 sort(divs.begin(),divs.end());
 L nn=n*n;
 for(L k:divs){
    if(k<24||k<f.back())continue;
    if(k==24){if(n%4435200==0)return true;continue;}
    if(k==25){if(n%110880000==0)return true;continue;}
    if(2*k>d+1)break;
    L a=nn/k;
    int u=1;
    for(int p:f){
       int e=0;while(a%p==0)a/=p,e++;
       u*=e+1;
    }
    if(u+1<2*k)continue;
    a=nn/k;
    auto lo=lower_bound(divs.begin(),divs.end(),(n+k-1)/k);
    L widths[852];int hits=0;int free[32]={};
    int hist[32][64]={};int hi[32]={};
    for(int i=0;i<int(f.size());i++){
       int x=f[i];L z=a;while(z%x==0)z/=x,hi[i]++;
    }
    for(auto it=lo;it!=divs.end();it++){
       L x=*it;if(x*x>a)break;
       if(a%x)continue;
       assert(hits<852);widths[hits++]=x;
       for(int i=0;i<int(f.size());i++)
          {
            int p=f[i],j=0;L z=x;
            while(z%p==0)z/=p,j++;
            hist[i][j]++;hist[i][hi[i]-j]++;
            if(j==0||j==hi[i])free[i]++;
          }
    }
    if(hits<k)continue;
    bool ok=true;
    for(int i=0;i<int(f.size());i++){
        int p=f[i];if(free[i]<(p==2?4:p)){ok=false;break;}
        int sum=0;
        for(int j=0;j<=hi[i];j++){
            int z=hist[i][j],w=j==ex[i]?(2*k)%p:0;
            if(z<w)ok=false;
            sum+=z-(z+p-w)%p;
        }
        if(sum<2*k)ok=false;
    }
    if(ok && cycleTest(n,k,a,hits,hi,free,widths))return true;
 }
 return false;
}
// Count the surviving prefixes by their divisor count D. Each entry
// is a lower bound on a sum of reciprocals in units of 1/scale.
map<int,L> live;
void sum(L n,int after,int D){
 if(n>1&&!keep[n])live[D]+=scale/n;
 for(int i=after;i<int(ps.size())&&(n>1||i==0);i++){
   int p=ps[i];if(n*p>M)break;
   int e=0;
   for(L t=n*p;t<=M;t*=p){e++;sum(t,i+1,D*(2*e+1));}
 }
}
void numbers(L n,int d,int cnt,int after){
 if(n>1){
   seen++;
   if(!keep[n]&&n>=5040&&cnt>=6&&d+1>=48&&2*f.back()<=d/(2*ex.back()+1)+1&&eligible(n,d)){
      possible++; if(!keep[n])for(L z=n;z<=M;z+=n)keep[z]=1;
   }
 }
 for(int i=after;i<int(ps.size())&&(n>1||i==0);i++){
    int p=ps[i];if(n*p>M)break;
    f.push_back(p);ex.push_back(0);
    for(L t=n*p;t<=M;t*=p){
        int e=++ex.back();
        numbers(t,d*(2*e+1),cnt+e,i+1);
    }
    ex.pop_back();f.pop_back();
 }
}
int main(int argc,char**argv){
 B=atoll(argv[1]);M=atoll(argv[2]);assert(3<=B&&B<=151&&5040<=M&&M<=2500000000LL);
 for(int p=2;p<=B;p++){
   int j=2;while(p%j)j++;if(j==p)ps.push_back(p);
 }
 keep.resize(M+1);numbers(1,1,0,0);
 sum(1,0,1);
 for(auto [D,w]:live)printf("%d %lld\n",D,w);
 fprintf(stderr,"B %lld M %lld even %lld marked generators %lld units %lld\n",B,M,seen,possible,scale);
 return 0;
}
