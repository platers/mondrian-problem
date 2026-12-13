import Std

/-!
# A zero-score Mondrian square

Standalone Lean 4 certificate. The ordered quadruples are x, y, width, height.
All checks use kernel reduction. No external solver or native computation.
-/
namespace Mondrian

structure Rect where
  x : Nat
  y : Nat
  w : Nat
  h : Nat
  deriving Repr

def side : Nat := 1366041600
def area : Nat := 44430229831680000
def count : Nat := 42

def data : List Rect := [
  ⟨0, 0, 1214259200, 36590400⟩,
  ⟨1214259200, 0, 151782400, 292723200⟩,
  ⟨0, 36590400, 1040793600, 42688800⟩,
  ⟨1040793600, 36590400, 173465600, 256132800⟩,
  ⟨0, 79279200, 166526976, 266805000⟩,
  ⟨166526976, 79279200, 666107904, 66701250⟩,
  ⟨832634880, 79279200, 208158720, 213444000⟩,
  ⟨166526976, 145980450, 222035968, 200103750⟩,
  ⟨388562944, 145980450, 141295616, 314448750⟩,
  ⟨529858560, 145980450, 302776320, 146742750⟩,
  ⟨529858560, 292723200, 264929280, 167706000⟩,
  ⟨794787840, 292723200, 198696960, 223608000⟩,
  ⟨993484800, 292723200, 165580800, 268329600⟩,
  ⟨1159065600, 292723200, 144883200, 306662400⟩,
  ⟨1303948800, 292723200, 62092800, 715545600⟩,
  ⟨0, 346084200, 388562944, 114345000⟩,
  ⟨0, 460429200, 794787840, 55902000⟩,
  ⟨0, 516331200, 993484800, 44721600⟩,
  ⟨0, 561052800, 1159065600, 38332800⟩,
  ⟨0, 599385600, 1303948800, 34073600⟩,
  ⟨0, 633459200, 1185408000, 37480960⟩,
  ⟨1185408000, 633459200, 118540800, 374809600⟩,
  ⟨0, 670940160, 1053696000, 42166080⟩,
  ⟨1053696000, 670940160, 131712000, 337328640⟩,
  ⟨0, 713106240, 903168000, 49193760⟩,
  ⟨903168000, 713106240, 150528000, 295162560⟩,
  ⟨0, 762300000, 722534400, 61492200⟩,
  ⟨722534400, 762300000, 180633600, 245968800⟩,
  ⟨0, 823792200, 353239040, 125779500⟩,
  ⟨353239040, 823792200, 128450560, 345893625⟩,
  ⟨481689600, 823792200, 240844800, 184476600⟩,
  ⟨0, 949571700, 151388160, 293485500⟩,
  ⟨151388160, 949571700, 201850880, 220114125⟩,
  ⟨481689600, 1008268800, 275251200, 161417025⟩,
  ⟨756940800, 1008268800, 189235200, 234788400⟩,
  ⟨946176000, 1008268800, 157696000, 281746080⟩,
  ⟨1103872000, 1008268800, 137984000, 321995520⟩,
  ⟨1241856000, 1008268800, 124185600, 357772800⟩,
  ⟨151388160, 1169685825, 605552640, 73371375⟩,
  ⟨0, 1243057200, 946176000, 46957680⟩,
  ⟨0, 1290014880, 1103872000, 40249440⟩,
  ⟨0, 1330264320, 1241856000, 35777280⟩
]

def tile (i : Nat) : Rect := data[i]?.getD ⟨0, 0, 0, 0⟩

def fits (n : Nat) (a : Rect) : Prop :=
  0 < a.w ∧ 0 < a.h ∧ a.x + a.w ≤ n ∧ a.y + a.h ≤ n

def apart (a b : Rect) : Prop :=
  a.x + a.w ≤ b.x ∨ b.x + b.w ≤ a.x ∨
  a.y + a.h ≤ b.y ∨ b.y + b.h ≤ a.y

def different (a b : Rect) : Prop :=
  a.w ≠ b.w ∧ a.h ≠ b.h ∧ a.w ≠ b.h ∧ a.h ≠ b.w

/-- The total area of pairwise interior-disjoint tiles contained in the
square is the area of the whole square. All dimensions are integers, all
areas agree, and even a quarter turn cannot make two tiles congruent. -/
structure Perfect (n k A : Nat) (f : Nat → Rect) : Prop where
  sidePos : 0 < n
  many : 2 ≤ k
  total : k * A = n * n
  inside : ∀ i < k, fits n (f i)
  equalArea : ∀ i < k, (f i).w * (f i).h = A
  separated : ∀ i < k, ∀ j < k, i ≠ j → apart (f i) (f j)
  distinct : ∀ i < k, ∀ j < k, i ≠ j → different (f i) (f j)

private def allBelow (p : Nat → Bool) : Nat → Bool
  | 0 => true
  | m + 1 => p m && allBelow p m

private theorem allBelow_sound {p : Nat → Bool} {n : Nat}
    (h : allBelow p n = true) : ∀ i < n, p i = true := by
  induction n with
  | zero => intro i hi; omega
  | succ n ih =>
    rw [allBelow, Bool.and_eq_true] at h
    intro i hi
    by_cases e : i = n
    · exact e.symm ▸ h.1
    · exact ih h.2 i (by omega)

private instance (n : Nat) (a : Rect) : Decidable (fits n a) := by
  unfold fits; infer_instance
private instance (a b : Rect) : Decidable (apart a b) := by
  unfold apart; infer_instance
private instance (a b : Rect) : Decidable (different a b) := by
  unfold different; infer_instance

private def one (i : Nat) : Bool :=
  decide (fits side (tile i) ∧ (tile i).w * (tile i).h = area)

private def two (i j : Nat) : Bool :=
  decide (i ≠ j → apart (tile i) (tile j) ∧ different (tile i) (tile j))

set_option maxRecDepth 16384 in
private theorem checkedOne : allBelow one count = true := by decide +kernel

set_option maxRecDepth 16384 in
set_option maxHeartbeats 4000000 in
private theorem checkedTwo : allBelow (fun i => allBelow (two i) count) count = true := by
  decide +kernel

private theorem singles (i : Nat) (hi : i < count) :
    fits side (tile i) ∧ (tile i).w * (tile i).h = area :=
  of_decide_eq_true (allBelow_sound checkedOne i hi)

private theorem pairs (i : Nat) (hi : i < count) (j : Nat) (hj : j < count) :
    i ≠ j → apart (tile i) (tile j) ∧ different (tile i) (tile j) :=
  of_decide_eq_true (allBelow_sound (allBelow_sound checkedTwo i hi) j hj)

/-- The explicit 42-tile certificate. -/
theorem witness : Perfect 1366041600 42 44430229831680000 tile where
  sidePos := by decide
  many := by decide
  total := by decide
  inside i hi := (singles i hi).1
  equalArea i hi := (singles i hi).2
  separated i hi j hj ne := (pairs i hi j hj ne).1
  distinct i hi j hj ne := (pairs i hi j hj ne).2

theorem exists_perfect : ∃ n k A : Nat, ∃ f : Nat → Rect, Perfect n k A f :=
  ⟨_, _, _, tile, witness⟩

end Mondrian
#print axioms Mondrian.witness
#print axioms Mondrian.exists_perfect
