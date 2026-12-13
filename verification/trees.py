"""Verify the integer rounding guarantees in seven rational slicing trees.
See Pegg.pdf for the recurrence. A digit's sign selects the cutting axis.
All inequalities controlling area, distinctness and positivity are exact.
"""
from fractions import Fraction as F
from pathlib import Path
import gzip
from math import factorial
if not __debug__:raise SystemExit("Run without -O")
table=[
    ('v-11320',3900000,1531),
    ('v-12100',4250000,1567),
    ('v-15000',4850000,1590),
    ('v-20500',7500000,1640),
    ('tr-26000',12000000,1800),
    ('tr-34000',24000000,2000),
    ('tr-50000',100000000,2600)]
def verify(data,X,Y,c):
    L=F(c,100)
    assert sum(L**j/factorial(j) for j in range(120))>Y
    seq=iter(data)
    K=next(seq)
    spans=[]
    def visit(s,w,h,e,f):
        assert w*h==F(s,K)
        assert X*w>e and X*h>f
        digit=next(seq)
        if digit<0:w,h,e,f=h,w,f,e
        a=abs(digit)
        if s==1: assert a==0
        elif s==2 or a==s+1:
            assert a==(1 if s==2 else s+1)
            w=w/s
            e=e/s+F(s-1,2)+F(s-1,s)
        else:
            assert 0<a<s
            for t in [a,s-a]:
                if digit<0:visit(t,h,w*t/s,f,e*t/s+F(1,2))
                else:visit(t,w*t/s,h,e*t/s+F(1,2),f)
            return
        assert X*w>e and X*h>f and w*h==F(1,K)
        assert 2*L*(w*f+h*e+e*f/X)<=1
        if w<h: w,h,e,f=h,w,f,e
        spans.append((w,e,h,f,s))
    visit(K,F(1),F(1),F(0),F(0))
    assert next(seq,None)==None and sum(x[-1] for x in spans)==K
    spans.sort()
    margin=min(W*X-E-max(w*X+e,h*X+f) for (w,e,h,f,_),(W,E,H,G,_) in zip(spans,spans[1:]))
    print(f"{X:,} through {Y:,}  |  {K:,} tiles in {len(spans):,} final groups. Strict separation verified.")
    assert margin>0
with gzip.open((Path(__file__).resolve().parent / "data" / 'trees.txt.gz'),'rt') as files:
    for i,(name,X,L) in enumerate(table):
        assert next(files).strip()==name
        data=map(int,next(files).split())
        verify(data,X,table[i+1][1] if i+1<len(table) else 75**6,L)
    assert not files.read().strip()
print("All seven interval proofs passed.")
