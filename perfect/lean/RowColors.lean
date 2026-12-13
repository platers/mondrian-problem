import Canonical
import Mathlib.Algebra.BigOperators.Intervals
open Finset

namespace Extension.Board
variable {n k A : ℕ} (B : Board n k A)

/-- Across any row, the changes of a potential along the tiles telescope.
This is the test used when column starts are pinned by a coloring. -/
theorem rowColors (r : ℕ) (hr : r ∈ range n) (f : ℕ → ℤ) :
    ∑ i ∈ (range k).filter (fun i => (B.t i).y ≤ r ∧ r < (B.t i).y+(B.t i).h),
      (f ((B.t i).x+(B.t i).w) - f (B.t i).x) = f n - f 0 := by
  let s := (range k).filter fun i => (B.t i).y ≤ r ∧ r < (B.t i).y+(B.t i).h
  let L := fun i => Ico (B.t i).x ((B.t i).x+(B.t i).w)
  have disj : (s : Set ℕ).PairwiseDisjoint L := by
    intro i hi j hj ne
    obtain ⟨ki,yi⟩ := mem_filter.mp hi
    obtain ⟨kj,yj⟩ := mem_filter.mp hj
    have geom := B.sep i (mem_range.mp ki) j (mem_range.mp kj) ne
    unfold apart at geom
    apply disjoint_left.mpr
    intro x ha hb
    have a := mem_Ico.mp ha
    have b := mem_Ico.mp hb
    omega
  have hsub : s.biUnion L ⊆ range n := by
    intro x hx
    obtain ⟨i,hi,h⟩ := mem_biUnion.mp hx
    have hi' := mem_range.mp (mem_filter.mp hi).1
    exact mem_range.mpr ((mem_Ico.mp h).2.trans_le (B.fits i hi').2.2.1)
  have eq : s.biUnion L = range n := by
    apply eq_of_subset_of_card_le hsub
    rw [card_range, card_biUnion disj]
    simp only [L, Nat.card_Ico, Nat.add_sub_cancel_left]
    have total := B.row_eq r hr
    unfold row at total
    rw [← sum_filter] at total
    exact total.ge
  have tel (i : ℕ) : ∑ x ∈ L i, (f (x+1) - f x) =
      f ((B.t i).x+(B.t i).w) - f (B.t i).x := by
    unfold L
    rw [sum_Ico_eq_sum_range, Nat.add_sub_cancel_left]
    exact sum_range_sub (fun x => f ((B.t i).x+x)) _
  have id := sum_range_sub f n
  rw [← eq, sum_biUnion disj] at id
  exact (sum_congr (s₁:=s) rfl (fun i _ => (tel i).symm)).trans id

/-- Two actual rows have the same total change, for any potential.
This also checks the update rule when some tiles continue. -/
theorem exchangeColors (r t : ℕ) (hr : r ∈ range n) (ht : t ∈ range n) (f : ℕ → ℤ) :
    ∑ i ∈ (range k).filter (fun i => (B.t i).y ≤ r ∧ r < (B.t i).y+(B.t i).h),
      (f ((B.t i).x+(B.t i).w) - f (B.t i).x) =
    ∑ i ∈ (range k).filter (fun i => (B.t i).y ≤ t ∧ t < (B.t i).y+(B.t i).h),
      (f ((B.t i).x+(B.t i).w) - f (B.t i).x) :=
  (B.rowColors r hr f).trans (B.rowColors t ht f).symm

#print axioms rowColors
#print axioms exchangeColors
end Extension.Board
