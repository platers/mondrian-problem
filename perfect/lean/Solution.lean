import Witness
import Area
import Nosplit

/-! Complete geometric proof. The small standalone certificate
    Witness.lean provides the finite data. This file also proves cell by
    cell coverage and derives the existence result in the Board model. -/
open Finset
namespace Mondrian

def contains (a : Rect) (x y : ℕ) : Prop :=
  (a.x ≤ x ∧ x < a.x + a.w) ∧ (a.y ≤ y ∧ y < a.y + a.h)

def cells (a : Rect) : Finset (ℕ × ℕ) :=
  Ico a.x (a.x + a.w) ×ˢ Ico a.y (a.y + a.h)

theorem mem_cells (a : Rect) (x y : ℕ) :
    (x,y) ∈ cells a ↔ contains a x y := by
  simp [cells, mem_product, contains]

namespace Perfect
variable {n k A : ℕ} {f : ℕ → Rect} (B : Perfect n k A f)

def board : Extension.Board n k A where
  t i := ⟨(f i).x, (f i).y, (f i).w, (f i).h⟩
  npos := B.sidePos
  many := B.many
  sum := B.total
  fits := B.inside
  area := B.equalArea
  sep := B.separated
  distinct i hi j hj e := by
    by_contra ne
    exact (B.distinct i hi j hj ne).1 e

theorem perfectBoard : B.board.perfect := by
  intro i hi j hj ne e
  exact (B.distinct i hi j hj ne).2.2.1 e.1

include B

theorem uniqueTile (x y i j : ℕ) (hi : i < k) (hj : j < k)
    (a : contains (f i) x y) (b : contains (f j) x y) : i = j := by
  by_contra ne
  have h := B.separated i hi j hj ne
  unfold apart at h
  unfold contains at a b
  omega

theorem covers :
    (range k).biUnion (fun i => cells (f i)) = range n ×ˢ range n := by
  have sub : (range k).biUnion (fun i => cells (f i)) ⊆ range n ×ˢ range n := by
    rintro ⟨x,y⟩ h
    obtain ⟨i,hi,t⟩ := mem_biUnion.mp h
    have b := B.inside i (mem_range.mp hi)
    have a := (mem_cells _ x y).mp t
    unfold fits at b
    unfold contains at a
    simp only [mem_product, mem_range]
    omega
  have disj : (range k : Set ℕ).PairwiseDisjoint (fun i => cells (f i)) := by
    intro i hi j hj ne
    apply disjoint_left.mpr
    rintro ⟨x,y⟩ a b
    exact ne (B.uniqueTile x y i j (mem_range.mp hi) (mem_range.mp hj)
      ((mem_cells (f i) _ _).mp a) ((mem_cells (f j) _ _).mp b))
  apply eq_of_subset_of_card_le sub
  rw [card_biUnion disj, card_product, card_range]
  have cnt (i : ℕ) (hi : i ∈ range k) : (cells (f i)).card = A := by
    simp only [cells, card_product, Nat.card_Ico, Nat.add_sub_cancel_left, B.equalArea i (mem_range.mp hi)]
  rw [sum_congr rfl cnt, sum_const, card_range, smul_eq_mul, B.total]

theorem exactlyOnce (x y : ℕ) (hx : x < n) (hy : y < n) :
    ∃! i, i < k ∧ contains (f i) x y := by
  have mem : (x,y) ∈ range n ×ˢ range n :=
    mem_product.mpr ⟨mem_range.mpr hx, mem_range.mpr hy⟩
  rw [← B.covers] at mem
  obtain ⟨i,hi,a⟩ := mem_biUnion.mp mem
  have t := (mem_cells (f i) x y).mp a
  exact ⟨i,⟨mem_range.mp hi,t⟩,fun j hj => B.uniqueTile x y j i hj.1 (mem_range.mp hi) hj.2 t⟩
end Perfect

/-- Each of the 1,866,069,652,930,560,000 unit cells is occupied exactly once. -/
theorem all_cells (x y : ℕ) (hx : x < 1366041600) (hy : y < 1366041600) :
    ∃! i, i < 42 ∧ contains (tile i) x y := witness.exactlyOnce x y hx hy

/-- The largest tile area minus the smallest. -/
def score (f : ℕ → Rect) (k : ℕ) (h : 0 < k) : ℕ :=
  let ne := nonempty_range_iff.mpr h.ne'
  let areas := fun i => (f i).w * (f i).h
  (range k).sup' ne areas - (range k).inf' ne areas

theorem score_of_witness : score tile 42 (by decide) = 0 := by
  let f := fun i => (tile i).w * (tile i).h
  have all (i : ℕ) (hi : i ∈ range 42) : f i = 44430229831680000 :=
    witness.equalArea i (mem_range.mp hi)
  have h : (range 42).Nonempty := nonempty_range_iff.mpr (by decide)
  change (range 42).sup' h f - (range 42).inf' h f = 0
  rw [sup'_eq_of_forall h f all, inf'_eq_of_forall h f all, Nat.sub_self]

/-- There is a genuine tiling, with every cell occupied exactly once,
positive integral dimensions, pairwise noncongruence and zero score. -/
theorem zero_score :
    ∃ n k A, ∃ f : ℕ → Rect, ∃ hk : 0 < k, Perfect n k A f ∧
      (∀ x < n, ∀ y < n, ∃! i, i < k ∧ contains (f i) x y) ∧
      score f k hk = 0 :=
  ⟨_, 42, _, tile, by decide, witness, fun x hx y hy => all_cells x y hx hy,
    score_of_witness⟩

theorem board_exists : ∃ n k A, ∃ B : Extension.Board n k A, B.perfect :=
  ⟨_,_,_,witness.board,witness.perfectBoard⟩

/-- Bonus consequence of the strip extension. -/
theorem every_large_prime (p : ℕ) (hp : p.Prime) (big : 42 < p) :
    ∃ n A, ∃ C : Extension.Board n p A, C.perfect := by
  apply witness.board.primeExtension hp _ big
  intro h
  have hd : 1366041600 ∣ (2*3*5*7*11)^10 := by decide
  have bad := hp.dvd_of_dvd_pow (h.trans hd)
  simp only [hp.dvd_mul] at bad
  rcases bad with (((e|e)|e)|e)|e <;> have := Nat.le_of_dvd (by decide) e <;> omega
end Mondrian
#print axioms Mondrian.all_cells
#print axioms Mondrian.score_of_witness
#print axioms Mondrian.zero_score
#print axioms Mondrian.board_exists
#print axioms Mondrian.every_large_prime
