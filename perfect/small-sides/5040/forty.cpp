#include "l42.hpp"
struct Forty : Supports {
  // 7 divides exactly one dimension. Start with every available width
  // avoiding 7. Flip zero or seven. Delete eight of the unflipped tiles.
  vector<vector<M>> table;
  M base;
  int offset[5][1024];
  bool add(M z){
    if((which++)%parts!=part)return false;
    M r=base^z;
    int key=0;
    for(auto &d:digits){
       int cnt=bitcount((r&d.a)|(~r&d.b));
       key+=d.base*((cnt+d.p-d.need)%d.p);
    }
    table[key].push_back(z);
    return false;
  }
  bool holes(M avail,M z,int left){
    if(!left){
      ++vis;
      if(vis%20000000==0)log();
      M r=z&base;
      for(M u:table[code(r,z^r)])if(!(z&u)){
        ++paired;
        M w=(base^u)&~z;
        if(test(w,(full^z)^w))return true;
      }
      return false;
    }
    while(bitcount(avail)>=left){
       M a=avail&-avail;avail^=a;
       if(holes(avail,z|a,left-1))return true;
    }
    return false;
  }
  bool run(){
    assert(m==50&&F[7].z==full);
    base=full^F[7].rev;table.resize(keys);
    add(0);for(M z:small)add(z);
    return holes(full,0,8);
  }
};
int main(int argc,char**argv){
  Forty s;s.n=5040;s.k=42;s.A=604800;
  if(argc>2){s.part=atoi(argv[1]);s.parts=atoi(argv[2]);}
  s.prepare();bool f=s.run();s.log();
  cout<<s.n<<" "<<s.k<<" "<<s.part<<" "<<s.parts<<" "<<s.vis<<" "<<s.which<<" "<<s.nodes<<" "<<s.sets<<" "<<s.lines<<" "<<s.states<<" "<<s.pc<<" "<<(f?"open":"excluded")<<endl;
}
