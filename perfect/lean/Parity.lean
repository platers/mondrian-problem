import Perfect

/-! A parity test that works before the orientations are known.
If the power of two in the area has odd exponent 2j−1, exactly one
dimension of each tile avoids 2^j. Pick a side on every tile, for
example the unique dimension indivisible by seven. -/
namespace Perfect.Rows
open Finset
variable {n A : ℕ} (B : Perfect.Rows n A)

private lemma power {x : ℕ} (hx : x ≠ 0) (d : ℕ) :
    2^d ∣ x ↔ d ≤ x.factorization 2 := by
  constructor
  · intro h
    have v := (Nat.factorization_le_iff_dvd (pow_pos Nat.prime_two.pos d).ne' hx).mpr h 2
    rwa [Nat.factorization_pow_self Nat.prime_two] at v
  · intro h
    exact (Nat.pow_dvd_pow _ h).trans (Nat.ordProj_dvd _ _)

private lemma uniqueSide {j : ℕ} (ha : 0 < A) (e : A.factorization 2 + 1 = j+j)
    (i : ℕ) (hi : i ∈ B.s) :
    (¬ 2^j ∣ B.w i) ↔ 2^j ∣ B.h i := by
  have t : B.w i * B.h i ≠ 0 := by rw [B.area i hi]; exact ha.ne'
  have u := left_ne_zero_of_mul t
  have v := right_ne_zero_of_mul t
  have h : A.factorization 2 = (B.w i).factorization 2 + (B.h i).factorization 2 := by
    have h' : (B.w i * B.h i).factorization 2 =
        (B.w i).factorization 2 + (B.h i).factorization 2 := by
      rw [Nat.factorization_mul u v]
      rfl
    rw [B.area i hi] at h'
    exact h'
  rw [power u, power v]
  omega

private lemma indicator (s : Finset ℕ) (f : ℕ → Prop) [DecidablePred f] :
    (s.filter f).card = ∑ i ∈ s, if f i then (1:ℕ) else 0 := by
  rw [← sum_filter]
  simp

private lemma sumParity {s : Finset ℕ} {f g : ℕ → ℕ}
    (h : ∀ i ∈ s, f i ≡ g i [MOD 2]) : ∑ i ∈ s, f i ≡ ∑ i ∈ s, g i [MOD 2] := by
  induction s using Finset.induction_on with
  | empty => simp; rfl
  | @insert i s hi ih =>
    rw [sum_insert hi, sum_insert hi]
    exact (h i (mem_insert_self _ _)).add (ih fun j hj => h j (mem_insert_of_mem hj))

/-- Select the height where f holds and the width elsewhere.
Count selected dimensions avoiding the given power of two. -/
theorem selectedParity {j : ℕ} (ha : 0 < A) (e : A.factorization 2 + 1 = j+j)
    (hn : 2^j ∣ n) (hk : 2 ∣ B.s.card)
    (f : ℕ → Prop) [DecidablePred f] :
    (B.s.filter (fun i => ¬ 2^j ∣ (if f i then B.h i else B.w i))).card ≡
      (B.s.filter f).card [MOD 2] := by
  have h := B.powerCount ha Nat.prime_two j
  rw [if_pos hn] at h
  have evenH := h.trans (Nat.modEq_zero_iff_dvd.mpr hk)
  have pair :
      (B.s.filter (fun i => ¬ 2^j ∣ (if f i then B.h i else B.w i))).card ≡
      (B.s.filter f).card + (B.s.filter (fun i => 2^j ∣ B.h i)).card [MOD 2] := by
    simp only [indicator, ← Finset.sum_add_distrib]
    apply sumParity
    intro i hi
    have hi' := B.uniqueSide ha e i hi
    by_cases hf : f i <;> by_cases hh : 2^j ∣ B.h i <;>
      simp [hf, hi', hh] <;> decide
  exact pair.trans (by simpa using (Nat.ModEq.refl (B.s.filter f).card).add evenH)

/-- At side 5,040 with area 604,800, orient every tile so the
dimension avoiding seven is the chosen one. -/
theorem split42 (T : Perfect.Rows 5040 604800) (k : T.s.card = 42) :
    (T.s.filter (fun i => ¬ 16 ∣ (if ¬ 7 ∣ T.h i then T.h i else T.w i))).card ≡
      (T.s.filter (fun i => ¬ 7 ∣ T.h i)).card [MOD 2] := by
  have a := (power (x:=604800) (by decide) 7).mp (by decide)
  have b := mt (power (x:=604800) (by decide) 8).mpr (by decide)
  exact T.selectedParity (j:=4) (by decide) (by omega) (by decide)
      (by rw [k]; decide) (fun i => ¬ 7 ∣ T.h i)
end Perfect.Rows
#print axioms Perfect.Rows.selectedParity
#print axioms Perfect.Rows.split42

namespace Perfect.Rows
open Finset

/-- Color grid lines cyclically. For every color, the total width
starting at that color equals the total width ending there. -/
theorem period {n A m : ℕ} (B : Perfect.Rows n A) (hm : m ∣ n) (r : ℕ) :
    (∑ i ∈ B.s, if B.y i % m = r then (B.w i : ℤ) else 0) =
      ∑ i ∈ B.s, if (B.y i + B.h i) % m = r then (B.w i : ℤ) else 0 := by
  have h := B.potential (fun t => if t % m = r then 1 else 0)
  simp only [Nat.mod_eq_zero_of_dvd hm, Nat.zero_mod, sub_self, mul_zero,
    mul_sub, mul_ite, mul_one, Finset.sum_sub_distrib] at h
  exact (sub_eq_zero.mp h).symm

end Perfect.Rows
#print axioms Perfect.Rows.period
