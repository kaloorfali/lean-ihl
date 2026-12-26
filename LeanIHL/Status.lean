/-!
# Status and protection

Small models of three questions in international armed conflict: which rules protect a
detained person, when a medical unit loses protection, and what an attack must satisfy.
The value judgements stay open. Proportionality and precautions are propositions that a
lawyer has to supply, not numbers to calculate.
-/

namespace LeanIHL.Status

/-- The main source of protection for a person in enemy hands. -/
inductive Regime where
  | prisonerOfWar
  | medicalOrReligious
  | protectedCivilian
  | fundamentalGuarantees
  /-- Customary law, with common Art. 3 as the minimum standard. -/
  | customaryMinimum
  deriving DecidableEq, Repr

structure Detainee where
  /-- Falls in a category of Art. 4 A of Geneva Convention III. -/
  inPowCategory : Bool := false
  medicalOrReligious : Bool := false
  /-- Doubt about prisoner-of-war status, Art. 5 of Geneva Convention III. -/
  powDoubt : Bool := false
  /-- A competent tribunal has denied prisoner-of-war status. -/
  tribunalDenied : Bool := false
  /-- Spy or mercenary, Arts. 46 and 47 of Additional Protocol I. -/
  spyOrMercenary : Bool := false
  ownNational : Bool := false
  /-- Excluded by Art. 4(2) of Geneva Convention IV: a national of a State not bound by it,
  of a co-belligerent, or of a neutral State when held in the belligerent's own territory.
  The last two are excluded only while normal diplomatic relations last. -/
  excludedNational : Bool := false
  /-- The detaining State is bound by Additional Protocol I. -/
  ap1 : Bool := false
  deriving DecidableEq, Repr

def regime (d : Detainee) : Regime :=
  if d.medicalOrReligious then .medicalOrReligious
  else if d.inPowCategory && !d.spyOrMercenary then .prisonerOfWar
  else if d.powDoubt && !d.tribunalDenied then .prisonerOfWar
  else if !d.ownNational && !d.excludedNational then .protectedCivilian
  else if d.ap1 then .fundamentalGuarantees
  else .customaryMinimum

/-- With Additional Protocol I in force, every detainee has protection under a treaty. -/
theorem ap1_closes_gap (d : Detainee) (h : d.ap1 = true) : regime d ≠ .customaryMinimum := by
  unfold regime
  repeat' split
  all_goals simp_all

/-- Without it, the nationality rule in Geneva Convention IV can leave a person outside the
detailed treaty rules. -/
theorem gap_without_ap1 : ∃ d : Detainee, d.ap1 = false ∧ regime d = .customaryMinimum :=
  ⟨{ excludedNational := true }, by decide⟩

/-- In case of doubt, prisoner-of-war protection lasts until a tribunal decides. -/
theorem doubt_gives_pow (d : Detainee) (hm : d.medicalOrReligious = false)
    (hd : d.powDoubt = true) (ht : d.tribunalDenied = false) : regime d = .prisonerOfWar := by
  simp [regime, hm, hd, ht]

/-- Loss of protection under Art. 21 of Geneva Convention I and Art. 13 of AP I. -/
structure MedicalUnit where
  /-- Used for acts harmful to the enemy, outside its humanitarian duties. -/
  harmfulActs : Bool
  warningGiven : Bool
  /-- A time limit is required only "in all appropriate cases". -/
  timeLimitAppropriate : Bool
  timeLimitSet : Bool
  warningUnheeded : Bool
  deriving DecidableEq, Repr

def MedicalUnit.losesProtection (m : MedicalUnit) : Bool :=
  m.harmfulActs && m.warningGiven && (!m.timeLimitAppropriate || m.timeLimitSet) &&
    m.warningUnheeded

/-- Harmful acts alone are not enough. -/
theorem no_loss_without_warning (m : MedicalUnit) (h : m.warningGiven = false) :
    m.losesProtection = false := by
  simp [MedicalUnit.losesProtection, h]

/-- Where a time limit is appropriate, it has to be set. -/
theorem no_loss_without_time_limit (m : MedicalUnit) (ha : m.timeLimitAppropriate = true)
    (hs : m.timeLimitSet = false) : m.losesProtection = false := by
  simp [MedicalUnit.losesProtection, ha, hs]

/-- Findings about a planned attack. -/
structure Attack where
  /-- The target is a military objective, a combatant, or a civilian taking a direct part
  in hostilities. -/
  lawfulTarget : Prop
  /-- No prohibited weapon and no perfidy. -/
  lawfulMeans : Prop
  /-- Expected civilian harm is not excessive, Art. 51(5)(b) of AP I. -/
  proportionate : Prop
  /-- Feasible precautions are taken, Art. 57 of AP I. -/
  precautions : Prop

/-- Conditions every attack must meet. They are necessary and not a full test of legality. -/
def Attack.meetsConditions (a : Attack) : Prop :=
  a.lawfulTarget ∧ a.lawfulMeans ∧ a.proportionate ∧ a.precautions

/-- An unlawful target cannot be made good by a proportionate and careful attack. -/
theorem target_not_balanced (a : Attack) (h : ¬ a.lawfulTarget) : ¬ a.meetsConditions :=
  fun hc => h hc.1

/-- The same holds for unlawful means. -/
theorem means_not_balanced (a : Attack) (h : ¬ a.lawfulMeans) : ¬ a.meetsConditions :=
  fun hc => h hc.2.1

end LeanIHL.Status
