#include "wide.hpp"
#include <sstream>
int main(int argc,char**argv){
 Solver s;s.n=atoi(argv[1]);s.k=atoi(argv[2]);s.A=s.n*s.n/s.k;s.init();s.cap=1000000000;
 int p=s.n==5880?7:11;
 auto search=[&](){
    if(argc==3)return s.choose(s.full,0,s.m-s.k);
    int q=1;while(s.A%(q*p)==0)q*=p;
    vector<int> factors;
    for(int a=q;a<=s.n;a+=q)if(s.A%a==0&&s.A/a<=s.n)factors.push_back(a);
    string line;
    while(getline(cin,line)){
       istringstream row(line);int n,k;M mask;
       row>>n>>k>>mask;assert(row);
       if(n!=s.n||k!=s.k)continue;
       M r=0,l=0,central=0;
       auto index=[&](int w){
          int h=s.A/w;
          int j=find(s.t.begin(),s.t.end(),T{min(w,h),max(w,h)})-s.t.begin();
          assert(j<s.m);return M(1)<<j;
       };
       for(M a=mask;a;a&=a-1){
          int x=factors.at(__builtin_ctzll(a));
          (x<s.A/x?r:l)|=index(x);
       }
       int x;
       while(row>>x)central|=index(x);
       assert(bitcount(r|l)==p && bitcount(central|r|l)==k&&!(central&(r|l)));
       ++s.which;
       if(s.orient(central,r,l))return true;
    }
    assert(cin.eof()&&s.which>0);return false;
 };
 bool open=search();
 cout<<s.n<<" "<<s.k<<" "<<s.which<<" "<<s.nodes<<" "<<s.sets<<" "<<s.lines<<" "<<s.states<<" "<<s.pc<<" "<<(open?"open":"excluded")<<endl;
}
