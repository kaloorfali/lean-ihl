"""Look things up in the data.

    python tools/query.py rule 14      one customary rule and its war crimes
    python tools/query.py crime b.iv   one war crime and the rules it reaches
    python tools/query.py gaps niac    prohibitions without a war crime
    python tools/query.py state SWE    the treaties a State is party to
    python tools/query.py shared SWE USA
"""
import json
import sys
from pathlib import Path

DATA = Path(__file__).resolve().parent.parent / "data"


def load(name):
    return json.loads((DATA / f"{name}.json").read_text(encoding="utf-8"))


def pick(rows, key, value):
    for r in rows:
        if r[key] == value:
            return r
    sys.exit(f"Not found: {value}")


def show_rule(n):
    r = pick(load("customary-rules"), "rule", int(n))
    titles = {t["id"]: t["title"] for t in load("treaties")}
    crimes = {c["id"]: c["label"] for c in load("war-crimes")}
    print(f"Rule {r['rule']}: {r['topic']}\nApplies: {r['scope']}")
    for p in r["parallels"]:
        print(f"  {titles[p['treaty']]}, Art. {p['article']}")
    for e in load("coverage"):
        if e["rule"] == r["rule"]:
            print(f"War crimes, {e['conflict'].upper()}: {e['coverage']}")
            for c in e["crimes"]:
                print(f"  {cite(c)} {crimes[c]}")
            if e["note"]:
                print(f"  {e['note']}")


def cite(crime):
    a, b = crime.split(".")
    return f"Art. 8(2)({a})({b})"


def show_crime(i):
    c = pick(load("war-crimes"), "id", i)
    topics = {r["rule"]: r["topic"] for r in load("customary-rules")}
    added = f", added in {c['amendment']}" if c["amendment"] else ""
    print(f"{cite(i)} {c['label']} ({c['conflict'].upper()}{added})")
    for e in load("coverage"):
        if i in e["crimes"]:
            print(f"  Rule {e['rule']}: {topics[e['rule']]} ({e['coverage']})")


def show_gaps(conflict):
    if conflict not in ("iac", "niac"):
        sys.exit("Use iac or niac.")
    rules = {r["rule"]: r for r in load("customary-rules")}
    for e in load("coverage"):
        if e["conflict"] == conflict and e["coverage"] == "none":
            r = rules[e["rule"]]
            arguable = conflict == "niac" and r["scope"] == "iac-arguably-niac"
            print(f"Rule {r['rule']}: {r['topic']}{' (rule arguably applies)' if arguable else ''}")


def show_states(*codes):
    d = load("states")
    found = [pick(d["states"], "iso3", c.upper()) for c in codes]
    print(" and ".join(s["name"] for s in found) + f", status on {d['asOf']}")
    for t, info in d["treaties"].items():
        if all(t in s["parties"] for s in found):
            print(f"  {info['title']}")
    for w in d["pendingWithdrawals"]:
        if w["iso3"] in [s["iso3"] for s in found]:
            print(f"  Note: {w['iso3']} leaves {d['treaties'][w['treaty']]['title']} on {w['effective']}")


COMMANDS = {"rule": (show_rule, 1), "crime": (show_crime, 1), "gaps": (show_gaps, 1),
            "state": (show_states, 1), "shared": (show_states, 2)}

if __name__ == "__main__":
    if hasattr(sys.stdout, "reconfigure"):
        sys.stdout.reconfigure(encoding="utf-8")
    cmd, args = (sys.argv[1] if len(sys.argv) > 1 else ""), sys.argv[2:]
    if cmd not in COMMANDS or len(args) != COMMANDS[cmd][1]:
        sys.exit(__doc__)
    COMMANDS[cmd][0](*args)
