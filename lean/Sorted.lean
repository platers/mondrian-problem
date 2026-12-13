import Blueprint
namespace Spread

def distinct : List ℕ → Bool
  | [] => true
  | y::ys => !(ys.contains y) && distinct ys

theorem distinct_ok (l : List ℕ) (e : distinct l = true) : l.Nodup := by
  induction l with
  | nil => simp
  | cons a l ih =>
    simp [distinct] at e
    exact List.nodup_cons.mpr ⟨e.1,ih e.2⟩

def bucket (n w : ℕ) := decide (w%1000000007 / (2^n) % 2 = 0)
def check : ℕ → List ℕ → Bool
  | 0, l => distinct l
  | n+1, l => check n (l.filter (bucket n)) && check n (l.filter (fun w => !(bucket n w)))

theorem check_ok (n : ℕ) (l : List ℕ) (e : check n l = true) : l.Nodup := by
  induction n generalizing l with
  | zero => exact distinct_ok l e
  | succ n ih =>
    simp only [check, Bool.and_eq_true] at e
    apply (List.filter_append_perm (bucket n) l).nodup_iff.mp
    refine List.nodup_append.mpr ⟨ih _ e.1,ih _ e.2,?_⟩
    intro a ha b hb h
    subst b
    have p := (List.mem_filter.mp ha).2
    have t := (List.mem_filter.mp hb).2
    simp [p] at t

set_option maxRecDepth 150000
set_option maxHeartbeats 80000000
theorem check_all : check 9 widths = true := by decide +kernel
theorem different : widths.Nodup := check_ok 9 widths check_all
#print axioms different
end Spread
