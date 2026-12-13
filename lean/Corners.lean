import Base

/-! A wall can be counted without defining the topology of a planar map.
A start at (x,y) means that tiles on both sides start there. Each such
start uses two vertical sides. If all heights are odd and distinct, two
further sides start strictly before the next double start on the line. -/
open Finset
namespace Spread

def starts (s : Finset Box) :=
  (s.image (fun a => (a.x,a.y))) ∩ (s.image (fun a => (a.r,a.y)))

variable {n A x y : ℕ} {s : Finset Box} {a b : Box}

theorem mem_starts : (x,y) ∈ starts s ↔
    (∃ a ∈ s, a.r = x ∧ a.y = y) ∧ ∃ b ∈ s, b.x = x ∧ b.y = y := by
  simp only [starts,mem_inter,mem_image,Prod.mk.injEq]
  exact and_comm

structure Front (s : Finset Box) (x y : ℕ) (a b : Box) : Prop where
  la : a ∈ s
  rb : b ∈ s
  left : a.r = x
  right : b.x = x
  lbot : a.y ≤ y
  rbot : b.y ≤ y
  ltop : y < a.t
  rtop : y < b.t

theorem Front.next (F : Front s x y a b) (B : Tiling n n s) (ne : a.t ≠ b.t) :
    ∃ c d, Front s x (min a.t b.t) c d ∧
      (c.y = min a.t b.t ∨ d.y = min a.t b.t) ∧
      (c.h % 2 = 1 → d.h % 2 = 1 → a.t % 2 = b.t % 2 → c.t ≠ d.t) := by
  obtain ⟨ha,hb,la,rb,ba,bb,ta,tb⟩ := F
  obtain ⟨aw,ah,ar,atop⟩ := B.fit a ha
  obtain ⟨bw,bh,br,btop⟩ := B.fit b hb
  unfold Box.r at la br
  rcases lt_or_gt_of_ne ne with lt | gt
  · rw [min_eq_left lt.le]
    obtain ⟨c,hc,ch⟩ := B.cover (x-1) a.t (by omega) (by omega)
    have cy : c.y = a.t := by
      by_contra h
      obtain ⟨c1,c2,c3,c4⟩ := ch
      have z := B.unique a ha c hc (x-1) (a.t-1)
        ⟨by omega, by unfold Box.r; omega, by omega, by omega⟩
        ⟨by omega, c2, by omega, by omega⟩
      subst c
      omega
    have cr : c.r = x := by
      by_contra h
      obtain ⟨c1,c2,c3,c4⟩ := ch
      have z := B.unique b hb c hc x a.t
        ⟨by omega, by unfold Box.r; omega, by omega, lt⟩
        ⟨by omega, by omega, c3, c4⟩
      subst c
      omega
    refine ⟨c,b,⟨hc,hb,cr,rb,cy.le,by omega,ch.2.2.2,lt⟩,.inl cy,?_⟩
    intro h1 _ h2
    unfold Box.t at *
    omega
  · rw [min_eq_right gt.le]
    obtain ⟨d,hd,dh⟩ := B.cover x b.t (by omega) (by omega)
    have dy : d.y = b.t := by
      by_contra h
      obtain ⟨d1,d2,d3,d4⟩ := dh
      have z := B.unique b hb d hd x (b.t-1)
        ⟨by omega, by unfold Box.r; omega, by omega, by omega⟩
        ⟨d1,d2,by omega,by omega⟩
      subst d
      omega
    have dx : d.x = x := by
      by_contra h
      obtain ⟨d1,d2,d3,d4⟩ := dh
      have z := B.unique a ha d hd (x-1) b.t
        ⟨by omega, by unfold Box.r; omega, by omega, gt⟩
        ⟨by omega, by omega, d3, d4⟩
      subst d
      omega
    refine ⟨a,d,⟨ha,hd,la,dx,by omega,dy.le,gt,dh.2.2.2⟩,.inr dy,?_⟩
    intro _ h1 h2
    unfold Box.t at *
    omega

theorem Front.noStart (F : Front s x y a b) (B : Tiling n n s)
    (ne : a.t ≠ b.t) (z : ℕ) (lo : y < z) (hz : (x,z) ∈ starts s) :
    min a.t b.t < z := by
  obtain ⟨⟨c,hc,cr,cy⟩,⟨d,hd,dx,dy⟩⟩ := mem_starts.mp hz
  obtain ⟨ha,hb,la,rb,ba,bb,ta,tb⟩ := F
  have aw := (B.fit a ha).1
  have bw := (B.fit b hb).1
  have cw := (B.fit c hc).1
  have ch := (B.fit c hc).2.1
  have dw := (B.fit d hd).1
  have dh := (B.fit d hd).2.1
  have za : a.t ≤ z := by
    by_contra hh
    unfold Box.r at cr la
    have eq := B.unique a ha c hc (x-1) z
      ⟨by omega, by unfold Box.r; omega, by omega, by omega⟩
      ⟨by omega, by unfold Box.r; omega, cy.le, by unfold Box.t; omega⟩
    subst c
    omega
  have zb : b.t ≤ z := by
    by_contra hh
    have eq := B.unique b hb d hd x z
      ⟨rb.le, by unfold Box.r; omega, by omega, by omega⟩
      ⟨dx.le, by unfold Box.r; omega, dy.le, by unfold Box.t; omega⟩
    subst d
    omega
  omega

abbrev Side := Box × Bool
def sides (s : Finset Box) : Finset Side := s ×ˢ ({false,true} : Finset Bool)
def line (p : Side) : ℕ := if p.2 then p.1.x else p.1.r
def inner (n : ℕ) (s : Finset Box) :=
  (sides s).filter fun p => 0 < line p ∧ line p < n
noncomputable def slots (n : ℕ) (s : Finset Box) (v : ℕ × ℕ) := by
  classical
  exact (inner n s).filter fun p => line p = v.1 ∧ v.2 ≤ p.1.y ∧
    ∀ z, v.2 < z → (v.1,z) ∈ starts s → p.1.y < z

theorem slot_mem {p : Side} (m : p.1 ∈ s) (l : line p = x)
    (xpos : 0 < x) (xlt : x < n) (ylo : y ≤ p.1.y)
    (h : ∀ z, y < z → (x,z) ∈ starts s → p.1.y < z) :
    p ∈ slots n s (x,y) := by
  classical
  have tag : p.2 ∈ ({false,true} : Finset Bool) := by cases p.2 <;> simp
  exact mem_filter.mpr ⟨mem_filter.mpr ⟨mem_product.mpr ⟨m,tag⟩,l.symm ▸ xpos,l.symm ▸ xlt⟩,l,ylo,h⟩

theorem Front.side (F : Front s x y a b) (e : a.y = y ∨ b.y = y) :
    ∃ p : Side, p.1 ∈ s ∧ line p = x ∧ p.1.y = y := by
  rcases e with e | e
  · exact ⟨(a,false),F.la,F.left,e⟩
  · exact ⟨(b,true),F.rb,F.right,e⟩

theorem four (B : Tiling n n s) (odd : ∀ a ∈ s, a.h % 2 = 1)
    (inj : ∀ a ∈ s, ∀ b ∈ s, a.h = b.h → a = b)
    (h : (x,y) ∈ starts s) : 4 ≤ (slots n s (x,y)).card := by
  classical
  obtain ⟨⟨a,ha,ar,ay⟩,⟨b,hb,bx,byy⟩⟩ := mem_starts.mp h
  obtain ⟨aw,ah,_,_⟩ := B.fit a ha
  obtain ⟨bw,bh,br,_⟩ := B.fit b hb
  have xp : 0 < x := by unfold Box.r at ar; omega
  have xn : x < n := by unfold Box.r at br; omega
  have F : Front s x y a b :=
    ⟨ha,hb,ar,bx,ay.le,byy.le,by unfold Box.t; omega,by unfold Box.t; omega⟩
  have ne : a.t ≠ b.t := by
    intro eq
    unfold Box.t at eq
    have q := inj a ha b hb (by omega)
    subst b
    unfold Box.r at ar
    omega
  let t := min a.t b.t
  have ty : y < t := lt_min F.ltop F.rtop
  obtain ⟨c,d,G,sg,step⟩ := F.next B ne
  have ne' := step (odd c G.la) (odd d G.rb) (by
    have o := odd a ha
    have u := odd b hb
    unfold Box.t
    omega)
  let u := min c.t d.t
  have ut : t < u := lt_min G.ltop G.rtop
  obtain ⟨e,f,H,sh,_⟩ := G.next B ne'
  obtain ⟨p,hp,pl,py⟩ := G.side sg
  obtain ⟨q,hq,ql,qy⟩ := H.side sh
  change p.1.y = t at py
  change q.1.y = u at qy
  have A : (a,false) ∈ slots n s (x,y) := slot_mem ha ar xp xn ay.ge fun _ lt _ => ay.symm ▸ lt
  have D : (b,true) ∈ slots n s (x,y) := slot_mem hb bx xp xn byy.ge fun _ lt _ => byy.symm ▸ lt
  have P := slot_mem (p := p) hp pl xp xn (y := y) (by omega) (by
    intro z lo m
    rw [py]
    exact F.noStart B ne z lo m)
  have Q := slot_mem (p := q) hq ql xp xn (y := y) (by omega) (by
    intro z lo m
    rw [qy]
    exact G.noStart B ne' z (F.noStart B ne z lo m) m)
  have sub : ({(a,false),(b,true),p,q} : Finset Side) ⊆ slots n s (x,y) := by
    simp [insert_subset_iff,A,D,P,Q]
  have e1 : p.1 ≠ a := by intro k; rw [k] at py; omega
  have e2 : p.1 ≠ b := by intro k; rw [k] at py; omega
  have e3 : q.1 ≠ a := by intro k; rw [k] at qy; omega
  have e4 : q.1 ≠ b := by intro k; rw [k] at qy; omega
  have e5 : p ≠ q := by intro k; rw [k] at py; omega
  have b1 : (b,true) ≠ p := fun e => e2 (congrArg Prod.fst e.symm)
  have b2 : (b,true) ≠ q := fun e => e4 (congrArg Prod.fst e.symm)
  have a1 : (a,false) ≠ p := fun e => e1 (congrArg Prod.fst e.symm)
  have a2 : (a,false) ≠ q := fun e => e3 (congrArg Prod.fst e.symm)
  have z := card_le_card sub
  rw [card_insert_of_notMem (by simp [a1,a2]),card_insert_of_notMem (by simp [b1,b2]),
      card_insert_of_notMem (by simp [e5]),card_singleton] at z
  exact z

theorem vertical_count (B : Tiling n n s) (odd : ∀ a ∈ s, a.h % 2 = 1)
    (inj : ∀ a ∈ s, ∀ b ∈ s, a.h = b.h → a = b) :
    4*(starts s).card ≤ (inner n s).card := by
  classical
  have dis : (starts s : Set (ℕ × ℕ)).PairwiseDisjoint (slots n s) := by
    rintro ⟨x,y⟩ ha ⟨x',y'⟩ hb ne
    change (x,y) ∈ starts s at ha
    change (x',y') ∈ starts s at hb
    apply disjoint_left.mpr
    intro p a b
    unfold slots at a b
    obtain ⟨_,e,w,u⟩ := mem_filter.mp a
    obtain ⟨_,f,v,t⟩ := mem_filter.mp b
    simp only at e w u f v t
    have eq : x' = x := f.symm.trans e
    clear f
    subst x'
    rcases lt_trichotomy y y' with lt | eq | gt
    · exact (u y' lt hb).not_ge v
    · exact ne (by rw [eq])
    · exact (t y gt ha).not_ge w
  have sub : (starts s).biUnion (slots n s) ⊆ inner n s := by
    intro p hp
    obtain ⟨v,_,m⟩ := mem_biUnion.mp hp
    exact (mem_filter.mp m).1
  have cnt : ∑ _ ∈ starts s, 4 ≤ ∑ v ∈ starts s, (slots n s v).card := by
    apply sum_le_sum
    rintro ⟨x,y⟩ h
    exact four B odd inj h
  rw [sum_const,nsmul_eq_mul,Nat.mul_comm,←card_biUnion dis] at cnt
  exact cnt.trans (card_le_card sub)
end Spread
