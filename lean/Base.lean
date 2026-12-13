import Mathlib.Algebra.BigOperators.Ring.Finset
import Mathlib.Algebra.Order.BigOperators.Group.Finset
import Mathlib.Order.Interval.Finset.Nat
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.Positivity
import Mathlib.Tactic.Ring
import Mathlib.Data.Nat.ModEq
import Mathlib.Data.Nat.Prime.Basic

open Finset
namespace Spread
structure Box where
  x : ℕ
  y : ℕ
  w : ℕ
  h : ℕ
  deriving DecidableEq, Repr

def Box.r (a : Box) := a.x + a.w
def Box.t (a : Box) := a.y + a.h
def Box.area (a : Box) := a.w * a.h
def Box.flip (a : Box) : Box := ⟨a.y,a.x,a.h,a.w⟩
def Box.fits (a : Box) (W H : ℕ) := 0 < a.w ∧ 0 < a.h ∧ a.r ≤ W ∧ a.t ≤ H
def Box.has (a : Box) (i j : ℕ) := a.x ≤ i ∧ i < a.r ∧ a.y ≤ j ∧ j < a.t
def Box.matches (a b : Box) := (a.w = b.w ∧ a.h = b.h) ∨ (a.w = b.h ∧ a.h = b.w)
def flip (s : Finset Box) := s.image Box.flip

structure Tiling (W H : ℕ) (s : Finset Box) : Prop where
  fit : ∀ a ∈ s, a.fits W H
  cover : ∀ i j, i < W → j < H → ∃ a ∈ s, a.has i j
  unique : ∀ a ∈ s, ∀ b ∈ s, ∀ i j, a.has i j → b.has i j → a = b

structure Legal (n : ℕ) (s : Finset Box) : Prop extends Tiling n n s where
  many : 1 < s.card
  diff : ∀ a ∈ s, ∀ b ∈ s, a.matches b → a = b

def Uniform (s : Finset Box) (A : ℕ) := ∀ a ∈ s, a.area = A
def ExactOne (n : ℕ) : Prop :=
  (∃ s, Legal n s ∧ ∃ A, (∀ a ∈ s, a.area = A ∨ a.area = A + 1) ∧
      (∃ a ∈ s, a.area = A) ∧ ∃ b ∈ s, b.area = A + 1) ∧
  ¬ ∃ s, Legal n s ∧ ∃ A, Uniform s A

variable {W H n A : ℕ} {s : Finset Box} {a b : Box}

theorem flipInj : Function.Injective Box.flip :=
  Function.LeftInverse.injective (g := Box.flip) (fun _ => rfl)
@[simp] theorem card_flip : (flip s).card = s.card := card_image_of_injective _ flipInj

theorem Tiling.transpose (B : Tiling W H s) : Tiling H W (flip s) := by
  constructor
  · intro a ha
    obtain ⟨t,ht,rfl⟩ := mem_image.mp ha
    obtain ⟨hw,hh,hx,hy⟩ := B.fit t ht
    exact ⟨hh,hw,hy,hx⟩
  · intro i j hi hj
    obtain ⟨t,ht,hx,hx',hy,hy'⟩ := B.cover j i hj hi
    exact ⟨t.flip,mem_image_of_mem _ ht,hy,hy',hx,hx'⟩
  · intro a ha b hb i j u v
    obtain ⟨t,ht,rfl⟩ := mem_image.mp ha
    obtain ⟨z,hz,rfl⟩ := mem_image.mp hb
    exact congrArg Box.flip (B.unique t ht z hz j i
      ⟨u.2.2.1,u.2.2.2,u.1,u.2.1⟩ ⟨v.2.2.1,v.2.2.2,v.1,v.2.1⟩)

theorem Legal.transpose (B : Legal n s) : Legal n (flip s) := by
  refine ⟨B.toTiling.transpose, by simpa using B.many, ?_⟩
  intro a ha b hb e
  obtain ⟨t,ht,rfl⟩ := mem_image.mp ha
  obtain ⟨z,hz,rfl⟩ := mem_image.mp hb
  exact congrArg Box.flip (B.diff t ht z hz (e.imp And.symm And.symm))

theorem Uniform.transpose (U : Uniform s A) : Uniform (flip s) A := by
  intro a ha
  obtain ⟨t,ht,rfl⟩ := mem_image.mp ha
  simpa [Box.flip, Box.area, Nat.mul_comm] using U t ht

def Box.cells (a : Box) := Ico a.x a.r ×ˢ Ico a.y a.t
@[simp] theorem mem_cells (i j : ℕ) : (i,j) ∈ a.cells ↔ a.has i j := by
  simp [Box.cells, Box.has, and_assoc]

theorem Tiling.total (B : Tiling W H s) : ∑ a ∈ s, a.area = W*H := by
  have v : s.biUnion Box.cells = range W ×ˢ range H := by
    ext ⟨x,y⟩
    simp only [mem_biUnion, mem_cells, mem_product, mem_range]
    constructor
    · rintro ⟨a,ha,_,h,_,k⟩
      exact ⟨lt_of_lt_of_le h (B.fit a ha).2.2.1,lt_of_lt_of_le k (B.fit a ha).2.2.2⟩
    · exact fun r => B.cover x y r.1 r.2
  have dis : (s : Set Box).PairwiseDisjoint Box.cells := by
    intro a ha b hb ne
    apply disjoint_left.mpr
    rintro ⟨i,j⟩ h k
    exact ne (B.unique a ha b hb i j ((mem_cells i j).mp h) ((mem_cells i j).mp k))
  have eq := congrArg Finset.card v
  rw [card_biUnion dis, card_product, card_range, card_range] at eq
  simpa [Box.cells, Box.r, Box.t, Box.area] using eq
end Spread
