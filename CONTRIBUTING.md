# Contributing

Corrections to the legal readings are the most useful contribution. You do not need to know Lean to make one.

## Correct a reading

Open an issue with the rule number, the kind of conflict, what you think it should say, and your source. Good sources are the Rome Statute, the Elements of Crimes, case law and academic writing.

## Change the data

1. Edit the file in `data/`. The files in `LeanIHL/Data/` are generated, so do not edit them.
2. Run `python tools/generate.py`.
3. Run `lake build`. If a list of gaps changed, the build stops at the theorem in `LeanIHL/Gaps.lean`. Update it if the change is intended.
4. Run `python tools/check_axioms.py`.

## Ground rules

- Do not paste text from the ICRC study, military manuals or other protected works. Use your own words.
- Do not use `sorry`, `native_decide` or new axioms.
- The project is for research and teaching. Changes that move it towards real targeting will not be accepted.
