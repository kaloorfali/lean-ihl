import LeanIHL.Data.Treaties
import LeanIHL.Data.CustomaryRules
import LeanIHL.Data.WarCrimes
import LeanIHL.Data.Coverage

/-!
# Checks on the data

These theorems show that the tables are complete and fit together.
They do not show that a legal reading in the tables is right.
-/

namespace LeanIHL

/-- The table holds rules 1 to 161, each once and in order. -/
theorem rules_complete : customaryRules.map (·.number) = (List.range 161).map (· + 1) := by
  decide +kernel

/-- Every treaty article cited as a parallel exists in that treaty. -/
theorem parallels_exist :
    (customaryRules.all fun r => r.parallels.all fun p =>
      decide (1 ≤ p.article) && decide (p.article ≤ p.treaty.articles)) = true := by
  decide +kernel

/-- A treaty only replaces older treaties. -/
theorem replaced_treaties_are_older :
    (TreatyId.all.all fun t => t.replaces.all fun u => decide (u.year < t.year)) = true := by
  decide +kernel

/-- Art. 8(2) has 34 + 3 crimes for international conflict and 23 for non-international. -/
theorem crime_counts :
    (Crime.all.filter (·.conflict == .iac)).length = 37 ∧
    (Crime.all.filter (·.conflict == .niac)).length = 23 := by
  decide +kernel

/-- Every prohibition has one coverage entry for each conflict it reaches, and no other. -/
theorem coverage_complete :
    (customaryRules.all fun r => [Conflict.iac, Conflict.niac].all fun c =>
      (coverageTable.filter fun e => e.rule == r.number && e.conflict == c).length ==
        if r.prohibition && r.scope.reaches c then 1 else 0) = true := by
  decide +kernel

/-- Every entry points to a rule in the table. -/
theorem coverage_rules_exist :
    (coverageTable.all fun e => decide (1 ≤ e.rule) && decide (e.rule ≤ 161)) = true := by
  decide +kernel

/-- An entry only cites crimes that belong to its own kind of conflict. -/
theorem coverage_crimes_match_conflict :
    (coverageTable.all fun e => e.crimes.all (·.conflict == e.conflict)) = true := by
  decide +kernel

/-- An entry cites a crime exactly when it claims full or partial coverage. -/
theorem coverage_crimes_cited :
    (coverageTable.all fun e =>
      (e.coverage == .covered || e.coverage == .partly) == !e.crimes.isEmpty) = true := by
  decide +kernel

end LeanIHL
