import Witness
namespace Mondrian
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


namespace Case24
def side : Nat := 4435200
def area : Nat := 819624960000
def count : Nat := 24
def data : List Rect := [
  ⟨0, 0, 211200, 3880800⟩,
  ⟨211200, 0, 352000, 2328480⟩,
  ⟨563200, 0, 3872000, 211680⟩,
  ⟨563200, 211680, 387200, 2116800⟩,
  ⟨950400, 211680, 3484800, 235200⟩,
  ⟨950400, 446880, 435600, 1881600⟩,
  ⟨1386000, 446880, 3049200, 268800⟩,
  ⟨1386000, 715680, 508200, 1612800⟩,
  ⟨1894200, 715680, 2117500, 387072⟩,
  ⟨4011700, 715680, 423500, 1935360⟩,
  ⟨1894200, 1102752, 1588125, 516096⟩,
  ⟨3482325, 1102752, 529375, 1548288⟩,
  ⟨1894200, 1618848, 1155000, 709632⟩,
  ⟨3049200, 1618848, 433125, 1892352⟩,
  ⟨211200, 2328480, 528000, 1552320⟩,
  ⟨739200, 2328480, 1848000, 443520⟩,
  ⟨2587200, 2328480, 462000, 1774080⟩,
  ⟨3482325, 2651040, 952875, 860160⟩,
  ⟨739200, 2772000, 739200, 1108800⟩,
  ⟨1478400, 2772000, 492800, 1663200⟩,
  ⟨1971200, 2772000, 616000, 1330560⟩,
  ⟨3049200, 3511200, 1386000, 591360⟩,
  ⟨0, 3880800, 1478400, 554400⟩,
  ⟨1971200, 4102560, 2464000, 332640⟩
]
def tile (i : Nat) : Rect := data[i]?.getD ⟨0, 0, 0, 0⟩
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

/-- The explicit 24-tile certificate. -/
theorem witness : Perfect 4435200 24 819624960000 tile where
  sidePos := by decide
  many := by decide
  total := by decide
  inside i hi := (singles i hi).1
  equalArea i hi := (singles i hi).2
  separated i hi j hj ne := (pairs i hi j hj ne).1
  distinct i hi j hj ne := (pairs i hi j hj ne).2

end Case24
#print axioms Case24.witness

namespace Case25
def side : Nat := 110880000
def area : Nat := 491774976000000
def count : Nat := 25
def data : List Rect := [
  ⟨0, 0, 93139200, 5280000⟩,
  ⟨0, 5280000, 55883520, 8800000⟩,
  ⟨0, 14080000, 5080320, 96800000⟩,
  ⟨5080320, 14080000, 50803200, 9680000⟩,
  ⟨5080320, 23760000, 5644800, 87120000⟩,
  ⟨10725120, 23760000, 45158400, 10890000⟩,
  ⟨10725120, 34650000, 6451200, 76230000⟩,
  ⟨17176320, 34650000, 38707200, 12705000⟩,
  ⟨17176320, 47355000, 9289728, 52937500⟩,
  ⟨17176320, 100292500, 46448640, 10587500⟩,
  ⟨26466048, 47355000, 12386304, 39703125⟩,
  ⟨26466048, 87058125, 37158912, 13234375⟩,
  ⟨38852352, 47355000, 17031168, 28875000⟩,
  ⟨38852352, 76230000, 45416448, 10828125⟩,
  ⟨55883520, 5280000, 37255680, 13200000⟩,
  ⟨55883520, 18480000, 10644480, 46200000⟩,
  ⟨55883520, 64680000, 42577920, 11550000⟩,
  ⟨63624960, 87058125, 20643840, 23821875⟩,
  ⟨66528000, 18480000, 26611200, 18480000⟩,
  ⟨66528000, 36960000, 39916800, 12320000⟩,
  ⟨66528000, 49280000, 31933440, 15400000⟩,
  ⟨84268800, 76230000, 14192640, 34650000⟩,
  ⟨93139200, 0, 13305600, 36960000⟩,
  ⟨98461440, 49280000, 7983360, 61600000⟩,
  ⟨106444800, 0, 4435200, 110880000⟩
]
def tile (i : Nat) : Rect := data[i]?.getD ⟨0, 0, 0, 0⟩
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

/-- The explicit 25-tile certificate. -/
theorem witness : Perfect 110880000 25 491774976000000 tile where
  sidePos := by decide
  many := by decide
  total := by decide
  inside i hi := (singles i hi).1
  equalArea i hi := (singles i hi).2
  separated i hi j hj ne := (pairs i hi j hj ne).1
  distinct i hi j hj ne := (pairs i hi j hj ne).2

end Case25
#print axioms Case25.witness

namespace Case26
def side : Nat := 2402400
def area : Nat := 221981760000
def count : Nat := 26
def data : List Rect := [
  ⟨0, 0, 2021250, 109824⟩,
  ⟨0, 109824, 1212750, 183040⟩,
  ⟨0, 292864, 110250, 2013440⟩,
  ⟨110250, 292864, 1102500, 201344⟩,
  ⟨110250, 494208, 122500, 1812096⟩,
  ⟨232750, 494208, 980000, 226512⟩,
  ⟨232750, 720720, 140000, 1585584⟩,
  ⟨372750, 720720, 840000, 264264⟩,
  ⟨372750, 984984, 201600, 1101100⟩,
  ⟨372750, 2086084, 1008000, 220220⟩,
  ⟨574350, 984984, 268800, 825825⟩,
  ⟨574350, 1810809, 806400, 275275⟩,
  ⟨843150, 984984, 369600, 600600⟩,
  ⟨843150, 1585584, 985600, 225225⟩,
  ⟨1212750, 109824, 808500, 274560⟩,
  ⟨1212750, 384384, 231000, 960960⟩,
  ⟨1212750, 1345344, 924000, 240240⟩,
  ⟨1380750, 1810809, 448000, 495495⟩,
  ⟨1443750, 384384, 577500, 384384⟩,
  ⟨1443750, 768768, 866250, 256256⟩,
  ⟨1443750, 1025024, 693000, 320320⟩,
  ⟨1828750, 1585584, 308000, 720720⟩,
  ⟨2021250, 0, 288750, 768768⟩,
  ⟨2136750, 1025024, 173250, 1281280⟩,
  ⟨0, 2306304, 2310000, 96096⟩,
  ⟨2310000, 0, 92400, 2402400⟩
]
def tile (i : Nat) : Rect := data[i]?.getD ⟨0, 0, 0, 0⟩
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

/-- The explicit 26-tile certificate. -/
theorem witness : Perfect 2402400 26 221981760000 tile where
  sidePos := by decide
  many := by decide
  total := by decide
  inside i hi := (singles i hi).1
  equalArea i hi := (singles i hi).2
  separated i hi j hj ne := (pairs i hi j hj ne).1
  distinct i hi j hj ne := (pairs i hi j hj ne).2

end Case26
#print axioms Case26.witness
end Mondrian
