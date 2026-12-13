// Compile on its own. Regenerate the shapes using the census routine.
#define main countAll
#include "census.cpp"
#undef main
#include <array>
#include <cinttypes>
#include <cstdlib>
#include <tuple>
using namespace std;
constexpr int MAX=650;
int dom[MAX]; // 1 smaller width, 2 larger width, 4 unused
struct Choice{int i,left;};
struct Class{
 vector<Choice> tiles;
 int mod,lower,res,lo,hi;
 bool central;
 int cap,need,lmax,rmax,lf,rf;
 bool count(int floor,int ceil,bool update,bool &changed){
    if(!update){
       cap=need=lmax=rmax=lf=rf=0;
       for(auto t:tiles){
          int v=dom[t.i];
          if(!v)return false;
          if(v==4)continue;
          cap++;
          if(v&t.left)lmax++;
          if(v&(3^t.left))rmax++;
          if(!(v&4)){need++;lf+=v==t.left;rf+=v==(3^t.left);}
       }
    }
    int bottom=max({lower,need,floor}),top=min(ceil,cap);
    lo=k+1;hi=-1;
    int lowL=k+1,highL=-1,lowR=k+1,highR=-1;
    if(central){
        lo=bottom+(res+mod-bottom%mod)%mod;
        hi=top-(top+mod-res)%mod;
    }else{
       // Both exact width classes have residue zero for unequal exponents.
       int a=lf+(mod-lf%mod)%mod,b=rf+(mod-rf%mod)%mod;
       int c=lmax-lmax%mod,d=rmax-rmax%mod;
       if(a>c||b>d)return false;
       lo=max(a+b,bottom+(mod-bottom%mod)%mod);
       hi=min(c+d,top-top%mod);
       lowL=max(a,lo-d);highL=min(c,hi-b);
       lowR=max(b,lo-c);highR=min(d,hi-a);
    }
    if(lo>hi)return false;
    if(!update)return true;
    for(auto t:tiles){
        int i=t.i,u=dom[i],z=u;
        if(u==4)continue;
        if(lo==cap)z&=3;
        if(hi==need&&(u&4))z&=4;
        if(!central){
           int l=t.left,r=3^l;
           if(highL==lf&&u!=l)z&=~l;
           if(highR==rf&&u!=r)z&=~r;
           if(lowL==lmax&&(u&l))z&=l;
           if(lowR==rmax&&(u&r))z&=r;
        }
        if(!z)return false;
        if(u!=z)dom[i]=z,changed=true;
    }
    return true;
 }
};
struct Prime{
 vector<Class> classes;
 int q;
 bool reduce(bool &changed){
     int mn=0,mx=0;
     for(auto &s:classes){
        if(!s.count(0,k,false,changed))return false;
        mn+=s.lo;mx+=s.hi;
     }
     if(mn>k||mx<k)return false;
     for(auto &s:classes){
        if(!s.count(k-(mx-s.hi),k-(mn-s.lo),true,changed))return false;
     }
     return true;
 }
};
vector<Prime> rules;
int valuations[MAX][2][12];
bool prepare(){
  sq=L(n)*n; A=sq/k;
  int u=n;m=0;
  for(int z=2;u>1;z++)if(u%z==0){
    p[m]=z;f[m]=vp(A,z);e[m]=vp(n,z);
    while(u%z==0)u/=z;
    m++;
  }
  pool.clear();lengths(0,1);
  assert(pool.size()<MAX);
  fill(dom,dom+pool.size(),7);
  rules.clear();
  bool fixed=false;
  for(int j=m-1;j>=0;j--){
     int q=p[j],z=f[j];
     Prime rule;rule.q=q;
     for(int t=0;t*2<=z;t++){
         Class c{};c.mod=q;c.central=t*2==z;
         c.lower=t==0?(q==2?4:q):0;
         c.res=t==e[j]?k%q:0;
         assert(!c.res||c.central);
         rule.classes.push_back(c);
     }
     for(int i=0;i<pool.size();i++){
        auto t=pool[i];
        int a=vp(t.a,q),b=z-a;
        valuations[i][0][j]=a;valuations[i][1][j]=b;
        rule.classes[min(a,b)].tiles.push_back({i,a<b?1:2});
     }
     auto &outer=rule.classes.front().tiles;
     int unit=q==2?4:q;
     if(!fixed&&z&&min<int>(k,outer.size())<2*unit){
        fixed=true;
        for(auto t:outer)dom[t.i]&=4|t.left;
     }
     rules.push_back(std::move(rule));
  }
  return true;
}
long long drops=0;
bool seams(bool&changed){
 for(int j=0;j<m;j++)if(f[j]){
    int q=p[j];
    auto &outer=rules[m-1-j].classes.front().tiles;
    for(int axis:{0,1}){
       // For a given axis, every eligible label has a unique orientation.
       int cnt[12]={},first[12]={},next[12]={},high[12]={};
       for(auto t:outer){
           int orient=axis?3^t.left:t.left;
           if(!(dom[t.i]&orient))continue;
           int *v=valuations[t.i][t.left-1];
           for(int r=0;r<m;r++)if(v[r]){
              if(v[r]>high[r])cnt[r]=0,high[r]=v[r];
              if(v[r]==high[r]){
                 if(!cnt[r])first[r]=t.i;
                 else if(cnt[r]==1)next[r]=t.i;
                 cnt[r]++;
              }
           }
       }
       for(int r=0;r<m;r++)if(cnt[r]&&cnt[r]<=2){
          int a=first[r],b=next[r];
          auto width=[q](int i){auto t=pool[i];return t.a%q?t.a:t.b;};
          int x=width(a),y=width(b);
          if(cnt[r]==2){
             L h=A/x,g=A/y;int z=p[r];
             while(h%z==0)h/=z,g/=z;
             if(((x+y)%q==0&&(h-g)%z==0)||((x-y)%q==0&&(h+g)%z==0))continue;
          }
          for(int i:{a,cnt[r]==1?a:b}){
             int orientation=(pool[i].a%q?1:2);
             if(axis)orientation=3^orientation;
             if(dom[i]&orientation){
                dom[i]^=orientation;changed=true;++drops;
                if(!dom[i])return false;
             }
          }
       }
    }
 }
 return true;
}
bool test(bool edge){
 bool changed=true;
 while(changed){
   changed=false;
   for(auto &rule:rules)if(!rule.reduce(changed))return false;
   if(!changed&&edge&&!seams(changed))return false;
 }
 return true;
}
int main(int argc,char**argv){
 int h;long long totals[3]={};int last=0,nside=0;
 while(scanf("%d%d%d",&n,&k,&h)==3){
   prepare();assert(h==int(pool.size()));
   totals[0]++;
   if(!test(false))continue;
   totals[1]++;
   if(argc==1&&!test(true))continue;
   if(last!=n)nside++,last=n;
   totals[2]++;
   printf("%d %d %d\n",n,k,h);
 }
 fprintf(stderr,"input %lld after counts %lld after edges %lld sides %d orientation removals %lld\n",totals[0],totals[1],totals[2],nside,drops);
}
