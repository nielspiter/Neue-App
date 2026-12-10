#!/usr/bin/env python3
"""Spielt Quelltext-Wächter einer App ohne Mac nach (nur git, liest nichts außerhalb des Repos, schreibt nichts).
Aufruf: quellwaechter.py <git-ref> <App>

Nachgebaut:
  1. DataSheetTests.testNoOtherSendPathInSources, Teil „Neu bewerten“: Zeilen mit „.reanalyze“ und „onCorrect(“ in Sources/.
  2. Einfache Fälle in Tests/*.swift: `let x = try read("Pfad")` / `try source("Pfad")` (auch in XCTUnwrap) und danach
     `XCTAssertTrue/False(x.contains("…"))` bzw. `x.lowercased().contains("…")` in derselben Testfunktion.
Nicht nachgebaut: alles mit Variablen, Schleifen, mehrzeiligen Literalen, Zählungen.
"""
import re, subprocess, sys

ref, app = sys.argv[1], sys.argv[2]
root = f"Apps/{app}"

def git(*a):
    return subprocess.run(["git", *a], capture_output=True, text=True).stdout

files = [f for f in git("ls-tree", "-r", "--name-only", ref, root).split("\n") if f.endswith(".swift")]
def show(path):
    return git("show", f"{ref}:{path}")

hits = []

# 1. Neu bewerten nur aus dem Korrektur-Blatt (DataSheetTests)
reanalyze, corrections = [], []
for f in sorted(x for x in files if x.startswith(f"{root}/Sources/")):
    lines = show(f).split("\n")
    for i, line in enumerate(lines):
        if line.strip().startswith("//"):
            continue
        around = "\n".join(lines[max(0, i - 3):i + 1])
        if "onCorrect(" in line:
            corrections.append("CorrectionSheet" if "CorrectionSheet(" in around else f"{f}:{i + 1}")
        if ".reanalyze" in line:
            reanalyze.append(line.strip())
if reanalyze != ["onCorrect: scan.reanalyze,"]:
    hits.append(f"DataSheetTests.testNoOtherSendPathInSources: .reanalyze-Zeilen {reanalyze}")
if corrections != ["CorrectionSheet"]:
    hits.append(f"DataSheetTests.testNoOtherSendPathInSources: onCorrect-Stellen {corrections}")

# 2. Einfache contains-Wächter
lit = r'"((?:\\.|[^"\\])*)"'
def unescape(s):
    return re.sub(r'\\(.)', lambda m: {"n": "\n", "t": "\t"}.get(m.group(1), m.group(1)), s)

for f in sorted(x for x in files if x.startswith(f"{root}/Tests/")):
    src = show(f)
    helpers = {}
    for m in re.finditer(r"func (read|source)\(_ \w+: String\)[^{]*\{(.{0,400})", src, re.S):
        body = m.group(2)
        helpers[m.group(1)] = f"{root}/Sources/" if "sources.appendingPathComponent" in body else f"{root}/"
    if not helpers:
        continue
    for fm in re.finditer(r"func (test\w*)\(\)(.*?)(?=\n    func |\n}\s*$)", src, re.S):
        name, body = fm.group(1), fm.group(2)
        vars_ = {}
        for vm in re.finditer(r"let (\w+) = (?:try XCTUnwrap\()?try (read|source)\(" + lit + r"\)", body):
            base = helpers.get(vm.group(2))
            if base:
                vars_[vm.group(1)] = show(base + unescape(vm.group(3)))
        # Nur die einfache Form: das contains(...) ist die ganze Bedingung (danach „)“ oder „, Meldung“), kein ||, kein \\(…).
        for am in re.finditer(r"XCTAssert(True|False)\((\w+)(\.lowercased\(\))?\.contains\(" + lit + r"\)\s*[,)]", body):
            kind, var, lower, needle = am.groups()
            if var not in vars_ or not vars_[var] or "\\(" in needle:
                continue
            text = vars_[var].lower() if lower else vars_[var]
            found = unescape(needle) in text
            if found != (kind == "True"):
                hits.append(f"{f.split('/')[-1]}.{name}: XCTAssert{kind}({var}{lower or ''}.contains(\"{needle[:60]}\"))")

for h in hits:
    print(h)
print(f"Wächter nachgespielt auf {ref}: Treffer {len(hits)}")
