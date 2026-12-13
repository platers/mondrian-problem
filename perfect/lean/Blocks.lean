import Perfect

/-! A weighted graph argument for a prime p and p-free tile heights.
Use units of the largest power of p dividing the area along the horizontal
axis. Each directed edge then contributes the same area C, coprime to p. -/
namespace Blocks
open Finset
variable {p C : ℕ} {E V : Finset ℕ} {a b w : ℕ → ℕ}

def load (E : Finset ℕ) (a w : ℕ → ℕ) (v : ℕ) :=
  ∑ i ∈ E, if a i = v then w i else 0

private lemma sumMod (s : Finset ℕ) (f g : ℕ → ℕ)
    (e : ∀ i ∈ s, f i ≡ g i [MOD p]) :
    (∑ i ∈ s, f i) ≡ (∑ i ∈ s, g i) [MOD p] := by
  induction s using Finset.induction_on with
  | empty => simp; rfl
  | @insert i s hi ih =>
    rw [sum_insert hi, sum_insert hi]
    exact (e i (mem_insert_self _ _)).add (ih fun j hj => e j (mem_insert_of_mem hj))

theorem collect (x : ℕ → ℕ) (w : ℕ → ℕ) (ha : ∀ i ∈ E, a i ∈ V) :
    (∑ v ∈ V, x v * load E a w v) = ∑ i ∈ E, x (a i) * w i := by
  unfold load
  simp_rw [mul_sum]
  rw [sum_comm]
  apply sum_congr rfl
  intro i hi
  simp [mul_ite, ha i hi, eq_comm]

/-- A piece attached to the rest of a graph at one vertex is balanced
at that vertex too. -/
theorem joint (ha : ∀ i ∈ E, a i ∈ V) (hb : ∀ i ∈ E, b i ∈ V)
    {t : ℕ} (ht : t ∈ V)
    (h : ∀ v ∈ V, v ≠ t → load E a w v ≡ load E b w v [MOD p]) :
    load E a w t ≡ load E b w t [MOD p] := by
  have a1 := collect (fun _ => 1) w ha
  have b1 := collect (fun _ => 1) w hb
  simp only [one_mul] at a1 b1
  have total := a1.trans b1.symm
  rw [← add_sum_erase _ _ ht, ← add_sum_erase V (load E b w) ht] at total
  have q := sumMod (V.erase t) (load E a w) (load E b w) (p := p)
    (fun i hi => h i (mem_erase.mp hi).2 (mem_erase.mp hi).1)
  exact q.add_right_cancel (by rw [total])

/-- Each balanced block has an edge count divisible by p. -/
theorem count (ha : ∀ i ∈ E, a i ∈ V) (hb : ∀ i ∈ E, b i ∈ V)
    (x : ℕ → ℕ) (hp : Nat.Coprime C p)
    (area : ∀ i ∈ E, x (b i) * w i = x (a i) * w i + C)
    (bal : ∀ v ∈ V, load E a w v ≡ load E b w v [MOD p]) :
    p ∣ E.card := by
  have q := sumMod V (fun v => x v * load E a w v) (fun v => x v * load E b w v)
    (p := p) (fun v hv => (bal v hv).mul_left _)
  rw [collect x w ha, collect x w hb, sum_congr rfl area, sum_add_distrib,
      sum_const, smul_eq_mul] at q
  have d : E.card * C ≡ 0 [MOD p] := by
    apply (Nat.ModEq.refl (∑ i ∈ E, x (a i)*w i)).add_left_cancel
    rw [add_zero]
    exact q.symm
  exact hp.symm.dvd_of_dvd_mul_right (Nat.modEq_zero_iff_dvd.mp d)
end Blocks
#print axioms Blocks.joint
#print axioms Blocks.count
