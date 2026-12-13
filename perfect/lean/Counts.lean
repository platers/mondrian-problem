import Solution
import Minimum
import Thirty
import Smaller

namespace Extension.Board
variable {n k A : ℕ} (B : Board n k A)
private def v (n : ℕ) := n.factorization 2
private lemma mulV {x y : ℕ} (hx : 0 < x) (hy : 0 < y) : v (x*y) = v x + v y := by
  unfold v
  rw [Nat.factorization_mul hx.ne' hy.ne']
  rfl
private lemma freeV {m : ℕ} (free : ¬2 ∣ m) : v m = 0 :=
  Nat.factorization_eq_zero_of_not_dvd free

private def regular : Prop :=
  (¬2 ∣ k → ∀ i < k, v n ≤ v (B.t i).w) ∧
  (2 ∣ k → ∀ i < k, v n ≤ v (B.t i).h ∧ v (B.t i).w < v n)

private lemma toEven (r : B.ready) (ok : B.regular) (h : 2 ∣ k+1) :
    ∀ i < k+1, v ((k+1)*n) ≤ v ((B.extend r).t i).h ∧
      v ((B.extend r).t i).w < v ((k+1)*n) := by
  have hk : ¬ 2 ∣ k := by omega
  have pos : 0 < v k.succ := by
    have a := (Nat.factorization_le_iff_dvd (by decide : (2:ℕ) ≠ 0)
      (Nat.succ_pos k).ne').mpr h 2
    have b : (2:ℕ).factorization 2 = 1 := by simpa using
      (Nat.factorization_pow_self (n:=1) Nat.prime_two)
    rw [b] at a
    exact a
  intro i hi
  have u : v ((k+1)*n) ≤ v ((B.extend r).t i).h := by
    change _ ≤ v (B.extendTiles i).h
    unfold extendTiles
    split
    · rename_i small
      simp only [old, mulV (Nat.succ_pos _) B.npos, mulV (Nat.succ_pos _) (B.fits i small).1]
      exact Nat.add_le_add_left (ok.1 hk i small) _
    · exact le_rfl
  refine ⟨u,?_⟩
  have e := congrArg v ((B.extend r).area i hi)
  have f := (B.extend r).fits i hi
  rw [mulV f.1 f.2.1, mulV B.npos (Nat.mul_pos (Nat.succ_pos _) B.npos),
    mulV (Nat.succ_pos _) B.npos] at e
  rw [mulV (Nat.succ_pos _) B.npos] at u ⊢
  omega

private lemma toOdd (r : B.ready) (ok : B.regular) (h : ¬2 ∣ k+1) :
    ∀ i < k+1, v ((k+1)*n) ≤ v ((B.extend r).t i).w := by
  intro i _
  have hk : 2 ∣ k := by omega
  change _ ≤ v (B.extendTiles i).w
  rw [mulV (Nat.succ_pos _) B.npos, freeV h, zero_add]
  unfold extendTiles
  split
  · rename_i small
    have kp : 0 < k := by have := B.many; omega
    simp only [old,mulV kp (B.fits i small).2.1]
    have := (ok.2 hk i small).1
    omega
  · exact le_rfl

private lemma nextPerfect (r : B.ready) (ok : B.regular) :
    (B.extend r).perfect := by
  intro i hi j hj _ e
  have eq := congrArg v e.1
  by_cases h : 2 ∣ k+1
  · have a := (B.toEven r ok h i hi).2
    have b := (B.toEven r ok h j hj).1
    omega
  have a := B.toOdd r ok h i hi
  rw [mulV (Nat.succ_pos _) B.npos, freeV h, zero_add, eq] at a
  change v n ≤ v (B.extendTiles j).h at a
  unfold extendTiles at a
  split at a
  · rename_i small
    simp only [old,mulV (Nat.succ_pos _) (B.fits j small).1,freeV h, zero_add] at a
    exact (Nat.not_le_of_lt (ok.2 (by omega) j small).2) a
  · rename_i large
    have w := B.readyExt r i hi
    rw [e.1] at w
    change (B.extendTiles j).h < _ at w
    rw [extendTiles,if_neg large] at w
    exact (Nat.lt_irrefl _) w

set_option maxRecDepth 16384 in
private theorem baseCheck : ∀ i : Fin 25, (Mondrian.Case25.tile i.val).w < 110880000 ∧
    256 ∣ (Mondrian.Case25.tile i.val).w := by decide +kernel

private theorem base :
    ∃ n A, ∃ C : Board n 25 A, C.ready ∧ C.perfect ∧ C.regular := by
  let T := Mondrian.Case25.witness.board
  have r : T.ready := fun i hi => (baseCheck ⟨i,hi⟩).1
  refine ⟨_,_,T,r,Mondrian.Case25.witness.perfectBoard,?_,?_⟩
  · intro _ i hi
    have d : 2^8 ∣ (T.t i).w := (baseCheck ⟨i,hi⟩).2
    have g := (Nat.factorization_le_iff_dvd (by decide : (2:ℕ)^8 ≠ 0)
      (T.fits i hi).1.ne').mpr d 2
    rw [Nat.factorization_pow_self Nat.prime_two] at g
    have z : v 110880000 ≤ 8 := by
      by_contra! a
      have dv : 2^9 ∣ (110880000 : ℕ) :=
        (Nat.pow_dvd_pow 2 a).trans (Nat.ordProj_dvd _ 2)
      exact (by decide : ¬2^9 ∣ (110880000 : ℕ)) dv
    exact z.trans g
  · intro bad
    omega
private theorem growAll : ∀ m : ℕ, 25 ≤ m →
    ∃ n A, ∃ C : Board n m A, C.ready ∧ C.perfect ∧ C.regular := by
  intro m h
  induction m,h using Nat.le_induction with
  | base => exact base
  | succ m _ ih =>
    obtain ⟨_,_,C,r,_,ok⟩ := ih
    exact ⟨_,_,C.extend r,C.readyExt r,C.nextPerfect r ok,C.toOdd r ok,C.toEven r ok⟩

theorem allCounts (m : ℕ) (h : 24 ≤ m) : ∃ n A, ∃ C : Board n m A, C.perfect := by
  by_cases big : 25 ≤ m
  · obtain ⟨_,_,C,_,p,_⟩ := growAll m big
    exact ⟨_,_,C,p⟩
  have hm : m = 24 := by omega
  subst m
  exact ⟨_,_,_,Mondrian.Case24.witness.perfectBoard⟩
end Extension.Board
#print axioms Extension.Board.allCounts

namespace Mondrian
open Finset

theorem Case24.all_cells (x y : ℕ) (hx : x < 4435200) (hy : y < 4435200) :
    ∃! i, i < 24 ∧ contains (Case24.tile i) x y := Case24.witness.exactlyOnce x y hx hy

theorem Case26.all_cells (x y : ℕ) (hx : x < 2402400) (hy : y < 2402400) :
    ∃! i, i < 26 ∧ contains (Case26.tile i) x y := Case26.witness.exactlyOnce x y hx hy

theorem Case30.all_cells (x y : ℕ) (hx : x < 252806400) (hy : y < 252806400) :
    ∃! i, i < 30 ∧ contains (Case30.tile i) x y := Case30.witness.exactlyOnce x y hx hy

theorem Case37.all_cells (x y : ℕ) (hx : x < 164102400) (hy : y < 164102400) :
    ∃! i, i < 37 ∧ contains (Case37.tile i) x y := Case37.witness.exactlyOnce x y hx hy

theorem Case39.all_cells (x y : ℕ) (hx : x < 5114459750400) (hy : y < 5114459750400) :
    ∃! i, i < 39 ∧ contains (Case39.tile i) x y := Case39.witness.exactlyOnce x y hx hy

/-- The full geometric conclusion, including coverage and the area score,
for every prescribed number of pieces from 24 on. -/
theorem all_scores_zero (k : ℕ) (h : 24 ≤ k) :
    ∃ n A, ∃ f : ℕ → Rect, ∃ hk : 0 < k, Perfect n k A f ∧
      (∀ x < n, ∀ y < n, ∃! i, i < k ∧ contains (f i) x y) ∧
      score f k hk = 0 := by
  obtain ⟨n,A,B,ok⟩ := Extension.Board.allCounts k h
  let f : ℕ → Rect := fun i => ⟨(B.t i).x,(B.t i).y,(B.t i).w,(B.t i).h⟩
  have cert : Perfect n k A f := by
    refine ⟨B.npos,B.many,B.sum,B.fits,B.area,B.sep,?_⟩
    intro i hi j hj ne
    refine ⟨fun e => ne (B.distinct i hi j hj e),fun e => ne (B.uniqueH i hi j hj e),?_,?_⟩
    · intro eq
      change (B.t i).w = (B.t j).h at eq
      apply ok i hi j hj ne
      refine ⟨eq,Nat.mul_left_cancel (B.fits i hi).1 ?_⟩
      rw [B.area i hi, eq, Nat.mul_comm (B.t j).h, B.area j hj]
    · intro eq
      change (B.t i).h = (B.t j).w at eq
      apply ok i hi j hj ne
      refine ⟨Nat.mul_right_cancel (B.fits i hi).2.1 ?_,eq⟩
      rw [B.area i hi, eq, Nat.mul_comm (B.t j).h, B.area j hj]
  have hk : 0 < k := by omega
  refine ⟨n,A,f,hk,cert,fun x hx y hy => cert.exactlyOnce x y hx hy,?_⟩
  let a := fun i => (f i).w * (f i).h
  have same (i : ℕ) (hi : i ∈ range k) : a i = A := cert.equalArea i (mem_range.mp hi)
  have ne : (range k).Nonempty := nonempty_range_iff.mpr hk.ne'
  change (range k).sup' ne a - (range k).inf' ne a = 0
  rw [sup'_eq_of_forall ne a same, inf'_eq_of_forall ne a same, Nat.sub_self]
end Mondrian
#print axioms Mondrian.Case39.all_cells
#print axioms Mondrian.all_scores_zero
#print axioms Mondrian.Case30.all_cells
#print axioms Mondrian.Case37.all_cells
#print axioms Mondrian.Case24.all_cells
#print axioms Mondrian.Case26.all_cells
