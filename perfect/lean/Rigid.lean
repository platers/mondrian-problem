import Blocks

/-! Rigidity with a fixed directed seam graph. The same argument works over
the positive reals. Here all lengths are integers, as in the puzzle. -/
open Finset Blocks
namespace Rigid

structure Drawing (E V : Finset ℕ) (a b : ℕ → ℕ) (l r n A : ℕ) where
  x : ℕ → ℕ
  w : ℕ → ℕ
  h : ℕ → ℕ
  left : x l = 0
  right : x r = n
  src : ∀ i ∈ E, a i ∈ V
  dst : ∀ i ∈ E, b i ∈ V
  right_mem : r ∈ V
  width : ∀ i ∈ E, x (b i) = x (a i) + w i
  area : ∀ i ∈ E, w i * h i = A
  balance : ∀ v ∈ V, load E b h v + (if v = l then n else 0)
                       = load E a h v + (if v = r then n else 0)

variable {E V : Finset ℕ} {a b : ℕ → ℕ} {l r n A : ℕ}
variable (P Q : Drawing E V a b l r n A)

/-- Widths from P and heights from Q give the same total area. -/
theorem mixed : ∑ i ∈ E, P.w i * Q.h i = n * n := by
  have t : ∀ v ∈ V, P.x v * load E b Q.h v =
      P.x v * load E a Q.h v + (if v = r then n * n else 0) := by
    intro v hv
    have z := congrArg (P.x v * ·) (Q.balance v hv)
    have z₀ : P.x v * (if v = l then n else 0) = 0 := by
      by_cases e : v = l <;> simp [e, P.left]
    have z₁ : P.x v * (if v = r then n else 0) = (if v = r then n*n else 0) := by
      by_cases e : v = r <;> simp [e, P.right]
    simpa only [mul_add, z₀, z₁, add_zero] using z
  have T := sum_congr (s₁ := V) rfl t
  rw [sum_add_distrib, collect P.x Q.h P.dst, collect P.x Q.h P.src] at T
  have u : ∀ i ∈ E, P.x (b i) * Q.h i =
      P.x (a i) * Q.h i + P.w i * Q.h i := by
    intro i hi
    rw [P.width i hi, add_mul]
  rw [sum_congr rfl u, sum_add_distrib] at T
  simpa [P.right_mem] using T

private theorem cross {w h W H : ℕ} (e : w * h = W * H) (hp : 0 < H)
    (d : w < W) : w * h + W * H < w * H + W * h := by
  have q := Nat.mul_lt_mul_of_pos_right d hp
  have g : H < h := by
    by_contra! j
    have := Nat.mul_le_mul_left w j
    omega
  obtain ⟨c, hc⟩ := Nat.exists_eq_add_of_le d.le
  have cp : 0 < c := by omega
  have := Nat.mul_lt_mul_of_pos_left g cp
  rw [hc, add_mul, add_mul]
  omega

/-- Fix each tile's left and right seams. Equal area fixes all dimensions. -/
theorem unique (hp : 0 < A) : ∀ i ∈ E, P.w i = Q.w i ∧ P.h i = Q.h i := by
  have step : ∀ i ∈ E, P.w i * P.h i + Q.w i * Q.h i ≤
      P.w i * Q.h i + Q.w i * P.h i := by
    intro i hi
    have p := P.area i hi
    have q := Q.area i hi
    rcases lt_trichotomy (P.w i) (Q.w i) with h|h|h
    · exact (cross (p.trans q.symm) (Nat.pos_of_mul_pos_left (q.symm ▸ hp)) h).le
    · rw [h, add_comm]
    · have z := cross (q.trans p.symm) (Nat.pos_of_mul_pos_left (p.symm ▸ hp)) h
      omega
  have each := (Finset.sum_eq_sum_iff_of_le step).1 (by
    rw [sum_add_distrib, sum_add_distrib, mixed P P, mixed Q Q, mixed P Q, mixed Q P])
  intro i hi
  have eq := each i hi
  have p := P.area i hi
  have q := Q.area i hi
  have hw : P.w i = Q.w i := by
    rcases lt_trichotomy (P.w i) (Q.w i) with h|h|h
    · have := cross (p.trans q.symm) (Nat.pos_of_mul_pos_left (q.symm ▸ hp)) h
      omega
    · exact h
    · have := cross (q.trans p.symm) (Nat.pos_of_mul_pos_left (p.symm ▸ hp)) h
      omega
  refine ⟨hw, ?_⟩
  rw [hw] at p
  exact Nat.eq_of_mul_eq_mul_left (Nat.pos_of_mul_pos_right (q.symm ▸ hp)) (p.trans q.symm)

end Rigid
#print axioms Rigid.mixed
#print axioms Rigid.unique
