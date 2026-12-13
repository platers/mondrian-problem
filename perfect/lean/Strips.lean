import Perfect
import Mathlib.Tactic.Ring
import Mathlib.Tactic.NormNum

/-! Five consecutive removable outer strips. With k tiles put x = k − 2.
The fourth thickness is n*x/B and the fifth n*B/D. Geometry supplies
their integrality and, in the exceptional case, the scaled core rows. -/
namespace Strips

def B (x : ℤ) := (x-1)*(x+1)
def D (x : ℤ) := (x-2)*x*(x+2)

/-- Since B divides n and D divides nB, any integer combination g of
B² and D gives the stronger divisibility BD ∣ gn. -/
private theorem stronger {n x g : ℤ} (four : B x ∣ n*x) (five : D x ∣ n*B x)
    (u v : ℤ) (eq : B x^2*u + D x*v = g) : B x*D x ∣ g*n := by
  obtain ⟨a,ha⟩ := four
  obtain ⟨b,hb⟩ := five
  have p : n = B x * (a*x-n) := by
    calc n = n*x*x - B x*n := by unfold B; ring
         _ = _ := by rw [ha]; ring
  refine ⟨b*u + (a*x-n)*v, ?_⟩
  calc g*n = B x*u*(n*B x) + D x*v*n := by rw [← eq]; ring
       _ = B x*u*(D x*b) + D x*v*(B x*(a*x-n)) := by rw [hb]; exact congrArg (B x*u*(D x*b) + ·) (congrArg (D x*v * ·) p)
       _ = _ := by ring

theorem product {n x : ℤ} (four : B x ∣ n*x) (five : D x ∣ n*B x) :
    B x * D x ∣ 9*n := by
  -- Square the identity B(B−2) − xD = 3.
  exact stronger four five ((B x-2)^2) (x*x*D x - 2*x*B x*(B x-2))
    (by unfold B D; ring)

theorem exception {n x : ℤ} (hx : 27 ≤ x) (hn : 0 < n) (small : n ≤ 2402400)
    (four : B x ∣ n*x) (five : D x ∣ n*B x) :
    x = 29 ∧ n = 2265480 := by
  have div := product four five
  have low := Int.le_of_dvd (by omega : 0 < 9*n) div
  have up : x < 30 := by
    by_contra h
    have b : 29*31 ≤ B x := Int.mul_le_mul (by omega) (by omega) (by decide) (by omega)
    have c : 28*30 ≤ (x-2)*x := Int.mul_le_mul (by omega) (by omega) (by decide) (by omega)
    have d : 28*30*32 ≤ D x := Int.mul_le_mul c (by omega) (by decide) (by omega)
    have := Int.mul_le_mul b d (by decide) (by omega)
    omega
  have h : x = 27 ∨ x = 28 ∨ x = 29 := by omega
  clear hx div low up
  rcases h with rfl|rfl|rfl
  · have d := stronger (g := 1) four five 19414 (-525625) (by decide)
    have := Int.le_of_dvd (by omega : 0 < 1*n) d
    norm_num [B,D] at this
    omega
  · have d := stronger (g := 3) four five 1907 (-53533) (by decide)
    have := Int.le_of_dvd (by omega : 0 < 3*n) d
    norm_num [B,D] at this
    omega
  · have d := stronger (g := 9) four five 1024 (-29767) (by decide)
    obtain ⟨q,hq⟩ := d
    norm_num [B,D] at hq
    clear four five
    omega

open Finset
/-- Scale the 2111751 by 2038400 core to a square of side the product.
Turn it so that the 2111751 edge becomes vertical. -/
theorem noCore {A : ℕ} (R : Perfect.Rows 4304593238400 A) (ha : 0 < A)
    (count : R.s.card = 26)
    (scale : ∀ i ∈ R.s, 2038400 ∣ R.h i)
    (distinct : ∀ i ∈ R.s, ∀ j ∈ R.s, R.h i = R.h j → i = j) : False := by
  have full (i : ℕ) (hi : i ∈ R.s) (h : 3^4 ∣ R.h i) : R.h i = 4304593238400 := by
    have d := R.denominator ha i hi
    rw [count] at d
    have e : 26071 ∣ R.h i :=
      (show Nat.Coprime 26071 (Nat.factorial 26) by decide +kernel).dvd_of_dvd_mul_left
        (dvd_trans (by decide : 26071 ∣ 4304593238400) d)
    have f := (show Nat.Coprime (3^4) 26071 by decide).mul_dvd_of_dvd_of_dvd h e
    have g := (show Nat.Coprime (3^4*26071) 2038400 by decide).mul_dvd_of_dvd_of_dvd f (scale i hi)
    have m := R.area i hi
    have z : 0 < R.h i := Nat.pos_of_ne_zero (fun hz => by rw [hz, Nat.mul_zero] at m; omega)
    have lo := Nat.le_of_dvd z g
    have := R.inside i hi
    omega
  have lim : (R.s.filter (fun i => 3^4 ∣ R.h i)).card ≤ 1 := by
    apply card_le_one.mpr
    intro i hi j hj
    obtain ⟨a,b⟩ := mem_filter.mp hi
    obtain ⟨c,d⟩ := mem_filter.mp hj
    exact distinct i a j c ((full i a b).trans (full j c d).symm)
  have q := R.powerCount ha Nat.prime_three 4
  rw [if_pos (by decide),count] at q
  unfold Nat.ModEq at q
  omega
/-- Geometry is used only to read off the two thicknesses and, if
needed, give the projected rows of the scaled 26-tile remainder. -/
theorem fiveStrips {n x : ℤ} (hx : 27 ≤ x) (hn : 0 < n)
    (four : B x ∣ n*x) (five : D x ∣ n*B x)
    (core : x = 29 → n = 2265480 → ∃ A, ∃ R : Perfect.Rows 4304593238400 A,
      0 < A ∧ R.s.card = 26 ∧ (∀ i ∈ R.s, 2038400 ∣ R.h i) ∧
      (∀ i ∈ R.s, ∀ j ∈ R.s, R.h i = R.h j → i = j)) :
    2402400 < n := by
  by_contra h
  obtain ⟨r,s⟩ := exception hx hn (by omega) four five
  obtain ⟨_,R,ha,hc,hs,hd⟩ := core r s
  exact noCore R ha hc hs hd

end Strips
#print axioms Strips.product
#print axioms Strips.exception
#print axioms Strips.noCore
#print axioms Strips.fiveStrips
