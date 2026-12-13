import Power

namespace Spread
set_option maxHeartbeats 1000000

structure Good (u : UnitPair) : Prop where
  pos : 0 < u.1
  snd : 0 < u.2
  norm : u.1*u.1 + 2*u.1*u.2 = 5524*u.2*u.2 + 1

theorem Good.mul {u v : UnitPair} (h : Good u) (k : Good v) : Good (times u v) := by
  obtain ⟨a,b,e⟩ := h
  obtain ⟨c,d,f⟩ := k
  constructor
  · simp only [times]; positivity
  · simp only [times]; positivity
  · have w : (u.1*u.1+2*u.1*u.2)*(v.1*v.1+2*v.1*v.2) + (5524*u.2*u.2)*(5524*v.2*v.2) =
        (u.1*u.1+2*u.1*u.2)*(5524*v.2*v.2)+(5524*u.2*u.2)*(v.1*v.1+2*v.1*v.2)+1 := by
      rw [e,f]
      ring
    simp only [times]
    linarith only [w]

theorem Good.larger {u v : UnitPair} (h : Good u) (k : Good v) :
    u.2 < (times u v).2 := by
  have w := Nat.mul_le_mul_left u.2 k.pos
  have a := Nat.mul_pos h.pos k.snd
  simp only [times]
  rw [Nat.mul_one] at w
  omega

def Represents (v : UnitPair) := ∃ u, Good u ∧ reduce u = v
theorem reduced (u v : UnitPair) :
    reduce (times (reduce u) (reduce v)) = reduce (times u v) := by
  simp only [reduce, times, Nat.add_mod, Nat.mul_mod, Nat.mod_mod]

theorem Good.next {u : UnitPair} (h : Good u) (bit : Bool) : Good (nextPair u bit) := by
  cases bit
  · exact h.mul h
  · exact (h.mul h).mul (by constructor <;> decide : Good step)

theorem reduced_next (u : UnitPair) (bit : Bool) :
    reduce (nextPair (reduce u) bit) = reduce (nextPair u bit) := by
  cases bit
  · exact reduced _ _
  · simp only [nextPair, if_true]
    have se : reduce step = step := by decide
    have t := reduced (times (reduce u) (reduce u)) step
    rw [reduced u u,se] at t
    exact t.symm.trans (by simpa only [se] using reduced (times u u) step)

theorem realize_aux (bits : List Bool) {v : UnitPair} (h : Represents v) :
    Represents (bits.foldl (fun u b => reduce (nextPair u b)) v) := by
  induction bits generalizing v with
  | nil => exact h
  | cons bit tail ih =>
    obtain ⟨u,g,rfl⟩ := h
    exact ih ⟨nextPair u bit,g.next bit,(reduced_next u bit).symm⟩

theorem realize (bits : List Bool) : Represents (residue bits) :=
  realize_aux bits ⟨step,by constructor <;> decide, by decide⟩

theorem large_pair (L : ℕ) : ∃ u, Good u ∧ L ≤ u.2 ∧ reduce u = residue initial := by
  induction L with
  | zero =>
    obtain ⟨u,h,r⟩ := realize initial
    exact ⟨u,h,Nat.zero_le _,r⟩
  | succ L ih =>
    obtain ⟨u,h,l,r⟩ := ih
    obtain ⟨v,k,s⟩ := realize period
    refine ⟨times u v, h.mul k, Nat.succ_le_of_lt (lt_of_le_of_lt l (h.larger k)),?_⟩
    rw [← reduced u v,s,period_res]
    simpa [times,reduce] using r

abbrev tileA := (B*C)/q
theorem base_area : q * tileA = B*C := by decide +kernel

theorem init_conditions {u : UnitPair} (r : reduce u = residue initial) :
    u.1 % 2 = 1 ∧ B ∣ 2762*u.2 ∧ C ∣ 2762*u.2 - u.1 := by
  have dn : 2 ∣ md := by decide
  have db : B ∣ md := by decide
  have dc : C ∣ md := by decide
  obtain ⟨h,j,k⟩ := init_res
  rw [←r] at h j k
  simp only [reduce] at h j k
  rw [Nat.mod_mod_of_dvd _ dn] at h
  have a : u.2 % md ≡ u.2 [MOD md] := Nat.mod_mod _ _
  have v : u.1 % md ≡ u.1 [MOD md] := Nat.mod_mod _ _
  have a' := (Nat.ModEq.refl 2762).mul a
  have eb : 2762*u.2 ≡ 0 [MOD B] := (a'.of_dvd db).symm.trans j
  have ec : 2762*u.2 ≡ u.1 [MOD C] :=
    (a'.of_dvd dc).symm.trans ((show 2762*(u.2%md) ≡ u.1%md [MOD C] from k).trans (v.of_dvd dc))
  refine ⟨h,Nat.modEq_zero_iff_dvd.mp eb,?_⟩
  rcases le_total u.1 (2762*u.2) with lt|lt
  · exact (Nat.modEq_iff_dvd' lt).mp ec.symm
  · rw [Nat.sub_eq_zero_of_le lt]
    exact dvd_zero _

structure Params (L u v X : ℕ) : Prop where
  upl : C < u
  vp : 0 < v
  xp : 0 < X
  edge : B*u = C*v + X
  center : X*X = tileA*u*v + 1
  odd : (B*u+C*v)%2 = 1
  large : L < B*u+C*v
  cop : u.Coprime v

theorem make_params (L : ℕ) : ∃ u v X, Params L u v X := by
  obtain ⟨p,g,l,r⟩ := large_pair (L+B*C+1)
  obtain ⟨po,⟨u,hu⟩,⟨v,hv⟩⟩ := init_conditions r
  obtain ⟨x,y,eq⟩ := g
  have gt : p.1 < 2762*p.2 := by
    by_contra! le
    have e := Nat.mul_le_mul le le
    nlinarith only [e,eq,show 1 ≤ p.2*p.2 from Nat.mul_pos y y, Nat.zero_le (p.1*p.2)]
  have edge : B*u = C*v + p.1 := by omega
  have vp : 0 < v := by by_contra! h; rw [show v = 0 by omega, Nat.mul_zero] at hv; omega
  have ap : C < u := by
    apply Nat.lt_of_mul_lt_mul_left (a := B)
    omega
  have area : p.1*p.1 = 2*p.2*(C*v)+1 := by
    rw [←hv, Nat.mul_sub_left_distrib]
    have e := Nat.mul_le_mul_left (2*p.2) gt.le
    linarith only [eq, Nat.sub_add_cancel e]
  have co : Nat.Coprime u v := by
    apply Nat.coprime_of_dvd
    intro m pm du dv
    have d1 : m ∣ C*v := dvd_mul_of_dvd_right dv _
    have d2 : m ∣ B*u := dvd_mul_of_dvd_right du _
    rw [edge] at d2
    have d3 : m ∣ p.1 := (Nat.dvd_add_iff_right d1).mpr d2
    have d4 : m ∣ p.1*p.1 := dvd_mul_of_dvd_right d3 _
    rw [area] at d4
    exact pm.not_dvd_one ((Nat.dvd_add_iff_right (dvd_mul_of_dvd_right d1 (2*p.2))).mpr d4)
  have id : tileA*u*v = 2*p.2*(C*v) := by
    apply Nat.eq_of_mul_eq_mul_left (show 0 < q by decide)
    calc
      _ = (q*tileA)*u*v := by ring
      _ = B*u*(C*v) := by rw [base_area]; ring
      _ = _ := by rw [←hu]; unfold q; ring
  refine ⟨u,v,p.1,ap,vp,x,edge,area.trans (by rw [id]),?_,?_,co⟩
  · omega
  · omega

#print axioms make_params
end Spread
