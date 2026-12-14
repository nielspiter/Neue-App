# Erzeugt auswahl.html (python3 gen.py). Statisches HTML, Stilwechsel per Inline-Script.
import os, html, json
from gen_stile import STILE, FONTS, ICONS, CSS
from gen_screens_a import S1, S2, S3
from gen_screens_b import S4, S5, S6, S7

W = os.path.dirname(os.path.abspath(__file__))
SCREENS = [("1", "fristen", "Fristen (Start)", S1), ("2", "pruefen", "Prüfen-Ergebnis nach Foto einer Bordkarte", S2),
           ("3", "verfahren", "Verfahren-Katalog (Verbandsklagen)", S3), ("4", "fall", "Fall-Detail mit kopierfertigem Anschreiben", S4),
           ("5", "akten", "Akten / Rückhol-Konto", S5), ("6", "bezahlen", "Bezahlseite", S6), ("7", "ich", "Ich / Profil", S7)]
BEGR = {
 "1": "Empfehlung: Die eine nächste Frist ist die Hauptaufgabe; Stempel + Tage-Lineal zeigen sie in 1 Sekunde, zwei Knöpfe erledigen sie. Markenzeichen: Frist-Stempel mit Tage-Lineal und Provisions-Zeile.",
 "2": "Empfehlung: ehrlichster Aufbau – fester Betrag mit Bedingung, Rechenweg, Sicherheit und Quelle auf einem Blick; nie „Ihnen stehen zu“.",
 "3": "Empfehlung: Register ordnet nach Klage-Art (wann gibt es Geld?), zeigt Verband, Gericht, Spanne und Quelle und sagt, dass Eintragen beim Amt kostenlos ist.",
 "4": "Empfehlung: Die Arbeit ist fertig erledigt (Text mit markierten Angaben), der Fristenweg zeigt, was danach kommt; nichts wird für den Nutzer eingereicht.",
 "5": "Empfehlung: Rückhol-Lineal zeigt zurückgeholt/offen/abgelehnt in Euro ohne Ring; Kontozeilen sind lesbarer als Logo-Karten.",
 "6": "Empfehlung: Gebührenzettel mit Durchschlag – jeder Posten mit Betrag, Gratis-Umfang offen, beide Preise gleich groß, Provision 0,00 € doppelt unterstrichen, Gratis-Weg gleichwertig – erfüllt „ehrliche Bezahlseite“.",
 "7": "Empfehlung: Sprache und Land sofort, dazu ein prüfbarer Vermerk, was auf dem Gerät liegt, und wer die App macht (Impressum, keine Kanzlei, kein Inkasso) – das Gegenteil von Konto + Bankverbindung.",
}

def esc(t): return html.escape(t, quote=True)

out = [f'''<!doctype html><html lang="de"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1">
<title>Mitklage – Entwürfe</title><link rel="preconnect" href="https://fonts.gstatic.com" crossorigin><link rel="stylesheet" href="{FONTS}">
<style>:root{{{";".join(f"{k}:{v}" for k,v in STILE[0]["vars"].items())}}}{CSS}</style></head><body>{ICONS}<div class="page">
<h1>Mitklage · Entwürfe</h1>
<p class="lead">Sammelklagen &amp; Fahrgastrechte. Stand 14.12.2026. Oben ein Grunddesign wählen – alle Bildschirme färben sich um. Je Bildschirm: Variante 1 zeichnet den Marktführer (Catch/Settlemate) in Graustufen nach und wird nie gebaut; Varianten 2–5 sind eigene Entwürfe, eine davon ist die Empfehlung. Beispieldaten: Flug LH 1172, ICE 597, drei Verbandsklagen. Bewertung: bewertung.md.</p>
<h2>Grunddesign wählen</h2><div class="stile">''']
for i, s in enumerate(STILE):
    v = s["vars"]
    sw = "".join(f'<i style="background:{v[k]}"></i>' for k in ["--bg", "--card", "--fg", "--ac", "--ac2", "--bad"])
    badge = '<span class="badge">Empfehlung</span>' if s["marke"] else ""
    out.append(f'''<button class="stil" data-stil="{i}" aria-pressed="{str(i==0).lower()}"><b style="font-family:{v["--font-head"]}">{i+1} · {esc(s["name"])}{badge}</b>
<div class="sw">{sw}</div><div style="font-family:{v["--font"]};font-size:14px"><b style="font:inherit;font-weight:700;display:inline">Schrift:</b> {esc(s["fonts"])}</div>
<small><b style="font:inherit;font-weight:700;display:inline">Inspiration:</b> {esc(s["insp"])}</small><small>{esc(s["eigen"])}</small><small><b style="font:inherit;font-weight:700;display:inline">Form:</b> {esc(s["form"])}</small></button>''')
out.append('''</div><p class="lead" style="margin-top:14px"><b>Empfehlung: Eingangsstempel.</b> Mitklage ist ein Werkzeug für Fristen und Ansprüche; der Posteingangsstempel ist genau das Zeichen, mit dem Behörden Fristen festhalten. Aktengrau mit Stempelblau-Violett ist ruhig, gut lesbar bei Tageslicht, wirkt amtlich-seriös statt werblich und ist im Stilregister frei (keine App mit Oswald/PT Sans, kein Stempelstil auf grauem Aktenpapier). Fahrplanaushang ist stark, passt aber nur zur Bahn; Gerichtsreportage ist textlastig; Hängeregister ist ruhig, aber weniger markant; Nachtbriefkasten ist dunkel und eignet sich als Dunkel-Fassung.</p>''')
for nr, key, title, vs in SCREENS:
    out.append(f'<h2>{nr} · {esc(title)}</h2><p class="lead">{esc(BEGR[nr])}</p><div class="row">')
    for j, (name, diff, marke, ph) in enumerate(vs):
        mk = {"marktfuehrer": '<span class="mk m">So macht es der Marktführer · wird nie gebaut</span>', "empfehlung": '<span class="mk e">Empfehlung</span>'}.get(marke, f'<span class="mk">Variante {j+1}</span>')
        ph = ph.replace('id=""', f'id="p{nr}-{j+1}"', 1)
        out.append(f'<div class="var">{ph}<div class="cap">{mk}<b>{j+1}. {esc(name)}</b>{esc(diff)}</div></div>')
    out.append('</div>')
js = "const S=" + json.dumps([s["vars"] for s in STILE], ensure_ascii=False) + ";"
out.append(f'''</div><script>{js}
document.querySelectorAll(".stil").forEach(b=>b.addEventListener("click",()=>{{const v=S[+b.dataset.stil];for(const k in v)document.documentElement.style.setProperty(k,v[k]);document.querySelectorAll(".stil").forEach(x=>x.setAttribute("aria-pressed",x===b));}}));
const q=new URLSearchParams(location.search).get("stil");if(q)document.querySelector('.stil[data-stil="'+q+'"]').click();
</script></body></html>''')
open(os.path.join(W, "auswahl.html"), "w").write("".join(out))
print("ok", sum(len(x) for x in out))
