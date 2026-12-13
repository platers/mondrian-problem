"""Exact check of the wall-network elimination in Fixed-counts.pdf.
Use Python 3 and SymPy 1.14.0. All equalities are polynomial identities over Q.
"""
from itertools import combinations
import sympy as S

x,y,z=S.symbols("x y z")
r=S.sqrt(19)
p=[0,x,y,z,1]
all_edges=set(combinations(range(5),2))-{(0,4)}
def candidates(k):
    for F in combinations(sorted(all_edges-{(0,1),(3,4)}),9-k):
        if tuple(sorted((4-j,4-i) for i,j in F))<F: continue
        E=all_edges-set(F)
        if any(sum(a in e for e in E)<(2 if a in (0,4) else 3) for a in range(5)):continue
        print("missing",F,end=" -> ")
        if tuple(sorted((4-j,4-i) for i,j in F))==F:
            print("reflection symmetry")
            continue
        neighbors=lambda v: {a for a in range(5) if tuple(sorted((v,a))) in E}
        if any(j==i+1 and neighbors(i)==neighbors(j) for i,j in combinations(range(1,4),2)):
            print("identical neighbors")
            continue
        yield F,E

def polys(E):
    gaps={e:p[e[1]]-p[e[0]] for e in E}
    vals=[]
    for i in range(5):
        val=sum((1 if l==i else -1)/g for (l,j),g in gaps.items() if i in (l,j))
        val-={0:len(E),4:-len(E)}.get(i,0)
        vals.append(S.together(val).as_numer_denom()[0])
    return vals

tables=[
 [(7-r)/15,S.Rational(2,5),(7+r)/15],
 [(8-r)/21,(13-r)/21,(7+r)/14]
]
bad=[[(7+r)/15,S.Rational(2,5),(7-r)/15],[S.Rational(2,7),S.Rational(16,21),S.Rational(2,7)],
     [(8+r)/21,(13+r)/21,(7-r)/14],[S.Rational(1,5),S.Rational(4,5),S.Rational(1,2)]]
quartic=512*x**4-824*x**3+423*x**2-80*x+5
assert S.Poly(quartic,x,modulus=7).is_irreducible
assert S.rem(x**49-x,quartic,x,modulus=7)==-x**3-3*x**2-2
B=-64*x**3+95*x**2-41*x+5
C=(256*x**3-380*x**2+160*x-15)/3
rec=S.invert(8*x,quartic)
assert S.Matrix([[a.coeff(x,i) for i in range(4)] for a in [S.Integer(1),x,B,rec]]).det()!=0
for k in [7,8]:
    count=0
    for F,E in candidates(k):
        i=count
        count+=1
        order=[x,y,z] if k==7 else [z,y,x]
        gb=S.groebner(polys(E),*order,order="lex",domain=S.QQ)
        print([S.factor(poly) for poly in gb])
        if k==7:
            assert len(gb)==3 and S.degree(gb[2],z)==3
            assert S.degree(gb[0],x)==S.degree(gb[1],y)==1
            assert gb[0].diff(x)==1 and gb[1].diff(y)==1 and not gb[0].has(y) and not gb[1].has(x)
            for row in [tables[i]]+bad[2*i:2*i+2]:
                coords=dict(zip([x,y,z],row))
                assert all(S.simplify(a.subs(coords))==0 for a in gb)
                assert bool(row[0]<row[1]<row[2])==(row==tables[i])
            gaps=[S.simplify((p[j]-p[l]).subs(dict(zip([x,y,z],tables[i])))) for l,j in E]
            if i==0: widthset=set(gaps)
            else: assert set(S.radsimp(1/(7*v)).expand() for v in gaps)==widthset
        else:
            assert gb.reduce(quartic)[1]==0
            assert gb.reduce((z if i==0 else y)-B)[1]==0
            assert gb.reduce((y if i==0 else z)-C)[1]==0
    assert count==2
print("All checks passed.")
