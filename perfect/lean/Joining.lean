import Perfect

/-! Arithmetic of a first join of two strip-extended 24-tile blocks.
The geometric reduction and height coincidences are in extensions/Joining.md. -/
namespace Joining
abbrev Kind := Fin 9

/-- Primitive height and tile area, in the order used in the proof. -/
def row (i : Kind) : ℕ × ℕ :=
  [(6600,4435200), (16128,4435200), (16800,4435200), (6864,4435200),
   (226800,57657600), (64064,518918400), (234900,518918400),
   (6875,4435200), (419328,110880000)][i.val]'(by simp)

def Y (i : Kind) := (row i).1
def α (i : Kind) := (row i).2
def L (i j : Kind) := Nat.lcm (Y i) (Y j)
def D (i j : Kind) := Nat.lcm (α i * (L i j / Y i)) (α j * (L i j / Y j))

def Fits (i : Kind) (H A : ℕ) := ∃ u v, H = Y i * v ∧ A = α i * v * u
def shared (i j : Kind) : Bool :=
  (i == 0 && j == 2) || (i == 1 && j == 2) || (i == 0 && j == 7)

private theorem scale {i : Kind} {H A R : ℕ} (h : Fits i H A)
    (d : R ∣ H) (e : Y i ∣ R) : α i * (R / Y i) ∣ A := by
  obtain ⟨u,v,rfl,rfl⟩ := h
  have y : ∀ t : Kind, 0 < Y t := by decide +kernel
  have t : Y i * (R / Y i) ∣ Y i * v := by rw [Nat.mul_div_cancel' e]; exact d
  have z := Nat.dvd_of_mul_dvd_mul_left (y i) t
  exact Nat.dvd_mul_right_of_dvd (Nat.mul_dvd_mul_left _ z) _

/-- A common height forces a joint area divisor. -/
theorem join {i j : Kind} {H A : ℕ} (a : Fits i H A) (b : Fits j H A) :
    L i j ∣ H ∧ D i j ∣ A := by
  have x : Y i ∣ H := by obtain ⟨u,v,eq,_⟩ := a; exact ⟨v,eq⟩
  have y : Y j ∣ H := by obtain ⟨u,v,eq,_⟩ := b; exact ⟨v,eq⟩
  have d := Nat.lcm_dvd x y
  exact ⟨d, Nat.lcm_dvd (scale a d (Nat.dvd_lcm_left _ _))
                          (scale b d (Nat.dvd_lcm_right _ _))⟩

set_option maxHeartbeats 3000000 in
private theorem table : ∀ i j : Kind, i < j → shared i j = false →
    2402400 ≤ L i j ∨ 2882880000 ∣ D i j ∨ 213102489600 ∣ D i j ∨
    3113510400 ∣ D i j := by decide +kernel

private theorem lift {p m n : ℕ} (hp : Nat.Prime p) (hn : 0 < n)
    (h : p^m ∣ n*n) : p^((m+1)/2) ∣ n := by
  rw [hp.pow_dvd_iff_le_factorization hn.ne']
  rw [hp.pow_dvd_iff_le_factorization (Nat.mul_pos hn hn).ne',
    Nat.factorization_mul hn.ne' hn.ne', Finsupp.add_apply] at h
  omega

/-- A square containing the first join has side at least 2,402,400. -/
theorem firstJoin {i j : Kind} {H A n : ℕ} (ord : i < j) (ok : shared i j = false)
    (hp : 0 < H) (hn : H ≤ n) (board : A ∣ n*n)
    (a : Fits i H A) (b : Fits j H A) : 2402400 ≤ n := by
  have pn := lt_of_lt_of_le hp hn
  obtain ⟨height,area⟩ := join a b
  have dvd := area.trans board
  rcases table i j ord ok with x|x|x|x
  · exact x.trans ((Nat.le_of_dvd hp height).trans hn)
  · have f := x.trans dvd
    have d2 := lift (p:=2) (m:=9) (by decide) pn (dvd_trans (by decide) f)
    have d3 := lift (p:=3) (m:=2) (by decide) pn (dvd_trans (by decide) f)
    have d5 := lift (p:=5) (m:=4) (by decide) pn (dvd_trans (by decide) f)
    have d7 := lift (p:=7) (m:=1) (by decide) pn (dvd_trans (by decide) f)
    have d11 := lift (p:=11) (m:=1) (by decide) pn (dvd_trans (by decide) f)
    have d13 := lift (p:=13) (m:=1) (by decide) pn (dvd_trans (by decide) f)
    have m := Nat.lcm_dvd d2 (Nat.lcm_dvd d3 (Nat.lcm_dvd d5 (Nat.lcm_dvd d7 (Nat.lcm_dvd d11 d13))))
    exact le_trans (by decide : 2402400 ≤ 2402400) (Nat.le_of_dvd pn m)
  · have f := x.trans dvd
    have d2 := lift (p:=2) (m:=12) (by decide) pn (dvd_trans (by decide) f)
    have d3 := lift (p:=3) (m:=3) (by decide) pn (dvd_trans (by decide) f)
    have d5 := lift (p:=5) (m:=2) (by decide) pn (dvd_trans (by decide) f)
    have d7 := lift (p:=7) (m:=2) (by decide) pn (dvd_trans (by decide) f)
    have d11 := lift (p:=11) (m:=2) (by decide) pn (dvd_trans (by decide) f)
    have d13 := lift (p:=13) (m:=1) (by decide) pn (dvd_trans (by decide) f)
    have m := Nat.lcm_dvd d2 (Nat.lcm_dvd d3 (Nat.lcm_dvd d5 (Nat.lcm_dvd d7 (Nat.lcm_dvd d11 d13))))
    exact le_trans (by decide : 2402400 ≤ 2882880) (Nat.le_of_dvd pn m)
  · have f := x.trans dvd
    have d2 := lift (p:=2) (m:=9) (by decide) pn (dvd_trans (by decide) f)
    have d3 := lift (p:=3) (m:=5) (by decide) pn (dvd_trans (by decide) f)
    have d5 := lift (p:=5) (m:=2) (by decide) pn (dvd_trans (by decide) f)
    have d7 := lift (p:=7) (m:=1) (by decide) pn (dvd_trans (by decide) f)
    have d11 := lift (p:=11) (m:=1) (by decide) pn (dvd_trans (by decide) f)
    have d13 := lift (p:=13) (m:=1) (by decide) pn (dvd_trans (by decide) f)
    have m := Nat.lcm_dvd d2 (Nat.lcm_dvd d3 (Nat.lcm_dvd d5 (Nat.lcm_dvd d7 (Nat.lcm_dvd d11 d13))))
    exact le_trans (by decide : 2402400 ≤ 4324320) (Nat.le_of_dvd pn m)
end Joining
#print axioms Joining.join
#print axioms Joining.firstJoin
