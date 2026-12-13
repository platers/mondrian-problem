"""Integer-only verification of the perfect witnesses and three Pell families."""
import csv
from pathlib import Path

def check(n, boxes, height=None):
    height=n if height is None else height
    assert all(0 <= x < x+w <= n and 0 <= y < y+h <= height for x,y,w,h in boxes)
    assert len({tuple(sorted((w,h))) for x,y,w,h in boxes}) == len(boxes) >= 2
    for i,(x,y,w,h) in enumerate(boxes):
        for a,b,c,d in boxes[:i]:
            assert x+w<=a or a+c<=x or y+h<=b or b+d<=y
    areas=[w*h for x,y,w,h in boxes]
    assert sum(areas)==n*height
    return max(areas)-min(areas)

def pell(p,q,k):
    """Integer coordinates, x from left and y from bottom."""
    assert p*p-19*q*q==-2 and p%2==q%2==1 and k in (7,8)
    w=7 if k==7 else 8
    n=w*15*q
    a,b,c=w*(7*q-p),w*6*q,w*(7*q+p)
    d,e,f=5*(8*q-p),5*(13*q-p),15*(7*q+p)//2
    t=105*q
    out=[(a,0,n-a,d),(0,0,a,f),(0,f,c,t-f),(c,e,n-c,t-e),
         (b,d,n-b,e-d),(a,d,b-a,f-d),(b,e,c-b,f-e)]
    if k==8: out.append((0,t,n,n-t))
    return n,out

if __name__ == '__main__':
    if not __debug__: raise SystemExit("Run without -O")
    for k,n in ((24,4435200),(26,2402400),(30,252806400),(37,164102400),(42,1366041600),(39,5114459750400)):
        root = Path(__file__).resolve().parent
        paper = root / "data" / f"{k}.csv"
        original = root.parent / "perfect" / ("solution.csv" if k == 42 else f"solution{k}.csv")
        assert paper.read_text() == original.read_text(), f"Coordinate mismatch for {k} tiles"
        with paper.open() as f:
            a=[tuple(int(row[c]) for c in ['x','y','width','height']) for row in csv.DictReader(f)]
        assert len(a)==k and check(n,a)==0
        print(f"Perfect. Side {n:,}, {k} tiles, {k*(k-1)//2} pairs checked.")
    p,q=13,3
    for j in range(100):
        for k in [7,8]:
            n,rectangles=pell(p,q,k)
            assert check(n,rectangles)==40*k
            if j==0: print(f"Side {n}, {k} tiles, spread {40*k}, boxes {rectangles}")
        p,q=170*p+741*q,39*p+170*q
    p,q=170,39
    for j in range(100):
        n,height=15*q,42*q
        a,b,c=7*q-p,6*q,7*q+p
        d,e,f=2*(8*q-p),2*(13*q-p),3*(7*q+p)
        boxes=[(a,0,n-a,d),(0,0,a,f),(0,f,c,height-f),(c,e,n-c,height-e),
               (b,d,n-b,e-d),(a,d,b-a,f-d),(b,e,c-b,f-e)]
        assert p*p-19*q*q==1
        assert check(n,boxes,height)==8
        if j==0: print(f"Rectangle {n} x {height}, spread 8, boxes {boxes}")
        p,q=170*p+741*q,39*p+170*q
    print("All 300 Pell examples verified.")
