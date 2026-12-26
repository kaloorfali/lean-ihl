import LeanIHL.Checks

/-!
# Gaps between customary law and war crimes

Each theorem states the exact list that follows from the coverage table.
If someone changes a reading in `data/coverage.json`, the list changes too and
the build stops until the theorem is updated.
-/

namespace LeanIHL

/-- The coverage recorded for a rule in a conflict, if there is an entry. -/
def coverageOf (rule : Nat) (c : Conflict) : Option Coverage :=
  (coverageTable.find? fun e => e.rule == rule && e.conflict == c).map (·.coverage)

/-- Prohibitions that clearly apply in the conflict and have no matching war crime. -/
def gaps (c : Conflict) : List Nat :=
  (customaryRules.filter fun r =>
    r.scope.clearlyReaches c && coverageOf r.number c == some .none).map (·.number)

/-- Prohibitions that only arguably apply in the conflict and have no matching war crime. -/
def arguableGaps (c : Conflict) : List Nat :=
  (customaryRules.filter fun r =>
    r.scope.reaches c && !r.scope.clearlyReaches c &&
      coverageOf r.number c == some .none).map (·.number)

/-- Prohibitions at least partly criminalised in international conflict, but not at all in
non-international conflict, although the rule clearly applies there. -/
def lostInNiac : List Nat :=
  (gaps .niac).filter fun n =>
    coverageOf n .iac == some .covered || coverageOf n .iac == some .partly

/-- Prohibitions whose crimes in the conflict all come from later amendments, which bind
only through separate ratification. -/
def amendmentOnly (c : Conflict) : List Nat :=
  (coverageTable.filter fun e =>
    e.conflict == c && !e.crimes.isEmpty && e.crimes.all (·.amendment.isSome)).map (·.rule)

theorem gaps_iac : gaps .iac = [26, 39, 48, 61, 63, 64, 70, 71, 75, 78, 80, 85, 88, 98, 103] := by
  decide +kernel

theorem gaps_niac : gaps .niac =
    [14, 26, 36, 37, 39, 43, 48, 58, 59, 60, 61, 64, 70, 71, 75, 78, 80, 85, 88, 95, 97, 98, 99, 103] := by
  decide +kernel

theorem arguable_gaps_niac : arguableGaps .niac = [45, 62, 63] := by
  decide +kernel

/-- A gap in international conflict is always a gap in non-international conflict too,
except for rule 63, whose application there is only arguable. -/
theorem iac_gaps_persist :
    ((gaps .iac).all fun n => (gaps .niac).contains n || (arguableGaps .niac).contains n) = true := by
  rw [gaps_iac, gaps_niac, arguable_gaps_niac]
  decide

theorem lost_in_niac : lostInNiac = [14, 36, 37, 43, 58, 59, 60, 95, 97, 99] := by
  unfold lostInNiac
  rw [gaps_niac]
  decide +kernel

theorem amendment_only_iac : amendmentOnly .iac = [73, 79, 86] := by
  decide +kernel

theorem amendment_only_niac : amendmentOnly .niac = [53, 54, 72, 73, 74, 76, 77, 79, 86] := by
  decide +kernel

end LeanIHL
