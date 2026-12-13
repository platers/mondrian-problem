import Perfect

/-! Prime number of tiles. After turning the square if necessary, all
widths are multiples of the number of tiles. The heights therefore come
from a short list of divisors. -/
namespace Perfect
open Finset

theorem Square.primeOrder {n A p : ℕ} (S : Square n A) (ha : 0 < A)
    (hp : p.Prime) (k : S.s.card = p) :
    ∃ m : ℕ, 0 < m ∧ n = p * m ∧ A = p * (m * m) ∧
      ∃ B : Rows n A, B.s.card = p ∧ Set.InjOn B.h (B.s : Set ℕ) ∧
        ∀ i ∈ B.s, m ≤ B.h i ∧ B.h i ≤ n ∧ B.h i ∣ m * m := by
  have budget := S.toRows.budget
  rw [k] at budget
  have dn : p ∣ n := (hp.dvd_mul.mp (show p ∣ n * n from ⟨A,budget.symm⟩)).elim id id
  obtain ⟨m,e⟩ := dn
  have a : A = p * (m * m) := by
    apply Nat.eq_of_mul_eq_mul_left hp.pos
    rw [budget,e]
    ac_rfl
  have hm : 0 < m := Nat.pos_of_ne_zero (fun h => by simp [a,h] at ha)
  refine ⟨m,hm,e,a,?_⟩
  have use (B : Rows n A)
      (full : ∀ i ∈ B.s, p ∣ B.w i) (wide : ∀ i ∈ B.s, B.w i ≤ n) :
      ∀ i ∈ B.s, m ≤ B.h i ∧ B.h i ≤ n ∧ B.h i ∣ m * m := by
    intro i hi
    obtain ⟨v,hv⟩ := full i hi
    have hw : p * v ≤ p * m := hv.ge.trans ((wide i hi).trans e.le)
    have hvm := Nat.le_of_mul_le_mul_left hw hp.pos
    have eq : p * v * B.h i = p * (m * m) :=
      (congrArg (fun x => x * B.h i) hv.symm).trans ((B.area i hi).trans a)
    rw [Nat.mul_assoc] at eq
    have h := Nat.eq_of_mul_eq_mul_left hp.pos eq
    refine ⟨Nat.le_of_mul_le_mul_left ?_ hm,
      by have := B.inside i hi; omega, ⟨v, by rw [← h,mul_comm]⟩⟩
    exact h.ge.trans (Nat.mul_le_mul_right _ hvm)
  by_cases h : ∀ i ∈ S.s, p ∣ S.w i
  · exact ⟨S.toRows,k,S.distinctH,use S.toRows h
      (fun i hi => by have := S.inX i hi; omega)⟩
  have c := S.transposed.minority ha hp (show p ∣ n from ⟨m,e⟩)
  have pos : 0 < (S.s.filter (fun i => ¬ p ∣ S.w i)).card := by
    push_neg at h
    obtain ⟨i,u,v⟩ := h
    exact card_pos.mpr ⟨i,mem_filter.mpr ⟨u,v⟩⟩
  have same := eq_of_subset_of_card_le (filter_subset (fun i => ¬ p ∣ S.w i) S.s)
    (k.le.trans (Nat.le_of_dvd pos c))
  have turn (i : ℕ) (hi : i ∈ S.s) : p ∣ S.h i := by
    have z : p ∣ S.w i * S.h i := by rw [S.area i hi,a]; exact dvd_mul_right _ _
    exact (hp.dvd_mul.mp z).resolve_left (mem_filter.mp (same.symm ▸ hi :
      i ∈ S.s.filter (fun j => ¬ p ∣ S.w j))).2
  exact ⟨S.transposed,k,S.distinctW,use S.transposed turn
    (fun i hi => by change S.h i ≤ n; have := S.inside i hi; omega)⟩

end Perfect
#print axioms Perfect.Square.primeOrder
