import Perfect

/-!
# Prime extension

A tiling here is specified by integer coordinates. Containment, pairwise
disjoint interiors and the area equation together certify coverage.
No row/column relaxation is used in this construction.
-/
namespace Extension
structure Tile where
  x : ℕ
  y : ℕ
  w : ℕ
  h : ℕ

def Tile.fits (t : Tile) (n : ℕ) : Prop :=
  0 < t.w ∧ 0 < t.h ∧ t.x + t.w ≤ n ∧ t.y + t.h ≤ n

def apart (t u : Tile) : Prop :=
  t.x + t.w ≤ u.x ∨ u.x + u.w ≤ t.x ∨ t.y + t.h ≤ u.y ∨ u.y + u.h ≤ t.y

/-- Equal area with distinct widths. Rotated matches are still allowed. -/
structure Board (n k A : ℕ) where
  t : ℕ → Tile
  npos : 0 < n
  many : 2 ≤ k
  sum : k*A = n*n
  fits : ∀ i < k, (t i).fits n
  area : ∀ i < k, (t i).w * (t i).h = A
  sep : ∀ i < k, ∀ j < k, i ≠ j → apart (t i) (t j)
  distinct : ∀ i < k, ∀ j < k, (t i).w = (t j).w → i = j

namespace Board
variable {n k A : ℕ} (B : Board n k A)

def perfect : Prop :=
  ∀ i < k, ∀ j < k, i ≠ j → ¬ ((B.t i).w = (B.t j).h ∧ (B.t i).h = (B.t j).w)

def ready : Prop := ∀ i < k, (B.t i).w < n

lemma uniqueH (i : ℕ) (hi : i < k) (j : ℕ) (hj : j < k)
    (he : (B.t i).h = (B.t j).h) : i = j := by
  apply B.distinct i hi j hj
  apply Nat.mul_right_cancel (B.fits i hi).2.1
  rw [B.area i hi, he, B.area j hj]

def flip : Board n k A where
  t := fun i => ⟨(B.t i).y, (B.t i).x, (B.t i).h, (B.t i).w⟩
  npos := B.npos
  many := B.many
  sum := B.sum
  fits i hi := by
    obtain ⟨a,b,c,d⟩ := B.fits i hi
    exact ⟨b,a,d,c⟩
  area i hi := (mul_comm _ _).trans (B.area i hi)
  sep i hi j hj ne := by
    rcases B.sep i hi j hj ne with a|b|c|d
    · exact Or.inr (Or.inr (Or.inl a))
    · exact Or.inr (Or.inr (Or.inr b))
    · exact Or.inl c
    · exact Or.inr (Or.inl d)
  distinct := B.uniqueH

include B in
lemma prepare : ∃ C : Board n k A, C.ready := by
  by_cases hb : B.ready
  · exact ⟨B,hb⟩
  unfold ready at hb
  push_neg at hb
  obtain ⟨i,hi,hfull⟩ := hb
  refine ⟨B.flip, ?_⟩
  intro j hj
  change (B.t j).h < n
  by_contra! hh
  have fi := B.fits i hi
  have fj := B.fits j hj
  unfold Tile.fits at fi fj
  by_cases e : i = j
  · subst j
    have ew : (B.t i).w = n := by omega
    have eh : (B.t i).h = n := by omega
    have a := B.area i hi
    rw [ew,eh] at a
    have hp := B.npos
    have ha : 0 < A := by rw [← a]; exact Nat.mul_pos hp hp
    have eq := B.sum
    rw [a] at eq
    have c := Nat.mul_left_cancel ha (show A*k = A*1 by rw [mul_comm, eq, mul_one])
    have := B.many
    omega
  · have s := B.sep i hi j hj e
    unfold apart at s
    omega

def old (k : ℕ) (t : Tile) : Tile :=
  ⟨k*t.y, (k+1)*t.x, k*t.h, (k+1)*t.w⟩

def strip (n k : ℕ) : Tile := ⟨k*n, 0, n, (k+1)*n⟩

def extendTiles (i : ℕ) : Tile := if i < k then old k (B.t i) else strip n k

private lemma fitsOld (i : ℕ) (hi : i < k) :
    (old k (B.t i)).fits ((k+1)*n) := by
  have hk : 0 < k := by have := B.many; omega
  obtain ⟨a,b,c,d⟩ := B.fits i hi
  refine ⟨Nat.mul_pos hk b, Nat.mul_pos (Nat.succ_pos _) a, ?_, ?_⟩
  · simp only [old, ← mul_add]
    exact (Nat.mul_le_mul_left k d).trans (Nat.mul_le_mul_right _ (Nat.le_succ _))
  · simp only [old, ← mul_add]
    exact Nat.mul_le_mul_left _ c

private lemma smaller (r : B.ready) (i : ℕ) (hi : i < k) :
    n < k*(B.t i).h := by
  have h := Nat.mul_lt_mul_of_pos_left (r i hi)
    (Nat.mul_pos (show 0 < k by have := B.many; omega) (B.fits i hi).2.1)
  rw [mul_assoc k, mul_comm (B.t i).h, B.area i hi, B.sum] at h
  exact Nat.lt_of_mul_lt_mul_right h

private lemma distExt (r : B.ready) (i : ℕ) (hi : i < k+1) (j : ℕ) (hj : j < k+1)
    (e : (B.extendTiles i).w = (B.extendTiles j).w) : i=j := by
  unfold extendTiles at e
  split at e <;> rename_i a <;> split at e <;> rename_i b
  · exact B.uniqueH i a j b (Nat.mul_left_cancel (by have := B.many; omega : 0 < k) e)
  · exact False.elim ((B.smaller r i a).ne' e)
  · exact False.elim ((B.smaller r j b).ne e)
  · omega

private lemma apartExt (i : ℕ) (hi : i < k+1) (j : ℕ) (hj : j < k+1)
    (ne : i ≠ j) : apart (B.extendTiles i) (B.extendTiles j) := by
  unfold extendTiles
  split <;> rename_i a <;> split <;> rename_i b
  · unfold apart
    simp only [old, ← mul_add]
    rcases B.sep i a j b ne with u|u|u|u
    · exact Or.inr (Or.inr (Or.inl (Nat.mul_le_mul_left _ u)))
    · exact Or.inr (Or.inr (Or.inr (Nat.mul_le_mul_left _ u)))
    · exact Or.inl (Nat.mul_le_mul_left _ u)
    · exact Or.inr (Or.inl (Nat.mul_le_mul_left _ u))
  · apply Or.inl
    simp only [old, strip, ← mul_add]
    exact Nat.mul_le_mul_left _ (B.fits i a).2.2.2
  · apply Or.inr; apply Or.inl
    simp only [old, strip, ← mul_add]
    exact Nat.mul_le_mul_left _ (B.fits j b).2.2.2
  · omega

/-- Transpose, scale and append a full-height strip at the right. -/
def extend (r : B.ready) : Board ((k+1)*n) (k+1) (n*((k+1)*n)) where
  t := B.extendTiles
  npos := Nat.mul_pos (Nat.succ_pos _) B.npos
  many := Nat.le.step B.many
  sum := by ac_rfl
  fits i _ := by
    unfold extendTiles
    split
    · exact B.fitsOld i (by assumption)
    · refine ⟨B.npos, Nat.mul_pos (Nat.succ_pos _) B.npos, ?_, ?_⟩
      · simp [strip, add_mul]
      · simp [strip]
  area i _ := by
    unfold extendTiles
    split
    · rename_i a
      simp only [old]
      calc
        _ = (k+1)*(k*((B.t i).w*(B.t i).h)) := by ac_rfl
        _ = _ := by rw [B.area i a, B.sum]; ac_rfl
    · rfl
  sep := B.apartExt
  distinct := B.distExt r

lemma readyExt (r : B.ready) : (B.extend r).ready := by
  intro i _
  change (B.extendTiles i).w < _
  unfold extendTiles
  split
  · rename_i a
    have h : (B.t i).h ≤ n := by have := (B.fits i a).2.2.2; omega
    exact lt_of_le_of_lt (Nat.mul_le_mul_left k h)
      (Nat.mul_lt_mul_of_pos_right (Nat.lt_succ_self _) B.npos)
  · have h : 1 < k+1 := by have := B.many; omega
    simpa [strip] using Nat.mul_lt_mul_of_pos_right h B.npos

lemma uncovered {p : ℕ} (hp : p.Prime) (free : ¬ p ∣ n) (i : ℕ) (hi : i < k) :
    ¬p ∣ (B.t i).h := by
  intro hh
  have all : p ∣ n*n :=
    (dvd_mul_of_dvd_right (dvd_mul_of_dvd_right hh (B.t i).w) k).trans
      (dvd_of_eq (by rw [B.area i hi,B.sum]))
  rcases hp.dvd_mul.mp all with t|t <;> exact free t

lemma finalStep (r : B.ready) (hp : (k+1).Prime) (free : ¬ k+1 ∣ n) :
    (B.extend r).perfect := by
  have hw (i : ℕ) : ¬k+1 ∣ (B.extendTiles i).w := by
    unfold extendTiles
    split
    · rename_i a
      change ¬ k+1 ∣ k * (B.t i).h
      rw [hp.dvd_mul]
      exact not_or.mpr ⟨Nat.not_dvd_of_pos_of_lt (by have := B.many; omega)
        (Nat.lt_succ_self _), B.uncovered hp free i a⟩
    · exact free
  have hh (j : ℕ) : k+1 ∣ (B.extendTiles j).h := by
    unfold extendTiles
    split <;> exact dvd_mul_right _ _
  intro i _ j _ _ eq
  have h : (B.extendTiles i).w = (B.extendTiles j).h := eq.1
  exact hw i (h ▸ hh j)

include B in
lemma grow (r : B.ready) {p : ℕ} (hp : p.Prime) (free : ¬ p ∣ n)
    {m : ℕ} (km : k ≤ m) (mp : m < p) :
    ∃ N S, (¬p ∣ N) ∧ ∃ C : Board N m S, C.ready := by
  induction m, km using Nat.le_induction with
  | base => exact ⟨n,A,free,B,r⟩
  | succ m h ih =>
    obtain ⟨N,S,e,C,t⟩ := ih (by omega)
    have hN : ¬p ∣ (m+1)*N :=
      fun d => (hp.dvd_mul.mp d).elim (Nat.not_dvd_of_pos_of_lt (Nat.succ_pos _) mp) e
    exact ⟨_,_,hN,C.extend t,C.readyExt t⟩

include B in
theorem primeExtension {p : ℕ} (hp : p.Prime) (free : ¬p ∣ n) (big : k < p) :
    ∃ N S, ∃ C : Board N p S, C.perfect := by
  obtain ⟨C,r⟩ := B.prepare
  cases p with
  | zero => omega
  | succ m =>
    obtain ⟨N,S,e,D,t⟩ := C.grow r hp free (m := m) (by omega) (by omega)
    exact ⟨_,_,D.extend t,D.finalStep t hp e⟩
end Board

/-- The existence problem is unchanged if rotated pairs are allowed.
One weak witness would give perfect squares with every sufficiently large
prime tile count. -/
theorem equivalent :
    (∃ n k A, Nonempty (Board n k A)) ↔
      ∀ L : ℕ, ∃ p : ℕ, L < p ∧ p.Prime ∧ ∃ n A, ∃ C : Board n p A, C.perfect := by
  constructor
  · rintro ⟨n,k,A,⟨B⟩⟩ L
    obtain ⟨p,b,hp⟩ := Nat.exists_infinite_primes (n+k+L+1)
    exact ⟨p, by omega, hp, B.primeExtension hp
      (Nat.not_dvd_of_pos_of_lt B.npos (by omega)) (by omega)⟩
  · intro t
    obtain ⟨p,_,_,n,A,C,_⟩ := t 1
    exact ⟨n,p,A,⟨C⟩⟩
end Extension
#print axioms Extension.Board.primeExtension
#print axioms Extension.equivalent
