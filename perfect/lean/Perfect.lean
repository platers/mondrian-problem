import Mathlib.NumberTheory.Divisors
import Mathlib.Data.Nat.Factorization.Basic
import Mathlib.Data.Nat.Prime.Basic
import Mathlib.Data.Nat.ModEq
import Mathlib.Algebra.BigOperators.Ring.Finset
import Mathlib.Tactic.Positivity
import Mathlib.Order.Interval.Finset.Nat
import Mathlib.Algebra.Order.BigOperators.Group.Finset
open Finset

/-!
# A power-of-a-prime counting rule for equal-area tilings

The only geometric hypothesis is that the tile widths covering each row sum
to n. Transpose the tiling to apply the same result to widths.
-/
namespace Perfect

structure Rows (n A : ℕ) where
  s : Finset ℕ
  w : ℕ → ℕ
  y : ℕ → ℕ
  h : ℕ → ℕ
  inside : ∀ i ∈ s, y i + h i ≤ n
  area : ∀ i ∈ s, w i * h i = A
  cover : ∀ r ∈ range n,
    ∑ i ∈ s, (if y i ≤ r ∧ r < y i + h i then w i else 0) = n

private lemma intervalSum (g : ℕ → ℕ) (y h n : ℕ) (b : y+h ≤ n) :
    ∑ r ∈ range n, (if y ≤ r ∧ r < y+h then g r else 0) =
    ∑ j ∈ range h, g (y+j) := by
  obtain ⟨a, rfl⟩ := Nat.exists_eq_add_of_le b
  rw [sum_range_add, sum_range_add]
  have h1 : (∑ r ∈ range y, (if y ≤ r ∧ r < y+h then g r else 0)) = 0 :=
    sum_eq_zero fun r hr => if_neg (by have := mem_range.mp hr; omega)
  have h2 : (∑ r ∈ range a, (if y ≤ y+h+r ∧ y+h+r < y+h then g (y+h+r) else 0)) = 0 :=
    sum_eq_zero fun r _ => if_neg (by omega)
  rw [h1, h2, zero_add, add_zero]
  exact sum_congr rfl fun j hj => if_pos (by have := mem_range.mp hj; omega)

private lemma telescope (m y h : ℕ) :
    ∑ j ∈ range h, ((y+j+1)/m - (y+j)/m) = (y+h)/m - y/m := by
  induction h with
  | zero => simp
  | succ h ih =>
    rw [sum_range_succ, ih, ← Nat.add_assoc]
    have a := Nat.div_le_div_right (show y ≤ y+h by omega) (c := m)
    have b := Nat.div_le_div_right (show y+h ≤ y+h+1 by omega) (c := m)
    omega

def term (m w y h : ℕ) := w * ((y+h)/m - y/m)

variable {n A p : ℕ}

theorem Rows.moment (B : Rows n A) (m : ℕ) :
    ∑ i ∈ B.s, term m (B.w i) (B.y i) (B.h i) = term m n 0 n := by
  let g := fun r : ℕ => (r+1)/m - r/m
  have eq (i : ℕ) (hi : i ∈ B.s) :
      term m (B.w i) (B.y i) (B.h i) =
      ∑ r ∈ range n, (if B.y i ≤ r ∧ r < B.y i + B.h i then B.w i else 0) * g r := by
    simp_rw [ite_mul, zero_mul]
    rw [intervalSum (fun r => B.w i * g r) _ _ _ (B.inside i hi), ← mul_sum]
    unfold term g
    rw [telescope]
  rw [sum_congr rfl eq, sum_comm]
  calc
    _ = ∑ r ∈ range n, n * g r := by
      apply sum_congr rfl
      intro r hr
      rw [← sum_mul, B.cover r hr]
    _ = _ := by
      rw [← mul_sum]
      have h := telescope m 0 n
      simp only [zero_add] at h
      unfold g term
      rw [h, zero_add]

theorem Rows.budget (B : Rows n A) : B.s.card * A = n * n := by
  have e := B.moment 1
  simp only [term, Nat.div_one, Nat.add_sub_cancel_left] at e
  rw [sum_congr rfl B.area, sum_const, smul_eq_mul] at e
  exact e

private lemma split (hp : p.Prime) (a j w h : ℕ) (ha : p^a ∣ w*h)
    (hh : ¬ p^j ∣ h) : p^a * p ∣ p^j * w := by
  induction j generalizing w h with
  | zero => simp at hh
  | succ j ih =>
    by_cases ph : p ∣ h
    · obtain ⟨v, rfl⟩ := ph
      have h1 : p^a ∣ (p*w)*v := by rwa [mul_comm p w, mul_assoc]
      have h2 : ¬p^j ∣ v := by
        intro e
        apply hh
        rw [pow_succ']
        exact Nat.mul_dvd_mul_left p e
      rw [pow_succ, mul_assoc]
      exact ih _ _ h1 h2
    · have e := ((hp.coprime_iff_not_dvd.mpr ph).pow_left a).dvd_of_dvd_mul_right ha
      rw [pow_succ, mul_comm _ w, ← mul_assoc]
      exact Nat.mul_dvd_mul_right (dvd_mul_of_dvd_left e _) p

private lemma reduce (hp : p.Prime) (a j w y h : ℕ) (ha : p^a ∣ w*h) :
    p^j * term (p^j) w y h ≡ (if p^j ∣ h then w*h else 0) [MOD p^a*p] := by
  by_cases he : p^j ∣ h
  · rw [if_pos he]
    obtain ⟨v,rfl⟩ := he
    unfold term
    rw [Nat.add_mul_div_left y v (pow_pos hp.pos _), Nat.add_sub_cancel_left, mul_left_comm]
  · rw [if_neg he, Nat.modEq_zero_iff_dvd]
    unfold term
    rw [← mul_assoc]
    exact dvd_mul_of_dvd_left (split hp a j w h ha he) _

private lemma sumMod (s : Finset ℕ) {m : ℕ} (f g : ℕ → ℕ)
    (e : ∀ i ∈ s, f i ≡ g i [MOD m]) :
    (∑ i ∈ s, f i) ≡ (∑ i ∈ s, g i) [MOD m] := by
  induction s using Finset.induction_on with
  | empty => simp; rfl
  | @insert i s hi ih =>
    rw [sum_insert hi, sum_insert hi]
    exact (e i (mem_insert_self _ _)).add (ih fun j hj => e j (mem_insert_of_mem hj))

/-- Count the heights divisible by any specified prime power. -/
theorem Rows.powerCount (B : Rows n A) (ha : 0 < A) (hp : p.Prime) (j : ℕ) :
    (B.s.filter (fun i => p^j ∣ B.h i)).card ≡
      (if p^j ∣ n then B.s.card else 0) [MOD p] := by
  obtain ⟨a,u,hu,e⟩ := Nat.exists_eq_pow_mul_and_not_dvd ha.ne' p hp.ne_one
  have fac : p^a ∣ A := ⟨u,e⟩
  have hs := sumMod B.s
    (fun i => p^j * term (p^j) (B.w i) (B.y i) (B.h i))
    (fun i => if p^j ∣ B.h i then A else 0) (m := p^a*p) (by
      intro i hi
      have hh : p^a ∣ B.w i * B.h i := by rwa [B.area i hi]
      simpa only [B.area i hi] using reduce hp a j (B.w i) (B.y i) (B.h i) hh)
  rw [← mul_sum, B.moment, ← sum_filter, sum_const, smul_eq_mul] at hs
  have hn : p^a ∣ n*n := by rw [← B.budget]; exact dvd_mul_of_dvd_right fac _
  have r := hs.symm.trans (reduce hp a j n 0 n hn)
  have it : (if p^j ∣ n then B.s.card * A else 0) = (if p^j ∣ n then B.s.card else 0) * A := by split <;> simp
  rw [← B.budget, it] at r
  subst A
  rw [mul_left_comm _ (p^a) u, mul_left_comm (ite _ _ _ : ℕ) (p^a) u] at r
  exact Nat.ModEq.cancel_right_of_coprime (hp.coprime_iff_not_dvd.mpr hu)
    (Nat.ModEq.mul_left_cancel' (pow_pos hp.pos a).ne' r)

/-- If p divides the side length, the number of heights avoiding p is a
multiple of p. With a single such tile there must therefore be at least p. -/
theorem Rows.minority (B : Rows n A) (ha : 0 < A) (hp : p.Prime) (hn : p ∣ n) :
    p ∣ (B.s.filter (fun i => ¬ p ∣ B.h i)).card := by
  have eq := B.powerCount ha hp 1
  rw [pow_one, if_pos hn] at eq
  have c := sum_filter_add_sum_filter_not B.s (fun i => p ∣ B.h i) (fun _ => (1:ℕ))
  simp only [sum_const, smul_eq_mul, mul_one] at c
  rw [← c] at eq
  have h := Nat.modEq_iff_dvd.mp eq
  simp at h
  exact_mod_cast h


/-- If the part m of the side away from p has too few divisors of m²,
all heights share a factor of p. Apply also after transposition for widths. -/
theorem Rows.forceFactor (B : Rows n A) (ha : 0 < A) (hp : p.Prime)
    (hn : p ∣ n) {m b : ℕ} (hm : 0 < m) (e : n = p^b * m)
    (few : (m^2).divisors.card < p)
    (distinct : Set.InjOn B.h (B.s : Set ℕ)) :
    ∀ i ∈ B.s, p ∣ B.h i := by
  let S := B.s.filter fun i => ¬p ∣ B.h i
  have sub : Set.MapsTo B.h (S : Set ℕ) ((m^2).divisors : Set ℕ) := by
    intro i hi
    obtain ⟨h1,h2⟩ := mem_filter.mp hi
    apply Nat.mem_divisors.mpr
    refine ⟨?_, by positivity⟩
    have d : B.h i ∣ A := ⟨B.w i, (B.area i h1).symm.trans (mul_comm _ _)⟩
    have d2 : B.h i ∣ n*n := B.budget ▸ dvd_mul_of_dvd_right d B.s.card
    have d3 : B.h i ∣ p^(b*2) * m^2 := d2.trans (dvd_of_eq (by rw [e, ← pow_two, mul_pow, ← pow_mul]))
    exact ((hp.coprime_iff_not_dvd.mpr h2).pow_left (b*2)).symm.dvd_of_dvd_mul_left d3
  have hc : S.card ≤ (m^2).divisors.card := card_le_card_of_injOn B.h sub
    (fun _ hi _ hj => distinct (mem_filter.mp hi).1 (mem_filter.mp hj).1)
  intro i hi
  by_contra ne
  have pos : 0 < S.card := Finset.card_pos.mpr ⟨i, mem_filter.mpr ⟨hi,ne⟩⟩
  exact (not_le.mpr few) ((Nat.le_of_dvd pos (B.minority ha hp hn)).trans hc)

/-- Prime powers can be peeled off successively without assuming the
intermediate scaled grids have integral coordinates. -/
theorem Rows.liftFactor (B : Rows n A) (ha : 0 < A) (hp : p.Prime)
    {m b c : ℕ} (hm : 0 < m) (hc : 0 < c) (e : n = c * (p^(b+1) * m))
    (few : (m^2).divisors.card < p) (distinct : Set.InjOn B.h (B.s : Set ℕ))
    (ch : ∀ i ∈ B.s, c ∣ B.h i) (cw : ∀ i ∈ B.s, c ∣ B.w i) :
    ∀ i ∈ B.s, c*p ∣ B.h i := by
  obtain ⟨j,u,hu,ec⟩ := Nat.exists_eq_pow_mul_and_not_dvd hc.ne' p hp.ne_one
  have dp : p^(j+1) ∣ c*p := ⟨u, by rw [ec, pow_succ]; ac_rfl⟩
  have dn : p^(j+1) ∣ n :=
    dp.trans ⟨p^b*m, by rw [e, pow_succ]; ac_rfl⟩
  let S := B.s.filter fun i => ¬p^(j+1) ∣ B.h i
  have modS : p ∣ S.card := by
    have eq := B.powerCount ha hp (j+1)
    rw [if_pos dn] at eq
    have t := sum_filter_add_sum_filter_not B.s (fun i => p^(j+1) ∣ B.h i) (fun _ => (1:ℕ))
    simp only [sum_const, smul_eq_mul, mul_one] at t
    rw [← t] at eq
    have h := Nat.modEq_iff_dvd.mp eq
    simp at h
    unfold S
    exact_mod_cast h
  let f := fun i => B.h i / c
  have dec (i : ℕ) (hi : i ∈ B.s) : c * f i = B.h i := Nat.mul_div_cancel' (ch i hi)
  have sub : Set.MapsTo f (S : Set ℕ) ((m^2).divisors : Set ℕ) := by
    intro i hi
    obtain ⟨h1,h2⟩ := mem_filter.mp hi
    apply Nat.mem_divisors.mpr
    refine ⟨?_, by positivity⟩
    have free : ¬ p ∣ f i := by
      intro he
      apply h2
      rw [← dec i h1]
      exact dp.trans (Nat.mul_dvd_mul_left c he)
    have total : c^2 * f i ∣ n*n := by
      have d : c^2 * f i ∣ A := by
        calc
          _ = c * (B.h i) := by rw [pow_two, mul_assoc, dec i h1]
          _ ∣ B.w i * B.h i := Nat.mul_dvd_mul_right (cw i h1) _
          _ = A := B.area i h1
      exact d.trans ⟨B.s.card, B.budget.symm.trans (mul_comm _ _)⟩
    have d2 : c^2 * f i ∣ c^2 * (p^((b+1)*2) * m^2) :=
      total.trans (dvd_of_eq (by rw [e, ← pow_two, mul_pow, mul_pow, ← pow_mul]))
    exact ((hp.coprime_iff_not_dvd.mpr free).pow_left _).symm.dvd_of_dvd_mul_left
      (Nat.dvd_of_mul_dvd_mul_left (by positivity) d2)
  have inj : Set.InjOn f (S : Set ℕ) := by
    intro i hi l hl eq
    have hi' := (mem_filter.mp hi).1
    have hl' := (mem_filter.mp hl).1
    apply distinct hi' hl'
    rw [← dec i hi', ← dec l hl', eq]
  have bound := card_le_card_of_injOn f sub inj
  intro i hi
  have hh : p^(j+1) ∣ B.h i := by
    by_contra ne
    have pos : 0 < S.card := Finset.card_pos.mpr ⟨i, mem_filter.mpr ⟨hi,ne⟩⟩
    exact (not_le.mpr few) ((Nat.le_of_dvd pos modS).trans bound)
  rw [← dec i hi]
  apply Nat.mul_dvd_mul_left
  rw [← dec i hi, ec, pow_succ, mul_assoc] at hh
  exact (hp.coprime_iff_not_dvd.mpr hu).dvd_of_dvd_mul_left
    (Nat.dvd_of_mul_dvd_mul_left (pow_pos hp.pos _) hh)

/-- Build a family of impossible sizes from 1. An arbitrary positive power
of p may be appended when p exceeds the number of divisors of m². -/
inductive Peels : ℕ → Prop
  | one : Peels 1
  | step {m p : ℕ} (b : ℕ) (base : Peels m) (hm : 0 < m)
      (hp : p.Prime) (few : (m^2).divisors.card < p) : Peels (p^b*m)

structure Square (n A : ℕ) extends Rows n A where
  x : ℕ → ℕ
  inX : ∀ i ∈ s, x i + w i ≤ n
  cols : ∀ r ∈ range n,
    ∑ i ∈ s, (if x i ≤ r ∧ r < x i + w i then h i else 0) = n
  distinctH : Set.InjOn h (s : Set ℕ)
  distinctW : Set.InjOn w (s : Set ℕ)
  many : 2 ≤ s.card

def Square.transposed (B : Square n A) : Rows n A :=
  ⟨B.s,B.h,B.x,B.w,B.inX,fun i hi => (mul_comm _ _).trans (B.area i hi),B.cols⟩

def Square.Common (B : Square n A) (c : ℕ) :=
  (∀ i ∈ B.s, c ∣ B.h i) ∧ (∀ i ∈ B.s, c ∣ B.w i)

theorem Square.finish (B : Square n A) (ha : 0 < A) {m : ℕ} (peel : Peels m)
    {c : ℕ} (hc : 0 < c) (e : n = c*m) (h : B.Common c) : B.Common n := by
  induction peel generalizing c with
  | one => rw [mul_one] at e; exact (show c = n from e.symm) ▸ h
  | @step m p b base hm hp few ih =>
    induction b generalizing c with
    | zero => rw [pow_zero, one_mul] at e; exact ih hc e h
    | succ b rec =>
      have g := B.toRows.liftFactor ha hp hm hc e few B.distinctH h.1 h.2
      have f := B.transposed.liftFactor ha hp hm hc e few B.distinctW h.2 h.1
      exact rec (Nat.mul_pos hc hp.pos) (by rw [e, pow_succ]; ac_rfl) ⟨g,f⟩

/-- Every genuine perfect dissection satisfies these row and column axioms.
No non-overlap hypothesis is needed for the obstruction. -/
theorem noPerfect {n A : ℕ} (ha : 0 < A) (peel : Peels n)
    (B : Square n A) : False := by
  have all := B.finish ha peel (c := 1) (by decide) (by simp)
    ⟨fun _ _ => one_dvd _, fun _ _ => one_dvd _⟩
  have eq (i : ℕ) (hi : i ∈ B.s) : B.h i = n := by
    have pos : 0 < B.h i := Nat.pos_of_ne_zero (by
      intro hz
      have t := B.area i hi
      rw [hz, mul_zero] at t
      omega)
    exact le_antisymm (by have := B.inside i hi; omega) (Nat.le_of_dvd pos (all.1 i hi))
  have h1 : B.s.card ≤ 1 := card_le_one.mpr fun i hi j hj =>
    B.distinctH hi hj ((eq i hi).trans (eq j hj).symm)
  have := B.many
  omega

/- Soundness of the finite geometry test used by verify.py.
   Row and column patterns are sets of labels of the tiles they hit. -/
abbrev Patterns := Finset (Finset ℕ)

def prune (tiles : Finset ℕ) (X Y : Patterns) : Patterns :=
  X.filter fun x => ∀ i ∈ tiles, ∃ y ∈ Y, i ∈ y ∧ (x ∩ y).card = 1

/-- If R,C are the actual row and column patterns, one pruning round
cannot remove any of them from supersets X,Y. -/
theorem preserve {tiles : Finset ℕ} {R C X Y : Patterns}
    (meets : ∀ x ∈ R, ∀ y ∈ C, (x ∩ y).card = 1)
    (rows : ∀ i ∈ tiles, ∃ x ∈ R, i ∈ x)
    (cols : ∀ i ∈ tiles, ∃ y ∈ C, i ∈ y)
    (rx : R ⊆ X) (cy : C ⊆ Y) :
    R ⊆ prune tiles X Y ∧ C ⊆ prune tiles Y (prune tiles X Y) := by
  have sub : R ⊆ prune tiles X Y := by
    intro x hx
    refine mem_filter.mpr ⟨rx hx, ?_⟩
    intro i hi
    obtain ⟨y,hy,iy⟩ := cols i hi
    exact ⟨y,cy hy,iy,meets x hx y hy⟩
  refine ⟨sub, ?_⟩
  intro y hy
  refine mem_filter.mpr ⟨cy hy, ?_⟩
  intro i hi
  obtain ⟨x,hx,ix⟩ := rows i hi
  exact ⟨x,sub hx,ix,by rw [inter_comm]; exact meets x hx y hy⟩


variable {p : ℕ}

def Rows.exceptions (B : Rows n A) (q : ℕ) := B.s.filter (fun i => ¬q ∣ B.h i)

private lemma divisible_term {q w y h : ℕ} (pos : 0 < q) (d : q ∣ h) :
    q * term q w y h = w*h := by
  obtain ⟨u,rfl⟩ := d
  unfold term
  rw [Nat.add_mul_div_left _ _ pos, Nat.add_sub_cancel_left, mul_left_comm]

/-- The exceptional tiles carry the same total width on the sampled rows
as their count and common area predict. -/
theorem Rows.sample (B : Rows n A) {q : ℕ} (pos : 0 < q) (d : q ∣ n) :
    q * (∑ i ∈ B.exceptions q, term q (B.w i) (B.y i) (B.h i)) =
    (B.exceptions q).card * A := by
  let marked := fun i => q ∣ B.h i
  let f := fun i => q * term q (B.w i) (B.y i) (B.h i)
  have tot : ∑ i ∈ B.s, f i = ∑ _i ∈ B.s, A := by
    unfold f
    rw [← mul_sum, B.moment, divisible_term pos d, sum_const, smul_eq_mul, B.budget]
  have eq : ∑ i ∈ B.s.filter marked, f i = ∑ _i ∈ B.s.filter marked, A := by
    refine sum_congr rfl ?_
    intro i hi
    obtain ⟨h,m⟩ := mem_filter.mp hi
    exact (divisible_term pos m).trans (B.area i h)
  rw [← sum_filter_add_sum_filter_not B.s marked f,
      ← sum_filter_add_sum_filter_not B.s marked (fun _ => A), eq] at tot
  have res := Nat.add_left_cancel tot
  rw [sum_const, smul_eq_mul] at res
  rw [mul_sum]
  exact res

/-- Denominator control at a prime power. Only the number of tiles
whose height misses this power is charged in the factorial. -/
theorem Rows.localDenominator (B : Rows n A) (ha : 0 < A) (hp : p.Prime)
    (i : ℕ) (hi : i ∈ B.s) (b : ℕ) (dn : p^b ∣ n) :
    p^b ∣ (B.exceptions (p^b)).card.factorial * B.h i := by
  obtain ⟨a,u,hu,area⟩ := Nat.exists_eq_pow_mul_and_not_dvd ha.ne' p hp.ne_one
  have ad : p^a ∣ A := ⟨u,area⟩
  induction b using Nat.strong_induction_on with
  | h b ih =>
    let S := B.exceptions (p^b)
    by_cases z : S.card = 0
    · have ok : p^b ∣ B.h i := by
        by_contra ne
        have hx : i ∈ S := mem_filter.mpr ⟨hi,ne⟩
        rw [card_eq_zero.mp z] at hx
        simp at hx
      exact dvd_mul_of_dvd_right ok _
    let F := (S.card-1).factorial * B.h i
    have factor (j : ℕ) (hj : j ∈ S) : p^a ∣ F * B.w j := by
      obtain ⟨mem,exc⟩ := mem_filter.mp hj
      have pos : B.h j ≠ 0 := by
        intro he
        exact exc (by rw [he]; exact dvd_zero _)
      obtain ⟨c,v,hv,hc⟩ := Nat.exists_eq_pow_mul_and_not_dvd pos p hp.ne_one
      have pc : p^c ∣ B.h j := ⟨v,hc⟩
      have lt : c < b := by
        by_contra! le
        exact exc (Nat.pow_dvd_of_le_of_pow_dvd le pc)
      have dc := Nat.pow_dvd_pow p lt.le
      have sub : B.exceptions (p^c) ⊂ S := by
        constructor
        · intro l hl
          obtain ⟨m,k⟩ := mem_filter.mp hl
          exact mem_filter.mpr ⟨m,fun hm => k (dc.trans hm)⟩
        · intro larger
          exact (mem_filter.mp (larger hj)).2 pc
      have ltcard := card_lt_card sub
      have fd : p^c ∣ F :=
        (ih c lt (dc.trans dn)).trans
          (Nat.mul_dvd_mul_right (Nat.factorial_dvd_factorial (by omega)) _)
      have prodD : p^a ∣ (p^c * B.w j) * v :=
        ad.trans (dvd_of_eq (by rw [mul_comm (p^c), mul_assoc, ← hc, B.area j mem]))
      have cop := (hp.coprime_iff_not_dvd.mpr hv).pow_left a
      exact (cop.dvd_of_dvd_mul_right prodD).trans (Nat.mul_dvd_mul_right fd _)
    have whole : p^a ∣ F * ∑ j ∈ S, term (p^b) (B.w j) (B.y j) (B.h j) := by
      rw [mul_sum]
      apply dvd_sum
      intro j hj
      unfold term
      rw [← mul_assoc]
      exact dvd_mul_of_dvd_left (factor j hj) _
    have lift := Nat.mul_dvd_mul_left (p^b) whole
    have hq : p^b * (∑ j ∈ S, term (p^b) (B.w j) (B.y j) (B.h j)) = S.card * A :=
      B.sample (pow_pos hp.pos b) dn
    rw [mul_left_comm (p^b) F, hq] at lift
    have main : p^b * p^a ∣ (S.card*F*u) * p^a :=
      lift.trans (dvd_of_eq (by rw [area]; ac_rfl))
    have low : p^b ∣ S.card*F :=
      ((hp.coprime_iff_not_dvd.mpr hu).pow_left b).dvd_of_dvd_mul_right
        (Nat.dvd_of_mul_dvd_mul_right (pow_pos hp.pos _) main)
    have ee : S.card.factorial = S.card * (S.card-1).factorial := by
      have e := Nat.factorial_succ (S.card-1)
      rwa [Nat.sub_add_cancel (show 1 ≤ S.card by omega)] at e
    change p^b ∣ S.card.factorial * B.h i
    rw [ee, mul_assoc]
    exact low

theorem Rows.denominator (B : Rows n A) (ha : 0 < A) (i : ℕ) (hi : i ∈ B.s) :
    n ∣ B.s.card.factorial * B.h i := by
  apply (Nat.dvd_iff_prime_pow_dvd_dvd _ _).mpr
  intro p b hp dn
  exact (B.localDenominator ha hp i hi b dn).trans
    (Nat.mul_dvd_mul_right (Nat.factorial_dvd_factorial (card_le_card (filter_subset _ _))) _)

/-- In any primitive tiling by k equal-area rectangles the side divides k!.
The theorem permits repeated shapes. -/
theorem Square.factorialBound (B : Square n A) (ha : 0 < A)
    (primitive : ∀ p : ℕ, p.Prime → p ∣ n →
        ∃ i ∈ B.s, ¬p ∣ B.h i ∨ ¬p ∣ B.w i) :
    n ∣ B.s.card.factorial := by
  apply (Nat.dvd_iff_prime_pow_dvd_dvd _ _).mpr
  intro p b hp dn
  by_cases bz : b = 0
  · simp [bz]
  have d := (Nat.pow_dvd_of_le_of_pow_dvd (show 1 ≤ b by omega) dn)
  rw [pow_one] at d
  obtain ⟨i,hi,miss⟩ := primitive p hp d
  rcases miss with h | h
  · exact ((hp.coprime_iff_not_dvd.mpr h).pow_left b).dvd_of_dvd_mul_right
      (dn.trans (B.toRows.denominator ha i hi))
  · exact ((hp.coprime_iff_not_dvd.mpr h).pow_left b).dvd_of_dvd_mul_right
      (dn.trans (B.transposed.denominator ha i hi))



private lemma intervalInt (g : ℕ → ℤ) (y h n : ℕ) (b : y+h ≤ n) :
    ∑ r ∈ range n, (if y ≤ r ∧ r < y+h then g r else 0) =
    ∑ j ∈ range h, g (y+j) := by
  obtain ⟨a, rfl⟩ := Nat.exists_eq_add_of_le b
  rw [sum_range_add, sum_range_add]
  have h1 : (∑ r ∈ range y, (if y ≤ r ∧ r < y+h then g r else 0)) = 0 :=
    sum_eq_zero fun r hr => if_neg (by have := mem_range.mp hr; omega)
  have h2 : (∑ r ∈ range a, (if y ≤ y+h+r ∧ y+h+r < y+h then g (y+h+r) else 0)) = 0 :=
    sum_eq_zero fun r _ => if_neg (by omega)
  rw [h1, h2, zero_add, add_zero]
  exact sum_congr rfl fun j hj => if_pos (by have := mem_range.mp hj; omega)

/-- Sum changes in any integer potential across the tiles. -/
theorem Rows.potential (B : Rows n A) (f : ℕ → ℤ) :
    ∑ i ∈ B.s, (B.w i : ℤ) * (f (B.y i + B.h i) - f (B.y i)) =
    (n : ℤ) * (f n - f 0) := by
  let g := fun r => f (r+1) - f r
  have eq (i : ℕ) (hi : i ∈ B.s) :
      (B.w i : ℤ) * (f (B.y i + B.h i) - f (B.y i)) =
      ∑ r ∈ range n, ((if B.y i ≤ r ∧ r < B.y i + B.h i then B.w i else 0 : ℕ) : ℤ) * g r := by
    simp only [Nat.cast_ite, Nat.cast_zero, ite_mul, zero_mul]
    rw [intervalInt (fun r => (B.w i : ℤ) * g r) _ _ _ (B.inside i hi), ← mul_sum]
    have h := sum_range_sub (fun r => f (B.y i+r)) (B.h i)
    simp only [← add_assoc, add_zero] at h
    unfold g
    rw [h]
  rw [sum_congr rfl eq, sum_comm]
  calc
    _ = ∑ r ∈ range n, (n : ℤ) * g r := by
      apply sum_congr rfl
      intro r hr
      rw [← sum_mul, ← Nat.cast_sum, B.cover r hr]
    _ = _ := by rw [← mul_sum]; unfold g; rw [sum_range_sub]

/-- If all but one of the relevant edges have zero change under f,
the remaining edge must have zero weight modulo d. -/
theorem Rows.noBridge (B : Rows n A) {d : ℕ} (hd : d ∣ n)
    (i : ℕ) (hi : i ∈ B.s) (f : ℕ → ℤ)
    (jump : f (B.y i + B.h i) - f (B.y i) = 1)
    (flat : ∀ j ∈ B.s, j ≠ i → ¬d ∣ B.w j → f (B.y j + B.h j) = f (B.y j)) :
    d ∣ B.w i := by
  let termI := fun j => (B.w j : ℤ) * (f (B.y j + B.h j) - f (B.y j))
  have tot : (d : ℤ) ∣ ∑ j ∈ B.s, termI j := by
    unfold termI
    rw [B.potential]
    exact dvd_mul_of_dvd_left (Int.natCast_dvd_natCast.mpr hd) _
  have rest : (d : ℤ) ∣ ∑ j ∈ B.s.erase i, termI j := by
    apply dvd_sum
    intro j hj
    obtain ⟨ne,h⟩ := mem_erase.mp hj
    by_cases hw : d ∣ B.w j
    · exact dvd_mul_of_dvd_left (Int.natCast_dvd_natCast.mpr hw) _
    · simp [termI, flat j h ne hw]
  rw [← B.s.add_sum_erase termI hi] at tot
  have t := (dvd_add_left rest).mp tot
  apply Int.natCast_dvd_natCast.mp; simpa [termI, jump] using t

/-- A residue-class specialization of the bridge test. -/
theorem Rows.noIsolated (B : Rows n A) {d m : ℕ} (hd : d ∣ n)
    (i : ℕ) (hi : i ∈ B.s) (bad : ¬m ∣ B.h i)
    (others : ∀ j ∈ B.s, j ≠ i → ¬d ∣ B.w j → m ∣ B.h j) :
    d ∣ B.w i := by
  let z := (B.y i + B.h i) % m
  let f := fun a : ℕ => if a % m = z then (1:ℤ) else 0
  apply B.noBridge hd i hi f
  · have ne : B.y i % m ≠ z := by
      intro he
      have mod : B.y i + B.h i ≡ B.y i + 0 [MOD m] := he.symm
      exact bad (Nat.modEq_zero_iff_dvd.mp ((Nat.ModEq.refl (B.y i)).add_left_cancel mod))
    simp [f, ne, z] at *
  · intro j hj ji h
    have mod := (Nat.ModEq.refl (B.y j) (n := m)).add
      (Nat.modEq_zero_iff_dvd.mpr (others j hj ji h))
    have eq : (B.y j + B.h j) % m = B.y j % m := mod
    simp [f, eq]



/-- The widths and heights of the candidate in example.json. -/
def dimensions : List (ℕ × ℕ) := [
  (420, 11340), (486, 9800), (567, 8400), (675, 7056),
  (700, 6804), (720, 6615), (882, 5400), (945, 5040),
  (1008, 4725), (1080, 4410), (1134, 4200), (1176, 4050),
  (1215, 3920), (1225, 3888), (1260, 3780), (1296, 3675),
  (1323, 3600), (1350, 3528), (1400, 3402), (1470, 3240),
  (1512, 3150), (1575, 3024), (1620, 2940), (1680, 2835),
  (1764, 2700), (2025, 2352), (2205, 2160), (2268, 2100),
  (2430, 1960), (2450, 1944), (2520, 1890), (2646, 1800),
  (2800, 1701), (3969, 1200), (4536, 1050), (4860, 980),
  (4900, 972), (5670, 840), (5880, 810), (6075, 784),
  (6300, 756), (6480, 735), (7350, 648), (7560, 630),
  (7938, 600), (8100, 588), (8505, 560), (9450, 504)
]

private theorem unique_exception :
    ∀ j ∈ Finset.range 48, j ≠ 32 →
      ¬2 ∣ (dimensions[j]?.getD (0,0)).2 → 3 ∣ (dimensions[j]?.getD (0,0)).1 := by
  decide +kernel

/-- No placements of the 48 given tiles can satisfy column coverage. -/
theorem exampleImpossible (B : Rows 15120 4762800) (ids : B.s = range 48)
    (tiles : ∀ i ∈ B.s, (B.h i, B.w i) = dimensions[i]?.getD (0,0)) : False := by
  have hx : 32 ∈ B.s := by rw [ids]; decide
  have pair : (B.h 32,B.w 32) = (2800,1701) := tiles 32 hx
  obtain ⟨a,b⟩ := Prod.mk.inj pair
  have h := B.noIsolated (d:=2) (m:=3) (by decide) 32 hx (by rw [a]; decide) (by
    intro j hj ne odd
    have t := unique_exception j (ids ▸ hj) ne
    rw [← tiles j hj] at t
    exact t odd)
  rw [b] at h
  exact (by decide : ¬2 ∣ 1701) h

end Perfect
#print axioms Perfect.Rows.powerCount
#print axioms Perfect.noPerfect
#print axioms Perfect.preserve
#print axioms Perfect.Rows.localDenominator
#print axioms Perfect.Rows.denominator
#print axioms Perfect.Square.factorialBound
#print axioms Perfect.Rows.noBridge
#print axioms Perfect.Rows.noIsolated
#print axioms Perfect.exampleImpossible
