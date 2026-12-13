import Realize
namespace Spread

def part (u x : ℕ) := if u ∣ x then x / u else 0
def decode (u : ℕ) (a : Box) := part u a.w + part u a.h

variable {L u v X : ℕ} {l m : List Box}

theorem decode_same {a b : Box} (u : ℕ) (e : a.matches b) : decode u a = decode u b := by
  rcases e with ⟨h,k⟩|⟨h,k⟩
  · rw [decode,decode,h,k]
  · rw [decode,decode,h,k,Nat.add_comm]

theorem Arm.read (p : Params L u v X) (h : Arm l) :
    (l.map (Box.scale u v)).map (decode u) = l.map Box.w := by
  rw [List.map_map]
  apply List.map_congr_left
  intro a ha
  obtain ⟨_,y,_,_,_,eh⟩ := h.region.fit _ ha
  simp only [Box.t,Nat.zero_add] at eh
  have lt := p.upl
  have up : 0<u := by omega
  have nd : ¬u ∣ a.h*v := by
    intro d
    have e := Nat.le_of_dvd y (p.cop.dvd_of_dvd_mul_right d)
    omega
  simp [decode,part,Box.scale,nd,Nat.mul_div_cancel _ up]

@[simp] theorem read_shift (l : List Box) (i j u : ℕ) :
    (l.map (Box.shift i j)).map (decode u) = l.map (decode u) := by
  rw [List.map_map]; rfl
@[simp] theorem read_flip (l : List Box) (u : ℕ) :
    (l.map Box.flip).map (decode u) = l.map (decode u) := by
  rw [List.map_map]
  apply List.map_congr_left
  intro a _
  exact Nat.add_comm _ _

theorem same_area {a b : Box} (e : a.matches b) : a.area = b.area := by
  rcases e with ⟨h,k⟩|⟨h,k⟩
  · rw [Box.area,Box.area,h,k]
  · rw [Box.area,Box.area,h,k,Nat.mul_comm]

theorem parts_diff {A : ℕ} {z : Box} (h : Level m A) (t : z.area=A+1)
    (d : (m.map (decode u)).Nodup) :
    ∀ a ∈ (z::m).toFinset, ∀ b ∈ (z::m).toFinset, a.matches b → a=b := by
  intro a ha b hb e
  have eq := same_area e
  simp only [List.mem_toFinset,List.mem_cons] at ha hb
  rcases ha with rfl|i <;> rcases hb with rfl|j
  · rfl
  · rw [h _ j] at eq; omega
  · rw [h _ i] at eq; omega
  · exact List.inj_on_of_nodup_map d i j (decode_same u e)

end Spread
