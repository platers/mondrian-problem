import Perfect

/-! Prime order 29 at side 5220. Orient the square so all the widths
are multiples of 29. Index the possible heights by the width / 29. -/
namespace Perfect.Gap
open Finset

private def possible (p : ℕ → Prop) [DecidablePred p] :=
  (range 181).filter fun q => 7 ≤ q ∧ q ∣ 32400 ∧ p (32400/q)

private theorem bound (B : Rows 5220 939600)
    (wide : ∀ i ∈ B.s, B.w i ≤ 5220) (inj : Set.InjOn B.h (B.s : Set ℕ))
    (full : ∀ i ∈ B.s, 29 ∣ B.w i) (p : ℕ → Prop) [DecidablePred p] :
    (B.s.filter (fun i => p (B.h i))).card ≤ (possible p).card := by
  let q := fun i => B.w i / 29
  have spec (i : ℕ) (hi : i ∈ B.s) :
      7 ≤ q i ∧ q i < 181 ∧ q i ∣ 32400 ∧ 32400 / q i = B.h i := by
    have eq : 29 * q i = B.w i := Nat.mul_div_cancel' (full i hi)
    have pr : q i * B.h i = 32400 := by
      have g := B.area i hi
      rw [← eq, Nat.mul_assoc] at g
      omega
    have lo : 7 ≤ q i := by
      by_contra small
      have z := Nat.mul_le_mul (show q i ≤ 6 by omega)
        (show B.h i ≤ 5220 by have := B.inside i hi; omega)
      omega
    have high := wide i hi
    exact ⟨lo, by omega, ⟨B.h i,pr.symm⟩, by rw [← pr, Nat.mul_div_cancel_left _ (by omega)]⟩
  refine card_le_card_of_injOn q ?_ ?_
  · intro i hi
    obtain ⟨h,t⟩ := mem_filter.mp hi
    obtain ⟨a,b,c,d⟩ := spec i h
    exact mem_filter.mpr ⟨mem_range.mpr b,a,c,by rwa [d]⟩
  · intro i hi j hj e
    have u := (mem_filter.mp hi).1
    have v := (mem_filter.mp hj).1
    apply inj u v
    rw [← (spec i u).2.2.2, ← (spec j v).2.2.2, e]

set_option maxRecDepth 4000
set_option maxHeartbeats 1500000

private theorem oriented (B : Rows 5220 939600)
    (wide : ∀ i ∈ B.s, B.w i ≤ 5220) (inj : Set.InjOn B.h (B.s : Set ℕ))
    (full : ∀ i ∈ B.s, 29 ∣ B.w i) (k : B.s.card = 29) : False := by
  have lim := bound B wide inj full (fun x => ¬ 3 ∣ x)
  rw [show (possible (fun x => ¬ 3 ∣ x)).card = 2 by decide +kernel] at lim
  have byThree := B.minority (by decide) Nat.prime_three (by decide)
  have all (i : ℕ) (hi : i ∈ B.s) : 3 ∣ B.h i := by
    by_contra hn
    have z : 0 < (B.s.filter (fun j => ¬ 3 ∣ B.h j)).card :=
      card_pos.mpr ⟨i,mem_filter.mpr ⟨hi,hn⟩⟩
    omega
  have small := bound B wide inj full (fun x => ¬ 25 ∣ x)
  rw [show (possible (fun x => ¬ 25 ∣ x)).card = 17 by decide +kernel] at small
  have big := bound B wide inj full (fun x => 3 ∣ x ∧ 25 ∣ x)
  rw [show (possible (fun x => 3 ∣ x ∧ 25 ∣ x)).card = 13 by decide +kernel] at big
  have eq : B.s.filter (fun i => 3 ∣ B.h i ∧ 25 ∣ B.h i) =
      B.s.filter (fun i => 25 ∣ B.h i) := by
    ext i
    simp only [mem_filter]
    exact ⟨fun h => ⟨h.1,h.2.2⟩,fun h => ⟨h.1,all i h.1,h.2⟩⟩
  rw [eq] at big
  have split := sum_filter_add_sum_filter_not B.s (fun i => 25 ∣ B.h i) (fun _ => (1:ℕ))
  simp only [sum_const, smul_eq_mul, mul_one] at split
  have five := B.powerCount (by decide) (show Nat.Prime 5 by decide) 2
  rw [show (5:ℕ)^2=25 by decide, if_neg (by decide)] at five
  have := Nat.modEq_zero_iff_dvd.mp five
  omega

theorem no5220 {A : ℕ} (S : Square 5220 A) (k : S.s.card = 29) : False := by
  have a := S.toRows.budget
  rw [k] at a
  have hA : A = 939600 := by omega
  subst A
  have p : Nat.Prime 29 := by decide
  by_cases h : ∀ i ∈ S.s, 29 ∣ S.w i
  · exact oriented S.toRows (fun i hi => by have := S.inX i hi; omega) S.distinctH h k
  have c := S.transposed.minority (by decide) p (by decide)
  have e : 0 < (S.s.filter (fun i => ¬ 29 ∣ S.w i)).card := by
    push_neg at h
    obtain ⟨i,u,v⟩ := h
    exact card_pos.mpr ⟨i,mem_filter.mpr ⟨u,v⟩⟩
  have sub := filter_subset (fun i => ¬ 29 ∣ S.w i) S.s
  have same := eq_of_subset_of_card_le sub (k.le.trans (Nat.le_of_dvd e c))
  have turn (i : ℕ) (hi : i ∈ S.s) : 29 ∣ S.h i := by
    have z : 29 ∣ S.w i * S.h i := by rw [S.area i hi]; decide
    exact (p.dvd_mul.mp z).resolve_left (mem_filter.mp (same.symm ▸ hi :
      i ∈ S.s.filter (fun j => ¬29 ∣ S.w j))).2
  exact oriented S.transposed (fun i hi => by
    change S.h i ≤ 5220
    have := S.inside i hi
    omega) S.distinctW turn k
end Perfect.Gap
#print axioms Perfect.Gap.no5220
