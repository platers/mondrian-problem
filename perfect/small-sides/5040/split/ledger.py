from pathlib import Path
assert __debug__
def read(file):
    r=Path(__file__).with_name(file).read_text().splitlines()[1:]
    rows=[list(map(int,x.split())) for x in r[:-1]]
    assert [x[0] for x in rows]==list(range(171))
    s=[sum(v)for v in zip(*[x[1:]for x in rows])]
    assert r[-1].split()==['total',*map(str,s)]
    return rows,s
a,sa=read('expected5.txt')
b,sb=read('completed5.txt')
c,sc=read('expected10.txt')
assert all(x[-1]==y[1]>=y[3]>=y[5]>=y[7]==0 for x,y in zip(a,b))
assert sb==[3292343,190039531719,203218,8851123272,8478,7077845114,0]
assert sc[-1]==19069119 and sc[0]==205559098415
print('5 + 20 all 171 recorded groups resolved. 10 + 15 input count verified.')
