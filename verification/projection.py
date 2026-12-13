"""Enumerate signed corner identities for r rectangles, up to simultaneous reversal.
This is a finite cross-check. The proof for all moduli is in Paper 14.
"""
from math import gcd

def norm(M,a,b,c,d):
    return min((a,b,c,d),(b,a,d,c))

def matrix(t):
    a,b,c,d=t
    return {(a,c):1,(b,d):1,(a,d):-1,(b,c):-1}

def enumerate_models(M,r):
    assert M > r and gcd(M,r) == 1
    inv=pow(r,-1,M)
    sides=[(u,inv*pow(u,-1,M)%M) for u in range(1,M) if gcd(u,M)==1]
    ans=set()
    # F is the outstanding corner matrix. The linear functional sending
    # a corner at (x,y) to xy mod M evaluates to count/r. For M>r it
    # cannot be zero while a nonempty part of a solution remains.
    def visit(F,P):
        count=r-len(P)
        if not count:
            if not F:ans.add(tuple(sorted(P)))
            return
        if not F or sum(map(abs,F.values()))>4*count:return
        # One remaining rectangle must contribute at the chosen corner
        # with the requested sign. Reverse both intervals if necessary,
        # placing that corner at (a,c) for +, or (a,d) for -.
        x,y=max(F,key=lambda k:abs(F[k]))
        for w,h in sides:
            if F[x,y]>0:t=norm(M,x,(x+w)%M,y,(y+h)%M)
            else:t=norm(M,x,(x+w)%M,(y-h)%M,y)
            G=F.copy()
            for q,a in matrix(t).items():
                G[q]=G.get(q,0)-a
                if G[q]==0:del G[q]
            visit(G,P+[t])
    visit(matrix((0,1,0,1)),[])
    return ans

def ref(M):
    a=pow(3,-1,M)
    T=[[(0,1,j*a%M,(j+1)*a%M) for j in range(3)]]
    if M%2:
        b=pow(2,-1,M)
        T.append([(0,1,0,a),(0,b,a,1),(b,1,a,1)])
        T.append([(0,1,2*a%M,1),(0,b,0,2*a%M),(b,1,0,2*a%M)])
    return {tuple(sorted(norm(M,*t) for t in L)) for P in T for L in (P,[(c,d,a,b) for a,b,c,d in P])}
if __name__ == "__main__":
    if not __debug__:
        raise SystemExit("Run without -O")
    moduli = [m for m in range(4, 201) if gcd(m,3) == 1]
    for m in moduli:
        models = enumerate_models(m,3)
        assert models == ref(m)
        assert len(models) == (6 if m%2 else 2)
    print(f"Three rectangles: all {len(moduli)} tested moduli from 4 to 200 coprime to 3 passed.")
    print("Two strip models on each, four additional T models exactly at odd moduli.")
