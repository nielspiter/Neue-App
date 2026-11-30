#!/usr/bin/env python3
"""Baut aus docs/branche/soll-tabellen/daten/<App>.txt die Soll-Tabellen:
eine HTML-Seite (alle Apps untereinander), je App eine Markdown-Datei und eine Übersicht.

Aufruf:  python3 qa/soll_tabellen.py            (schreibt nach docs/branche/soll-tabellen/)

Format der Daten-Dateien (eine Zeile je Merkmal, Felder mit " | " getrennt):
  @app, @stand, @nische, @lage (direkt|analog), @text, @punkte, @unserpreis
  @spalte Name | Markt | Sterne | Preise | Warum diese App          (3 bis 5 Stück)
  # Kategorie
  ## Unterkategorie
  Merkmal | Zelle je Konkurrent ... | Soll unserer App | Status | Bemerkung
  @widerspruch Text
Zelle: "3 Notiz" (vorbildlich), "2" (vorhanden), "1" (schwach, beklagt), "0" (fehlt), "?" (nicht belegt).
In der Unterkategorie "Preis" ist die Zelle freier Text.
Status: u umgesetzt · g gebaut, Gerätetest offen · y teilweise / in Arbeit · o geplant, nicht gebaut
        r war nicht geplant, neu aufgenommen · x bewusst nicht
"""
import html
import pathlib
import re
import sys

ROOT = pathlib.Path(__file__).resolve().parent.parent
OUT = ROOT / "docs" / "branche" / "soll-tabellen"
DATA = OUT / "daten"

STATUS = {
    "u": ("Umgesetzt", "Umgesetzt und vom Prüfer belegt"),
    "g": ("Gebaut, Test offen", "Gebaut, am echten iPhone noch nicht geprüft"),
    "y": ("Teilweise", "Teilweise gebaut oder in Arbeit"),
    "o": ("Geplant", "Im Soll-Konzept, noch nicht gebaut"),
    "r": ("Neu aufgenommen", "War bisher nicht einmal geplant; jetzt ins Soll-Konzept übernommen"),
    "x": ("Bewusst nicht", "Mit Begründung weggelassen"),
}
ORDER = "ugyorx"
DOTS = {"3": "●●●", "2": "●●", "1": "●", "0": "–", "?": "k. A."}
FIRST = ["GainPlate", "GainPlate-MacroFactor", "Wiederwert", "Rotstift"]


def parse(path):
    app = {"spalten": [], "kats": [], "wider": [], "datei": path.stem}
    kat = sub = None
    for nr, raw in enumerate(path.read_text(encoding="utf-8").splitlines(), 1):
        line = raw.strip()
        if not line:
            continue
        if line.startswith("@"):
            key, _, val = line[1:].partition(" ")
            val = val.strip()
            if key == "spalte":
                f = [x.strip() for x in val.split("|")]
                if len(f) != 5:
                    sys.exit(f"{path.name}:{nr}: @spalte braucht 5 Felder")
                app["spalten"].append(dict(zip(["name", "markt", "sterne", "preis", "warum"], f)))
            elif key == "widerspruch":
                app["wider"].append(val)
            else:
                app[key] = val
        elif line.startswith("## "):
            sub = {"name": line[3:].strip(), "zeilen": []}
            kat["subs"].append(sub)
        elif line.startswith("# "):
            kat = {"name": line[2:].strip(), "subs": []}
            app["kats"].append(kat)
        else:
            f = [x.strip() for x in line.split("|")]
            n = len(app["spalten"])
            if len(f) == n + 3:
                f.append("")
            if len(f) != n + 4:
                sys.exit(f"{path.name}:{nr}: {len(f)} Felder statt {n + 4}: {line[:60]}")
            if f[n + 2] not in STATUS:
                sys.exit(f"{path.name}:{nr}: unbekannter Status {f[n + 2]!r}")
            sub["zeilen"].append({
                "merkmal": f[0], "zellen": f[1:n + 1], "soll": f[n + 1], "status": f[n + 2],
                "notiz": f[n + 3], "text": sub["name"] == "Preis",
            })
    return app


def rows(app):
    for k in app["kats"]:
        for s in k["subs"]:
            for z in s["zeilen"]:
                yield z


def counts(app):
    c = {k: 0 for k in ORDER}
    for z in rows(app):
        c[z["status"]] += 1
    return c


def cell(z, raw):
    """(Punkte, Notiz) einer Konkurrenz-Zelle."""
    if z["text"]:
        return None, raw
    m = re.match(r"^([0-3?])(?:\s+(.*))?$", raw)
    if not m:
        return None, raw
    return m.group(1), m.group(2) or ""


def slug(name):
    return re.sub(r"[^a-z0-9]+", "-", name.lower()).strip("-")


e = html.escape

CSS = """
/* Aufbau: Kopf mit Lesehilfe, Übersicht aller Apps, dann je App Steckbrief und eine breite Vergleichstabelle. */
:root{
  --bg:#f6f7f5; --panel:#ffffff; --fg:#16201c; --muted:#5d6b64; --line:#d9dfdb; --head:#e9eeeb; --sub:#f1f4f2; --accent:#0f5c4a;
  --s-u-bg:#14532d; --s-u-fg:#ffffff; --s-g-bg:#86d19a; --s-g-fg:#0b2e16; --s-y-bg:#f4d35e; --s-y-fg:#3a2c00;
  --s-o-bg:#f29b4b; --s-o-fg:#3a1a00; --s-r-bg:#d64545; --s-r-fg:#ffffff; --s-x-bg:#c9cfcc; --s-x-fg:#2a302d;
  --own:#eef6f2;
  --font-body:"Inter",system-ui,-apple-system,"Segoe UI",sans-serif; --font-head:"Space Grotesk","Inter",system-ui,sans-serif;
}
@media (prefers-color-scheme: dark){ :root:not([data-theme="light"]){
  --bg:#111715; --panel:#1a2320; --fg:#e8eeea; --muted:#9aa9a1; --line:#2f3b36; --head:#222d29; --sub:#1e2825; --accent:#6fd1b4;
  --s-u-bg:#1f7a45; --s-u-fg:#ffffff; --s-g-bg:#5fae75; --s-g-fg:#06200e; --s-y-bg:#d9b83f; --s-y-fg:#241b00;
  --s-o-bg:#d98236; --s-o-fg:#241000; --s-r-bg:#c63d3d; --s-r-fg:#ffffff; --s-x-bg:#4a5450; --s-x-fg:#e8eeea;
  --own:#1d2b26; color-scheme:dark } }
:root[data-theme="dark"]{
  --bg:#111715; --panel:#1a2320; --fg:#e8eeea; --muted:#9aa9a1; --line:#2f3b36; --head:#222d29; --sub:#1e2825; --accent:#6fd1b4;
  --s-u-bg:#1f7a45; --s-u-fg:#ffffff; --s-g-bg:#5fae75; --s-g-fg:#06200e; --s-y-bg:#d9b83f; --s-y-fg:#241b00;
  --s-o-bg:#d98236; --s-o-fg:#241000; --s-r-bg:#c63d3d; --s-r-fg:#ffffff; --s-x-bg:#4a5450; --s-x-fg:#e8eeea;
  --own:#1d2b26; color-scheme:dark }
body{background:var(--bg);color:var(--fg);font-family:var(--font-body);font-size:15px;line-height:1.5}
.wrap{max-width:1500px;margin:0 auto;padding-block:28px 60px;padding-left:max(16px,env(safe-area-inset-left,0px));padding-right:max(16px,env(safe-area-inset-right,0px));display:flex;flex-direction:column;gap:28px}
h1,h2,h3{font-family:var(--font-head);text-wrap:balance;margin:0;line-height:1.2}
h1{font-size:1.9rem} h2{font-size:1.55rem} h3{font-size:1.05rem}
p{margin:0;max-width:75ch} .muted{color:var(--muted)} a{color:var(--accent)}
.stack{display:flex;flex-direction:column;gap:12px}
.legend{display:flex;flex-wrap:wrap;gap:8px 18px;font-size:.88rem}
.legend span{display:inline-flex;align-items:center;gap:6px}
.pill{display:inline-block;padding:2px 9px;border-radius:999px;font-size:.78rem;font-weight:600;white-space:nowrap}
.s-u{background:var(--s-u-bg);color:var(--s-u-fg)} .s-g{background:var(--s-g-bg);color:var(--s-g-fg)}
.s-y{background:var(--s-y-bg);color:var(--s-y-fg)} .s-o{background:var(--s-o-bg);color:var(--s-o-fg)}
.s-r{background:var(--s-r-bg);color:var(--s-r-fg)} .s-x{background:var(--s-x-bg);color:var(--s-x-fg)}
.scroll{overflow-x:auto;background:var(--panel);border:1px solid var(--line);border-radius:10px}
table{border-collapse:collapse;width:100%;font-size:.86rem}
th,td{border-bottom:1px solid var(--line);padding:7px 10px;text-align:left;vertical-align:top}
thead th{background:var(--head);font-family:var(--font-head);font-size:.86rem;position:sticky;top:0}
thead th small{display:block;font-family:var(--font-body);font-weight:400;color:var(--muted)}
.matrix{min-width:1380px}
.matrix td:first-child,.matrix th:first-child{min-width:210px;font-weight:600}
.matrix .own{background:var(--own);min-width:230px}
.matrix .st{min-width:190px}
tr.kat td{background:var(--accent);color:var(--bg);font-family:var(--font-head);font-weight:700;font-size:.95rem}
tr.sub td{background:var(--sub);font-weight:600;color:var(--muted);text-transform:uppercase;letter-spacing:.05em;font-size:.74rem}
.dots{font-weight:700;letter-spacing:.08em;white-space:nowrap;color:var(--accent)} .dots.none{color:var(--muted);font-weight:400}
.note{display:block;color:var(--muted);font-size:.8rem;margin-top:2px}
.bar{display:flex;height:12px;border-radius:6px;overflow:hidden;min-width:160px;background:var(--line)}
.bar i{display:block;height:100%}
.num{font-variant-numeric:tabular-nums;text-align:right}
.nav{display:flex;flex-wrap:wrap;gap:8px}
.nav a{padding:5px 12px;border:1px solid var(--line);border-radius:999px;background:var(--panel);text-decoration:none;font-weight:600;font-size:.88rem}
section.app{display:flex;flex-direction:column;gap:14px;padding-top:18px;border-top:3px solid var(--accent)}
.facts{display:grid;grid-template-columns:repeat(auto-fit,minmax(240px,1fr));gap:10px 24px}
.facts div{min-width:0} .facts b{display:block;font-size:.76rem;text-transform:uppercase;letter-spacing:.05em;color:var(--muted)}
ul{margin:0;padding-left:20px;max-width:90ch} li{margin-bottom:4px}
@media print{
  :root{--bg:#fff;--panel:#fff;--fg:#111;--muted:#444;--line:#bbb;--head:#e6e6e6;--sub:#f0f0f0;--accent:#0f5c4a;--own:#eef6f2}
  body{font-size:9.5pt} .wrap{max-width:none;padding:0;gap:14px} .scroll{overflow:visible;border:0}
  .matrix{min-width:0;table-layout:fixed;font-size:7.6pt} .matrix td:first-child,.matrix th:first-child,.matrix .own,.matrix .st{min-width:0}
  thead th{position:static} thead{display:table-header-group} tr{break-inside:avoid} section.app{break-before:page} .nav{display:none}
  *{-webkit-print-color-adjust:exact;print-color-adjust:exact}
}
"""


def bar(c):
    total = sum(c.values()) or 1
    return '<div class="bar">' + "".join(
        f'<i style="width:{c[k] * 100 / total:.1f}%;background:var(--s-{k}-bg)"></i>' for k in ORDER if c[k]) + "</div>"


def render_html(apps):
    h = ['<meta name="claude:viewport-fit-sides" content="cover">', "<title>Soll-Tabellen der Apps</title>",
         '<link rel="stylesheet" href="https://fonts.googleapis.com/css2?family=Inter:wght@400;600;700&family=Space+Grotesk:wght@500;700&display=swap">',
         f"<style>{CSS}</style>", '<div class="wrap">']
    stand = max(a.get("stand", "") for a in apps)
    h.append(f'<header class="stack"><h1>Soll-Tabellen: unsere Apps gegen die Branchenführer</h1>'
             f'<p>Je App eine Tabelle. Links stehen die Merkmale, geordnet nach Kategorie und Unterkategorie. '
             f'Daneben die besten Apps der Nische, dann das Soll-Konzept unserer App und rechts in Farbe, wie weit wir sind. '
             f'Stand {e(stand)}, {len(apps)} Tabellen für 27 Apps.</p>'
             '<p class="muted">Grenze der Prüfung: Keine fremde App wurde installiert. Die Urteile stammen aus Store-Texten, '
             'Store-Bildern, Versionshinweisen und Nutzer-Bewertungen. „k. A.“ heißt: dazu gibt es keinen Beleg. '
             'Unser Status ist am Code und an den Berichten des unabhängigen Prüfers abgelesen.</p>'
             '<div class="legend">'
             + "".join(f'<span><b class="pill s-{k}">{e(STATUS[k][0])}</b>{e(STATUS[k][1])}</span>' for k in ORDER)
             + '</div><div class="legend"><span><b class="dots">●●●</b>vorbildlich</span><span><b class="dots">●●</b>vorhanden</span>'
               '<span><b class="dots">●</b>schwach oder von Nutzern beklagt</span><span><b class="dots none">–</b>fehlt</span>'
               '<span><b class="dots none">k. A.</b>nicht belegt</span></div></header>')
    # Übersicht
    h.append('<section class="stack"><h2>Übersicht</h2><div class="scroll"><table><thead><tr><th>App</th><th>Verglichen mit</th>'
             '<th>Stand</th>' + "".join(f'<th class="num">{e(STATUS[k][0])}</th>' for k in ORDER) + '</tr></thead><tbody>')
    for a in apps:
        c = counts(a)
        h.append(f'<tr><td><a href="#{slug(a["app"])}"><b>{e(a["app"])}</b></a><span class="note">{e(a["nische"])}</span></td>'
                 f'<td>{e(", ".join(s["name"] for s in a["spalten"]))}</td><td>{bar(c)}</td>'
                 + "".join(f'<td class="num">{c[k] or ""}</td>' for k in ORDER) + '</tr>')
    h.append('</tbody></table></div><nav class="nav">' + "".join(
        f'<a href="#{slug(a["app"])}">{e(a["app"])}</a>' for a in apps) + '</nav></section>')
    for a in apps:
        n = len(a["spalten"])
        lage = ("Es gibt direkte Konkurrenten." if a.get("lage") == "direkt"
                else "Es gibt keinen direkten Konkurrenten. Verglichen wird mit den nächstähnlichen Top-Apps.")
        h.append(f'<section class="app" id="{slug(a["app"])}"><h2>{e(a["app"])}</h2>'
                 f'<p><b>{e(a["nische"])}.</b> {e(lage)} {e(a.get("text", ""))}</p>'
                 f'<div class="facts"><div><b>Unser Preis</b>{e(a.get("unserpreis", ""))}</div>'
                 f'<div><b>Geprüfte Punktzahl</b>{e(a.get("punkte", "noch keine"))}</div>'
                 f'<div><b>Stand der Merkmale</b>{bar(counts(a))}</div></div>')
        h.append('<h3>Die Vergleichs-Apps</h3><div class="scroll"><table><thead><tr><th>App</th><th>Markt</th><th>Bewertung im Store</th>'
                 '<th>Preise</th><th>Warum diese App</th></tr></thead><tbody>' + "".join(
                     f'<tr><td><b>{e(s["name"])}</b></td><td>{e(s["markt"])}</td><td>{e(s["sterne"])}</td><td>{e(s["preis"])}</td>'
                     f'<td>{e(s["warum"])}</td></tr>' for s in a["spalten"]) + '</tbody></table></div>')
        h.append('<h3>Merkmale im Vergleich</h3><div class="scroll"><table class="matrix"><thead><tr><th>Merkmal</th>' + "".join(
            f'<th>{e(s["name"])}<small>{e(s["markt"])}</small></th>' for s in a["spalten"])
            + '<th class="own">Soll-Konzept unsere App</th><th class="st">Stand bei uns</th></tr></thead><tbody>')
        for k in a["kats"]:
            h.append(f'<tr class="kat"><td colspan="{n + 3}">{e(k["name"])}</td></tr>')
            for s in k["subs"]:
                h.append(f'<tr class="sub"><td colspan="{n + 3}">{e(s["name"])}</td></tr>')
                for z in s["zeilen"]:
                    tds = []
                    for raw in z["zellen"]:
                        p, note = cell(z, raw)
                        if p is None:
                            tds.append(f"<td>{e(note)}</td>")
                        else:
                            cls = "dots none" if p in "0?" else "dots"
                            tds.append(f'<td><span class="{cls}">{DOTS[p]}</span>'
                                       + (f'<span class="note">{e(note)}</span>' if note else "") + "</td>")
                    st = z["status"]
                    h.append(f'<tr><td>{e(z["merkmal"])}</td>{"".join(tds)}<td class="own">{e(z["soll"])}</td>'
                             f'<td class="st"><b class="pill s-{st}">{e(STATUS[st][0])}</b>'
                             + (f'<span class="note">{e(z["notiz"])}</span>' if z["notiz"] else "") + "</td></tr>")
        h.append("</tbody></table></div>")
        if a["wider"]:
            h.append('<h3>Wo sich Stärken widersprechen und wie wir gewählt haben</h3><ul>' + "".join(
                f"<li>{e(w)}</li>" for w in a["wider"]) + "</ul>")
        offen = [z for z in rows(a) if z["status"] in "or"]
        if offen:
            h.append('<h3>Noch zu bauen</h3><ul>' + "".join(
                f'<li><b class="pill s-{z["status"]}">{e(STATUS[z["status"]][0])}</b> {e(z["merkmal"])}: {e(z["soll"])}</li>'
                for z in sorted(offen, key=lambda z: z["status"], reverse=True)) + "</ul>")
        h.append("</section>")
    h.append("</div>")
    return "\n".join(h)


def md_cell(z, raw):
    p, note = cell(z, raw)
    if p is None:
        return note
    return (DOTS[p] + (" " + note if note else "")).replace("|", "/")


def render_md(a):
    n = len(a["spalten"])
    L = [f"# Soll-Tabelle: {a['app']}", "",
         f"Stand {a.get('stand', '')} · erzeugt aus `daten/{a['datei']}.txt` mit `qa/soll_tabellen.py` (nicht von Hand ändern).", "",
         f"**Nische:** {a['nische']}", "", a.get("text", ""), "",
         f"**Unser Preis:** {a.get('unserpreis', '')} · **Geprüfte Punktzahl:** {a.get('punkte', 'noch keine')}", "",
         "Zeichen: ●●● vorbildlich · ●● vorhanden · ● schwach oder beklagt · – fehlt · k. A. nicht belegt.", "",
         "## Vergleichs-Apps", "", "| App | Markt | Bewertung | Preise | Warum |", "|---|---|---|---|---|"]
    L += [f"| {s['name']} | {s['markt']} | {s['sterne']} | {s['preis']} | {s['warum']} |" for s in a["spalten"]]
    for k in a["kats"]:
        L += ["", f"## {k['name']}", "", "| Unterkategorie | Merkmal | " + " | ".join(s["name"] for s in a["spalten"])
              + " | Soll unsere App | Stand | Bemerkung |", "|" + "---|" * (n + 5)]
        for s in k["subs"]:
            for z in s["zeilen"]:
                L.append(f"| {s['name']} | {z['merkmal']} | " + " | ".join(md_cell(z, c) for c in z["zellen"])
                         + f" | {z['soll']} | **{STATUS[z['status']][0]}** | {z['notiz']} |")
    if a["wider"]:
        L += ["", "## Widersprüche und Auswahl", ""] + [f"- {w}" for w in a["wider"]]
    return "\n".join(L) + "\n"


def main():
    files = sorted(DATA.glob("*.txt"), key=lambda p: (FIRST.index(p.stem) if p.stem in FIRST else 99, p.stem))
    apps = [parse(p) for p in files]
    (OUT / "soll-tabellen.html").write_text(render_html(apps), encoding="utf-8")
    idx = ["# Soll-Tabellen gegen die Branchenführer", "",
           "Je App eine Tabelle: Merkmale (Kategorie, Unterkategorie) gegen die besten Apps der Nische, das Soll-Konzept",
           "unserer App und der Stand der Umsetzung. Daten in `daten/<App>.txt`, erzeugt mit `python3 qa/soll_tabellen.py`.", "",
           "| App | Verglichen mit | " + " | ".join(STATUS[k][0] for k in ORDER) + " |", "|---|---|" + "---|" * len(ORDER)]
    for a in apps:
        (OUT / f"{a['datei']}.md").write_text(render_md(a), encoding="utf-8")
        c = counts(a)
        idx.append(f"| [{a['app']}]({a['datei']}.md) | {', '.join(s['name'] for s in a['spalten'])} | "
                   + " | ".join(str(c[k]) for k in ORDER) + " |")
    (OUT / "README.md").write_text("\n".join(idx) + "\n", encoding="utf-8")
    print(f"{len(apps)} Apps:", ", ".join(f"{a['app']} {counts(a)}" for a in apps))


if __name__ == "__main__":
    main()
