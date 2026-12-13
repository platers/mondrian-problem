// Take 25 shapes with one side indivisible by five. By transposition the
// smaller of the two groups can be placed horizontally.
#include "larger.hpp"
struct Test:Screen {
  M a[8],b[8];
  struct Row{M r,l;U c,d;};
  struct Bag{U a,b;vector<Row> rows;};
  vector<Bag> index[22*16*9];
  bool possible2[1024];
  int sig(M r,M l,bool flip){
    int key=0;
    for(int i=0;i<4;i++)key+=((bitcount((r&a[i])|(l&b[i]))&1)<<i);
    for(int i:{4,5}){
       int n=bitcount((r&a[i])|(l&b[i]));
       key=key*3+(flip?63-n:n)%3;
    }
    int c=bitcount((r&a[6])|(l&b[6]));
    if(c>21)return -1;
    return key*22+(flip?21-c:c);
  }
  long long boards=0,raw=0,hits=0,pass2=0,pass3=0;
  void work(int size,int j,int count){
    assert(size==5||size==10);
    start();
    for(int i=0;i<7;i++){
       int idx=i==6?F[7].g:i<4?F[2].g+i:F[3].g+i-4;
       a[i]=G[idx].a;b[i]=G[idx].b;
    }
    possible2[0]=true;
    for(M u=F[2].z;u;u=(u-1)&F[2].z)possible2[compressed(u,2)]=testcycle(F[2].g,u);
    vector<M> cuts;
    for(M z:F[5].big)if(bitcount(z)==size)cuts.push_back(z);
    sort(cuts.begin(),cuts.end());
    cerr<<"choices "<<cuts.size()<<endl;
    map<M,vector<M>> ready;
    M s;
    while(cin>>s){
       assert(bitcount(s)==42&&!(s&~full));
       ++boards;
       if(bitcount(s&F[5].z)==25)ready[s&~F[5].z].push_back(s&F[5].z);
    }
    assert(cin.eof()&&boards==2475816);
    cerr<<ready.size()<<" groups\n";
    int jobId=0;
    assert(ready.size()==171);
    for(auto &job:ready){
      if((jobId++)%count!=j)continue;
      M central=job.first;
      for(auto&v:index)v.clear();
      for(M rest:{central}){
        assert(bitcount(rest)==17);
        for(M r=rest;;r=(r-1)&rest){
          ++raw;M l=rest^r;int c=sig(r,l,false);assert(c>=0);
          U a=bin(r,l,2),b=bin(l,r,2);
          auto&v=index[c];int i=0;
          while(i<int(v.size())&&(v[i].a!=a||v[i].b!=b))++i;
          if(i==int(v.size()))v.push_back({a,b,{}});
          v[i].rows.push_back({r,l,bin(r,l,3),bin(l,r,3)});
          if(!r)break;
        }
      }
      for(M chosen:job.second)for(M cut:cuts){
        if(cut&~chosen)continue;
        if(size==10&&!can5(compressed(chosen^cut,5)))continue;
        M x=(chosen&F[5].rev)^cut,y=chosen^x;
        assert(bin(x,y,5)==compressed(cut,5));
        int need=sig(x,y,true);if(need<0)continue;
        U a=bin(x,y,2),b=bin(y,x,2),c=bin(x,y,3),d=bin(y,x,3);
        for(auto&z:index[need]){
           hits+=z.rows.size();
           if(!possible2[a|z.a]||!possible2[b|z.b])continue;
           pass2+=z.rows.size();
           for(auto&row:z.rows){
             if(!can3(c|row.c)||!can3(d|row.d))continue;
             pass3++;
             M r=x|row.r,l=y|row.l;
             if((pass3&65535)==1){assert(sig(r,l,false)==21);assert(code(r,l,true)==0);}
             cout<<r<<" "<<l<<" 0\n";
           }
        }
      }
      cerr<<"done "<<jobId-1<<" hits "<<hits<<" odd "<<pass2<<" three "<<pass3<<endl;
    }
    cerr<<"boards "<<boards<<" raw "<<raw<<" hits "<<hits<<" odd "<<pass2<<" three "<<pass3<<" cpu "<<double(clock())/CLOCKS_PER_SEC<<endl;
  }
};
int main(int argc,char**argv){assert(argc==4);ios::sync_with_stdio(false);cin.tie(nullptr);auto t=make_unique<Test>();t->work(atoi(argv[1]),atoi(argv[2]),atoi(argv[3]));}
