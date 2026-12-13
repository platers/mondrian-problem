"""Compare every normalised solution modulo 29 before lifting on the sample."""
import hashlib, subprocess, sys, tempfile
from pathlib import Path
assert __debug__
plantri=Path(sys.argv[1]).resolve()
root=Path(__file__).resolve().parent
def replace(s,old,new):
    assert s.count(old)==1,old
    return s.replace(old,new)
report=r'''cout<<nGraphs<<" "<<s<<" "<<t<<" ";
 for(int i=0;i<n;i++)cout<<char('a'+color[i]);cout<<"\n";return false;'''
a=(root/'../order26/order26.cpp').read_text()
a=replace(a,'k==26','k==27')
a=replace(a,'i==s?26:i==t?3:0','i==s?27:i==t?2:0')
a=replace(a,'if(i!=k-1)F*=i;prepare();','F*=i;')
a=replace(a,' ++nLifts;', ' ++nLifts;'+report)
b=(root/'edge.cpp').read_text()
b=replace(b,' if(!inverseJacobian(J)){++nSings;return true;}',report)
b=replace(b,'F*=i;prepare();','F*=i;')
sample=b''
for v,part in ((14,'2/72'),(15,'0/216')):
    with subprocess.Popen([plantri,'-pa','-e28',str(v),part],stdout=subprocess.PIPE,stderr=subprocess.DEVNULL)as p:
        sample+=b''.join(p.stdout.readline()for _ in range(3000))
        p.stdout.close()
assert hashlib.sha256(sample).hexdigest()=='7492dcb88966b183d005c5922fecdca97adfc90615bb6174637bd04537a68d77'
out=[]
with tempfile.TemporaryDirectory()as tmp:
    for name,code in [('fixed',a),('free',b)]:
        f=Path(tmp)/name
        f.with_suffix('.cpp').write_text(code)
        subprocess.run(['c++','-std=c++17','-O3','-march=native',f.with_suffix('.cpp'),'-o',f],check=True)
        run=subprocess.run([f,'29'],input=sample,stdout=subprocess.PIPE,check=True)
        data=sorted(run.stdout.splitlines(keepends=True))
        assert len(data)==54623 and hashlib.sha256(b''.join(data)).hexdigest()=='05c162f8e6aa37747b7d671f55220cd97ac040caa96e2501e77b65fcd2990af8'
        out.append(data)
assert out[0]==out[1]
print('All 54,623 normalised solutions agree.')
