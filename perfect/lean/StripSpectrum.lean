import Perfect
import CoreScales

/-! Exact side restrictions for alternate strip additions to the 24-piece design.
The input equations describe the rectangles before the last stretch, in final
integer units. In each step add a strip on the right, then transpose. -/
namespace StripSpectrum

/-- In a j-piece rectangle, the preceding strip has thickness t.
The next perpendicular strip has its long side j*t and thickness u. -/
theorem turnDivides (A j t u : ℕ) (next : A = j * t * u) : j ∣ A :=
  ⟨t*u, by rw [next, Nat.mul_assoc]⟩

def base (n : ℕ) : Prop :=
  2402400 ∣ n ∨ 4435200 ∣ n ∨ 32432400 ∣ n ∨ 15550254720 ∣ n ∨
  894669753007645655040 ∣ n

def dims (turn : Bool) : ℕ → ℕ × ℕ
  | 0 => if turn then (6600,16128) else (16128,6600)
  | i+1 =>
    let z := dims turn i
    (z.2, (25+i) * (z.1 / Nat.gcd z.1 (24+i)))

structure Chain (turn : Bool) (m n A : ℕ) where
  X : ℕ → ℕ
  Y : ℕ → ℕ
  first : (dims turn 0).1 ∣ X 0 ∧ (dims turn 0).2 ∣ Y 0
  step : ∀ i < m, ∃ t, X i = (24+i)*t ∧ X (i+1) = Y i ∧ Y (i+1) = (25+i)*t
  equal : ∀ i ≤ m, X i * Y i = (24+i)*A
  square : X m = n ∧ Y m = n

variable {turn : Bool} {m n A : ℕ}

theorem axis (C : Chain turn m n A) (i : ℕ) (hi : i ≤ m) :
    (dims turn i).1 ∣ C.X i ∧ (dims turn i).2 ∣ C.Y i := by
  induction i with
  | zero => exact C.first
  | succ i ih =>
    obtain ⟨u,v⟩ := ih (by omega)
    obtain ⟨t,ht,hx,hy⟩ := C.step i hi
    rw [ht] at u
    let a := (dims turn i).1
    have pos : 0 < Nat.gcd a (24+i) := Nat.gcd_pos_of_pos_right a (by omega)
    have z : a ∣ Nat.gcd a (24+i) * t := by
      rw [← Nat.gcd_mul_right]
      exact Nat.dvd_gcd (Nat.dvd_mul_right _ _) u
    have p : a / Nat.gcd a (24+i) ∣ t := by
      apply Nat.dvd_of_mul_dvd_mul_left pos
      rw [Nat.mul_div_cancel' (Nat.gcd_dvd_left a (24+i))]
      exact z
    rw [hx,hy,dims]
    exact ⟨v,Nat.mul_dvd_mul_left _ p⟩

private theorem lift {p e : ℕ} (hp : Nat.Prime p) (hn : 0 < n)
    (h : p^e ∣ n*n) : p^((e+1)/2) ∣ n := by
  rw [hp.pow_dvd_iff_le_factorization hn.ne']
  rw [hp.pow_dvd_iff_le_factorization (Nat.mul_pos hn hn).ne',
    Nat.factorization_mul hn.ne' hn.ne', Finsupp.add_apply] at h
  omega

private theorem fromArea (hn : 0 < n) (d : 8515584000 ∣ n*n) : 4435200 ∣ n := by
  have d2 := lift (p:=2) (e:=15) (by decide) hn (dvd_trans (by decide) d)
  have d3 := lift (p:=3) (e:=3) (by decide) hn (dvd_trans (by decide) d)
  have d5 := lift (p:=5) (e:=3) (by decide) hn (dvd_trans (by decide) d)
  have d7 := lift (p:=7) (e:=1) (by decide) hn (dvd_trans (by decide) d)
  have d11 := lift (p:=11) (e:=1) (by decide) hn (dvd_trans (by decide) d)
  exact Nat.lcm_dvd d2 (Nat.lcm_dvd d3 (Nat.lcm_dvd d5 (Nat.lcm_dvd d7 d11)))

/-- A block of 126 successive outer strips, starting at ANY count.
s is the count including the first strip. t i is strip thickness i.
The next strip has length (s+i) * t i. -/
theorem any126 {s : ℕ} (t : ℕ → ℕ) (hn : 0 < n) (board : A ∣ n*n)
    (positive : ∀ i < 126, 0 < t i)
    (area : ∀ i < 125, A = (s+i)*t i*t (i+1)) : 4435200 ∣ n ∧ 4435200 < n := by
  have divides (i : ℕ) (hi : i < 125) : s+i ∣ A :=
    turnDivides _ _ _ _ (area i hi)
  have smallDiv (q : ℕ) (pos : 0 < q) (lim : q ≤ 125) : q ∣ A := by
    let z := s+124
    have e := Nat.mod_lt z pos
    have e' := Nat.mod_le z q
    have sum : s+(124-z%q) = z-z%q := by unfold z at *; omega
    have h : q ∣ s + (124-z%q) := by rw [sum]; exact Nat.dvd_sub_mod z
    exact h.trans (divides _ (by omega))
  let b := s%2
  have hb : b ≤ 1 := by unfold b; omega
  have step (r : ℕ) (hr : r ≤ 15) : 2^r ∣ t (b+2*r) := by
    induction r with
    | zero => exact one_dvd _
    | succ r ih =>
      let i := b+2*r
      have h : 2^r ∣ t i := ih (by omega)
      have eq : (s+i)*t i = (s+i+1)*t (i+2) := by
        apply Nat.mul_right_cancel (positive (i+1) (by unfold i; omega))
        rw [← area i (by unfold i; omega), Nat.mul_right_comm (s+i+1),
            show s+i+1 = s+(i+1) from Nat.add_assoc _ _ _, ← area (i+1) (by unfold i; omega)]
      have ev : 2 ∣ s+i := by unfold i b; omega
      have cp : Nat.Coprime 2 (s+i+1) :=
        Nat.coprime_two_left.mpr ⟨(s+i)/2, by omega⟩
      have d : 2^(r+1) ∣ (s+i+1)*t (i+2) := by
        rw [← eq,pow_succ,Nat.mul_comm (s+i)]
        exact Nat.mul_dvd_mul h ev
      rw [show b+2*(r+1)=i+2 by unfold i; omega]
      exact (cp.pow_left _).dvd_of_dvd_mul_left d
  have d2 : 2^15 ∣ A := by
    rw [area (b+2*15) (by omega)]
    exact dvd_mul_of_dvd_left (dvd_mul_of_dvd_right (step 15 le_rfl) _) _
  have e : 8515584000 ∣ A :=
    Nat.lcm_dvd d2 (Nat.lcm_dvd (smallDiv 27 (by decide) (by decide))
      (Nat.lcm_dvd (smallDiv 125 (by decide) (by decide))
      (Nat.lcm_dvd (smallDiv 7 (by decide) (by decide)) (smallDiv 11 (by decide) (by decide)))))
  have orig := fromArea hn (e.trans board)
  have extra := lift (p:=13) (e:=1) (by decide) hn ((smallDiv 13 (by decide) (by decide)).trans board)
  have big : 57657600 ∣ n := Nat.lcm_dvd orig extra
  exact ⟨orig, lt_of_lt_of_le (by decide : 4435200 < 57657600) (Nat.le_of_dvd hn big)⟩

set_option maxRecDepth 12000 in
private theorem grid126 (t : Bool) : 126 * 8515584000 ∣
    (dims t 102).1 * (dims t 102).2 := by cases t <;> decide +kernel

/-- Once there are 126 tiles the side is a multiple of the original side. -/
theorem tail (C : Chain turn m n A) (hn : 0 < n) (h : 102 ≤ m) : 4435200 ∣ n := by
  obtain ⟨x,y⟩ := axis C 102 h
  have z := (grid126 turn).trans (Nat.mul_dvd_mul x y)
  rw [C.equal 102 h] at z
  have q : 8515584000 ∣ A := Nat.dvd_of_mul_dvd_mul_left (by decide : 0 < 126) z
  have d : 8515584000 ∣ n*n := by
    have eq := C.equal m (le_refl m)
    rw [C.square.1, C.square.2] at eq
    rw [eq]
    exact dvd_mul_of_dvd_right q _
  exact fromArea hn d

set_option maxRecDepth 12000 in
set_option maxHeartbeats 10000000 in
private theorem small :
    ∀ t : Bool, ∀ i : Fin 102, (i.val = 1 → t = true) →
    base (Nat.lcm (dims t i.val).1 (dims t i.val).2) := by
  unfold base
  decide +kernel

/-- The excluded orientation at 25 makes tiles 13 and 19 congruent. -/
theorem five (C : Chain turn m n A) (hn : 0 < n)
    (notMatched : m = 1 → turn = true) : base n := by
  by_cases h : 102 ≤ m
  · exact Or.inr (Or.inl (tail C hn h))
  obtain ⟨x,y⟩ := axis C m le_rfl
  rw [C.square.1] at x
  rw [C.square.2] at y
  have d := Nat.lcm_dvd x y
  have b := small turn ⟨m, by omega⟩ notMatched
  unfold base at *
  rcases b with a|a|a|a|a
  · exact .inl (dvd_trans a d)
  · exact .inr (.inl (dvd_trans a d))
  · exact .inr (.inr (.inl (dvd_trans a d)))
  · exact .inr (.inr (.inr (.inl (dvd_trans a d))))
  · exact .inr (.inr (.inr (.inr (dvd_trans a d))))
end StripSpectrum
#print axioms StripSpectrum.turnDivides
#print axioms StripSpectrum.axis
#print axioms StripSpectrum.tail
#print axioms StripSpectrum.five
#print axioms StripSpectrum.any126
