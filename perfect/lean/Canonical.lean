import Extension
open Finset
namespace Extension.Board
variable {n k A : ℕ} (B : Board n k A)

def row (t : Tile) (r : ℕ) := if t.y ≤ r ∧ r < t.y+t.h then t.w else 0

lemma row_le (r : ℕ) : ∑ i ∈ range k, row (B.t i) r ≤ n := by
  let s := (range k).filter fun i => (B.t i).y ≤ r ∧ r < (B.t i).y+(B.t i).h
  let L := fun i => Ico (B.t i).x ((B.t i).x+(B.t i).w)
  have disj : (s : Set ℕ).PairwiseDisjoint L := by
    intro i hi j hj ne
    obtain ⟨ki,yi⟩ := mem_filter.mp hi
    obtain ⟨kj,yj⟩ := mem_filter.mp hj
    have geom := B.sep i (mem_range.mp ki) j (mem_range.mp kj) ne
    unfold apart at geom
    apply disjoint_left.mpr
    intro x ha hb
    have a := mem_Ico.mp ha
    have b := mem_Ico.mp hb
    omega
  have hsub : s.biUnion L ⊆ range n := by
    intro x hx
    obtain ⟨i,hi,h⟩ := mem_biUnion.mp hx
    have hi' := mem_range.mp (mem_filter.mp hi).1
    exact mem_range.mpr ((mem_Ico.mp h).2.trans_le (B.fits i hi').2.2.1)
  have bound := card_le_card hsub
  rw [card_range, card_biUnion disj] at bound
  simp only [L, Nat.card_Ico, Nat.add_sub_cancel_left] at bound
  unfold row
  rw [← sum_filter]
  exact bound

lemma row_eq : ∀ r ∈ range n, (∑ i ∈ range k, row (B.t i) r) = n := by
  apply (sum_eq_sum_iff_of_le (fun r (_ : r ∈ range n) => B.row_le r)).mp
  rw [sum_comm]
  have a (i : ℕ) (hi : i ∈ range k) : ∑ r ∈ range n, row (B.t i) r = A := by
    have h := mem_range.mp hi
    have eq : (range n).filter (fun r => (B.t i).y ≤ r ∧ r < (B.t i).y + (B.t i).h) =
        Ico (B.t i).y ((B.t i).y + (B.t i).h) := by
      ext r
      have t := (B.fits i h).2.2.2
      simp only [mem_filter,mem_range,mem_Ico]
      omega
    unfold row
    rw [← sum_filter, eq, sum_const, smul_eq_mul, Nat.card_Ico, Nat.add_sub_cancel_left,
      mul_comm, B.area i h]
  rw [sum_congr rfl a]
  simp [B.sum]

def rows : Perfect.Rows n A where
  s := range k
  w i := (B.t i).w
  h i := (B.t i).h
  y i := (B.t i).y
  area i hi := B.area i (mem_range.mp hi)
  inside i hi := (B.fits i (mem_range.mp hi)).2.2.2
  cover := B.row_eq

def projections : Perfect.Square n A where
  toRows := B.rows
  x i := (B.t i).x
  inX i hi := (B.fits i (mem_range.mp hi)).2.2.1
  cols := B.flip.row_eq
  distinctH := fun i hi j hj => B.uniqueH i (mem_range.mp hi) j (mem_range.mp hj)
  distinctW := fun i hi j hj => B.distinct i (mem_range.mp hi) j (mem_range.mp hj)
  many := by change 2 ≤ (range k).card; rw [card_range]; exact B.many

include B in
lemma area_pos : 0 < A := by
  have hi : 0 < k := by have := B.many; omega
  rw [← B.area 0 hi]
  exact Nat.mul_pos (B.fits 0 hi).1 (B.fits 0 hi).2.1

lemma denominators (i : ℕ) (hi : i < k) :
    n ∣ k.factorial * (B.t i).w ∧ n ∣ k.factorial * (B.t i).h := by
  have u := B.flip.rows.denominator B.area_pos i (mem_range.mpr hi)
  have v := B.rows.denominator B.area_pos i (mem_range.mpr hi)
  simp only [rows, flip, card_range] at u v
  exact ⟨u,v⟩

def scaled (i : ℕ) : Tile :=
  let t := B.t i
  let g := fun x => k.factorial * x / n
  ⟨g t.x, g t.y, g t.w, g t.h⟩

private lemma scaled_pos {w : ℕ} (hw : 0 < w) (hd : n ∣ k.factorial*w) :
    0 < k.factorial*w/n := by
  apply Nat.pos_of_ne_zero
  intro he
  have h := Nat.mul_div_cancel' hd
  rw [he, mul_zero] at h
  have := Nat.mul_pos (Nat.factorial_pos k) hw
  omega

private lemma exact_add {w : ℕ} (x : ℕ) (hd : n ∣ k.factorial*w) (hn : 0 < n) :
    k.factorial*x/n + k.factorial*w/n = k.factorial*(x+w)/n := by
  rw [mul_add]
  obtain ⟨j, hj⟩ := hd
  rw [hj, Nat.add_mul_div_left _ _ hn, Nat.mul_div_cancel_left _ hn]

lemma scaled_fits (i : ℕ) (hi : i < k) : (B.scaled i).fits k.factorial := by
  obtain ⟨w,h,x,y⟩ := B.fits i hi
  obtain ⟨dw,dh⟩ := B.denominators i hi
  refine ⟨scaled_pos w dw, scaled_pos h dh, ?_, ?_⟩
  · simp only [scaled, exact_add _ dw B.npos]
    simpa [Nat.mul_div_cancel _ B.npos] using
      Nat.div_le_div_right (c := n) (Nat.mul_le_mul_left k.factorial x)
  · simp only [scaled, exact_add _ dh B.npos]
    simpa [Nat.mul_div_cancel _ B.npos] using
      Nat.div_le_div_right (c := n) (Nat.mul_le_mul_left k.factorial y)

lemma scaled_sep (i : ℕ) (hi : i < k) (j : ℕ) (hj : j < k) (ne : i ≠ j) :
    apart (B.scaled i) (B.scaled j) := by
  obtain ⟨a,b⟩ := B.denominators i hi
  obtain ⟨c,d⟩ := B.denominators j hj
  simp only [apart, scaled, exact_add _ a B.npos, exact_add _ b B.npos,
    exact_add _ c B.npos, exact_add _ d B.npos]
  have mono {u v : ℕ} (h : u ≤ v) : k.factorial*u/n ≤ k.factorial*v/n :=
    Nat.div_le_div_right (Nat.mul_le_mul_left _ h)
  rcases B.sep i hi j hj ne with t|t|t|t
  · exact Or.inl (mono t)
  · exact Or.inr (Or.inl (mono t))
  · exact Or.inr (Or.inr (Or.inl (mono t)))
  · exact Or.inr (Or.inr (Or.inr (mono t)))

private lemma cancel_scale {u v : ℕ} (a : n ∣ k.factorial*u) (b : n ∣ k.factorial*v)
    (e : k.factorial*u/n = k.factorial*v/n) : u = v := by
  have h := congrArg (n * ·) e
  dsimp only at h
  rw [Nat.mul_div_cancel' a, Nat.mul_div_cancel' b] at h
  exact Nat.mul_left_cancel (Nat.factorial_pos _) h

def sizeArea (k : ℕ) := k.factorial*k.factorial/k

private lemma size_sum (hk : 0 < k) : k*sizeArea k = k.factorial*k.factorial :=
  Nat.mul_div_cancel' (dvd_mul_of_dvd_left (Nat.dvd_factorial hk le_rfl) _)

lemma scaled_area (i : ℕ) (hi : i < k) :
    (B.scaled i).w * (B.scaled i).h = sizeArea k := by
  have hk : 0 < k := by have := B.many; omega
  apply Nat.mul_left_cancel (Nat.mul_pos hk (Nat.mul_pos B.npos B.npos))
  obtain ⟨a,b⟩ := B.denominators i hi
  calc
    _ = k*((n*(B.scaled i).w)*(n*(B.scaled i).h)) := by ac_rfl
    _ = k*((k.factorial*(B.t i).w)*(k.factorial*(B.t i).h)) := by
      simp only [scaled, Nat.mul_div_cancel' a, Nat.mul_div_cancel' b]
    _ = k.factorial*k.factorial*(k*((B.t i).w*(B.t i).h)) := by ac_rfl
    _ = _ := by rw [B.area i hi, B.sum, ← size_sum hk]; ac_rfl

def normalized : Board k.factorial k (sizeArea k) where
  t := B.scaled
  npos := Nat.factorial_pos _
  many := B.many
  sum := size_sum (by have := B.many; omega)
  fits := B.scaled_fits
  area := B.scaled_area
  sep := B.scaled_sep
  distinct i hi j hj e := B.distinct i hi j hj
    (cancel_scale (B.denominators i hi).1 (B.denominators j hj).1 e)

lemma normalized_perfect (h : B.perfect) : B.normalized.perfect := by
  intro i hi j hj ne e
  exact h i hi j hj ne
    ⟨cancel_scale (B.denominators i hi).1 (B.denominators j hj).2 e.1,
     cancel_scale (B.denominators i hi).2 (B.denominators j hj).1 e.2⟩

/-- A single exact size for each tile count covers every possible side length. -/
theorem fixed_k (m : ℕ) :
    (∃ n A, ∃ C : Board n m A, C.perfect) ↔
      ∃ C : Board m.factorial m (sizeArea m), C.perfect := by
  constructor
  · rintro ⟨_,_,C,h⟩
    exact ⟨C.normalized,C.normalized_perfect h⟩
  · rintro ⟨C,h⟩
    exact ⟨_,_,C,h⟩
end Extension.Board

namespace Extension
/-- A zero-score tiling exists iff it exists on the canonical grid for
every sufficiently large prime number of tiles. -/
theorem canonical :
    (∃ n k A, ∃ B : Board n k A, B.perfect) ↔
    ∃ L : ℕ, ∀ p : ℕ, L < p → p.Prime →
      ∃ C : Board p.factorial p (Board.sizeArea p), C.perfect := by
  constructor
  · rintro ⟨n,k,A,B,_⟩
    refine ⟨n+k,?_⟩
    intro p pl hp
    exact (Board.fixed_k p).mp (B.primeExtension hp
      (Nat.not_dvd_of_pos_of_lt B.npos (by omega)) (by omega))
  · rintro ⟨L,h⟩
    obtain ⟨p,pl,hp⟩ := Nat.exists_infinite_primes (L+1)
    exact (Board.fixed_k p).mpr (h p pl hp) |>.elim fun n e =>
      e.elim fun A c => ⟨n,p,A,c⟩
end Extension
#print axioms Extension.Board.fixed_k
#print axioms Extension.canonical
