import Solution

/-!
Elementary consequences of the seam count in Followups.md.
The geometric argument that builds these data from a drawing is on paper.
We split both ways at a cross. All the bookkeeping below is explicit.
-/
namespace Seams
open Finset Extension
variable {n k A : ℕ} (B : Board n k A)

/-- A length is a side of a tile of common area A. -/
def AtTile (u v : ℕ) := ∃ i < k, ((B.t i).w = u ∧ (B.t i).h = v) ∨
    ((B.t i).w = v ∧ (B.t i).h = u)

def Side (u : ℕ) := ∃ v, 0 < u ∧ 0 < v ∧ u * v = A ∧ AtTile B u v

structure Drawing where
  tees : ℕ
  crosses : ℕ
  boundary : ℕ
  segments : ℕ
  corners : 4*k = 4 + 2*tees + 4*crosses
  ends : 2*segments = tees + 4*crosses
  perimeter : 4 < boundary
  degree : ℕ → ℕ
  sides : boundary + ∑ i ∈ range segments, degree i = 4*k
  minimum : ∀ i < segments, 3 ≤ degree i
  triple : ∀ i < segments, degree i = 3 →
    ∃ a b, a < b ∧ Side B a ∧ Side B b ∧ Side B (a+b)

variable {B : Board n k A} (D : Drawing B)
include D

theorem split :
    ∃ a b, a < b ∧ Side B a ∧ Side B b ∧ Side B (a+b) := by
  by_cases h : ∃ i < D.segments, D.degree i = 3
  · obtain ⟨i,hi,e⟩ := h
    exact D.triple i hi e
  have q : (∑ _i ∈ range D.segments, (4:ℕ)) ≤ ∑ i ∈ range D.segments, D.degree i := by
    apply sum_le_sum
    intro i hi
    have l := D.minimum i (mem_range.mp hi)
    have x : D.degree i ≠ 3 := fun e => h ⟨i,mem_range.mp hi,e⟩
    omega
  rw [sum_const,card_range,smul_eq_mul] at q
  have := D.corners
  have := D.ends
  have := D.perimeter
  have := D.sides
  omega

theorem evenArea : 2 ∣ A := by
  obtain ⟨a,b,_,⟨x,_,_,hx,_⟩,⟨y,_,_,hy,_⟩,⟨z,_,_,hz,_⟩⟩ := split D
  by_cases e : 2 ∣ a
  · rw [← hx]; exact dvd_mul_of_dvd_left e _
  by_cases f : 2 ∣ b
  · rw [← hy]; exact dvd_mul_of_dvd_left f _
  rw [← hz]
  exact dvd_mul_of_dvd_left (by omega : 2 ∣ a+b) _

theorem evenSide : 2 ∣ n :=
  (Nat.prime_two.dvd_mul.mp (B.sum ▸ dvd_mul_of_dvd_right (evenArea D) k : 2 ∣ n*n)).elim id id

/-- At least one side exceeds twice its complementary length.
The short side a and the long side a+b cannot both satisfy the bound. -/
theorem elongated : ∃ w h : ℕ, w*h = A ∧ 2*h < w ∧
    (AtTile B w h ∨ AtTile B h w) := by
  obtain ⟨a,b,ab,⟨x,ha,hx,e,s⟩,_,⟨z,hb,hz,f,t⟩⟩ := split D
  by_cases u : 2*a < x
  · exact ⟨x,a,(Nat.mul_comm _ _).trans e,u, Or.inr s⟩
  have p : 2*z < x := by
    refine Nat.lt_of_mul_lt_mul_left (a := a) ?_
    calc
      a * (2*z) = (a*2)*z := (Nat.mul_assoc _ _ _).symm
      _ < (a+b)*z := Nat.mul_lt_mul_of_pos_right (by omega) hz
      _ = a*x := f.trans e.symm
  exact ⟨a+b,z,f,by omega, Or.inl t⟩
end Seams
#print axioms Seams.split
#print axioms Seams.evenSide
#print axioms Seams.elongated
