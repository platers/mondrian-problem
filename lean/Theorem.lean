import Arms
import Decode
import Spiral
import Odd

namespace Spread
open Finset

/-- A legal 5525-piece witness, with only the central square one unit larger. -/
def Witness (n : ℕ) := ∃ s, Legal n s ∧ s.card = 5525 ∧
  ∃ z ∈ s, z.w = z.h ∧ z.x = z.y ∧ z.x + z.r = n ∧
    ∃ A, z.area = A+1 ∧ ∀ a ∈ s, a ≠ z → a.area = A

theorem Witness.exact_one {n : ℕ} (odd : n%2 = 1) (w : Witness n) : ExactOne n := by
  obtain ⟨s,h,_,z,hz,_,_,_,A,t,e⟩ := w
  refine ⟨⟨s,h,A,?_,?_,z,hz,t⟩,odd_impossible odd⟩
  · intro a ha
    by_cases eq : a = z
    · exact .inr (eq ▸ t)
    · exact .inl (e a ha eq)
  · obtain ⟨a,ha,b,hb,ne⟩ := one_lt_card.mp h.many
    by_cases eq : a = z
    · exact ⟨b,hb,e b hb (by rw [←eq]; exact ne.symm)⟩
    · exact ⟨a,ha,e a ha eq⟩

theorem certify {n A u : ℕ} {m : List Box} {z : Box}
    (g : Region ⟨0,0,n,n⟩ (z::m)) (s : Level m A) (t : z.area=A+1)
    (d : (m.map (decode u)).Nodup) (l : m.length = 5524)
    (f : z.w=z.h) (j : z.x=z.y) (k : z.x+z.r=n) : Witness n := by
  have sz : (z::m).toFinset.card = 5525 := by rw [List.toFinset_card_of_nodup g.nodup,List.length_cons,l]
  refine ⟨_,⟨g.tiling,by omega,parts_diff s t d⟩,sz,z,by simp,f,j,k,A,t,?_⟩
  intro a ha ne
  exact s a ((List.mem_cons.mp (List.mem_toFinset.mp ha)).resolve_left ne)

set_option maxHeartbeats 2000000
theorem build {L u v X : ℕ} (p : Params L u v X) : Witness (B*u+C*v) := by
  obtain ⟨a,b,c,d,ha,hb,hc,hd,nd⟩ := make_arms
  have up := lt_trans (by decide : 0<C) p.upl
  have vp := p.vp
  let U := B*u
  let V := C*v
  have h : 0<V := Nat.mul_pos (by decide : 0<C) vp
  have s0 : Region ⟨0,0,U,V⟩ (a.map (Box.scale u v)) := by
    simpa [Box.scale,U,V] using ha.region.scale up vp
  have s1 : Region ⟨U,0,V,U⟩ (((b.map (Box.scale u v)).map Box.flip).map (Box.shift U 0)) := by
    simpa [Box.scale,Box.flip,Box.shift,U,V] using ((hb.region.scale up vp).flip.shift U 0)
  have s2 : Region ⟨V,U,U,V⟩ ((c.map (Box.scale u v)).map (Box.shift V U)) := by
    simpa [Box.scale,Box.shift,U,V] using ((hc.region.scale up vp).shift V U)
  have s3 : Region ⟨0,V,V,U⟩ (((d.map (Box.scale u v)).map Box.flip).map (Box.shift 0 V)) := by
    simpa [Box.scale,Box.flip,Box.shift,U,V] using ((hd.region.scale up vp).flip.shift 0 V)
  have g := spiral p.edge h p.xp s0 s1 s2 s3
  refine certify (u:=u) g ((ha.level.scale u v).append
    (((hb.level.scale u v).flip.shift U 0).append
      (((hc.level.scale u v).shift V U).append ((hd.level.scale u v).flip.shift 0 V))))
    p.center ?_ ?_ rfl rfl ?_
  · simp only [List.map_append,read_shift,read_flip,ha.read p,hb.read p,hc.read p,hd.read p] at *
    exact nd
  · simp only [List.length_append,List.length_map,ha.count,hb.count,hc.count,hd.count]
    decide
  · change C*v+(C*v+X) = B*u+C*v
    rw [p.edge, Nat.add_comm (C*v) (C*v+X)]

/-- Arbitrarily large odd boards have optimal area spread exactly one. -/
theorem infinitely_many (L : ℕ) : ∃ n > L, n%2 = 1 ∧ ExactOne n ∧ Witness n := by
  obtain ⟨u,v,X,p⟩ := make_params L
  have w := build p
  exact ⟨_,p.large,p.odd,w.exact_one p.odd,w⟩

#print axioms infinitely_many
end Spread
