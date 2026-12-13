import Canonical

open Finset
namespace Perfect.Square
variable {n A p : ℕ} (B : Square n A)

private lemma pow_criterion (hp : p.Prime) {x : ℕ} (hx : x ≠ 0) (d : ℕ) :
    p^d ∣ x ↔ d ≤ x.factorization p := by
  constructor
  · intro h
    have v := (Nat.factorization_le_iff_dvd (pow_pos hp.pos d).ne' hx).mpr h p
    rwa [Nat.factorization_pow_self hp] at v
  · intro h
    exact (Nat.pow_dvd_pow _ h).trans (Nat.ordProj_dvd _ _)

private lemma fact_mul {x y : ℕ} (h : x*y ≠ 0) (p : ℕ) :
    (x*y).factorization p = x.factorization p + y.factorization p := by
  rw [Nat.factorization_mul (left_ne_zero_of_mul h) (right_ne_zero_of_mul h)]
  rfl

private lemma pos_dim (ha : 0 < A) (i : ℕ) (hi : i ∈ B.s) :
    B.w i ≠ 0 ∧ B.h i ≠ 0 := by
  have h := ha.ne'
  rw [← B.area i hi] at h
  exact ⟨left_ne_zero_of_mul h,right_ne_zero_of_mul h⟩

private lemma dim_fact (ha : 0 < A) (i : ℕ) (hi : i ∈ B.s) (p : ℕ) :
    (B.h i).factorization p + (B.w i).factorization p = A.factorization p := by
  have t : B.w i * B.h i ≠ 0 := by rw [B.area i hi]; exact ha.ne'
  have v := fact_mul t p
  rw [B.area i hi, add_comm] at v
  exact v.symm

private lemma pair_bound (ha : 0 < A) (hp : p.Prime)
    (i : ℕ) (hi : i ∈ B.s) (j : ℕ) (hj : j ∈ B.s)
    {c d m : ℕ} (hc : c ≤ n.factorization p) (hd : d ≤ n.factorization p)
    (size : (B.toRows.exceptions (p^c)).card + (B.transposed.exceptions (p^d)).card ≤ m) :
    p^(c+d) ∣ m.factorial * (B.h i * B.w j) := by
  have hx := B.toRows.localDenominator ha hp i hi c
    ((Nat.pow_dvd_pow _ hc).trans (Nat.ordProj_dvd _ _))
  have hy := B.transposed.localDenominator ha hp j hj d
    ((Nat.pow_dvd_pow _ hd).trans (Nat.ordProj_dvd _ _))
  have f := (Nat.factorial_mul_factorial_dvd_factorial_add _ _).trans
    (Nat.factorial_dvd_factorial size)
  rw [pow_add]
  apply Dvd.dvd.trans _ (Nat.mul_dvd_mul_right f (B.h i * B.w j))
  rw [mul_mul_mul_comm]
  exact Nat.mul_dvd_mul hx hy

/-- A bound on the reduced denominator of the ratio hᵢ / hⱼ.
The product of the two exceptional factorials uses disjoint sets of tiles. -/
theorem ratioBound (ha : 0 < A)
    (i : ℕ) (hi : i ∈ B.s) (j : ℕ) (hj : j ∈ B.s) :
    A ∣ (B.s.card-1).factorial * (B.h i * B.w j) := by
  let k := B.s.card
  let F := (k-1).factorial * (B.h i * B.w j)
  have hk : 0 < k := card_pos.mpr ⟨i,hi⟩
  have n2 : n*n ≠ 0 := by rw [← B.toRows.budget]; exact (Nat.mul_pos hk ha).ne'
  have fn : F ≠ 0 :=
    mul_ne_zero (Nat.factorial_pos _).ne'
      (mul_ne_zero (B.pos_dim ha i hi).2 (B.pos_dim ha j hj).1)
  apply (Nat.dvd_iff_prime_pow_dvd_dvd _ _).mpr
  intro p l hp hl
  let a := A.factorization p
  let b := n.factorization p
  have la : l ≤ a := (pow_criterion hp ha.ne' _).mp hl
  have budget : k.factorization p + a = b+b := by
    rw [← fact_mul (mul_ne_zero hk.ne' ha.ne'), show k * A = n * n from B.toRows.budget,
      fact_mul n2]
  let H := fun r => (B.h r).factorization p
  let W := fun r => (B.w r).factorization p
  let X := fun c : ℕ => B.toRows.exceptions (p^c)
  let Y := fun d : ℕ => B.transposed.exceptions (p^d)
  have memX (r c : ℕ) : r ∈ X c ↔ r ∈ B.s ∧ H r < c := by
    change r ∈ B.s.filter (fun t => ¬ p^c ∣ B.h t) ↔ _
    rw [mem_filter]
    apply and_congr_right
    intro hr
    rw [pow_criterion hp (B.pos_dim ha r hr).2, not_le]
  have memY (r d : ℕ) : r ∈ Y d ↔ r ∈ B.s ∧ W r < d := by
    change r ∈ B.s.filter (fun t => ¬ p^d ∣ B.w t) ↔ _
    rw [mem_filter]
    apply and_congr_right
    intro hr
    rw [pow_criterion hp (B.pos_dim ha r hr).1, not_le]
  have union (c d : ℕ) : X c ∪ Y d ⊆ B.s := by
    intro r h
    rw [mem_union, memX, memY] at h
    exact h.elim And.left And.left
  have sum (r : ℕ) (hr : r ∈ B.s) : H r + W r = a := B.dim_fact ha r hr p
  by_cases central : ∃ r ∈ B.s, H r ≤ b ∧ W r ≤ b
  · obtain ⟨r,hr,h,w⟩ := central
    have disj : Disjoint (X (H r)) (Y (W r)) := by
      apply disjoint_left.mpr
      intro s hs ht
      rw [memX] at hs
      rw [memY] at ht
      have := sum s hs.1
      have := sum r hr
      omega
    have strict : X (H r) ∪ Y (W r) ⊂ B.s := by
      refine ⟨union _ _,?_⟩
      intro bad
      have h' := bad hr
      simp only [mem_union,memX,memY,lt_self_iff_false,and_false,or_self] at h'
    have size := card_lt_card strict
    rw [card_union_of_disjoint disj] at size
    apply (Nat.pow_dvd_pow p (la.trans (sum r hr).ge)).trans
    exact B.pair_bound ha hp i hi j hj h w (m:=k-1) (Nat.le_sub_one_of_lt size)
  · have disj : Disjoint (X b) (Y b) := by
      apply disjoint_left.mpr
      intro s hs ht
      rw [memX] at hs
      rw [memY] at ht
      exact central ⟨s,hs.1,hs.2.le,ht.2.le⟩
    have size := card_le_card (union b b)
    rw [card_union_of_disjoint disj] at size
    have z : p^(b+b) ∣ k.factorial * (B.h i * B.w j) :=
      B.pair_bound ha hp i hi j hj le_rfl le_rfl size
    have ef : k.factorial = k * (k-1).factorial := by
      have h := Nat.factorial_succ (k-1)
      rwa [Nat.sub_add_cancel hk] at h
    rw [ef, mul_assoc] at z
    have v : b+b ≤ (k*F).factorization p :=
      (pow_criterion hp (mul_ne_zero hk.ne' fn) _).mp z
    rw [fact_mul (mul_ne_zero hk.ne' fn)] at v
    exact (pow_criterion hp fn _).mpr (by omega)

/-- Remove the common factors from the horizontal and vertical dimensions
separately. The remaining common area divides (k−1)!. -/
theorem primitiveArea (ha : 0 < A)
    (prim : ∀ p : ℕ, p.Prime → p ∣ A →
      (∃ i ∈ B.s, ¬ p ∣ B.h i) ∧ (∃ j ∈ B.s, ¬ p ∣ B.w j)) :
    A ∣ (B.s.card-1).factorial := by
  apply (Nat.dvd_iff_prime_pow_dvd_dvd _ _).mpr
  intro p l hp d
  by_cases zero : l = 0
  · simp [zero]
  have low := (Nat.pow_dvd_pow p (show 1 ≤ l by omega)).trans d
  rw [pow_one] at low
  obtain ⟨⟨i,hi,h⟩,⟨j,hj,w⟩⟩ := prim p hp low
  have c := hp.coprime_iff_not_dvd.mpr (not_or.mpr ⟨h,w⟩ ∘ hp.dvd_mul.mp)
  exact (c.pow_left l).dvd_of_dvd_mul_right (d.trans (B.ratioBound ha i hi j hj))
end Perfect.Square
#print axioms Perfect.Square.ratioBound
#print axioms Perfect.Square.primitiveArea

namespace Extension.Board
variable {n k A : ℕ} (B : Board n k A)

/-- The common area after removing separate horizontal and vertical scales
divides (k−1)!, even when the resulting canvas is rectangular. -/
theorem reducedArea (g h area : ℕ) (decomp : A = area * (g*h))
    (W H : ℕ → ℕ)
    (sizes : ∀ i < k, (B.t i).w = g * W i ∧ (B.t i).h = h * H i)
    (prim : ∀ p : ℕ, p.Prime → p ∣ area →
      (∃ i < k, ¬p ∣ H i) ∧ (∃ j < k, ¬p ∣ W j)) :
    area ∣ (k-1).factorial := by
  have pos : 0 < area * (g*h) := decomp ▸ B.area_pos
  have hp : 0 < g*h := Nat.pos_of_ne_zero (right_ne_zero_of_mul pos.ne')
  apply (Nat.dvd_iff_prime_pow_dvd_dvd _ _).mpr
  intro p l pp d
  by_cases zero : l = 0
  · simp [zero]
  have low := (Nat.pow_dvd_pow p (show 1 ≤ l by omega)).trans d
  rw [pow_one] at low
  obtain ⟨⟨i,hi,ih⟩,⟨j,hj,jw⟩⟩ := prim p pp low
  have c := pp.coprime_iff_not_dvd.mpr (not_or.mpr ⟨ih,jw⟩ ∘ pp.dvd_mul.mp)
  have div := B.projections.ratioBound B.area_pos i (mem_range.mpr hi) j (mem_range.mpr hj)
  change A ∣ ((range k).card-1).factorial * ((B.t i).h * (B.t j).w) at div
  rw [card_range,(sizes i hi).2,(sizes j hj).1] at div
  have wanted : area*(g*h) ∣ ((k-1).factorial*(H i * W j))*(g*h) := by
    rw [← decomp]
    exact div.trans (dvd_of_eq (by ac_rfl))
  exact (c.pow_left l).dvd_of_dvd_mul_right
    (d.trans (Nat.dvd_of_mul_dvd_mul_right hp wanted))
end Extension.Board
#print axioms Extension.Board.reducedArea
