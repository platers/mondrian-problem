import Witness
namespace Mondrian
private def allBelow (p : Nat → Bool) : Nat → Bool
  | 0 => true
  | m + 1 => p m && allBelow p m

private theorem allBelow_sound {p : Nat → Bool} {n : Nat}
    (h : allBelow p n = true) : ∀ i < n, p i = true := by
  induction n with
  | zero => intro i hi; omega
  | succ n ih =>
    rw [allBelow, Bool.and_eq_true] at h
    intro i hi
    by_cases e : i = n
    · exact e.symm ▸ h.1
    · exact ih h.2 i (by omega)

private instance (n : Nat) (a : Rect) : Decidable (fits n a) := by
  unfold fits; infer_instance
private instance (a b : Rect) : Decidable (apart a b) := by
  unfold apart; infer_instance
private instance (a b : Rect) : Decidable (different a b) := by
  unfold different; infer_instance


namespace Inset
def side : Nat := 26335108800
def area : Nat := 16512808464472320000
def count : Nat := 42
def data : List Rect := [
  ⟨877836960, 23647852800, 8100041040, 2038608000⟩,
  ⟨8279598600, 0, 698279400, 23647852800⟩,
  ⟨7406749350, 4729570560, 872849250, 18918282240⟩,
  ⟨5486481000, 15048633600, 1920268350, 8599219200⟩,
  ⟨877836960, 20064844800, 4608644040, 3583008000⟩,
  ⟨877836960, 25686460800, 25457271840, 648648000⟩,
  ⟨0, 0, 2194592400, 7524316800⟩,
  ⟨2194592400, 0, 1097296200, 15048633600⟩,
  ⟨3291888600, 0, 1496313000, 11035664640⟩,
  ⟨4788201600, 0, 3491397000, 4729570560⟩,
  ⟨4788201600, 4729570560, 2618547750, 6306094080⟩,
  ⟨3291888600, 11035664640, 4114860750, 4012968960⟩,
  ⟨2194592400, 15048633600, 3291888600, 5016211200⟩,
  ⟨877836960, 7524316800, 1316755440, 12540528000⟩,
  ⟨0, 7524316800, 877836960, 18810792000⟩,
  ⟨8977878000, 0, 764085504, 21611205000⟩,
  ⟨9741963504, 0, 1273475840, 12966723000⟩,
  ⟨11015439344, 0, 14008234240, 1178793000⟩,
  ⟨11015439344, 1178793000, 1400823424, 11787930000⟩,
  ⟨12416262768, 1178793000, 12607410816, 1309770000⟩,
  ⟨12416262768, 2488563000, 1575926352, 10478160000⟩,
  ⟨13992189120, 2488563000, 11031484464, 1496880000⟩,
  ⟨13992189120, 3985443000, 1838580744, 8981280000⟩,
  ⟨15830769864, 3985443000, 7660753100, 2155507200⟩,
  ⟨23491522964, 3985443000, 1532150620, 10777536000⟩,
  ⟨15830769864, 6140950200, 5745564825, 2874009600⟩,
  ⟨21576334689, 6140950200, 1915188275, 8622028800⟩,
  ⟨15830769864, 9014959800, 4178592600, 3951763200⟩,
  ⟨20009362464, 9014959800, 1566972225, 10538035200⟩,
  ⟨9741963504, 12966723000, 1910213760, 8644482000⟩,
  ⟨11652177264, 12966723000, 6685748160, 2469852000⟩,
  ⟨18337925424, 12966723000, 1671437040, 9879408000⟩,
  ⟨21576334689, 14762979000, 3447338895, 4790016000⟩,
  ⟨11652177264, 15436575000, 2674299264, 6174630000⟩,
  ⟨14326476528, 15436575000, 1782866176, 9261945000⟩,
  ⟨16109342704, 15436575000, 2228582720, 7409556000⟩,
  ⟨20009362464, 19552995000, 5014311120, 3293136000⟩,
  ⟨8977878000, 21611205000, 5348598528, 3087315000⟩,
  ⟨16109342704, 22846131000, 8914330880, 1852389000⟩,
  ⟨25023673584, 0, 668574816, 24698520000⟩,
  ⟨8977878000, 24698520000, 16714370400, 987940800⟩,
  ⟨25692248400, 0, 642860400, 25686460800⟩
]
def tile (i : Nat) : Rect := data[i]?.getD ⟨0, 0, 0, 0⟩
private def one (i : Nat) : Bool :=
  decide (fits side (tile i) ∧ (tile i).w * (tile i).h = area)

private def two (i j : Nat) : Bool :=
  decide (i ≠ j → apart (tile i) (tile j) ∧ different (tile i) (tile j))

set_option maxRecDepth 16384 in
private theorem checkedOne : allBelow one count = true := by decide +kernel

set_option maxRecDepth 16384 in
set_option maxHeartbeats 20000000 in
private theorem checkedTwo : allBelow (fun i => allBelow (two i) count) count = true := by
  decide +kernel

private theorem singles (i : Nat) (hi : i < count) :
    fits side (tile i) ∧ (tile i).w * (tile i).h = area :=
  of_decide_eq_true (allBelow_sound checkedOne i hi)

private theorem pairs (i : Nat) (hi : i < count) (j : Nat) (hj : j < count) :
    i ≠ j → apart (tile i) (tile j) ∧ different (tile i) (tile j) :=
  of_decide_eq_true (allBelow_sound (allBelow_sound checkedTwo i hi) j hj)

/-- The explicit 42-tile certificate. -/
theorem witness : Perfect 26335108800 42 16512808464472320000 tile where
  sidePos := by decide
  many := by decide
  total := by decide
  inside i hi := (singles i hi).1
  equalArea i hi := (singles i hi).2
  separated i hi j hj ne := (pairs i hi j hj ne).1
  distinct i hi j hj ne := (pairs i hi j hj ne).2


/-- The 27-tile block sits in the top right corner. -/
def block : Rect := ⟨8977878000, 0, 17357230800, 25686460800⟩

private def placed (i : Nat) : Bool :=
  decide ((tile i).w < side ∧ (tile i).h < side ∧
    (15 ≤ i → block.x ≤ (tile i).x ∧ block.y ≤ (tile i).y ∧
      (tile i).x + (tile i).w ≤ block.x + block.w ∧
      (tile i).y + (tile i).h ≤ block.y + block.h) ∧
    (i < 15 → apart block (tile i)))

set_option maxRecDepth 16384 in
private theorem checkedPositions : allBelow placed count = true := by decide +kernel

/-- The square is perfect, every tile stops short of spanning it, and
the last 27 tiles lie in a rectangle of exactly their combined area.
The first 15 lie outside its interior. -/
theorem inset :
    Perfect side 42 area tile ∧
    fits side block ∧ block.w * block.h = 27 * area ∧
    (∀ i < 42, (tile i).w < side ∧ (tile i).h < side ∧
      (15 ≤ i → block.x ≤ (tile i).x ∧ block.y ≤ (tile i).y ∧
        (tile i).x + (tile i).w ≤ block.x + block.w ∧
        (tile i).y + (tile i).h ≤ block.y + block.h) ∧
      (i < 15 → apart block (tile i))) := by
  refine ⟨witness, by decide, by decide, ?_⟩
  intro i hi
  exact of_decide_eq_true (allBelow_sound checkedPositions i hi)

private theorem cancel (a b n : Nat) (cop : Nat.gcd a b = 1)
    (h : a ∣ b * n) : a ∣ n := by
  have d := Nat.dvd_gcd (Nat.dvd_mul_right a n) h
  rw [Nat.gcd_mul_right, cop, Nat.one_mul] at d
  exact d

/-- Three dimensions in the 15-tile surround and two in the
17-tile surround already force their full square grids. -/
theorem outerDimensions (n : Nat) :
    ((660 ∣ 203 * n) ∧ (1421 ∣ 110 * n) ∧ (1056 ∣ 35 * n) → 7502880 ∣ n) ∧
    ((8075 ∣ 224 * n) ∧ (225792 ∣ 8075 * n) → 1823270400 ∣ n) := by
  constructor
  · rintro ⟨a,b,c⟩
    exact Nat.lcm_dvd (Nat.lcm_dvd (cancel _ _ _ (by decide) a)
      (cancel _ _ _ (by decide) b)) (cancel _ _ _ (by decide) c)
  · rintro ⟨a,b⟩
    exact Nat.lcm_dvd (cancel _ _ _ (by decide) a) (cancel _ _ _ (by decide) b)

namespace SmallerFrame
def side : Nat := 20055974400
def area : Nat := 9577193074606080000
def count : Nat := 42
def data : List Rect := [
  ⟨0, 0, 492602880, 19442016000⟩,
  ⟨492602880, 0, 521579520, 18361904000⟩,
  ⟨1014182400, 0, 556351488, 17214285000⟩,
  ⟨18261078528, 0, 635830272, 15062499375⟩,
  ⟨18896908800, 0, 596090880, 16066666000⟩,
  ⟨19492999680, 0, 562974720, 17011764000⟩,
  ⟨0, 19442016000, 15599091200, 613958400⟩,
  ⟨9359454720, 17907120000, 6239636480, 1534896000⟩,
  ⟨492602880, 18361904000, 8866851840, 1080112000⟩,
  ⟨1014182400, 17214285000, 8345272320, 1147619000⟩,
  ⟨4908642816, 15062499375, 4450811904, 2151785625⟩,
  ⟨1570533888, 14345237500, 3338108928, 2869047500⟩,
  ⟨4908642816, 14345237500, 13352435712, 717261875⟩,
  ⟨9359454720, 15062499375, 9537454080, 1004166625⟩,
  ⟨9359454720, 16066666000, 10133544960, 945098000⟩,
  ⟨9359454720, 17011764000, 10696519680, 895356000⟩,
  ⟨15599091200, 17907120000, 4456883200, 2148854400⟩,
  ⟨1570533888, 0, 794787840, 12049999500⟩,
  ⟨2365321728, 0, 1324646400, 7229999700⟩,
  ⟨3689968128, 0, 14571110400, 657272700⟩,
  ⟨3689968128, 657272700, 1457111040, 6572727000⟩,
  ⟨5147079168, 657272700, 13113999360, 730303000⟩,
  ⟨5147079168, 1387575700, 1639249920, 5842424000⟩,
  ⟨6786329088, 1387575700, 11474749440, 834632000⟩,
  ⟨6786329088, 2222207700, 1912458240, 5007792000⟩,
  ⟨8698787328, 2222207700, 7968576000, 1201870080⟩,
  ⟨16667363328, 2222207700, 1593715200, 6009350400⟩,
  ⟨8698787328, 3424077780, 5976432000, 1602493440⟩,
  ⟨14675219328, 3424077780, 1992144000, 4807480320⟩,
  ⟨8698787328, 5026571220, 4346496000, 2203428480⟩,
  ⟨13045283328, 5026571220, 1629936000, 5875809280⟩,
  ⟨2365321728, 7229999700, 1986969600, 4819999800⟩,
  ⟨4352291328, 7229999700, 6954393600, 1377142800⟩,
  ⟨11306684928, 7229999700, 1738598400, 5508571200⟩,
  ⟨14675219328, 8231558100, 3585859200, 2670822400⟩,
  ⟨4352291328, 8607142500, 2781757440, 3442857000⟩,
  ⟨7134048768, 8607142500, 1854504960, 5164285500⟩,
  ⟨8988553728, 8607142500, 2318131200, 4131428400⟩,
  ⟨13045283328, 10902380500, 5215795200, 1836190400⟩,
  ⟨1570533888, 12049999500, 5563514880, 1721428500⟩,
  ⟨8988553728, 12738570900, 9272524800, 1032857100⟩,
  ⟨1570533888, 13771428000, 16690544640, 573809500⟩
]
def tile (i : Nat) : Rect := data[i]?.getD ⟨0, 0, 0, 0⟩
private def one (i : Nat) : Bool :=
  decide (fits side (tile i) ∧ (tile i).w * (tile i).h = area)

private def two (i j : Nat) : Bool :=
  decide (i ≠ j → apart (tile i) (tile j) ∧ different (tile i) (tile j))

set_option maxRecDepth 16384 in
private theorem checkedOne : allBelow one count = true := by decide +kernel

set_option maxRecDepth 16384 in
set_option maxHeartbeats 20000000 in
private theorem checkedTwo : allBelow (fun i => allBelow (two i) count) count = true := by
  decide +kernel

private theorem singles (i : Nat) (hi : i < count) :
    fits side (tile i) ∧ (tile i).w * (tile i).h = area :=
  of_decide_eq_true (allBelow_sound checkedOne i hi)

private theorem pairs (i : Nat) (hi : i < count) (j : Nat) (hj : j < count) :
    i ≠ j → apart (tile i) (tile j) ∧ different (tile i) (tile j) :=
  of_decide_eq_true (allBelow_sound (allBelow_sound checkedTwo i hi) j hj)

/-- The explicit 42-tile certificate. -/
theorem witness : Perfect 20055974400 42 9577193074606080000 tile where
  sidePos := by decide
  many := by decide
  total := by decide
  inside i hi := (singles i hi).1
  equalArea i hi := (singles i hi).2
  separated i hi j hj ne := (pairs i hi j hj ne).1
  distinct i hi j hj ne := (pairs i hi j hj ne).2


/-- The central 24-piece drawing alone, excluding the extra strip. -/
def core : Rect := ⟨1570533888, 0, 16690544640, 13771428000⟩

private def condition (i : Nat) : Bool :=
  decide ((tile i).w < side ∧ (tile i).h < side ∧
    (17 ≤ i ∧ i < 41 → core.x ≤ (tile i).x ∧ core.y ≤ (tile i).y ∧
      (tile i).x + (tile i).w ≤ core.x + core.w ∧
      (tile i).y + (tile i).h ≤ core.y + core.h) ∧
    (i < 17 ∨ i = 41 → apart core (tile i)))

set_option maxRecDepth 16384 in
private theorem positions : allBelow condition count = true := by decide +kernel

theorem withCore :
    Perfect side 42 area tile ∧
    fits side core ∧ core.w * core.h = 24 * area ∧
    (∀ i < 42, (tile i).w < side ∧ (tile i).h < side ∧
      (17 ≤ i ∧ i < 41 → core.x ≤ (tile i).x ∧ core.y ≤ (tile i).y ∧
        (tile i).x + (tile i).w ≤ core.x + core.w ∧
        (tile i).y + (tile i).h ≤ core.y + core.h) ∧
      (i < 17 ∨ i = 41 → apart core (tile i))) := by
  refine ⟨witness, by decide, by decide, ?_⟩
  intro i hi
  exact of_decide_eq_true (allBelow_sound positions i hi)
end SmallerFrame

end Inset
#print axioms Inset.inset
#print axioms Inset.SmallerFrame.withCore
#print axioms Inset.outerDimensions
end Mondrian
