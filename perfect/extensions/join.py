"""Check the nine rows in Joining.md from the 24-tile certificate."""
import csv
from fractions import Fraction as Q
from math import gcd,lcm
from pathlib import Path
from itertools import combinations

root=Path(__file__).resolve().parents[1]
N=2402400
with open(root/'solution24.csv')as file:
    start=[(int(w),int(h)) for i,x,y,w,h in list(csv.reader(file))[1:]]

def minimum(a):
    # Least positive n such that a divides n squared.
    p,d=2,a
    while p*p<=a:
        while a%(p*p)==0:a//=p*p;d//=p
        while a%p==0:a//=p
        p+=1
    return d

def reduce_axes(t):
    x=gcd(*(w for w,h in t))
    y=gcd(*(h for w,h in t))
    return [(w//x,h//y) for w,h in t]

def turn(t):return [(h,w) for w,h in t]

def save(t,X,Y):
    A=t[0][0]*t[0][1]
    assert all(w*h==A and w<=X and h<=Y for w,h in t)
    assert len(t)*A==X*Y
    assert gcd(*(w for w,h in t))==gcd(*(h for w,h in t))==1
    rows.append((len(t),X,Y,A,{Q(h,Y)for w,h in t}))

t=reduce_axes(start)
X,Y=16128,6600
assert t[0]==(768,5775)
rows=[]
save(t,X,Y);save(turn(t),Y,X)
for base,x,y in [(turn(t),Y,X),(t,X,Y)]:
    u=base
    while True:
        A=u[0][0]*u[0][1]
        assert x*y==len(u)*A
        z=x//gcd(x,A)
        v=reduce_axes([(w,h*z)for w,h in u]+[(x,A*z//x)])
        B=v[0][0]*v[0][1]
        a=v[-1][0];b=len(v)*B//a
        if max(a,b,minimum(B))>=N:break
        save(v,a,b)
        u,x,y=turn(v),b,a
expected=[(6600,4435200),(16128,4435200),(16800,4435200),(6864,4435200),
          (226800,57657600),(64064,518918400),(234900,518918400),
          (6875,4435200),(419328,110880000)]
assert [(y,a)for k,x,y,a,h in rows]==expected
for i,(k,x,y,a,h) in enumerate(rows):
    print(i,k,x,y,a)
print('Cases with a possible common height below the bound')
cases=0
for i,j in combinations(range(9),2):
    k,x,y,a,h=rows[i];K,X,Y,A,H=rows[j]
    L=lcm(y,Y)
    if L>=N:continue
    D=lcm(a*(L//y),A*(L//Y))
    if h&H:
        assert (i,j) in [(0,2),(1,2),(0,7)]
        print(i,j,'repeated height fraction',min(h&H))
    else:
        assert minimum(D)>=N
        print(i,j,'height multiple',L,'area multiple',D,'side multiple',minimum(D))
    cases+=1
assert cases==9
