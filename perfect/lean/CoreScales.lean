import Minimum

/- The primitive dimensions of the 24-piece core need just two tiles. -/
namespace Mondrian.Case24

def integralCore (X Y : Nat) : Prop :=
  ∀ i < count, side ∣ X * (tile i).w ∧ side ∣ Y * (tile i).h

private theorem dimensions (i : Nat) (hi : i < count) :
    side ∣ 16128 * (tile i).w ∧ side ∣ 6600 * (tile i).h := by
  have h : ∀ j : Fin count, side ∣ 16128 * (tile j).w ∧ side ∣ 6600 * (tile j).h := by
    decide +kernel
  exact h ⟨i, hi⟩

theorem exactCore (X Y : Nat) : integralCore X Y ↔ 16128 ∣ X ∧ 6600 ∣ Y := by
  constructor
  · intro h
    have a := h 2 (by decide)
    have b := h 13 (by decide)
    have u := Nat.dvd_gcd a.1 b.1
    have v := Nat.dvd_gcd a.2 b.2
    rw [Nat.gcd_mul_left] at u v
    have u' := Nat.dvd_gcd (Nat.dvd_mul_left side X) u
    have v' := Nat.dvd_gcd (Nat.dvd_mul_left side Y) v
    rw [Nat.gcd_mul_left, show Nat.gcd side (Nat.gcd (tile 2).w (tile 13).w) = 275 by decide +kernel,
        Nat.mul_comm X] at u'
    rw [Nat.gcd_mul_left, show Nat.gcd side (Nat.gcd (tile 2).h (tile 13).h) = 672 by decide +kernel,
        Nat.mul_comm Y] at v'
    change 275 * 16128 ∣ 275 * X at u'
    change 672 * 6600 ∣ 672 * Y at v'
    exact ⟨Nat.dvd_of_mul_dvd_mul_left (by decide) u',
           Nat.dvd_of_mul_dvd_mul_left (by decide) v'⟩
  · rintro ⟨⟨a,rfl⟩,⟨b,rfl⟩⟩ i hi
    have d := dimensions i hi
    rw [Nat.mul_right_comm 16128, Nat.mul_right_comm 6600]
    exact ⟨Nat.dvd_mul_right_of_dvd d.1 a, Nat.dvd_mul_right_of_dvd d.2 b⟩

/-- A core of width a*n/b and height c*n/d fits its integer grid. -/
def scaled (a b c d n : Nat) : Prop :=
  ∃ X Y, b * X = a * n ∧ d * Y = c * n ∧ integralCore X Y

private theorem grid (a b c d n : Nat) :
    scaled a b c d n ↔ (b * 16128) ∣ a * n ∧ (d * 6600) ∣ c * n := by
  constructor
  · rintro ⟨X,Y,hx,hy,h⟩
    obtain ⟨⟨r,hr⟩,⟨s,hs⟩⟩ := (exactCore X Y).mp h
    rw [← hx, ← hy, hr, hs, ← Nat.mul_assoc, ← Nat.mul_assoc]
    exact ⟨Nat.dvd_mul_right _ _, Nat.dvd_mul_right _ _⟩
  · rintro ⟨⟨r,hr⟩,⟨s,hs⟩⟩
    refine ⟨16128*r,6600*s,?_,?_,(exactCore _ _).mpr ⟨⟨r,rfl⟩,⟨s,rfl⟩⟩⟩
    · rw [hr,Nat.mul_assoc]
    · rw [hs,Nat.mul_assoc]

private theorem reduce (u v n : Nat) (hu : 0 < u) :
    u ∣ v * n ↔ (u / Nat.gcd u v) ∣ n := by
  have pos := Nat.gcd_pos_of_pos_left v hu
  have factor := (Nat.mul_div_cancel' (Nat.gcd_dvd_left u v)).symm
  have h : u ∣ v * n ↔ u ∣ Nat.gcd u v * n := by
    rw [← Nat.gcd_mul_right, Nat.dvd_gcd_iff]
    exact (and_iff_right (Nat.dvd_mul_right u n)).symm
  rw [h]
  conv => lhs; lhs; rw [factor]
  exact Nat.mul_dvd_mul_iff_left pos

theorem allFive (n : Nat) :
    (scaled 1 1 1 1 n ↔ 4435200 ∣ n) ∧
    (scaled 24 25 1 1 n ↔ 184800 ∣ n) ∧
    (scaled 1 1 24 25 n ↔ 110880000 ∣ n) ∧
    (scaled 24 25 25 26 n ↔ 2402400 ∣ n) ∧
    (scaled 25 26 24 25 n ↔ 2882880000 ∣ n) := by
  refine ⟨?_,?_,?_,?_,?_⟩
  all_goals
    rw [grid, reduce _ _ n (by decide), reduce _ _ n (by decide), ← Nat.lcm_dvd_iff]
    exact Iff.rfl
end Mondrian.Case24
#print axioms Mondrian.Case24.exactCore
#print axioms Mondrian.Case24.allFive
