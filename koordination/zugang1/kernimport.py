#!/usr/bin/env python3
"""Findet Dateien einer App (Tests und Quellen), die oeffentliche Namen des Kerns nutzen, ohne PhotoCore zu importieren.
Aufruf: kernimport.py <git-ref> <App> [nur-gegen-ref]"""
import subprocess, re, sys
ref, app = sys.argv[1], sys.argv[2]
base = sys.argv[3] if len(sys.argv) > 3 else None
def git(*a): return subprocess.run(["git", *a], capture_output=True, text=True).stdout
core = [f for f in git("ls-tree", "-r", "--name-only", ref, "Packages/PhotoCore/Sources").split("\n") if f.endswith(".swift")]
names = set()
for f in core:
    for m in re.finditer(r"^\s*public\s+(?:final\s+)?(?:enum|struct|class|protocol|actor|typealias)\s+(\w+)", git("show", f"{ref}:{f}"), re.M):
        names.add(m.group(1))
if base:
    files = [f for f in git("diff", "--name-only", base, ref, "--", f"Apps/{app}").split("\n") if f.endswith(".swift")]
else:
    files = [f for f in git("ls-tree", "-r", "--name-only", ref, f"Apps/{app}").split("\n") if f.endswith(".swift")]
# Namen, die die App selbst definiert (Schatten), nicht melden
own = set()
for f in git("ls-tree", "-r", "--name-only", ref, f"Apps/{app}").split("\n"):
    if f.endswith(".swift"):
        for m in re.finditer(r"^\s*(?:private\s+|fileprivate\s+|public\s+|internal\s+)?(?:final\s+)?(?:enum|struct|class|protocol|actor|typealias)\s+(\w+)", git("show", f"{ref}:{f}"), re.M):
            own.add(m.group(1))
bad = 0
for f in files:
    src = git("show", f"{ref}:{f}")
    if not src or re.search(r"^\s*(@testable\s+)?import\s+PhotoCore", src, re.M): continue
    code = re.sub(r'"(?:\\.|[^"\\])*"', '""', re.sub(r"//.*", "", src))
    used = sorted(n for n in names - own if re.search(r"(?<![\w.])" + re.escape(n) + r"\b(?=[.(<\[ ])", code))
    if used:
        bad += 1; print(f"{f}: nutzt ohne import PhotoCore: {', '.join(used[:12])}")
print(f"geprueft {len(files)} Dateien, auffaellig {bad}")
