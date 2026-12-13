import Base
namespace Spread
abbrev B : ℕ := 723171789126904840451905546836963753984
abbrev C : ℕ := 4571084072214919411111416015625
abbrev q : ℕ := 1381
abbrev md : ℕ := 2*B*C

/-! A pair (a,b) stands for a + b + b√5525. -/
abbrev UnitPair := ℕ × ℕ
def times (u v : UnitPair) : UnitPair :=
  (u.1*v.1 + 5524*u.2*v.2, u.1*v.2 + u.2*v.1 + 2*u.2*v.2)
def reduce (u : UnitPair) : UnitPair := (u.1 % md,u.2 % md)
def step : UnitPair := (5469857,74592)
def nextPair (u : UnitPair) (bit : Bool) : UnitPair :=
  if bit then times (times u u) step else times u u
def residue (bits : List Bool) : UnitPair :=
  bits.foldl (fun u b => reduce (nextPair u b)) step
set_option maxRecDepth 20000
set_option maxHeartbeats 4000000

-- Exponent 1707579178666707028062707538591744, most significant one implicit.
def initial : List Bool := [
  false,true,false,true,false,false,false,false,true,true,false,false,false,false,
  true,false,true,false,true,true,false,true,true,true,true,false,false,true,
  true,false,true,true,true,true,true,true,true,false,false,false,false,false,
  true,false,false,false,true,true,false,true,true,false,true,false,true,false,
  true,true,false,true,false,true,false,true,false,false,true,false,false,true,
  true,true,false,false,false,false,true,false,false,false,true,false,false,false,
  false,true,true,false,true,true,false,false,true,false,false,false,false,false,
  false,false,false,false,false,false,false,false,false,false,false,false]

-- Exponent 323617367666942987296538880000000000, most significant one implicit.
def period : List Bool := [
  true,true,true,true,false,false,true,false,true,false,false,true,true,true,
  false,false,true,false,false,false,true,false,true,true,false,true,true,true,
  true,false,false,false,false,false,false,true,true,true,false,false,false,true,
  false,true,false,false,true,false,false,true,true,true,true,false,true,false,
  true,false,false,false,true,false,true,false,false,true,false,true,true,true,
  false,false,true,true,false,true,false,false,false,false,false,false,false,false,
  true,true,false,false,false,true,true,false,true,true,true,false,false,true,
  false,true,false,false,false,false,false,false,false,false,false,false,false,false,
  false,false,false,false,false]

theorem init_res :
    (residue initial).1 % 2 = 1 ∧
    2762*(residue initial).2 % B = 0 ∧
    2762*(residue initial).2 % C = (residue initial).1 % C := by decide +kernel
theorem period_res : residue period = (1,0) := by decide +kernel
#print axioms init_res
#print axioms period_res
end Spread
