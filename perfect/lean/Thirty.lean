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


namespace Case30
def side : Nat := 252806400
def area : Nat := 2130369196032000
def count : Nat := 30
def data : List Rect := [
  ⟨0, 0, 47672064, 44688000⟩,
  ⟨47672064, 0, 184909824, 11521125⟩,
  ⟨232581888, 0, 20224512, 105336000⟩,
  ⟨47672064, 11521125, 107053056, 19900125⟩,
  ⟨154725120, 11521125, 48660480, 43780275⟩,
  ⟨203385600, 11521125, 29196288, 72967125⟩,
  ⟨47672064, 31421250, 17842176, 119400750⟩,
  ⟨65514240, 31421250, 89210880, 23880150⟩,
  ⟨0, 44688000, 12545280, 169814400⟩,
  ⟨12545280, 44688000, 15054336, 141512000⟩,
  ⟨27599616, 44688000, 20072448, 106134000⟩,
  ⟨65514240, 55301400, 22302720, 95520600⟩,
  ⟨87816960, 55301400, 42577920, 50034600⟩,
  ⟨130394880, 55301400, 72990720, 29186850⟩,
  ⟨130394880, 84488250, 102187008, 20847750⟩,
  ⟨87816960, 105336000, 15966720, 133425600⟩,
  ⟨103783680, 105336000, 31046400, 68618880⟩,
  ⟨134830080, 105336000, 117976320, 18057600⟩,
  ⟨134830080, 123393600, 98313600, 21669120⟩,
  ⟨233143680, 123393600, 19662720, 108345600⟩,
  ⟨134830080, 145062720, 73735200, 28892160⟩,
  ⟨208565280, 145062720, 24578400, 86676480⟩,
  ⟨27599616, 150822000, 60217344, 35378000⟩,
  ⟨103783680, 173954880, 104781600, 20331520⟩,
  ⟨12545280, 186200000, 75271680, 28302400⟩,
  ⟨103783680, 194286400, 47900160, 44475200⟩,
  ⟨151683840, 194286400, 56881440, 37452800⟩,
  ⟨0, 214502400, 87816960, 24259200⟩,
  ⟨151683840, 231739200, 101122560, 21067200⟩,
  ⟨0, 238761600, 151683840, 14044800⟩
]
def tile (i : Nat) : Rect := data[i]?.getD ⟨0, 0, 0, 0⟩
private def one (i : Nat) : Bool :=
  decide (fits side (tile i) ∧ (tile i).w * (tile i).h = area)

private def two (i j : Nat) : Bool :=
  decide (i ≠ j → apart (tile i) (tile j) ∧ different (tile i) (tile j))

set_option maxRecDepth 16384 in
private theorem checkedOne : allBelow one count = true := by decide +kernel

set_option maxRecDepth 16384 in
set_option maxHeartbeats 4000000 in
private theorem checkedTwo : allBelow (fun i => allBelow (two i) count) count = true := by
  decide +kernel

private theorem singles (i : Nat) (hi : i < count) :
    fits side (tile i) ∧ (tile i).w * (tile i).h = area :=
  of_decide_eq_true (allBelow_sound checkedOne i hi)

private theorem pairs (i : Nat) (hi : i < count) (j : Nat) (hj : j < count) :
    i ≠ j → apart (tile i) (tile j) ∧ different (tile i) (tile j) :=
  of_decide_eq_true (allBelow_sound (allBelow_sound checkedTwo i hi) j hj)

/-- The explicit 30-tile certificate. -/
theorem witness : Perfect 252806400 30 2130369196032000 tile where
  sidePos := by decide
  many := by decide
  total := by decide
  inside i hi := (singles i hi).1
  equalArea i hi := (singles i hi).2
  separated i hi j hj ne := (pairs i hi j hj ne).1
  distinct i hi j hj ne := (pairs i hi j hj ne).2

end Case30
#print axioms Case30.witness

namespace Case31
def side : Nat := 1567399680
def area : Nat := 79249734092390400
def count : Nat := 31
def data : List Rect := [
  ⟨0, 0, 286032384, 277065600⟩,
  ⟨286032384, 0, 1109458944, 71430975⟩,
  ⟨1395491328, 0, 121347072, 653083200⟩,
  ⟨286032384, 71430975, 642318336, 123380775⟩,
  ⟨928350720, 71430975, 291962880, 271437705⟩,
  ⟨1220313600, 71430975, 175177728, 452396175⟩,
  ⟨286032384, 194811750, 107053056, 740284650⟩,
  ⟨393085440, 194811750, 535265280, 148056930⟩,
  ⟨0, 277065600, 75271680, 1052849280⟩,
  ⟨75271680, 277065600, 90326016, 877374400⟩,
  ⟨165597696, 277065600, 120434688, 658030800⟩,
  ⟨393085440, 342868680, 133816320, 592227720⟩,
  ⟨526901760, 342868680, 255467520, 310214520⟩,
  ⟨782369280, 342868680, 437944320, 180958470⟩,
  ⟨782369280, 523827150, 613122048, 129256050⟩,
  ⟨526901760, 653083200, 95800320, 827238720⟩,
  ⟨622702080, 653083200, 186278400, 425437056⟩,
  ⟨808980480, 653083200, 707857920, 111957120⟩,
  ⟨808980480, 765040320, 589881600, 134348544⟩,
  ⟨1398862080, 765040320, 117976320, 671742720⟩,
  ⟨808980480, 899388864, 442411200, 179131392⟩,
  ⟨1251391680, 899388864, 147470400, 537394176⟩,
  ⟨165597696, 935096400, 361304064, 219343600⟩,
  ⟨622702080, 1078520256, 628689600, 126055424⟩,
  ⟨75271680, 1154440000, 451630080, 175474880⟩,
  ⟨622702080, 1204575680, 287400960, 275746240⟩,
  ⟨910103040, 1204575680, 341288640, 232207360⟩,
  ⟨0, 1329914880, 526901760, 150407040⟩,
  ⟨910103040, 1436783040, 606735360, 130616640⟩,
  ⟨0, 1480321920, 910103040, 87077760⟩,
  ⟨1516838400, 0, 50561280, 1567399680⟩
]
def tile (i : Nat) : Rect := data[i]?.getD ⟨0, 0, 0, 0⟩
private def one (i : Nat) : Bool :=
  decide (fits side (tile i) ∧ (tile i).w * (tile i).h = area)

private def two (i j : Nat) : Bool :=
  decide (i ≠ j → apart (tile i) (tile j) ∧ different (tile i) (tile j))

set_option maxRecDepth 16384 in
private theorem checkedOne : allBelow one count = true := by decide +kernel

set_option maxRecDepth 16384 in
set_option maxHeartbeats 4000000 in
private theorem checkedTwo : allBelow (fun i => allBelow (two i) count) count = true := by
  decide +kernel

private theorem singles (i : Nat) (hi : i < count) :
    fits side (tile i) ∧ (tile i).w * (tile i).h = area :=
  of_decide_eq_true (allBelow_sound checkedOne i hi)

private theorem pairs (i : Nat) (hi : i < count) (j : Nat) (hj : j < count) :
    i ≠ j → apart (tile i) (tile j) ∧ different (tile i) (tile j) :=
  of_decide_eq_true (allBelow_sound (allBelow_sound checkedTwo i hi) j hj)

/-- The explicit 31-tile certificate. -/
theorem witness : Perfect 1567399680 31 79249734092390400 tile where
  sidePos := by decide
  many := by decide
  total := by decide
  inside i hi := (singles i hi).1
  equalArea i hi := (singles i hi).2
  separated i hi j hj ne := (pairs i hi j hj ne).1
  distinct i hi j hj ne := (pairs i hi j hj ne).2

end Case31
#print axioms Case31.witness

namespace Case32
def side : Nat := 50156789760
def area : Nat := 78615736219651276800
def count : Nat := 32
def data : List Rect := [
  ⟨0, 0, 8589033600, 9153036288⟩,
  ⟨0, 9153036288, 2214360225, 35502686208⟩,
  ⟨0, 44655722496, 20245579200, 3883106304⟩,
  ⟨2214360225, 9153036288, 3824804025, 20554186752⟩,
  ⟨2214360225, 29707223040, 8414568855, 9342812160⟩,
  ⟨2214360225, 39050035200, 14024281425, 5605687296⟩,
  ⟨6039164250, 9153036288, 22948824150, 3425697792⟩,
  ⟨6039164250, 12578734080, 4589764830, 17128488960⟩,
  ⟨8589033600, 0, 32638327680, 2408693760⟩,
  ⟨8589033600, 2408693760, 27198606400, 2890432512⟩,
  ⟨8589033600, 5299126272, 20398954800, 3853910016⟩,
  ⟨10628929080, 12578734080, 18359059320, 4282122240⟩,
  ⟨10628929080, 16860856320, 9616650120, 8174960640⟩,
  ⟨10628929080, 25035816960, 5609712570, 14014218240⟩,
  ⟨16238641650, 25035816960, 4006937550, 19619905536⟩,
  ⟨20245579200, 16860856320, 25644400320, 3065610240⟩,
  ⟨20245579200, 19926466560, 13188548736, 5960908800⟩,
  ⟨20245579200, 25887375360, 3470670720, 22651453440⟩,
  ⟨23716249920, 25887375360, 4164804864, 18876211200⟩,
  ⟨23716249920, 44763586560, 20824024320, 3775242240⟩,
  ⟨27881054784, 25887375360, 5553073152, 14157158400⟩,
  ⟨27881054784, 40044533760, 16659219456, 4719052800⟩,
  ⟨28987988400, 5299126272, 6799651600, 11561730048⟩,
  ⟨33434127936, 19926466560, 3907718144, 20118067200⟩,
  ⟨35787640000, 2408693760, 5439721280, 14452162560⟩,
  ⟨37341846080, 19926466560, 8548133440, 9196830720⟩,
  ⟨37341846080, 29123297280, 7198428160, 10921236480⟩,
  ⟨41227361280, 0, 4662618240, 16860856320⟩,
  ⟨44540274240, 29123297280, 4049115840, 19415531520⟩,
  ⟨45889979520, 0, 2699410560, 29123297280⟩,
  ⟨0, 48538828800, 48589390080, 1617960960⟩,
  ⟨48589390080, 0, 1567399680, 50156789760⟩
]
def tile (i : Nat) : Rect := data[i]?.getD ⟨0, 0, 0, 0⟩
private def one (i : Nat) : Bool :=
  decide (fits side (tile i) ∧ (tile i).w * (tile i).h = area)

private def two (i j : Nat) : Bool :=
  decide (i ≠ j → apart (tile i) (tile j) ∧ different (tile i) (tile j))

set_option maxRecDepth 16384 in
private theorem checkedOne : allBelow one count = true := by decide +kernel

set_option maxRecDepth 16384 in
set_option maxHeartbeats 4000000 in
private theorem checkedTwo : allBelow (fun i => allBelow (two i) count) count = true := by
  decide +kernel

private theorem singles (i : Nat) (hi : i < count) :
    fits side (tile i) ∧ (tile i).w * (tile i).h = area :=
  of_decide_eq_true (allBelow_sound checkedOne i hi)

private theorem pairs (i : Nat) (hi : i < count) (j : Nat) (hj : j < count) :
    i ≠ j → apart (tile i) (tile j) ∧ different (tile i) (tile j) :=
  of_decide_eq_true (allBelow_sound (allBelow_sound checkedTwo i hi) j hj)

/-- The explicit 32-tile certificate. -/
theorem witness : Perfect 50156789760 32 78615736219651276800 tile where
  sidePos := by decide
  many := by decide
  total := by decide
  inside i hi := (singles i hi).1
  equalArea i hi := (singles i hi).2
  separated i hi j hj ne := (pairs i hi j hj ne).1
  distinct i hi j hj ne := (pairs i hi j hj ne).2

end Case32
#print axioms Case32.witness

namespace Case33
def side : Nat := 50156789760
def area : Nat := 76233441182692147200
def count : Nat := 33
def data : List Rect := [
  ⟨0, 0, 8875671552, 8589033600⟩,
  ⟨8875671552, 0, 34426847232, 2214360225⟩,
  ⟨43302518784, 0, 3765436416, 20245579200⟩,
  ⟨8875671552, 2214360225, 19931332608, 3824804025⟩,
  ⟨28807004160, 2214360225, 9059696640, 8414568855⟩,
  ⟨37866700800, 2214360225, 5435817984, 14024281425⟩,
  ⟨8875671552, 6039164250, 3321888768, 22948824150⟩,
  ⟨12197560320, 6039164250, 16609443840, 4589764830⟩,
  ⟨0, 8589033600, 2335703040, 32638327680⟩,
  ⟨2335703040, 8589033600, 2802843648, 27198606400⟩,
  ⟨5138546688, 8589033600, 3737124864, 20398954800⟩,
  ⟨12197560320, 10628929080, 4152360960, 18359059320⟩,
  ⟨16349921280, 10628929080, 7927234560, 9616650120⟩,
  ⟨24277155840, 10628929080, 13589544960, 5609712570⟩,
  ⟨24277155840, 16238641650, 19025362944, 4006937550⟩,
  ⟨16349921280, 20245579200, 2972712960, 25644400320⟩,
  ⟨19322634240, 20245579200, 5780275200, 13188548736⟩,
  ⟨25102909440, 20245579200, 21965045760, 3470670720⟩,
  ⟨25102909440, 23716249920, 18304204800, 4164804864⟩,
  ⟨43407114240, 23716249920, 3660840960, 20824024320⟩,
  ⟨25102909440, 27881054784, 13728153600, 5553073152⟩,
  ⟨38831063040, 27881054784, 4576051200, 16659219456⟩,
  ⟨5138546688, 28987988400, 11211374592, 6799651600⟩,
  ⟨19322634240, 33434127936, 19508428800, 3907718144⟩,
  ⟨2335703040, 35787640000, 14014218240, 5439721280⟩,
  ⟨19322634240, 37341846080, 8918138880, 8548133440⟩,
  ⟨28240773120, 37341846080, 10590289920, 7198428160⟩,
  ⟨0, 41227361280, 16349921280, 4662618240⟩,
  ⟨28240773120, 44540274240, 18827182080, 4049115840⟩,
  ⟨0, 45889979520, 28240773120, 2699410560⟩,
  ⟨47067955200, 0, 1568931840, 48589390080⟩,
  ⟨0, 48589390080, 48636887040, 1567399680⟩,
  ⟨48636887040, 0, 1519902720, 50156789760⟩
]
def tile (i : Nat) : Rect := data[i]?.getD ⟨0, 0, 0, 0⟩
private def one (i : Nat) : Bool :=
  decide (fits side (tile i) ∧ (tile i).w * (tile i).h = area)

private def two (i j : Nat) : Bool :=
  decide (i ≠ j → apart (tile i) (tile j) ∧ different (tile i) (tile j))

set_option maxRecDepth 16384 in
private theorem checkedOne : allBelow one count = true := by decide +kernel

set_option maxRecDepth 16384 in
set_option maxHeartbeats 4000000 in
private theorem checkedTwo : allBelow (fun i => allBelow (two i) count) count = true := by
  decide +kernel

private theorem singles (i : Nat) (hi : i < count) :
    fits side (tile i) ∧ (tile i).w * (tile i).h = area :=
  of_decide_eq_true (allBelow_sound checkedOne i hi)

private theorem pairs (i : Nat) (hi : i < count) (j : Nat) (hj : j < count) :
    i ≠ j → apart (tile i) (tile j) ∧ different (tile i) (tile j) :=
  of_decide_eq_true (allBelow_sound (allBelow_sound checkedTwo i hi) j hj)

/-- The explicit 33-tile certificate. -/
theorem witness : Perfect 50156789760 33 76233441182692147200 tile where
  sidePos := by decide
  many := by decide
  total := by decide
  inside i hi := (singles i hi).1
  equalArea i hi := (singles i hi).2
  separated i hi j hj ne := (pairs i hi j hj ne).1
  distinct i hi j hj ne := (pairs i hi j hj ne).2

end Case33
#print axioms Case33.witness

namespace Case37
def side : Nat := 164102400
def area : Nat := 727826964480000
def count : Nat := 37
def data : List Rect := [
  ⟨0, 0, 27350400, 26611200⟩,
  ⟨27350400, 0, 113960000, 6386688⟩,
  ⟨141310400, 0, 22792000, 31933440⟩,
  ⟨27350400, 6386688, 85470000, 8515584⟩,
  ⟨112820400, 6386688, 28490000, 25546752⟩,
  ⟨27350400, 14902272, 62160000, 11708928⟩,
  ⟨89510400, 14902272, 23310000, 31223808⟩,
  ⟨0, 26611200, 8951040, 81312000⟩,
  ⟨8951040, 26611200, 11934720, 60984000⟩,
  ⟨20885760, 26611200, 13923840, 52272000⟩,
  ⟨34809600, 26611200, 17404800, 41817600⟩,
  ⟨52214400, 26611200, 37296000, 19514880⟩,
  ⟨112820400, 31933440, 51282000, 14192640⟩,
  ⟨52214400, 46126080, 87024000, 8363520⟩,
  ⟨139238400, 46126080, 24864000, 29272320⟩,
  ⟨52214400, 54489600, 52214400, 13939200⟩,
  ⟨104428800, 54489600, 34809600, 20908800⟩,
  ⟨34809600, 68428800, 69619200, 10454400⟩,
  ⟨104428800, 75398400, 59673600, 12196800⟩,
  ⟨20885760, 78883200, 83543040, 8712000⟩,
  ⟨8951040, 87595200, 35804160, 20328000⟩,
  ⟨44755200, 87595200, 119347200, 6098400⟩,
  ⟨44755200, 93693600, 23869440, 30492000⟩,
  ⟨68624640, 93693600, 95477760, 7623000⟩,
  ⟨68624640, 101316600, 31825920, 22869000⟩,
  ⟨100450560, 101316600, 16973824, 42879375⟩,
  ⟨117424384, 101316600, 46678016, 15592500⟩,
  ⟨0, 107923200, 44755200, 16262400⟩,
  ⟨117424384, 116909100, 26673152, 27286875⟩,
  ⟨144097536, 116909100, 20004864, 36382500⟩,
  ⟨0, 124185600, 18233600, 39916800⟩,
  ⟨18233600, 124185600, 20838400, 34927200⟩,
  ⟨39072000, 124185600, 25006080, 29106000⟩,
  ⟨64078080, 124185600, 36372480, 20010375⟩,
  ⟨64078080, 144195975, 80019456, 9095625⟩,
  ⟨39072000, 153291600, 125030400, 5821200⟩,
  ⟨18233600, 159112800, 145868800, 4989600⟩
]
def tile (i : Nat) : Rect := data[i]?.getD ⟨0, 0, 0, 0⟩
private def one (i : Nat) : Bool :=
  decide (fits side (tile i) ∧ (tile i).w * (tile i).h = area)

private def two (i j : Nat) : Bool :=
  decide (i ≠ j → apart (tile i) (tile j) ∧ different (tile i) (tile j))

set_option maxRecDepth 16384 in
private theorem checkedOne : allBelow one count = true := by decide +kernel

set_option maxRecDepth 16384 in
set_option maxHeartbeats 4000000 in
private theorem checkedTwo : allBelow (fun i => allBelow (two i) count) count = true := by
  decide +kernel

private theorem singles (i : Nat) (hi : i < count) :
    fits side (tile i) ∧ (tile i).w * (tile i).h = area :=
  of_decide_eq_true (allBelow_sound checkedOne i hi)

private theorem pairs (i : Nat) (hi : i < count) (j : Nat) (hj : j < count) :
    i ≠ j → apart (tile i) (tile j) ∧ different (tile i) (tile j) :=
  of_decide_eq_true (allBelow_sound (allBelow_sound checkedTwo i hi) j hj)

/-- The explicit 37-tile certificate. -/
theorem witness : Perfect 164102400 37 727826964480000 tile where
  sidePos := by decide
  many := by decide
  total := by decide
  inside i hi := (singles i hi).1
  equalArea i hi := (singles i hi).2
  separated i hi j hj ne := (pairs i hi j hj ne).1
  distinct i hi j hj ne := (pairs i hi j hj ne).2

end Case37
#print axioms Case37.witness
end Mondrian
