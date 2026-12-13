"""Generate 2-connected simple planar graphs with up to 15 edges."""
import sys,subprocess,itertools,math
from collections import defaultdict

def key(E,v):
    links=[[]for i in range(v)]
    for a,b in E:links[a].append(b);links[b].append(a)
    heavy=[i for i,s in enumerate(links)if len(s)>2]
    if not heavy:return ('cycle',v)
    paths=[]
    for u in heavy:
        for t in links[u]:
            a=u;d=1
            while len(links[t])==2:
                b,c=links[t];a,t=t,c if a==b else b;d+=1
            assert u!=t
            if u<t:paths.append((u,t,d))
    assert sum(d for a,b,d in paths)==len(E)
    groups=defaultdict(list)
    for u in heavy:groups[tuple(sorted(d for a,b,d in paths if u in (a,b)))].append(u)
    # Retaining extra representatives is safe.
    if math.prod(math.factorial(len(s))for s in groups.values())>100:
        return ('raw',tuple(sorted(E)))
    def code(h):
        q={a:i for i,a in enumerate(itertools.chain.from_iterable(h))}
        return tuple(sorted((min(q[a],q[b]),max(q[a],q[b]),d)for a,b,d in paths))
    return min(code(h)for h in itertools.product(*(itertools.permutations(groups[k])for k in sorted(groups))))

def generate(m,plantri):
    assert 4<=m<=15
    last={}
    for v in range(3,m+1):
        if v==3:
            D={'triangle':frozenset([(0,1),(1,2),(0,2)])}
        elif v<=2*m//3:
            f=subprocess.check_output([plantri,'-pc2m2a',f'-e{v}:{min(m,3*v-6)}',str(v)],text=True)
            D={}
            for line in f.splitlines():
                n,T=line.split()
                assert int(n)==v
                E=frozenset((a,ord(b)-97) for a,L in enumerate(T.split(',')) for b in L if a<ord(b)-97)
                assert v<=len(E)<=m
                D[key(E,v)]=E
        else:
            D={}
            for E in last.values():
                if len(E)==m:continue
                for a,b in E:
                    E2=E|{(a,v-1),(b,v-1)}
                    if len(E2)<=m:D[key(E2,v)]=E2
                    E2=E2-{(a,b)}
                    D[key(E2,v)]=E2
        print('order',v,len(D),sum(len(E)==m for E in D.values()),file=sys.stderr)
        for E in D.values():
            if len(E)==m:
                T=[[]for i in range(v)]
                for a,b in E:T[a].append(b);T[b].append(a)
                print(v,','.join(''.join(chr(97+a)for a in sorted(L))for L in T))
        last=D
if __name__=='__main__':generate(int(sys.argv[1]),sys.argv[2])
