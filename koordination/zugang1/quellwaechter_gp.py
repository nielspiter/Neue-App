#!/usr/bin/env python3
"""Erweiterung zu quellwaechter.py fuer GainPlate-artige Tests: erkennt jede Hilfsfunktion `func NAME(_ x: String)`,
die per #filePath eine Datei liest, und spielt nach:
  let v = try NAME("Pfad") / try XCTUnwrap(try NAME("Pfad"))   + XCTAssertTrue/False(v[.lowercased()].contains("…"))
  XCTAssertTrue/False(try NAME("Pfad")[.lowercased()].contains("…"))   (direkt, ohne Variable)
Aufruf: quellwaechter_gp.py <git-ref> <App>"""
import re, subprocess, sys
ref, app = sys.argv[1], sys.argv[2]
root = f"Apps/{app}"
def git(*a): return subprocess.run(["git", *a], capture_output=True, text=True).stdout
files = [f for f in git("ls-tree", "-r", "--name-only", ref, root).split("\n") if f.endswith(".swift")]
cache = {}
def show(p):
    if p not in cache: cache[p] = git("show", f"{ref}:{p}")
    return cache[p]
lit = r'"((?:\\.|[^"\\])*)"'
def unescape(s): return re.sub(r'\\(.)', lambda m: {"n": "\n", "t": "\t"}.get(m.group(1), m.group(1)), s)
hits, checked, skipped = [], 0, 0
perfile = {}
for f in sorted(x for x in files if x.startswith(f"{root}/Tests/")):
    src = show(f)
    helpers = {}
    for m in re.finditer(r"func (\w+)\(_ \w+: String\)[^{]*\{(.*?)\n    \}", src, re.S):
        body = m.group(2)
        if "contentsOf" not in body or "#filePath" not in src: continue
        if "Localizable" in body or "NSDictionary" in body: continue
        helpers[m.group(1)] = f"{root}/Sources/" if re.search(r'"Sources"|sourcesURL|sources\.append|Sources/', body) else f"{root}/"
    if "#filePath" not in src: continue
    names = "|".join(map(re.escape, helpers)) or "NOHELPER_"
    for fm in re.finditer(r"func (test\w*)\(\)(.*?)(?=\n    (?:@\w+\s+)?(?:private |static )*func |\n}\s*$)", src, re.S):
        name, body = fm.group(1), fm.group(2)
        vars_ = {}
        for vm in re.finditer(r"let (\w+)(?:: String)? = (?:try XCTUnwrap\()?try (" + names + r")\(" + lit + r"\)", body):
            vars_[vm.group(1)] = show(helpers[vm.group(2)] + unescape(vm.group(3)))
        # inline: let u = <...>.appendingPathComponent("a")...; let t = try String(contentsOf: u ...) / contentsOf: <chain>
        urls = {}
        def chainpath(expr):
            base = ""
            m0 = re.match(r"\s*(\w+)\.appendingPathComponent", expr)
            if m0 and m0.group(1) in urls: base = urls[m0.group(1)]
            parts = re.findall(r'appendingPathComponent\(' + lit + r'\)', expr)
            if not parts: return None
            return (base + "/" if base else "") + "/".join(unescape(x) for x in parts)
        for um in re.finditer(r"let (\w+)(?:: URL)? = ([^\n]*appendingPathComponent[^\n]*)", body):
            cp = chainpath(um.group(2))
            if cp and "\\(" not in um.group(2): urls[um.group(1)] = cp
        for tm in re.finditer(r"let (\w+)(?:: String)? = try String\(contentsOf: ([^,\n]*)", body):
            e = tm.group(2).strip()
            path = urls.get(e) if re.fullmatch(r"\w+", e) else chainpath(e)
            if path and "\\(" not in e: vars_[tm.group(1)] = show(f"{root}/" + path)
        pat = r"XCTAssert(True|False)\((?:try )?(?:(\w+)|(" + names + r")\(" + lit + r"\))(\.lowercased\(\))?\.contains\(" + lit + r"\)\s*[,)]"
        for am in re.finditer(pat, body):
            kind, var, h, path, lower, needle = am.groups()
            text = vars_.get(var) if var else show(helpers[h] + unescape(path))
            if text is None or var in helpers: continue
            if not text or "\\(" in needle: skipped += 1; continue
            checked += 1; perfile[f.split("/")[-1]] = perfile.get(f.split("/")[-1], 0) + 1
            if lower: text = text.lower()
            if (unescape(needle) in text) != (kind == "True"):
                hits.append(f"{f.split('/')[-1]}.{name}: XCTAssert{kind}({var or h+'(…)'}{lower or ''}.contains(\"{needle[:70]}\"))")
import os
if os.environ.get("DBG"): print(perfile)
for h in hits: print(h)
print(f"nachgespielt {checked} Pruefstellen (uebersprungen {skipped}, Datei fehlt/Interpolation) auf {ref}: Treffer {len(hits)}")
