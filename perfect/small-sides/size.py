from math import isqrt,prod
def factor(n):
    a={}
    for p in range(2,isqrt(n)+1):
        while n%p==0:
            n//=p
            a[p]=a.get(p,0)+1
    if n>1: a[n]=1
    return a
def val(x,p):
    i=0
    while x%p==0:i+=1;x//=p
    return i
def boards(maxn):
    for n in range(2,maxn+1):
        f=factor(n);sq=n*n
        for k in range(23,(prod(2*e+1 for e in f.values())+1)//2+1):
            if sq%k:continue
            A=sq//k
            if prod(val(A,p)+1 for p in f)+1<2*k:continue
            T=[(x,A//x)for x in range((A+n-1)//n,isqrt(A)+1) if A%x==0]
            if len(T)<k:continue
            for p,b in f.items():
                e=val(A,p)
                bins=[0]*(e+1)
                for x,y in T:
                    bins[val(x,p)]+=1;bins[val(y,p)]+=1
                if bins[0]<p:break
                capacities=[num-(num-(2*k if j==b else 0))%p for j,num in enumerate(bins)]
                if min(capacities)<0 or sum(capacities)<2*k:break
            else:yield n,k,A,T
if __name__=='__main__':
    import sys
    for n,k,A,T in boards(int(sys.argv[1])):print(n,k,A,len(T))
