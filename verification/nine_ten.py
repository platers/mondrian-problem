"""Enumerate all admissible six-vertex low-rank possibilities for nine and ten tiles.
No numerical estimates. Rational Groebner bases and univariate factorization.
Requires SymPy. See Fixed-counts.pdf.
"""
if not __debug__: raise SystemExit("Run without -O")
from itertools import combinations
import sympy as S
x,y,z,w=S.symbols('x y z w')
p=[0,x,y,z,w,1]
all_edges=set(combinations(range(6),2))-{(0,5)}
def cand(k):
    for F in combinations(sorted(all_edges-{(0,1),(4,5)}),14-k):
        R=tuple(sorted((5-j,5-i) for i,j in F))
        if R<=F:continue
        E=all_edges-set(F)
        ns=[{a for a in range(6) if tuple(sorted((v,a))) in E} for v in range(6)]
        if len(ns[0])<2 or len(ns[-1])<2:continue
        if any(len(ns[i])<3 or min(ns[i])>=i or max(ns[i])<=i for i in range(1,5)):continue
        if any(ns[i]==ns[i+1] for i in range(1,4)):continue
        yield F,E
def polys(E):
    g={(l,j):p[j]-p[l] for l,j in E}
    return [S.together(sum((1 if l==i else -1)/v for (l,j),v in g.items() if i in (l,j))-{0:len(E),5:-len(E)}.get(i,0)).as_numer_denom()[0] for i in range(6)]
from itertools import product
from collections import Counter
from check import check

def roots(g,v):
    assert g.free_symbols=={v}
    for f,_ in S.factor_list(g,v)[1]:
        if S.degree(f,v)<=2:
            rs=S.solve(f,v)
            assert len(rs)==S.degree(f,v)
            for r in rs:
                assert r.is_real is not None
                if r.is_real and bool(r>0) and bool(r<1):yield r

def core(N,P):
    X=[S.Integer(0),(37*N-P)/144,(33*N+P)/108,(107*N-P)/144,(75*N+P)/108,N]
    E=[(1,4),(0,1),(1,2),(1,3),(3,4),(4,5),(0,2),(2,3),(3,5)]
    H=[(27*N-P)/70,(37*N+P)/70,(P-3*N)/35,8*N/35,(P+3*N)/35,
       (33*N+P)/70,(33*N-P)/70,(27*N+P)/70,(37*N-P)/70]
    Y=[0,0,H[0]+H[3],H[0],H[0],0,H[1],H[0]+H[3],H[0]+H[4]]
    return [(X[a],Y[i],X[b]-X[a],H[i]) for i,(a,b) in enumerate(E)]

r249=S.sqrt(249)
real=core(S.Integer(1),r249)
assert all(S.expand(a*b)==S.Rational(1,9) for _,_,a,b in real)
allowed=[frozenset(S.expand(row[i]) for row in real) for i in [2,3]]

def calc(k):
    count=Counter()
    for F,E in cand(k):
        count['graphs']+=1
        choices=[]
        G=polys(E)
        for v in [x,y,z,w]:
            vs=[a for a in [x,y,z,w] if a!=v]+[v]
            gb=S.groebner(G,*vs,order='grevlex',domain=S.QQ)
            assert gb.is_zero_dimensional
            choices.append(list(roots(gb.fglm(order='lex')[-1],v)))
            if not choices[-1]:break
        if not choices[-1]:continue
        for r in product(*choices):
            if not all(bool(a<=b) for a,b in zip(r,r[1:])):continue
            X=[0,*r,1]
            widths=[S.expand(X[j]-X[i]) for i,j in E]
            if 0 in widths or len(set(widths))<k:continue
            if any(S.expand(g.subs(dict(zip([x,y,z,w],r))))!=0 for g in G):continue
            # Different quadratic fields cannot fit a common two-dimensional Q-span.
            fields={a for val in r for a in val.atoms(S.Pow) if a.exp==S.Rational(1,2)}
            if len(fields)>1:
                assert fields in [{S.sqrt(21),S.sqrt(105)},{S.sqrt(10),S.sqrt(130)}]
                count['mixed fields']+=1
                continue
            assert k==9 and frozenset(widths) in allowed
            count['nine-tile core']+=1
    print(k,dict(count))
    assert count==({'graphs':47,'mixed fields':1,'nine-tile core':2} if k==9 else {'graphs':98,'mixed fields':1})

def asints(boxes):
    assert all(S.sympify(x).is_Integer for row in boxes for x in row)
    return [tuple(map(int,row)) for row in boxes]

def test():
    T,U=S.symbols('T U')
    factors=[S.expand(a*b).coeff(U,2) for _,_,a,b in core(T,U)]
    assert max(factors)-min(factors)==S.Rational(1,1440)
    # Core of seven stretched to 960 t by 945 t, below a 120 t high strip.
    from check import pell
    p,t=13,3
    for i in range(40):
        n=1080*t
        _,seven=pell(p,t,7)
        boxes=[(960*x//105,945*y//105,960*a//105,945*b//105) for x,y,a,b in seven]
        assert all(x%7==0 and a%7==0 for x,y,a,b in seven)
        boxes.extend([(0,945*t,960*t,135*t),(960*t,0,120*t,n)])
        assert check(n,boxes)==23040
        if not i:print('Nine tiles',n,boxes)
        p,t=170*p+741*t,39*p+170*t
    s,t=2388,454
    for i in range(40):
        assert 3*s*s-83*t*t==4
        n=S.Integer(560*t)
        boxes=[(9*x/10,y,9*a/10,b) for x,y,a,b in core(n,S.Integer(1680*s))]
        boxes.append((9*n/10,S.Integer(0),n/10,n))
        assert check(int(n),asints(boxes))==2352
        if not i:print('Ten tiles',n,asints(boxes))
        pure=core(S.Integer(2520*t),S.Integer(7560*s))
        assert check(2520*t,asints(pure))==52920
        # Eleven pieces. Rescale the 9-tile core and complete with two strips.
        n=S.Integer(6160*t)
        eleven=[(S.Rational(9,10)*x,S.Rational(10,11)*y,S.Rational(9,10)*a,S.Rational(10,11)*b) for x,y,a,b in core(n,S.Integer(18480*s))]
        eleven.extend([(9*n/10,S.Integer(0),n/10,10*n/11),(S.Integer(0),10*n/11,n,n/11)])
        assert check(int(n),asints(eleven))==258720
        if not i:print('Eleven tiles',n,asints(eleven))
        s,t=8553815*s+83*542076*t,3*542076*s+8553815*t
    print("Verified 40 instances of each of four Pell families.")
test()
for K in [9,10]:calc(K)
