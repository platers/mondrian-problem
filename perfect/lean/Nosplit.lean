import Area

namespace Perfect
open Finset
variable {n A p : ℕ}

theorem Rows.spare (B : Rows n A) (hn : 0 < n) (hp : p.Prime)
    (free : ¬p ∣ B.s.card) (short : ∀ i ∈ B.s, B.h i < n) :
    (B.exceptions (p^n.factorization p)).card + 2 ≤ B.s.card := by
  let b := n.factorization p
  let q := p^b
  have no : ¬p^(b+1) ∣ n := by
    intro d
    have l := (Nat.factorization_le_iff_dvd (pow_pos hp.pos (b+1)).ne' hn.ne').mpr d p
    rw [Nat.factorization_pow_self hp] at l
    exact (Nat.not_succ_le_self b) l
  have big (i : ℕ) (hi : i ∈ B.s) (small : ¬q ∣ B.h i) : p^(b+1) ∣ B.w i := by
    have dv : p^(b+b) ∣ A := by
      apply ((hp.coprime_iff_not_dvd.mpr free).pow_left (b+b)).dvd_of_dvd_mul_left
      rw [B.budget,pow_add]
      exact Nat.mul_dvd_mul (Nat.ordProj_dvd _ _) (Nat.ordProj_dvd _ _)
    rw [← B.area i hi] at dv
    have nz : B.w i * B.h i ≠ 0 := by
      rw [B.area i hi]
      intro h
      have eq := B.budget
      simp only [h, mul_zero] at eq
      exact (Nat.mul_pos hn hn).ne' eq.symm
    have z1 := left_ne_zero_of_mul nz
    have z2 := right_ne_zero_of_mul nz
    have e := (Nat.factorization_le_iff_dvd (pow_pos hp.pos _).ne' nz).mpr dv p
    rw [Nat.factorization_pow_self hp, Nat.factorization_mul z1 z2, Finsupp.add_apply] at e
    have v : (B.h i).factorization p < b := by
      by_contra! v
      exact small ((Nat.pow_dvd_pow p v).trans (Nat.ordProj_dvd _ _))
    exact (Nat.pow_dvd_pow p (show b+1 ≤ (B.w i).factorization p by omega)).trans
      (Nat.ordProj_dvd _ _)
  let S := B.s.filter fun i => q ∣ B.h i
  have meet (r : ℕ) (hr : r < n) :
      ∃ i ∈ S, B.y i ≤ r ∧ r < B.y i + B.h i := by
    by_contra bad
    push_neg at bad
    apply no
    rw [← B.cover r (mem_range.mpr hr)]
    apply dvd_sum
    intro i hi
    split
    · rename_i h
      exact big i hi (fun v => (Nat.not_lt_of_le (bad i (mem_filter.mpr ⟨hi,v⟩) h.1)) h.2)
    · exact dvd_zero _
  obtain ⟨i,hi,e,_⟩ := meet 0 hn
  obtain ⟨j,hj,_,v⟩ := meet (n-1) (by omega)
  have ne : i ≠ j := by
    intro t
    subst j
    have := short i (mem_filter.mp hi).1
    omega
  have two : 2 ≤ S.card := by
    have sub : ({i,j} : Finset ℕ) ⊆ S := by
      intro k h
      simp only [mem_insert,mem_singleton] at h
      rcases h with rfl|rfl
      · exact hi
      · exact hj
    simpa [ne] using card_le_card sub
  have eq := sum_filter_add_sum_filter_not B.s (fun i => q ∣ B.h i) (fun _ => (1:ℕ))
  simp only [sum_const,smul_eq_mul,mul_one] at eq
  change S.card + (B.exceptions q).card = B.s.card at eq
  change (B.exceptions q).card + 2 ≤ B.s.card
  omega

theorem Rows.no_span_bound (B : Rows n A) (hn : 0 < n) (ha : 0 < A)
    (short : ∀ i ∈ B.s, B.h i < n) (i : ℕ) (hi : i ∈ B.s)
    (hp : p.Prime) (free : ¬p ∣ B.s.card) :
    p^n.factorization p ∣ (B.s.card-2).factorial * B.h i := by
  have size := B.spare hn hp free short
  apply (B.localDenominator ha hp i hi _ (Nat.ordProj_dvd n p)).trans
  exact Nat.mul_dvd_mul_right (Nat.factorial_dvd_factorial (by omega)) _
end Perfect
#print axioms Perfect.Rows.spare
#print axioms Perfect.Rows.no_span_bound

namespace Perfect.Rows
open Finset
variable {n A : ℕ} (B : Rows n A)

theorem shortDenominator (hn : 0 < n) (ha : 0 < A)
    (many : 2 ≤ B.s.card) (short : ∀ i ∈ B.s, B.h i < n)
    (i : ℕ) (hi : i ∈ B.s) :
    n ∣ (B.s.card * (B.s.card-2).factorial) * B.h i := by
  let k := B.s.card
  apply (Nat.dvd_iff_prime_pow_dvd_dvd _ _).mpr
  intro p e hp d
  by_cases div : p ∣ k
  · have free : ¬p ∣ k-1 := by
      intro low
      have f : p ∣ k-(k-1) := Nat.dvd_sub div low
      rw [show k-(k-1) = 1 by unfold k; omega] at f
      exact hp.not_dvd_one f
    have grow : k.factorial = (k*(k-2).factorial)*(k-1) := by
      have eq := Nat.factorial_succ (k-1)
      rw [Nat.sub_add_cancel (show 1 ≤ k by unfold k; omega)] at eq
      have eq' := Nat.factorial_succ (k-2)
      rw [show k-2+1 = k-1 by unfold k; omega] at eq'
      rw [eq,eq']; ac_rfl
    have v : p^e ∣ k.factorial * B.h i := d.trans (B.denominator ha i hi)
    rw [grow, mul_right_comm] at v
    exact ((hp.coprime_iff_not_dvd.mpr free).pow_left e).dvd_of_dvd_mul_right v
  · have l := (Nat.factorization_le_iff_dvd (pow_pos hp.pos e).ne' hn.ne').mpr d p
    rw [Nat.factorization_pow_self hp] at l
    rw [mul_assoc]
    exact dvd_mul_of_dvd_right ((Nat.pow_dvd_pow _ l).trans
      (B.no_span_bound hn ha short i hi hp div)) _
end Perfect.Rows
#print axioms Perfect.Rows.shortDenominator
