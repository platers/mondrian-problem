import Minimum
namespace Mondrian

/-- Two rectangles suffice. If their four dimensions have gcd one,
clearing all the scaled dimensions forces the entire original side
to divide the new side. -/
theorem scaleByTwo (tile : Nat → Rect) (count side i j n : Nat)
    (hi : i < count) (hj : j < count)
    (cop : Nat.gcd (Nat.gcd (tile i).w (tile i).h)
      (Nat.gcd (tile j).w (tile j).h) = 1) :
    (∀ t < count, side ∣ n * (tile t).w ∧ side ∣ n * (tile t).h) ↔ side ∣ n := by
  constructor
  · intro h
    have a := h i hi
    have b := h j hj
    have d := Nat.dvd_gcd (Nat.dvd_gcd a.1 a.2) (Nat.dvd_gcd b.1 b.2)
    rw [Nat.gcd_mul_left, Nat.gcd_mul_left, Nat.gcd_mul_left, cop, Nat.mul_one] at d
    exact d
  · intro h t _
    exact ⟨Nat.dvd_mul_right_of_dvd h _, Nat.dvd_mul_right_of_dvd h _⟩

-- Tile numbers 1 and 12 in the coordinate files work in all three cases.
-- The classification of the underlying patterns is separate.
namespace Case24
theorem integerScales (n : Nat) :
    (∀ i < count, side ∣ n * (tile i).w ∧ side ∣ n * (tile i).h) ↔ side ∣ n :=
  scaleByTwo tile count side 0 11 n (by decide) (by decide) (by decide +kernel)
end Case24

namespace Case25
theorem integerScales (n : Nat) :
    (∀ i < count, side ∣ n * (tile i).w ∧ side ∣ n * (tile i).h) ↔ side ∣ n :=
  scaleByTwo tile count side 0 11 n (by decide) (by decide) (by decide +kernel)
end Case25

namespace Case26
theorem integerScales (n : Nat) :
    (∀ i < count, side ∣ n * (tile i).w ∧ side ∣ n * (tile i).h) ↔ side ∣ n :=
  scaleByTwo tile count side 0 11 n (by decide) (by decide) (by decide +kernel)
end Case26

end Mondrian
#print axioms Mondrian.scaleByTwo
#print axioms Mondrian.Case24.integerScales
#print axioms Mondrian.Case25.integerScales
#print axioms Mondrian.Case26.integerScales
