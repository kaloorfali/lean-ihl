# lean-ihl

International humanitarian law (IHL) as data that [Lean 4](https://lean-lang.org/) can check.

The project maps the prohibitions in customary IHL to the war crimes in Art. 8(2) of the Rome Statute, separately for international and non-international armed conflict. Lean then works out where a prohibition has no matching crime, and the build fails if the tables stop fitting together.

> **For research and teaching only.** This is not legal advice, and it must not be used to decide whether an attack is lawful.

## What it shows

Of the 74 customary rules worded, at least in part, as prohibitions, 16 clearly apply in non-international armed conflict but have no matching war crime. In international armed conflict the number is 10.

Six prohibitions are at least partly criminalised in international armed conflict and not at all in non-international armed conflict:

| Rule | Topic | Crime in international conflict |
| --- | --- | --- |
| 14 | Disproportionate attacks | 8(2)(b)(iv), in part |
| 36 | Attacks on demilitarised zones | 8(2)(b)(v), in part |
| 37 | Attacks on non-defended localities | 8(2)(b)(v) |
| 95 | Unpaid or abusive forced labour | 8(2)(a)(v) and (b)(xv), in part |
| 97 | Human shields | 8(2)(b)(xxiii) |
| 99 | Arbitrary detention | 8(2)(a)(vii), in part |

Another eight prohibitions, among them starvation of civilians, are reached in non-international armed conflict only through amendments that bind States through separate ratification.

The full lists are theorems in [LeanIHL/Gaps.lean](LeanIHL/Gaps.lean).

## What Lean proves, and what it does not

Lean proves that the tables are complete and consistent, and that the lists of gaps follow from them. It cannot prove that a legal reading is right. Whether a crime covers a rule fully, partly or not at all is a judgement, and it is recorded in [data/coverage.json](data/coverage.json) with a short note.

**The readings were prepared with AI assistance. They have not yet been reviewed rule by rule by a lawyer.** Every reading has had a second, AI-assisted check against the Rome Statute, the Elements of Crimes and the ICRC study. Check the readings against the sources before you rely on them. Corrections are very welcome.

The terms mean:

- **covered**: a listed crime reaches the prohibited conduct, apart from the mental element and the link to the conflict that all war crimes need.
- **partial**: a listed crime is built on the same wrong but reaches only part of it. It may require that someone is killed, for example, or name only some weapons.
- **none**: no crime in Art. 8(2) is built on the wrong that the rule prohibits. A particular act may still be a crime because of something more, such as who was attacked or how badly someone was treated.
- **states-only**: the rule is addressed to States.

The comparison is limited to war crimes in the Rome Statute. It does not cover crimes against humanity, grave breaches as such, other courts or national law.

## What is in it

| Data | Content |
| --- | --- |
| [customary-rules.json](data/customary-rules.json) | The 161 rules of the ICRC study: number, our own topic label, scope and main treaty parallels |
| [war-crimes.json](data/war-crimes.json) | The 60 war crimes in Art. 8(2), with the later amendments marked |
| [coverage.json](data/coverage.json) | Which crimes reach which prohibition, for each kind of conflict |
| [treaties.json](data/treaties.json) | 40 IHL treaties and related instruments, and which older treaties they replace |
| [states.json](data/states.json) | Treaty commitments of 196 States on 9 December 2026 |

Two small hand-written models complement the data. [Applicability.lean](LeanIHL/Applicability.lean) classifies conflicts and shows how the *Tadić* and *Nicaragua* control tests can give different answers on the same facts. [Status.lean](LeanIHL/Status.lean) covers detained persons, medical units and the conditions for an attack.

The rules of the ICRC study and the treaties are not reproduced. Read them at the [ICRC databases](https://ihl-databases.icrc.org/).

## Use it

Look things up with Python 3, without installing anything:

```bash
python tools/query.py rule 14
python tools/query.py crime b.iv
python tools/query.py gaps niac
python tools/query.py state SWE
python tools/query.py shared SWE USA
```

Check the proofs with Lean. Install [elan](https://github.com/leanprover/elan), then run:

```bash
lake build
```

There are no dependencies beyond Lean itself, and no `sorry`, `native_decide` or added axioms.

To change something, edit the JSON files and run `python tools/generate.py`. See [CONTRIBUTING.md](CONTRIBUTING.md).

## Sources

- **Customary rules:** numbering, scope and subject follow Jean-Marie Henckaerts and Louise Doswald-Beck, *Customary International Humanitarian Law, Volume I: Rules* (ICRC and Cambridge University Press 2005). The labels are ours. This project is not affiliated with the ICRC.
- **War crimes:** Rome Statute of the International Criminal Court, Art. 8(2), with the amendments of 2010, 2017 and 2019, and the Elements of Crimes.
- **Case law:** ICC, *Prosecutor v Katanga*, Trial Judgment, 7 March 2014, ICC-01/04-01/07-3436, para. 802; *Prosecutor v Al Mahdi*, Judgment and Sentence, 27 September 2016, ICC-01/12-01/15-171, para. 15; *Prosecutor v Ntaganda*, Trial Judgment, 8 July 2019, ICC-01/04-02/06-2359, paras. 921 and 1136.
- **States:** the UN Treaty Collection for most treaties. The Geneva Conventions, the Additional Protocols, Hague Convention IV, the Geneva Gas Protocol and the Biological Weapons Convention come from Wikipedia's lists of parties. Each source is linked in [states.json](data/states.json). Reservations and declarations are not included, apart from the declaration under Art. 90 of Additional Protocol I.

Always check the depositary before you rely on a State's status.

## Credits and licence

By Kalo Orfali. Inspired by [lean-us-law](https://github.com/lexifina/lean-us-law) and [lean-canadian-law](https://github.com/richardsondx/lean-canadian-law).

Released under the [MIT licence](LICENSE). To cite the project, use [CITATION.cff](CITATION.cff).
