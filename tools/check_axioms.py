"""Fail if a theorem rests on `sorry`, `native_decide` or an added axiom.

    python tools/check_axioms.py     run it after `lake build`
"""
import re
import subprocess
import sys
import tempfile
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
ALLOWED = {"propext", "Quot.sound", "Classical.choice"}


def theorems():
    for path in sorted((ROOT / "LeanIHL").rglob("*.lean")):
        source = path.read_text(encoding="utf-8")
        names = re.findall(r"^\s*(?:private |protected )*theorem\s+(\S+)", source, re.M)
        if names:
            space = re.search(r"^namespace\s+(\S+)", source, re.M).group(1)
            yield from (f"{space}.{name}" for name in names)


def main():
    names = list(theorems())
    with tempfile.TemporaryDirectory() as folder:
        script = Path(folder) / "Axioms.lean"
        script.write_text("import LeanIHL\n" + "".join(f"#print axioms {n}\n" for n in names), encoding="utf-8")
        run = subprocess.run(["lake", "env", "lean", str(script)], cwd=ROOT,
                             capture_output=True, text=True, encoding="utf-8")
    if run.returncode:
        sys.exit(run.stdout + run.stderr)
    reports = run.stdout.count("does not depend on any axioms")
    for found in re.findall(r"depends on axioms: \[(.*?)\]", run.stdout, re.S):
        reports += 1
        extra = {a.strip() for a in found.split(",")} - ALLOWED
        if extra:
            sys.exit(f"Not allowed: {', '.join(sorted(extra))}\n{run.stdout}")
    if not names or reports != len(names):
        sys.exit(f"Expected {len(names)} reports, got {reports}.\n{run.stdout}")
    print(f"Checked {len(names)} theorems: only Lean's standard axioms.")


if __name__ == "__main__":
    main()
