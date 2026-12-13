import Perfect
open Finset
namespace Perfect.Grid
def loose (m : ℕ) := (range (m+1)).filter (fun d => 0 < d ∧ d ∣ m*m)
private def count (a : ℕ) : ℕ → ℕ
| 0 => 0
| n+1 => count a n + if a % (n+1) = 0 then 1 else 0
theorem count_spec (m : ℕ) : (loose m).card = count (m*m) m := by
  have aux (n : ℕ) : ((range (n+1)).filter (fun d => 0 < d ∧ d ∣ m*m)).card =
      count (m*m) n := by
    induction n with
    | zero => simp [count]
    | succ n ih =>
      rw [range_add_one,filter_insert,count]
      by_cases h : n+1 ∣ m*m
      · rw [if_pos ⟨Nat.succ_pos _,h⟩,card_insert_of_notMem, ih,
          if_pos (Nat.dvd_iff_mod_eq_zero.mp h)]
        simp
      · simp [h, Nat.dvd_iff_mod_eq_zero.not.mp h, ih]
  exact aux m
def shortlist := [120,168,180,210,240,252,264,270,280,300,312,330,336]
set_option maxHeartbeats 8000000
set_option maxRecDepth 8000
theorem enough {m : ℕ} (h : m < 360) (e : 29 ≤ (loose m).card) :
    m ∈ shortlist := by
  rw [count_spec] at e
  have t : (List.range 360).filter (fun j => decide (29 ≤ count (j*j) j)) =
      shortlist := by decide +kernel
  rw [← t]
  exact List.mem_filter.mpr ⟨List.mem_range.mpr h, decide_eq_true e⟩
end Perfect.Grid
#print axioms Perfect.Grid.enough
