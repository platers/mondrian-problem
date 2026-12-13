import Perfect

/-! Taking every d-th row, with an arbitrary offset. After taking a
sample, the covering property can be used again on the smaller picture.
No equal-area hypothesis is needed for this operation. -/
namespace Perfect.Sample
open Finset

structure Picture (w h : ℕ) where
  ids : Finset ℕ
  width : ℕ → ℕ
  lo : ℕ → ℕ
  hi : ℕ → ℕ
  bounds : ∀ i ∈ ids, lo i ≤ hi i ∧ hi i ≤ h
  cover : ∀ r < h, ∑ i ∈ ids, (if lo i ≤ r ∧ r < hi i then width i else 0) = w

variable {w h n A d a : ℕ}

def ofSquare (T : Perfect.Rows n A) : Picture n n where
  ids := T.s
  width := T.w
  lo := T.y
  hi := fun i => T.y i + T.h i
  bounds i hi := ⟨Nat.le_add_right _ _,T.inside i hi⟩
  cover r hr := T.cover r (mem_range.mpr hr)

private theorem cut (ha : a < d) (z r : ℕ) :
    (z+a)/d ≤ r ↔ z ≤ (r+1)*d-1-a := by
  have hd : 0 < d := by omega
  rw [← Nat.lt_succ_iff, Nat.div_lt_iff_lt_mul hd, Nat.succ_mul]
  omega

/-- Select one residue class of rows. Offset a selects rows d-1-a modulo d. -/
def take (P : Picture w h) (dh : d ∣ h) (ha : a < d) : Picture w (h/d) where
  ids := P.ids
  width := P.width
  lo i := (P.lo i + a)/d
  hi i := (P.hi i + a)/d
  bounds i hi := by
    obtain ⟨u,v⟩ := P.bounds i hi
    refine ⟨Nat.div_le_div_right (Nat.add_le_add_right u _), ?_⟩
    rw [cut ha, Nat.add_mul, Nat.one_mul, Nat.div_mul_cancel dh]
    omega
  cover r hr := by
    have top := Nat.mul_le_mul_right d (show r+1 ≤ h/d by omega)
    rw [Nat.div_mul_cancel dh] at top
    have pos : 0 < (r+1)*d := Nat.mul_pos (by omega) (by omega)
    have H := P.cover ((r+1)*d-1-a) (by omega)
    simp only [← not_le (a := _ / d) (b := r), cut ha] -- comparison of the upper endpoint
    simpa only [not_le] using H

/-- Every resulting picture has the required total area. -/
theorem area (P : Picture w h) :
    ∑ i ∈ P.ids, P.width i * (P.hi i - P.lo i) = w*h := by
  have col (i : ℕ) (hi : i ∈ P.ids) :
      (∑ r ∈ range h, if P.lo i ≤ r ∧ r < P.hi i then P.width i else 0) =
        P.width i * (P.hi i - P.lo i) := by
    have f : (range h).filter (fun r => P.lo i ≤ r ∧ r < P.hi i) =
        Ico (P.lo i) (P.hi i) := by
      ext r
      have b := (P.bounds i hi).2
      simp only [mem_filter, mem_range, mem_Ico]
      omega
    rw [← sum_filter, f, sum_const, Nat.card_Ico, smul_eq_mul, Nat.mul_comm]
  rw [← sum_congr (s₁ := P.ids) rfl col, sum_comm]
  calc
    _ = ∑ _ ∈ range h, w := sum_congr rfl fun r hr => P.cover r (mem_range.mp hr)
    _ = w*h := by simp [Nat.mul_comm]

theorem split (P : Picture w h) (dh : d ∣ h) (ha : a < d) :
    ∑ i ∈ P.ids, P.width i * ((P.hi i + a)/d - (P.lo i + a)/d) = w*(h/d) :=
  area (take P dh ha)

end Perfect.Sample
#print axioms Perfect.Sample.take
#print axioms Perfect.Sample.area
#print axioms Perfect.Sample.split

namespace Perfect.Sample
/-- A single piece gives its extra row to one of the two pictures. -/
theorem two (y t : ℕ) (hy : y ≤ t) :
    let len := t-y
    let s := fun a => (t+a)/2 - (y+a)/2
    (s 0 = len/2 ∧ s 1 = (len+1)/2) ∨ (s 1 = len/2 ∧ s 0 = (len+1)/2) := by
  dsimp
  omega

/-- At a split into three, all three lengths equal the nearest integer
to a third of the height except possibly one, off by exactly one. -/
theorem three (y t : ℕ) (hy : y ≤ t) :
    let len := t-y
    let b := (len+1)/3
    let other := len - 2*b
    let s := fun a => (t+a)/3 - (y+a)/3
    (s 0 = other ∧ s 1 = b ∧ s 2 = b) ∨
    (s 1 = other ∧ s 0 = b ∧ s 2 = b) ∨
    (s 2 = other ∧ s 0 = b ∧ s 1 = b) := by
  dsimp
  rcases (show y%3=0 ∨ y%3=1 ∨ y%3=2 by omega) with a|a|a <;>
    rcases (show t%3=0 ∨ t%3=1 ∨ t%3=2 by omega) with b|b|b <;> omega

end Perfect.Sample
#print axioms Perfect.Sample.two
#print axioms Perfect.Sample.three
