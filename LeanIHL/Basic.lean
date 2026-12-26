/-!
# Basic types

The types used by the generated data in `LeanIHL/Data`.
-/

namespace LeanIHL

/-- The two kinds of armed conflict in international humanitarian law. -/
inductive Conflict where
  | iac
  | niac
  deriving DecidableEq, Repr

/-- Where a customary rule applies, following the ICRC study. -/
inductive Scope where
  /-- International armed conflict only. -/
  | iac
  /-- Non-international armed conflict only. -/
  | niac
  /-- Both kinds of conflict. -/
  | iacNiac
  /-- International conflict, and arguably also non-international conflict. -/
  | iacArguablyNiac
  deriving DecidableEq, Repr

/-- The rule applies in the given conflict, counting arguable application. -/
def Scope.reaches : Scope → Conflict → Bool
  | .iac, .iac | .niac, .niac | .iacNiac, _ | .iacArguablyNiac, _ => true
  | _, _ => false

/-- The rule applies in the given conflict, not counting arguable application. -/
def Scope.clearlyReaches : Scope → Conflict → Bool
  | .iacArguablyNiac, .niac => false
  | s, c => s.reaches c

/-- How far the war crimes in Art. 8(2) of the Rome Statute reach a prohibition. -/
inductive Coverage where
  /-- A listed crime reaches the prohibited conduct. -/
  | covered
  /-- A listed crime reaches only part of it. -/
  | partly
  /-- No listed crime is built on the wrong that the rule prohibits. -/
  | none
  /-- The rule is addressed to States, so no crime is expected. -/
  | statesOnly
  deriving DecidableEq, Repr

/-- The numbers strictly increase, so none occurs twice. -/
def increasing : List Nat → Bool
  | a :: b :: rest => decide (a < b) && increasing (b :: rest)
  | _ => true

end LeanIHL
