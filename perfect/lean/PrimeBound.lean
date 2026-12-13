import SmallGrid
import PrimeOrder
open Finset
namespace Perfect.Grid

set_option maxRecDepth 8000
set_option maxHeartbeats 4000000

def choices (m p : ℕ) := (loose m).filter (fun d => m*m/d ≤ p*m)
def rooms (m p : ℕ) (P : ℕ → Prop) [DecidablePred P] :=
  ((choices m p).filter fun d => P (m*m/d)).card

private theorem bound {n A m p : ℕ} (B : Rows n A) (hm : 0 < m)
    (en : n = p*m) (inj : Set.InjOn B.h (B.s : Set ℕ))
    (spec : ∀ i ∈ B.s, m ≤ B.h i ∧ B.h i ≤ n ∧ B.h i ∣ m*m)
    (P : ℕ → Prop) [DecidablePred P] :
    (B.s.filter (fun i => P (B.h i))).card ≤ rooms m p P := by
  let f := fun i => m*m / B.h i
  have fact (i : ℕ) (hi : i ∈ B.s) : f i ∈ choices m p ∧ m*m / f i = B.h i := by
    obtain ⟨lo,hi',dv⟩ := spec i hi
    have hpos := hm.trans_le lo
    have eq : f i * B.h i = m*m := Nat.div_mul_cancel dv
    have fp : 0 < f i := Nat.pos_of_ne_zero (by
      intro he
      have pos := Nat.mul_pos hm hm
      rw [he,zero_mul] at eq
      omega)
    have fl : f i ≤ m := Nat.le_of_mul_le_mul_right
      ((Nat.mul_le_mul_left _ lo).trans eq.le) hm
    have g : m*m / f i = B.h i := by rw [← eq,Nat.mul_div_cancel_left _ fp]
    exact ⟨mem_filter.mpr ⟨mem_filter.mpr ⟨mem_range.mpr (Nat.lt_succ_of_le fl),
      fp,⟨B.h i,eq.symm⟩⟩,g.le.trans (hi'.trans en.le)⟩,g⟩
  refine card_le_card_of_injOn f ?_ ?_
  · intro i hi
    obtain ⟨u,v⟩ := mem_filter.mp hi
    exact mem_filter.mpr ⟨(fact i u).1,by rwa [(fact i u).2]⟩
  · intro i hi j hj he
    have u := (mem_filter.mp hi).1
    have v := (mem_filter.mp hj).1
    apply inj u v
    rw [← (fact i u).2, ← (fact j v).2, he]

def tests (m : ℕ) : List (ℕ × ℕ) :=
    (((List.range ((loose m).card+1)).filter fun p =>
        decide (29 ≤ p ∧ p.Prime ∧ p ≤ (choices m p).card))).map fun p => (m,p)
def cases : List (ℕ × ℕ) :=
  [(180,29),(180,31),(210,29),(210,31),(240,29),(240,31),
   (252,29),(252,31),(300,29),(330,29),(330,31),(336,29),(336,31)]

private theorem which {m p : ℕ} (hm : m < 360) (hp : p.Prime) (large : 29 ≤ p)
    (pl : p ≤ (choices m p).card) : (m,p) ∈ cases := by
  have e := pl.trans (card_le_card (filter_subset _ (loose m)))
  have ok := enough hm (large.trans e)
  have table : shortlist.flatMap tests = cases := by decide +kernel
  rw [← table]
  apply List.mem_flatMap.mpr
  refine ⟨m,ok, List.mem_map.mpr ⟨p, ?_, rfl⟩⟩
  exact List.mem_filter.mpr ⟨List.mem_range.mpr (Nat.lt_succ_of_le e),
    decide_eq_true ⟨large,hp,pl⟩⟩

private def bins (m p u v : ℕ) : ℕ × ℕ × ℕ × ℕ :=
  (rooms m p (fun h => u ∣ h ∧ v ∣ h), rooms m p (fun h => u ∣ h ∧ ¬v ∣ h),
   rooms m p (fun h => (¬u ∣ h) ∧ v ∣ h), rooms m p (fun h => (¬u ∣ h) ∧ ¬v ∣ h))

private def fits (m p q j r l : ℕ) (b : ℕ × ℕ × ℕ × ℕ) : Prop :=
  ∃ a c d e : ℕ, a ≤ b.1 ∧ c ≤ b.2.1 ∧ d ≤ b.2.2.1 ∧ e ≤ b.2.2.2 ∧
    a+c+d+e = p ∧ (a+c)%q = (if q^j ∣ p*m then p else 0)%q ∧
    (a+d)%r = (if r^l ∣ p*m then p else 0)%r

private theorem pairTest {n A m p : ℕ} (B : Rows n A) (ha : 0 < A) (hm : 0 < m)
    (en : n = p*m) (inj : Set.InjOn B.h (B.s : Set ℕ))
    (spec : ∀ i ∈ B.s, m ≤ B.h i ∧ B.h i ≤ n ∧ B.h i ∣ m*m)
    (k : B.s.card = p) (q j r l : ℕ) (hq : q.Prime) (hr : r.Prime) :
    fits m p q j r l (bins m p (q^j) (r^l)) := by
  let P := fun i => q^j ∣ B.h i
  let Q := fun i => r^l ∣ B.h i
  have split (s : Finset ℕ) (U : ℕ → Prop) [DecidablePred U] :
      (s.filter U).card + (s.filter fun i => ¬U i).card = s.card := by
    simpa only [sum_const, smul_eq_mul, mul_one] using
      sum_filter_add_sum_filter_not s U (fun _ => (1:ℕ))
  have h1 := split (B.s.filter P) Q
  have h2 := split (B.s.filter fun i => ¬P i) Q
  have h3 := split (B.s.filter Q) P
  have h4 := split B.s P
  simp only [filter_filter] at h1 h2 h3
  have swap (V : ℕ → Prop) [DecidablePred V] :
      B.s.filter (fun i => Q i ∧ V i) = B.s.filter (fun i => V i ∧ Q i) := by
    ext i
    simp only [mem_filter]
    exact and_congr_right fun _ => and_comm
  rw [swap P,swap (fun i => ¬P i)] at h3
  have t := bound B hm en inj spec
  refine ⟨_,_,_,_,t (fun h => q^j ∣ h ∧ r^l ∣ h),t (fun h => q^j ∣ h ∧ ¬r^l ∣ h),
    t (fun h => (¬q^j ∣ h) ∧ r^l ∣ h),t (fun h => (¬q^j ∣ h) ∧ ¬r^l ∣ h),?_,?_,?_⟩
  · exact (Nat.add_assoc _ _ _).trans ((congrArg₂ Nat.add h1 h2).trans (h4.trans k))
  · have g := B.powerCount ha hq j
    exact (congrArg (· % q) h1).trans (g.trans (by simp [en,k,Nat.ModEq]))
  · have g := B.powerCount ha hr l
    exact (congrArg (· % r) h3).trans (g.trans (by simp [en,k,Nat.ModEq]))

private theorem impossible {m p : ℕ} (e : (m,p) ∈ cases)
    (T : ∀ q j r l : ℕ, q.Prime → r.Prime → fits m p q j r l (bins m p (q^j) (r^l))) :
    False := by
  simp only [cases,List.mem_cons,List.not_mem_nil,or_false,Prod.mk.injEq] at e
  rcases e with ⟨rfl,rfl⟩ | ⟨rfl,rfl⟩ | ⟨rfl,rfl⟩ | ⟨rfl,rfl⟩ | ⟨rfl,rfl⟩ | ⟨rfl,rfl⟩ | ⟨rfl,rfl⟩ | ⟨rfl,rfl⟩ | ⟨rfl,rfl⟩ | ⟨rfl,rfl⟩ | ⟨rfl,rfl⟩ | ⟨rfl,rfl⟩ | ⟨rfl,rfl⟩
  · have h := T 3 1 5 2 (by decide) (by decide)
    rw [show bins 180 29 (3^1) (5^2) = (13, 17, 2, 0) by decide +kernel] at h
    simp [fits] at h
    omega
  · have h := T 2 2 3 1 (by decide) (by decide)
    rw [show bins 180 31 (2^2) (3^1) = (22, 2, 9, 0) by decide +kernel] at h
    simp [fits] at h
    omega
  · have h := T 7 1 7 2 (by decide) (by decide)
    rw [show bins 210 29 (7^1) (7^2) = (17, 13, 0, 4) by decide +kernel] at h
    simp [fits] at h
    omega
  · have h := T 7 1 7 2 (by decide) (by decide)
    rw [show bins 210 31 (7^1) (7^2) = (17, 14, 0, 4) by decide +kernel] at h
    simp [fits] at h
    omega
  · have h := T 5 1 5 2 (by decide) (by decide)
    rw [show bins 240 29 (5^1) (5^2) = (14, 13, 0, 7) by decide +kernel] at h
    simp [fits] at h
    omega
  · have h := T 2 2 5 2 (by decide) (by decide)
    rw [show bins 240 31 (2^2) (5^2) = (14, 20, 1, 0) by decide +kernel] at h
    simp [fits] at h
    omega
  · have h := T 7 1 7 2 (by decide) (by decide)
    rw [show bins 252 29 (7^1) (7^2) = (15, 12, 0, 4) by decide +kernel] at h
    simp [fits] at h
    omega
  · have h := T 7 1 7 2 (by decide) (by decide)
    rw [show bins 252 31 (7^1) (7^2) = (15, 12, 0, 4) by decide +kernel] at h
    simp [fits] at h
    omega
  · have h := T 2 1 2 2 (by decide) (by decide)
    rw [show bins 300 29 (2^1) (2^2) = (19, 5, 0, 5) by decide +kernel] at h
    simp [fits] at h
    omega
  · have h := T 11 1 11 2 (by decide) (by decide)
    rw [show bins 330 29 (11^1) (11^2) = (17, 13, 0, 2) by decide +kernel] at h
    simp [fits] at h
    omega
  · have h := T 11 1 11 2 (by decide) (by decide)
    rw [show bins 330 31 (11^1) (11^2) = (17, 14, 0, 2) by decide +kernel] at h
    simp [fits] at h
    omega
  · have h := T 7 1 7 2 (by decide) (by decide)
    rw [show bins 336 29 (7^1) (7^2) = (15, 13, 0, 5) by decide +kernel] at h
    simp [fits] at h
    omega
  · have h := T 7 1 7 2 (by decide) (by decide)
    rw [show bins 336 31 (7^1) (7^2) = (15, 13, 0, 5) by decide +kernel] at h
    simp [fits] at h
    omega

end Perfect.Grid
namespace Perfect
open Grid

/-- Every perfect square with a prime number p ≥ 29 of tiles has side
at least 360p. Only the row and column equations are needed. -/
theorem Square.primeBound {n A p : ℕ} (S : Square n A) (ha : 0 < A)
    (hp : p.Prime) (k : S.s.card = p) (large : 29 ≤ p) : 360 * p ≤ n := by
  obtain ⟨m,hm,en,_,B,bk,inj,spec⟩ := S.primeOrder ha hp k
  have h : 360 ≤ m := by
    by_contra! h
    have c := bound B hm en inj spec (fun _ => True)
    simp only [rooms,filter_true,bk] at c
    exact impossible (which h hp large c) (pairTest B ha hm en inj spec bk)
  exact (Nat.mul_le_mul_right p h).trans (by rw [en,mul_comm])

end Perfect
#print axioms Perfect.Square.primeBound
