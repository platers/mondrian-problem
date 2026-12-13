"""Rational checks of identities in The cost of a cutting stage.
This is a consistency check of the parameters, not a proof of the asymptotics.
"""
from fractions import Fraction as F

for h in range(1,101):
    d=2**h
    gamma=F(2*d,4*d-1)
    theta=F(1,2)+F(1,6*d)
    nu=F(1,2)+F(1,4*(d+1))
    def E(b):
        return 2-(4*d+3)*(2*b-1)
    assert gamma<theta<=nu
    assert E(theta)==F(2,3)-F(1,d)
    assert E(nu)==F(1,2*(d+1))
    if d>2:
        assert (1-E(nu))/(nu-theta)==F(6*d*(2*d+1),d-2)
    for b in [theta,(theta+nu)/2,nu]:
        lam=d*(2*b-1)
        a=b-lam
        x=1-a
        t=2-2*b
        u=b+x+lam-t
        assert lam>=F(1,3) and a>0 and lam<t<1
        assert x+lam-t-a==3*lam-1
        assert 1+t-2*u==E(b)
        assert (2-F(1,d))*lam==1-2*a and 1-b+lam/d==b
    for b in [gamma,(gamma+theta)/2,theta]:
        lam=d*(2*b-1)
        T=b+(d-1)*(2*b-1)
        xi=max(lam/2,(3*lam-b)/2)
        assert 2*b-1<=lam/2<=xi and 2*lam-b<=xi
        assert b+T==1+lam
        assert 2*T-(2-b)==2*lam-b
        assert b+3*T-1-(2-b)==3*lam-b
        assert 2*b+T<2 and 5*b<3
        assert xi<lam
        if b==gamma:
            assert b+sum((2*b-1)*2**i for i in range(h+1))==1
            assert xi==b/4
        if b==theta:
            assert xi==(1-theta)/2
    if h<=5:
        print('stages', 2*h+4,2*h+5, 'best',gamma,'typical',theta,'uniform',nu,'E',E(theta))
print('parameter identities checked for 1 <= h <= 100')
