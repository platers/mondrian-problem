"""Audit the gap between 5040 and 5460. See ../Gap.md for the imported results."""
from size import boards
cases = [(n,k) for n,k,a,t in boards(5459) if n>5040]
assert cases == [(5220,29),(5280,24),(5400,25)]
print('Sieve outputs strictly between 5040 and 5460',cases)
W = [h for h in range(180,5221) if 32400%h==0]
assert len(W)==32
assert [h for h in W if h%3]==[200,400]
assert len([h for h in W if h%25==0])==15
assert len([h for h in W if h%25==0 and h%3==0])==13
print('5220 at order 29 requires 12 or 13 heights divisible by 25, hence impossible')
assert 5280<4435200 and 5400<110880000
print('5280 and 5400 excluded by the earlier minimum-side results at orders 24 and 25')
later=[(n,k) for n,k,a,t in boards(6719) if n>=5460 and k>=26]
assert later==[(5460,26),(5460,28),(5460,39),(5544,33),(5670,27),(5880,28),(5940,27),(5940,33),(6090,29),(6120,34),(6240,26),(6300,30),(6300,35),(6480,27),(6510,31),(6552,26)]
U=[x for x in range(210,6091) if (210*210)%x==0]
assert len(U)==34 and sum(x%7!=0 for x in U)==4 and sum(x%49==0 for x in U)==17
assert 4+17%7 > len(U)-29
print('Additional cases below 6720 after the first two count classifications',later)
print('6090 at 29 requires at least 7 omissions out of 34, more than the allowed 5')

extra = [(n, k, T) for n,k,A,T in boards(6929) if n >= 6720 and k >= 27]
assert [(n,k,len(T)) for n,k,T in extra] == [(6720,28,41),(6720,32,49),(6840,38,42)]
assert [(x,y) for x,y in extra[0][2] if x%2 or y%2] == [(315,5120),(525,3072),(1024,1575)]
from pathlib import Path
record = Path(__file__).parent.joinpath("gap", "6840.txt").read_text().split()
assert record == "6840 38 0 1 126 24755026 4228 1605 809 11850188 excluded".split()

at6930 = [(k, len(T)) for n,k,A,T in boards(6930) if n == 6930 and k >= 27]
assert at6930 == [(33,50), (35,40)]
assert Path(__file__).parent.joinpath("gap", "6930.txt").read_text().split() == (
    "6930 35 0 1 702 224704576 963745 273100 47452 127490509 excluded".split())

last=[(n,k,len(T)) for n,k,A,T in boards(7559) if n>6930 and k>=27]
assert last==[(6960,29,34),(7020,27,36),(7020,39,43),(7140,34,49),(7140,35,38),(7200,30,34),(7440,31,35)]
assert all(n < 360*k for n,k,_ in last if k in (29,31))
import runpy
runpy.run_path(str(Path(__file__).parent/'join'/'audit.py'))
print("Combining previous exclusions with the two join records, only (5040,42) remains below 7560.")
