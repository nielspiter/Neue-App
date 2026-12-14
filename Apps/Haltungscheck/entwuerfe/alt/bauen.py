#!/usr/bin/env python3
"""Baut entwuerfe/auswahl.html aus satz-a.html, satz-b.html und rangliste.json (Platz 1-4 je Bildschirm)."""
import json, re, html, pathlib

D = pathlib.Path(__file__).parent
a = (D / "satz-a.html").read_text()
b = (D / "satz-b.html").read_text()
rang = json.loads((D / "rangliste.json").read_text())


def style(frag):
    return "\n".join(re.findall(r"<style>(.*?)</style>", frag, re.S))


def frames(frag, cls):
    """Liefert {id: (desc, outerHTML)} für jeden .frame (Tiefe über div-Zählung)."""
    out = {}
    for m in re.finditer(r'<div class="frame"[^>]*data-id="([^"]+)"[^>]*>', frag):
        start, depth, i = m.start(), 0, m.start()
        for t in re.finditer(r"<div\b|</div>", frag[start:]):
            depth += 1 if t.group(0) != "</div>" else -1
            if depth == 0:
                i = start + t.end()
                break
        tag = m.group(0)
        d = re.search(r'data-desc="([^"]*)"', tag)
        out[m.group(1)] = (html.unescape(d.group(1)) if d else "", f'<div class="{cls}">{frag[start:i]}</div>')
    return out


F = {**frames(a, "sa"), **frames(b, "sb")}

secs = []
for n, s in enumerate(rang["bildschirme"], 1):
    cards = []
    for p, e in enumerate(s["plaetze"], 1):
        desc, fr = F[e["id"]]
        satz = "Satz A · dieser Chat" if "-A" in e["id"] else "Satz B · zweites Modell, unabhängig"
        cards.append(
            f'<article class="x-card{" x-win" if p == 1 else ""}"><div class="x-pl">Platz {p}</div>'
            f'<div class="x-shot"><div class="x-scale">{fr}</div></div>'
            f'<h3>{e["id"]}</h3><p class="x-satz">{satz}</p><p>{html.escape(e["grund"])}</p></article>'
        )
    secs.append(
        f'<section class="x-band" id="b{n}"><h2>{n} · {html.escape(s["name"])}</h2>'
        f'<p class="x-lead">{html.escape(s["frage"])}</p><div class="x-row">{"".join(cards)}</div></section>'
    )

page = (D / "rahmen.html").read_text()
page = page.replace("/*FRAMES_CSS*/", style(a) + "\n" + style(b)).replace("<!--SECTIONS-->", "\n".join(secs))
(D / "auswahl.html").write_text(page)
print("auswahl.html", len(page))
