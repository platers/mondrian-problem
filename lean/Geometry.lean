import Base
namespace Spread
open Finset

def Box.inside (a c : Box) : Prop :=
  0 < a.w ∧ 0 < a.h ∧ c.x ≤ a.x ∧ c.y ≤ a.y ∧ a.r ≤ c.r ∧ a.t ≤ c.t
def Box.apart (a b : Box) : Prop :=
  a.r ≤ b.x ∨ b.r ≤ a.x ∨ a.t ≤ b.y ∨ b.t ≤ a.y

instance (a c : Box) : Decidable (a.inside c) := by unfold Box.inside; infer_instance
instance (a b : Box) : Decidable (a.apart b) := by unfold Box.apart; infer_instance

structure Region (c : Box) (l : List Box) : Prop where
  fit : ∀ a ∈ l, a.inside c
  sep : l.Pairwise Box.apart
  sum : (l.map Box.area).sum = c.area

def Box.shift (dx dy : ℕ) (a : Box) : Box := ⟨dx+a.x,dy+a.y,a.w,a.h⟩
def Box.scale (u v : ℕ) (a : Box) : Box := ⟨a.x*u,a.y*v,a.w*u,a.h*v⟩

variable {a b c d e : Box} {l m : List Box} {W H u v : ℕ}

theorem inside_trans (ha : a.inside c) (hc : c.inside e) : a.inside e := by
  unfold Box.inside at *
  omega

theorem apart_small (h : c.apart d) (ha : a.inside c) (hb : b.inside d) : a.apart b := by
  unfold Box.apart at *
  unfold Box.inside at *
  omega

theorem Region.apart (p : Region c l) (q : Region d m) (h : c.apart d) :
    ∀ a ∈ l, ∀ b ∈ m, a.apart b :=
  fun a ha b hb => apart_small h (p.fit a ha) (q.fit b hb)

theorem Region.append (p : Region c l) (q : Region d m) (hc : c.inside e) (hd : d.inside e)
    (h : c.apart d) (sum : c.area + d.area = e.area) : Region e (l++m) := by
  constructor
  · intro a ha
    rcases List.mem_append.mp ha with t|t
    · exact inside_trans (p.fit _ t) hc
    · exact inside_trans (q.fit _ t) hd
  · exact List.pairwise_append.mpr ⟨p.sep,q.sep,p.apart q h⟩
  · rw [List.map_append,List.sum_append,p.sum,q.sum,sum]

theorem Region.single (w : 0 < c.w) (h : 0 < c.h) : Region c [c] := by
  constructor <;> simp [Box.inside,w,h]

theorem Region.shift (p : Region c l) (dx dy : ℕ) :
    Region (c.shift dx dy) (l.map (Box.shift dx dy)) := by
  constructor
  · intro a ha
    obtain ⟨x,hx,rfl⟩ := List.mem_map.mp ha
    have k := p.fit _ hx
    simp only [Box.inside,Box.r,Box.t,Box.shift] at *
    omega
  · apply List.pairwise_map.mpr
    apply p.sep.imp
    intro x y h
    simp only [Box.apart,Box.r,Box.t,Box.shift] at *
    omega
  · rw [List.map_map]
    exact p.sum

theorem Region.flip (p : Region c l) :
    Region c.flip (l.map Box.flip) := by
  constructor
  · intro a ha
    obtain ⟨x,hx,rfl⟩ := List.mem_map.mp ha
    have k := p.fit _ hx
    simp only [Box.inside,Box.r,Box.t,Box.flip] at *
    omega
  · apply List.pairwise_map.mpr
    apply p.sep.imp
    intro x y h
    simp only [Box.apart,Box.r,Box.t,Box.flip] at *
    omega
  · have e : Box.area ∘ Box.flip = Box.area := by
      funext b
      exact Nat.mul_comm _ _
    rw [List.map_map,e,p.sum]
    exact Nat.mul_comm _ _

theorem area_scale (a : Box) (u v : ℕ) : (a.scale u v).area = a.area*u*v := by
  simp only [Box.area,Box.scale]; ring

theorem sum_scale (l : List Box) (u v : ℕ) :
    ((l.map (Box.scale u v)).map Box.area).sum = (l.map Box.area).sum*u*v := by
  induction l with
  | nil => simp
  | cons a l ih => simp only [List.map_cons,List.sum_cons,area_scale,ih,Nat.add_mul]

theorem Region.scale (p : Region c l) (hu : 0<u) (hv : 0<v) :
    Region (c.scale u v) (l.map (Box.scale u v)) := by
  constructor
  · intro a ha
    obtain ⟨x,hx,rfl⟩ := List.mem_map.mp ha
    obtain ⟨k,j,h,g,t,s⟩ := p.fit _ hx
    simp only [Box.inside,Box.r,Box.t,Box.scale,←Nat.add_mul]
    exact ⟨Nat.mul_pos k hu,Nat.mul_pos j hv,Nat.mul_le_mul_right _ h,
      Nat.mul_le_mul_right _ g,Nat.mul_le_mul_right _ t,Nat.mul_le_mul_right _ s⟩
  · apply List.pairwise_map.mpr
    apply p.sep.imp
    intro x y h
    simp only [Box.apart,Box.r,Box.t,Box.scale,←Nat.add_mul] at *
    exact h.imp (Nat.mul_le_mul_right u) (Or.imp (Nat.mul_le_mul_right u)
      (Or.imp (Nat.mul_le_mul_right v) (Nat.mul_le_mul_right v)))
  · rw [sum_scale,p.sum,area_scale]

theorem Region.nodup (p : Region c l) : l.Nodup := by
  apply List.nodup_iff_pairwise_ne.mpr
  apply p.sep.imp_of_mem
  intro a b ha hb h eq
  subst b
  have k := p.fit _ ha
  simp only [Box.apart,Box.inside,Box.r,Box.t] at *
  omega

theorem Region.tiling (p : Region ⟨0,0,W,H⟩ l) : Tiling W H l.toFinset := by
  have fit : ∀ a ∈ l.toFinset, a.fits W H := by
    intro a ha
    obtain ⟨w,h,_,_,x,y⟩ := p.fit a (List.mem_toFinset.mp ha)
    exact ⟨w,h,by simpa [Box.r] using x,by simpa [Box.t] using y⟩
  have dis : (l.toFinset : Set Box).PairwiseDisjoint Box.cells := by
    intro a ha b hb ne
    have sym : Symmetric Box.apart := by
      intro i j; unfold Box.apart; omega
    have h := p.sep.forall sym (List.mem_toFinset.mp ha) (List.mem_toFinset.mp hb) ne
    apply disjoint_left.mpr
    rintro ⟨i,j⟩ f g
    simp only [mem_cells,Box.apart,Box.has] at *
    omega
  have v : l.toFinset.biUnion Box.cells = range W ×ˢ range H := by
    apply eq_of_subset_of_card_le
    · rintro ⟨i,j⟩ h
      simp only [mem_biUnion,mem_cells,mem_product,mem_range] at *
      obtain ⟨a,ha,_,x,_,y⟩ := h
      exact ⟨lt_of_lt_of_le x (fit a ha).2.2.1,lt_of_lt_of_le y (fit a ha).2.2.2⟩
    · rw [card_biUnion dis,card_product,card_range,card_range]
      have s := (List.sum_toFinset Box.area p.nodup).trans p.sum
      simpa [Box.cells,Box.r,Box.t,Box.area] using s.ge
  refine ⟨fit,?_,?_⟩
  · intro i j hi hj
    have h : (i,j) ∈ l.toFinset.biUnion Box.cells := by rw [v]; simp [hi,hj]
    simpa only [mem_biUnion,mem_cells] using h
  · intro a ha b hb i j f g
    by_contra ne
    exact disjoint_left.mp (dis ha hb ne) ((mem_cells i j).mpr f) ((mem_cells i j).mpr g)
end Spread
