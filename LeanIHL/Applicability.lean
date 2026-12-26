/-!
# When the law applies

A small model of conflict classification. The facts are yes-or-no findings that a lawyer
supplies. The model does not decide whether violence is intense enough or a group organised
enough. It treats occupation as its own class and leaves out wars of national liberation
under Art. 1(4) of Additional Protocol I.
-/

namespace LeanIHL.Applicability

inductive ConflictClass where
  | belowThreshold
  /-- Non-international conflict under common Art. 3. -/
  | niacCommonArt3
  /-- Non-international conflict that also meets Art. 1(1) of Additional Protocol II. -/
  | niacAP2
  | iac
  | occupation
  deriving DecidableEq, Repr

/-- The degree of control that turns a State's support for an armed group into an
international conflict. -/
inductive ControlTest where
  /-- ICTY Appeals Chamber, *Tadić* (1999). -/
  | overall
  /-- ICJ, *Nicaragua* (1986). The Court used it for State responsibility. -/
  | effective
  deriving DecidableEq, Repr

structure Facts where
  /-- Armed force between States, common Art. 2(1). -/
  forceBetweenStates : Bool := false
  /-- Territory under the authority of a hostile army, Art. 42 of the Hague Regulations. -/
  hostileAuthority : Bool := false
  /-- The occupation meets armed resistance, common Art. 2(2). -/
  armedResistance : Bool := false
  groupOrganised : Bool := false
  violenceIntense : Bool := false
  /-- State forces fight a group that controls territory as Art. 1(1) of AP II requires. -/
  ap2Threshold : Bool := false
  overallControl : Bool := false
  effectiveControl : Bool := false
  deriving DecidableEq, Repr

def classify (test : ControlTest) (f : Facts) : ConflictClass :=
  let foreignControl := match test with
    | .overall => f.overallControl
    | .effective => f.effectiveControl
  if f.hostileAuthority then .occupation
  else if f.forceBetweenStates then .iac
  else if f.groupOrganised && f.violenceIntense then
    if foreignControl then .iac
    else if f.ap2Threshold then .niacAP2
    else .niacCommonArt3
  else .belowThreshold

/-- Common Art. 2(2): resistance makes no difference to the classification. -/
theorem resistance_irrelevant (test : ControlTest) (f : Facts) (b : Bool) :
    classify test { f with armedResistance := b } = classify test f := rfl

/-- The same facts can give an international conflict under one control test and a
non-international conflict under the other. -/
theorem control_tests_diverge :
    ∃ f : Facts, classify .overall f = .iac ∧ classify .effective f = .niacCommonArt3 :=
  ⟨{ groupOrganised := true, violenceIntense := true, overallControl := true }, by decide⟩

/-- If effective control always includes overall control, the *Tadić* test finds an
international conflict whenever the *Nicaragua* test does. -/
theorem effective_implies_overall (f : Facts)
    (h : f.effectiveControl = true → f.overallControl = true)
    (hc : classify .effective f = .iac) : classify .overall f = .iac := by
  rcases f with ⟨a, b, c, d, e, g, o, x⟩
  cases a <;> cases b <;> cases d <;> cases e <;> cases g <;> cases o <;> cases x <;>
    simp_all [classify]

/-- General participation clause, Art. 2 of Hague Convention IV: the treaty applies only if
every belligerent is a party. The list says for each belligerent whether it is. -/
def boundByAllParties (belligerents : List Bool) : Bool := belligerents.all id

/-- Common Art. 2(3): two parties are bound between themselves, whoever else takes part. -/
def boundBetween (a b : Bool) (_others : List Bool) : Bool := a && b

/-- One outside belligerent switches off a treaty with a general participation clause but
leaves the Geneva Conventions in force between the parties. -/
theorem general_participation_differs (others : List Bool) (h : false ∈ others) :
    boundByAllParties (true :: true :: others) = false ∧
    boundBetween true true others = true := by
  simp [boundByAllParties, boundBetween, h]

end LeanIHL.Applicability
