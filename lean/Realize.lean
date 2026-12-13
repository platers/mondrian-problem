import Blueprint
import Geometry
namespace Spread

def Level (l : List Box) (A : ℕ) := ∀ b ∈ l, b.area = A
def Realizes (p : Patch) : Prop := p.ok = true →
  0 < p.w ∧ 0 < p.h ∧ ∃ l, Region ⟨0,0,p.w,p.h⟩ l ∧ Level l tileA ∧ l.map Box.w = p.ws

variable {l m : List Box} {A : ℕ} {p q' : Patch}

theorem Level.append (h : Level l A) (k : Level m A) : Level (l++m) A := by
  intro a ha
  exact (List.mem_append.mp ha).elim (h a) (k a)
theorem Level.shift (h : Level l A) (i j : ℕ) : Level (l.map (Box.shift i j)) A := by
  intro a ha
  obtain ⟨x,hx,rfl⟩ := List.mem_map.mp ha
  exact h x hx
theorem Level.flip (h : Level l A) : Level (l.map Box.flip) A := by
  intro a ha
  obtain ⟨x,hx,rfl⟩ := List.mem_map.mp ha
  exact (Nat.mul_comm _ _).trans (h _ hx)
theorem Level.scale (h : Level l A) (u v : ℕ) : Level (l.map (Box.scale u v)) (A*u*v) := by
  intro a ha
  obtain ⟨x,hx,rfl⟩ := List.mem_map.mp ha
  rw [area_scale,h _ hx]

theorem real_unit (w h : ℕ) : Realizes (unitTile w h) := by
  intro r
  simp [unitTile] at r
  refine ⟨r.1,r.2.1,[⟨0,0,w,h⟩],Region.single r.1 r.2.1,?_,rfl⟩
  simpa [Level,Box.area] using r.2.2

set_option maxRecDepth 50000 in
theorem real_seed : Region ⟨0,0,16128,6600⟩ base ∧ Level base 4435200 := by
  refine ⟨⟨?_,?_,?_⟩,?_⟩
  · decide +kernel
  · decide +kernel
  · decide +kernel
  · unfold Level; decide +kernel

theorem real_base (t : Bool) (u v : ℕ) : Realizes (baseTile t u v) := by
  intro r
  cases t
  · simp [baseTile] at r
    obtain ⟨hu,hv,h⟩ := r
    refine ⟨Nat.mul_pos (by decide : 0<16128) hu,Nat.mul_pos (by decide : 0<6600) hv,
      _,?_,h ▸ real_seed.2.scale u v,?_⟩
    · simpa [Box.scale] using real_seed.1.scale hu hv
    · simp [baseTile,Function.comp_def,Box.scale]
  · simp [baseTile] at r
    obtain ⟨hu,hv,h⟩ := r
    refine ⟨Nat.mul_pos (by decide : 0<6600) hu,Nat.mul_pos (by decide : 0<16128) hv,
      _,?_,h ▸ real_seed.2.flip.scale u v,?_⟩
    · simpa [Box.scale,Box.flip] using real_seed.1.flip.scale hu hv
    · simp [baseTile,Function.comp_def,Box.scale,Box.flip]

theorem real_beside (h : Realizes p) (k : Realizes q') : Realizes (beside p q') := by
  intro r
  simp [beside] at r
  obtain ⟨⟨a,b⟩,e⟩ := r
  obtain ⟨x,y,l,f,g,j⟩ := h a
  obtain ⟨x',y',m,f',g',j'⟩ := k b
  refine ⟨Nat.add_pos_left x _,y,_,?_,g.append (g'.shift p.w 0),?_⟩
  · apply f.append (f'.shift p.w 0)
    · simp [beside,Box.inside,Box.r,Box.t,x,y]
    · simp [beside,Box.inside,Box.r,Box.t,Box.shift,x',y',e]
    · simp [Box.apart,Box.r,Box.shift]
    · simp [beside,Box.area,Box.shift,e,Nat.add_mul]
  · rw [List.map_append,List.map_map]
    change l.map Box.w ++ m.map Box.w = p.ws ++ q'.ws
    rw [j,j']

theorem real_stack (h : Realizes p) (k : Realizes q') : Realizes (stack p q') := by
  intro r
  simp [stack] at r
  obtain ⟨⟨a,b⟩,e⟩ := r
  obtain ⟨x,y,l,f,g,j⟩ := h a
  obtain ⟨x',y',m,f',g',j'⟩ := k b
  refine ⟨x,Nat.add_pos_left y _,_,?_,g.append (g'.shift 0 p.h),?_⟩
  · apply f.append (f'.shift 0 p.h)
    · simp [stack,Box.inside,Box.r,Box.t,x,y]
    · simp [stack,Box.inside,Box.r,Box.t,Box.shift,x',y',e]
    · simp [Box.apart,Box.t,Box.shift]
    · simp [stack,Box.area,Box.shift,e,Nat.mul_add]
  · rw [List.map_append,List.map_map]
    change l.map Box.w ++ m.map Box.w = p.ws ++ q'.ws
    rw [j,j']

structure Arm (l : List Box) : Prop where
  region : Region ⟨0,0,B,C⟩ l
  level : Level l tileA
  count : l.length = q

theorem Realizes.arm (h : Realizes p) (k : goodSize p = true) :
    ∃ l, Arm l ∧ l.map Box.w = p.ws := by
  simp only [goodSize,Bool.and_eq_true,beq_iff_eq] at k
  obtain ⟨⟨⟨v,a⟩,b⟩,s⟩ := k
  obtain ⟨_,_,l,f,g,j⟩ := h v
  rw [a,b] at f
  rw [← j,List.length_map] at s
  exact ⟨l,⟨f,g,s⟩,j⟩
end Spread
