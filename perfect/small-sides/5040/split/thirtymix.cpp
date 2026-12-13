// Take 30 shapes with one side indivisible by five. By transposition the
// smaller of the two groups can be placed horizontally.
#include "larger.hpp"
struct Test:Screen {
  M a[8],b[8];
  vector<M> buckets[22*16*9];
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
  void work(int size){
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
       if(bitcount(s&F[5].z)==30)ready[s&~F[5].z].push_back(s&F[5].z);
    }
    assert(cin.eof()&&boards==2475816);
    cerr<<ready.size()<<" groups\n";
    for(auto &job:ready){
      M rest=job.first;
      assert(bitcount(rest)==17||bitcount(rest)==12);
      for(auto&v:buckets)v.clear();
      for(M r=rest;;r=(r-1)&rest){
        ++raw;int c=sig(r,r^rest,false);assert(c>=0);
        buckets[c].push_back(r);
        if(!r)break;
      }
      for(M chosen:job.second)for(M cut:cuts){
        if(cut&~chosen)continue;
        M x=(chosen&F[5].rev)^cut,y=chosen^x;
        assert(bin(x,y,5)==compressed(cut,5));
        int need=sig(x,y,true);if(need<0)continue;
        for(M z:buckets[need]){
           hits++;M r=x|z,l=y|(rest^z);
           if(!possible2[bin(r,l,2)]||!possible2[bin(l,r,2)])continue;
           pass2++;
           if(!can3(bin(r,l,3))||!can3(bin(l,r,3)))continue;
           pass3++;
           assert(sig(r,l,false)==21);
           assert(code(r,l,true)==0);
           cout<<r<<" "<<l<<" 0\n";
        }
      }
    }
    cerr<<"boards "<<boards<<" raw "<<raw<<" hits "<<hits<<" odd "<<pass2<<" three "<<pass3<<" cpu "<<double(clock())/CLOCKS_PER_SEC<<endl;
  }
};
int main(int argc,char**argv){assert(argc==2);ios::sync_with_stdio(false);auto t=make_unique<Test>();t->work(atoi(argv[1]));}
