import Perfect
open Finset

/-! Two prime factors force the widths with a fixed p-exponent into a chain.
A shortest exceptional tile would be isolated in a row residue class. -/
namespace Perfect
variable {n A p q a b : ℕ}

/-- Peel a prime from all widths whenever only one other prime is available. -/
theorem Rows.chain (B : Rows n A) (ha : 0 < A) (inj : Set.InjOn B.w ↑B.s)
    (hp : p.Prime) (hq : q.Prime) (fac : A ∣ p^a * q^b)
    (t : ℕ) (ht : p^t ∣ n) : ∀ i ∈ B.s, p^t ∣ B.w i := by
  induction t with
  | zero => simp
  | succ t ih =>
    have prev := ih ((Nat.pow_dvd_pow p (Nat.le_succ t)).trans ht)
    let E := B.s.filter fun i => ¬p^(t+1) ∣ B.w i
    have shape (i : ℕ) (hi : i ∈ E) : ∃ r : ℕ, B.w i = p^t * q^r := by
      obtain ⟨hs,hn⟩ := mem_filter.mp hi
      obtain ⟨u,hu⟩ := prev i hs
      have free : ¬p ∣ u := by
        rintro ⟨v,hv⟩
        apply hn
        exact ⟨v, by rw [hu,hv,pow_succ,mul_assoc]⟩
      have du : u ∣ p^a * q^b :=
        dvd_trans (show u ∣ A from ⟨p^t * B.h i, (B.area i hs).symm.trans (by rw [hu]; ac_rfl)⟩) fac
      have dq := ((hp.coprime_iff_not_dvd.mpr free).pow_left a).symm.dvd_of_dvd_mul_left du
      obtain ⟨r,_,rfl⟩ := (Nat.dvd_prime_pow hq).mp dq
      exact ⟨r,hu⟩
    intro z hz
    by_contra bad
    obtain ⟨i,hi,mx⟩ := E.exists_max_image B.w ⟨z,mem_filter.mpr ⟨hz,bad⟩⟩
    obtain ⟨hs,hn⟩ := mem_filter.mp hi
    obtain ⟨r,hr⟩ := shape i hi
    have pos : 0 < B.h i := Nat.pos_of_ne_zero fun he => by
      have e := B.area i hs
      rw [he,mul_zero] at e
      omega
    apply hn
    apply B.noIsolated (m := q * B.h i) ht i hs
    · intro dvd
      have gt : 1 * B.h i < q * B.h i := Nat.mul_lt_mul_of_pos_right hq.one_lt pos
      rw [one_mul] at gt
      exact (Nat.not_le_of_lt gt) (Nat.le_of_dvd pos dvd)
    intro j hj ne ex
    have jE : j ∈ E := mem_filter.mpr ⟨hj,ex⟩
    obtain ⟨s,hs'⟩ := shape j jE
    have lt : s < r := by
      by_contra! le
      have rev : B.w i ≤ B.w j := by
        rw [hr,hs']
        exact Nat.mul_le_mul_left _ (Nat.pow_le_pow_right hq.pos le)
      exact ne (inj hj hs (le_antisymm (mx j jE) rev))
    have d : B.w j * q ∣ B.w i := by
      rw [hr,hs',mul_assoc,←pow_succ]
      exact Nat.mul_dvd_mul_left _ (Nat.pow_dvd_pow q lt)
    apply Nat.dvd_of_mul_dvd_mul_left (k := B.w j) (by rw [hs']; exact Nat.mul_pos (pow_pos hp.pos _) (pow_pos hq.pos _))
    rw [←mul_assoc,(B.area j hj).trans (B.area i hs).symm]
    exact Nat.mul_dvd_mul d (dvd_refl _)

private theorem half (hp : p.Prime) (hn : 0 < n) (h : p^a ∣ n*n) :
    p^((a+1)/2) ∣ n := by
  rw [hp.pow_dvd_iff_le_factorization hn.ne']
  rw [hp.pow_dvd_iff_le_factorization (Nat.mul_pos hn hn).ne',
    Nat.factorization_mul hn.ne' hn.ne', Finsupp.add_apply] at h
  omega

/-- Even the common area needs at least three distinct prime divisors. -/
theorem Square.areaThree (B : Square n A) (ha : 0 < A)
    (hp : p.Prime) (hq : q.Prime) (ne : p ≠ q) (fac : A ∣ p^a * q^b) : False := by
  obtain ⟨u,v,du,dv,prod⟩ := Nat.dvd_mul.mp fac
  obtain ⟨r,_,rfl⟩ := (Nat.dvd_prime_pow hp).mp du
  obtain ⟨s,_,rfl⟩ := (Nat.dvd_prime_pow hq).mp dv
  have hn : 0 < n := by
    have z := Nat.mul_pos (show 0 < B.s.card by have := B.many; omega) ha
    rw [B.budget] at z
    by_contra! h
    simp [show n = 0 by omega] at z
  have dn : p^r * q^s ∣ n*n := ⟨B.s.card, by rw [prod,mul_comm A,B.budget]⟩
  have dp := half hp hn ((Nat.dvd_mul_right _ _).trans dn)
  have dq := half hq hn ((Nat.dvd_mul_left _ _).trans dn)
  let c := p^((r+1)/2) * q^((s+1)/2)
  have common (R : Rows n A) (inj : Set.InjOn R.w ↑R.s) (i : ℕ) (hi : i ∈ R.s) :
      c ∣ R.w i :=
    (((Nat.coprime_primes hp hq).mpr ne).pow_left _ |>.pow_right _).mul_dvd_of_dvd_of_dvd
      (R.chain ha inj hp hq fac _ dp i hi)
      (R.chain ha inj hq hp (by rw [mul_comm]; exact fac : A ∣ q^b * p^a) _ dq i hi)
  have le : A ≤ c*c := by
    unfold c
    rw [←prod,mul_mul_mul_comm (p^_) (q^_) (p^_) (q^_),←pow_add,←pow_add]
    exact Nat.mul_le_mul (Nat.pow_le_pow_right hp.pos (by omega)) (Nat.pow_le_pow_right hq.pos (by omega))
  have eq (i : ℕ) (hi : i ∈ B.s) : B.w i = c := by
    have pos : 0 < B.w i ∧ 0 < B.h i := by
      have e := B.area i hi
      exact ⟨Nat.pos_of_ne_zero fun h => by rw [h,zero_mul] at e; omega,
             Nat.pos_of_ne_zero fun h => by rw [h,mul_zero] at e; omega⟩
    have w := Nat.le_of_dvd pos.1 (common B.toRows B.distinctW i hi)
    have h := Nat.le_of_dvd pos.2 (common B.transposed B.distinctH i hi)
    apply le_antisymm _ w
    apply Nat.le_of_mul_le_mul_right _ (show 0 < c from Nat.mul_pos (pow_pos hp.pos _) (pow_pos hq.pos _))
    exact (Nat.mul_le_mul_left (B.w i) h).trans ((B.area i hi).le.trans le)
  have few : B.s.card ≤ 1 := card_le_one.mpr fun i hi j hj =>
    B.distinctW hi hj ((eq i hi).trans (eq j hj).symm)
  have := B.many
  omega

theorem Square.sideThree (B : Square n A) (ha : 0 < A)
    (hp : p.Prime) (hq : q.Prime) (ne : p ≠ q) (fac : n ∣ p^a * q^b) : False := by
  have d := Nat.mul_dvd_mul fac fac
  rw [mul_mul_mul_comm,←pow_add,←pow_add,←B.budget] at d
  exact B.areaThree ha hp hq ne ((Nat.dvd_mul_left _ _).trans d)

#print axioms Square.areaThree
#print axioms Square.sideThree
end Perfect
