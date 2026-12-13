import Perfect
open Finset

namespace Perfect.Rows
variable {n A d m i j : ℕ}

private theorem pairWeight (B : Rows n A) (hd : d ∣ n)
    (hi : i ∈ B.s) (hj : j ∈ B.s) (hne : i ≠ j)
    (f : ℕ → ℤ)
    (flat : ∀ t ∈ B.s, t ≠ i → t ≠ j → ¬d ∣ B.w t →
      f (B.y t + B.h t) = f (B.y t)) :
    (d : ℤ) ∣ (B.w i : ℤ) * (f (B.y i + B.h i) - f (B.y i)) +
      (B.w j : ℤ) * (f (B.y j + B.h j) - f (B.y j)) := by
  let v := fun t => (B.w t : ℤ) * (f (B.y t + B.h t) - f (B.y t))
  have total : (d : ℤ) ∣ ∑ t ∈ B.s, v t := by
    unfold v
    rw [B.potential]
    exact dvd_mul_of_dvd_left (Int.natCast_dvd_natCast.mpr hd) _
  have rest : (d : ℤ) ∣ ∑ t ∈ (B.s.erase i).erase j, v t := by
    apply dvd_sum
    intro t ht
    obtain ⟨tj,u⟩ := mem_erase.mp ht
    obtain ⟨ti,h⟩ := mem_erase.mp u
    by_cases hw : d ∣ B.w t
    · exact dvd_mul_of_dvd_left (Int.natCast_dvd_natCast.mpr hw) _
    · simp [v, flat t h ti tj hw]
  have hji := mem_erase.mpr ⟨hne.symm,hj⟩
  rw [← B.s.add_sum_erase v hi, ← (B.s.erase i).add_sum_erase v hji, ← add_assoc] at total
  exact (dvd_add_left rest).mp total

/-- Project onto residues modulo m. If exactly two edges have nonzero
length after projection and nonzero weight modulo d, they either agree
in direction with opposite weights, or reverse with equal weights. -/
theorem paired (B : Rows n A) (hd : d ∣ n)
    (hi : i ∈ B.s) (hj : j ∈ B.s) (hne : i ≠ j)
    (wi : ¬d ∣ B.w i) (li : ¬m ∣ B.h i)
    (others : ∀ t ∈ B.s, t ≠ i → t ≠ j → ¬d ∣ B.w t → m ∣ B.h t) :
    (B.h i ≡ B.h j [MOD m] ∧ d ∣ B.w i + B.w j) ∨
    (m ∣ B.h i + B.h j ∧ (d : ℤ) ∣ (B.w i : ℤ) - B.w j) := by
  let a := B.y i % m
  let b := (B.y i + B.h i) % m
  let c := B.y j % m
  let e := (B.y j + B.h j) % m
  have ne : a ≠ b := by
    intro h
    have h' : B.y i + B.h i ≡ B.y i + 0 [MOD m] := h.symm
    exact li (Nat.modEq_zero_iff_dvd.mp ((Nat.ModEq.refl (B.y i)).add_left_cancel h'))
  have law (g : ℕ → ℤ) : (d : ℤ) ∣
      (B.w i : ℤ) * (g b - g a) + (B.w j : ℤ) * (g e - g c) := by
    apply B.pairWeight hd hi hj hne (fun x => g (x % m))
    intro t ht ti tj hw
    exact congrArg g ((Nat.ModEq.refl (B.y t) (n := m)).add
      (Nat.modEq_zero_iff_dvd.mpr (others t ht ti tj hw)))
  have ha : c = a ∨ e = a := by
    by_contra! H
    have h := law (fun x => if x = a then 1 else 0)
    apply wi
    apply Int.natCast_dvd_natCast.mp
    simpa [ne.symm,H.1,H.2] using h
  have hb : c = b ∨ e = b := by
    by_contra! H
    have h := law (fun x => if x = b then 1 else 0)
    apply wi
    apply Int.natCast_dvd_natCast.mp
    simpa [ne,H.1,H.2] using h
  have h := law (fun x => if x = b then 1 else 0)
  rcases ha with ca|ea <;> rcases hb with cb|eb
  · exact (ne (ca.symm.trans cb)).elim
  · left
    refine ⟨Nat.ModEq.add_left_cancel (show B.y i ≡ B.y j [MOD m] from ca.symm) eb.symm, ?_⟩
    apply Int.natCast_dvd_natCast.mp
    simpa [ne,ca,eb] using h
  · right
    have ht : B.y i + B.h i ≡ B.y j [MOD m] := cb.symm
    have hu : B.y i + (B.h i + B.h j) ≡ B.y i + 0 [MOD m] := by
      rw [← add_assoc]
      exact (ht.add_right (B.h j)).trans (show B.y j + B.h j ≡ B.y i [MOD m] from ea)
    refine ⟨Nat.modEq_zero_iff_dvd.mp ((Nat.ModEq.refl _).add_left_cancel hu), ?_⟩
    simpa [ne,cb,ea,sub_eq_add_neg] using h
  · exact (ne (ea.symm.trans eb)).elim

#print axioms paired
end Perfect.Rows
