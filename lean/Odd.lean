import Corners

open Finset
namespace Spread
variable {n A : ℕ} {s : Finset Box} {a b : Box}

theorem Tiling.atStart (B : Tiling n n s) (ha : a ∈ s) : a.has a.x a.y := by
  obtain ⟨w,h,_,_⟩ := B.fit a ha
  exact ⟨le_rfl, by unfold Box.r; omega,le_rfl,by unfold Box.t; omega⟩

theorem Tiling.fromLeft (B : Tiling n n s) (ha : a ∈ s) (hx : 0 < a.x) :
    ∃ b ∈ s, b.r = a.x ∧ b.y ≤ a.y ∧ a.y < b.t := by
  have x := B.atStart ha
  have u := x.2.1
  have v := x.2.2.2
  have p := B.fit a ha
  obtain ⟨b,hb,l,r,y,t⟩ := B.cover (a.x-1) a.y
    (by have := p.2.2.1; omega) (by have := p.2.2.2; omega)
  refine ⟨b,hb,?_,y,t⟩
  by_contra e
  have q := B.unique a ha b hb a.x a.y x ⟨by omega, by omega,y,t⟩
  subst b
  omega

theorem Tiling.meeting (B : Tiling n n s) (ha : a ∈ s) (ne : a.x ≠ 0 ∨ a.y ≠ 0) :
    (a.x,a.y) ∈ starts s ∨ (a.y,a.x) ∈ starts (flip s) := by
  have ll : a.flip ∈ flip s := mem_image_of_mem _ ha
  by_contra! neg
  obtain ⟨nl,nb⟩ := neg
  have xp : 0 < a.x := by
    by_contra ex
    obtain ⟨c,hc,u,v,_⟩ := B.transpose.fromLeft ll
      (show 0 < a.y by omega)
    exact nb (mem_starts.mpr ⟨⟨c,hc,u,show c.y = a.x from le_antisymm v (by omega)⟩,
      a.flip,ll,rfl,rfl⟩)
  obtain ⟨b,hb,u,v,w⟩ := B.fromLeft ha xp
  have low : b.y < a.y := lt_of_le_of_ne v fun e =>
    nl (mem_starts.mpr ⟨⟨b,hb,u,e⟩,a,ha,rfl,rfl⟩)
  obtain ⟨c,hc,top,left,rr⟩ := B.transpose.fromLeft ll
    (show 0 < a.y by omega)
  obtain ⟨d,hd,rfl⟩ := mem_image.mp hc
  change d.t = a.y at top
  change d.x ≤ a.x at left
  change a.x < d.r at rr
  have west : d.x < a.x := lt_of_le_of_ne left fun e =>
    nb (mem_starts.mpr ⟨⟨d.flip,mem_image_of_mem _ hd,top,e⟩,a.flip,ll,rfl,rfl⟩)
  have bw := (B.fit b hb).1
  have dh := (B.fit d hd).2.1
  have bw' : b.x < b.r := by unfold Box.r; omega
  have dh' : d.y < d.t := by unfold Box.t; omega
  have eq := B.unique b hb d hd (a.x-1) (a.y-1)
    ⟨by omega,by omega,by omega,by omega⟩ ⟨by omega,by omega,by omega,by omega⟩
  subst d
  omega

theorem Tiling.start_count (B : Tiling n n s) (ha : a ∈ s) (ax : a.x = 0) (ay : a.y = 0) :
    s.card ≤ (starts s).card + (starts (flip s)).card + 1 := by
  let F := fun b : Box => (b.x,b.y)
  let U := starts s ∪ (starts (flip s)).image Prod.swap
  have sub : (s.erase a).image F ⊆ U := by
    intro z hz
    obtain ⟨b,hb,rfl⟩ := mem_image.mp hz
    obtain ⟨ne,m⟩ := mem_erase.mp hb
    have go : b.x ≠ 0 ∨ b.y ≠ 0 := by
      by_contra! eq
      have hm := B.atStart m
      rw [eq.1.trans ax.symm,eq.2.trans ay.symm] at hm
      exact ne (B.unique b m a ha _ _ hm (B.atStart ha))
    rcases B.meeting m go with h|h
    · exact mem_union_left _ h
    · exact mem_union_right _ (mem_image.mpr ⟨(b.y,b.x),h,rfl⟩)
  have inj : Set.InjOn F ↑(s.erase a) := by
    intro b hb c hc h
    have u := (mem_erase.mp hb).2
    have v := (mem_erase.mp hc).2
    obtain ⟨p,q⟩ := Prod.mk.inj h
    have g := B.atStart u
    rw [p,q] at g
    exact B.unique b u c v c.x c.y g (B.atStart v)
  have a1 := card_le_card sub
  rw [card_image_iff.mpr inj] at a1
  have a2 : U.card ≤ (starts s).card + (starts (flip s)).card :=
    (card_union_le _ _).trans (Nat.add_le_add_left card_image_le _)
  have a3 := card_erase_add_one ha
  omega

theorem Tiling.outer (B : Tiling n n s) (ha : a ∈ s) (ax : a.x = 0) (ay : a.y = 0) :
    (inner n s).card + 2 ≤ 2*s.card ∧
      (a.t < n → (inner n s).card + 3 ≤ 2*s.card) := by
  have fit := B.fit a ha
  have hn : 0 < n := by
    obtain ⟨_,p,_,q⟩ := fit
    unfold Box.t at q
    omega
  obtain ⟨b,hb,_,br,_⟩ := B.cover (n-1) 0 (by omega) hn
  have rb : b.r = n := by have := (B.fit b hb).2.2.1; omega
  let out := sides s \ inner n s
  have sub : inner n s ⊆ sides s := filter_subset _ _
  have tot : out.card + (inner n s).card = s.card * 2 := by
    rw [show out = _ from rfl,card_sdiff_add_card_eq_card sub]
    simp [sides,card_product]
  have ma : (a,true) ∈ out := by simp [out,inner,sides,line,ha,ax]
  have mb : (b,false) ∈ out := by simp [out,inner,sides,line,hb,rb]
  constructor
  · have e : 1 < out.card :=
      one_lt_card.mpr ⟨_,ma,_,mb,by simp⟩
    omega
  intro lt
  obtain ⟨c,hc,cx,_,cy,ct⟩ := B.cover 0 a.t hn lt
  have cx0 : c.x = 0 := by omega
  have ne : a ≠ c := by intro e; subst c; omega
  have mc : (c,true) ∈ out := by simp [out,inner,sides,line,hc,cx0]
  have e : 1 < (out.erase (c,true)).card :=
    one_lt_card.mpr ⟨(a,true),mem_erase.mpr ⟨by simp [ne],ma⟩,(b,false),
      mem_erase.mpr ⟨by simp,mb⟩,by simp⟩
  have e' := card_erase_add_one mc
  omega

theorem Legal.noFull (B : Legal n s) (ha : a ∈ s) (ax : a.x = 0) (ay : a.y = 0) :
    a.r < n ∨ a.t < n := by
  by_contra! e
  have all : ∀ b ∈ s, b = a := by
    intro b hb
    have m := B.toTiling.atStart hb
    have fx := (B.fit b hb).2.2.1
    have fy := (B.fit b hb).2.2.2
    have u := m.2.1
    have v := m.2.2.2
    exact B.unique b hb a ha b.x b.y m ⟨by omega,by omega,by omega,by omega⟩
  obtain ⟨b,hb,c,hc,ne⟩ := one_lt_card.mp B.many
  exact ne ((all b hb).trans (all c hc).symm)

theorem Legal.vertical (B : Legal n s) (hn : n % 2 = 1) (U : Uniform s A) :
    4*(starts s).card ≤ (inner n s).card := by
  have total := B.toTiling.total
  rw [sum_congr rfl U, sum_const, nsmul_eq_mul] at total
  have p : A % 2 = 1 := by
    have t := congrArg (· % 2) total
    dsimp only at t
    rw [Nat.mul_mod, Nat.mul_mod n n,hn] at t
    by_contra bad
    rw [show A%2 = 0 by omega,Nat.mul_zero] at t
    contradiction
  apply vertical_count B.toTiling
  · intro a ha
    by_contra e
    have h := U a ha
    unfold Box.area at h
    rw [←h,Nat.mul_mod,show a.h%2=0 by omega,Nat.mul_zero] at p
    contradiction
  intro a ha b hb eq
  have h := (U a ha).trans (U b hb).symm
  unfold Box.area at h
  rw [eq] at h
  exact B.diff a ha b hb (.inl ⟨Nat.mul_right_cancel (B.fit b hb).2.1 h,eq⟩)

/-- A perfect integer tiling of an odd square must repeat a shape. -/
theorem odd_impossible (hn : n % 2 = 1) :
    ¬ ∃ s, Legal n s ∧ ∃ A, Uniform s A := by
  rintro ⟨s,B,A,U⟩
  obtain ⟨a,ha,ax,_,ay,_⟩ := B.cover 0 0 (by omega) (by omega)
  have x : a.x = 0 := by omega
  have y : a.y = 0 := by omega
  have cnt := B.toTiling.start_count ha x y
  have left := B.vertical hn U
  have down := B.transpose.vertical hn U.transpose
  obtain ⟨l,l'⟩ := B.toTiling.outer ha x y
  obtain ⟨d,d'⟩ := B.transpose.toTiling.outer (a := a.flip) (mem_image_of_mem _ ha) y x
  rw [card_flip] at d d'
  rcases B.noFull ha x y with h | h
  · have := d' h
    omega
  · have := l' h
    omega

#print axioms odd_impossible
end Spread
