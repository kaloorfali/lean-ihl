import LeanIHL.Data.States

/-!
# Treaty commitments of States

Which treaties two States have in common, on the date given in `data/states.json`.
Reservations and declarations are not included.
-/

namespace LeanIHL

def State.isParty (s : State) (t : Commitment) : Bool := s.parties.contains t

def findState (iso3 : String) : Option State := states.find? (·.iso3 == iso3)

/-- The treaties that both States are party to. -/
def sharedTreaties (a b : State) : List Commitment := a.parties.filter b.isParty

/-- The order of the two States does not matter. -/
theorem shared_comm (a b : State) (t : Commitment) :
    t ∈ sharedTreaties a b ↔ t ∈ sharedTreaties b a := by
  simp [sharedTreaties, State.isParty, and_comm]

/-- Every State in the table is party to the four Geneva Conventions. -/
theorem geneva_universal : (states.all (·.isParty .gc_1949)) = true := by
  decide +kernel

/-- So any two States in the table share the Geneva Conventions. -/
theorem geneva_shared (a b : State) (ha : a ∈ states) (hb : b ∈ states) :
    .gc_1949 ∈ sharedTreaties a b := by
  have h := List.all_eq_true.mp geneva_universal
  have h1 := h a ha
  have h2 := h b hb
  simp [sharedTreaties, State.isParty] at *
  exact ⟨h1, h2⟩

/-- Only a party to the Rome Statute appears as party to one of its Art. 8 amendments. -/
theorem amendments_need_statute :
    (states.all fun s => s.isParty .rome_1998 ||
      [Commitment.rome_amend_2010, .rome_amend_2017_bio, .rome_amend_2017_frag,
        .rome_amend_2017_laser, .rome_amend_2019].all fun t => !s.isParty t) = true := by
  decide +kernel

end LeanIHL
