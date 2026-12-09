import json, os, sys, datetime
BASE = "/tmp/claude-0/s/077261698456/scratchpad/wwvar"
ROOT = BASE + "/project"
V = json.load(open(BASE + "/variants.json"))
HH = {"Start":600,"Name":600,"Zuordnung":600,"Anzeige":660,"Nachher":660,"Einnahmen":640,"Profil":700,"Boerse":620}
A = "#5B3DF5"; TX = "#15131C"; MU = "#6B6B70"; LINE = "#ECEAF2"
PAGE_H = int(sys.argv[1]) if len(sys.argv) > 1 else 9000
SEC = [
 ("Start","1 · Startbildschirm","Oben „Wiederwert“ als Logo, darunter die Übersicht mit Zahlen, darunter der Ablauf Schritt für Schritt. Sechs Formen. Reiter und Überschrift heißen hier noch „Stapel“, die Namen kommen im nächsten Abschnitt."),
 ("Name","2 · Neuer Name statt „Stapel“","Derselbe Bildschirm mit sechs verschiedenen Namen, im Reiter unten und in der Überschrift."),
 ("Zuordnung","3 · Welche Sache auf welche Börse","Alle auf alle oder je Sache einzeln, danach ein klares OK. Beispiel mit sechs Sachen und vier Börsen."),
 ("Anzeige","4 · Anzeige je Börse prüfen und ändern","Die App schlägt Titel, Text und die weiteren Felder vor, Sie ändern, was Sie wollen, und bestätigen. Wichtig beim Preis: Platz 1 und 4 zeigen einen „Empfohlenen Preis“, wie Sie es im Video wünschen. Platz 2, 3 und 5 zeigen nur eine grobe Orientierung, den Preis tragen Sie selbst ein. So ist es heute, weil die Preis-Orientierung im Test nur bei 6 von 20 Teilen stimmte. Das müssen Sie entscheiden."),
 ("Nachher","5 · Nach dem Übergeben: Stand und Ändern","Je Börse steht der Stand und woher die App ihn weiß. Ändern geht jederzeit. Bei eBay könnte die App die Anzeige selbst aktualisieren, bei den anderen Börsen öffnet sie die Börse und hält die Änderung zum Einfügen bereit."),
 ("Einnahmen","6 · Einnahmen neu","Eine interessantere Rechnung, ohne Sparziel. Bei jeder Zahl steht, woher sie kommt."),
 ("Profil","7 · Profil mit Börsen","Oben die Börsen mit ehrlichem Zustand. Nicht mehr drin: Sparziel, Abend-Runde, Begrüßung neu starten."),
 ("Boerse","8 · Feste Angaben je Börse","Alles, was immer gleich bleibt, zum Beispiel immer Versand mit DHL. Hier am Beispiel Kleinanzeigen. Die Reihenfolge der Felder richtet sich später nach dem echten Formular der Börse."),
]
def phone(key, e):
    h = HH[key]; first = e["rank"] == 1
    return f'''<div style="width: 272px; display: flex; flex-direction: column; gap: 8px">
<div style="display: flex; align-items: center; gap: 8px; min-height: 36px"><div style="flex-shrink: 0; padding: 3px 9px; border-radius: 10px; background: {A if first else "#FFFFFF"}; border: 1px solid {A}; color: {"#FFFFFF" if first else TX}; font-size: 12px; font-weight: 800; white-space: nowrap">Platz {e["rank"]}</div><div style="font-size: 14px; font-weight: 700; color: {TX}">{e["name"]}</div></div>
<div style="position: relative; width: 272px; height: {h+12}px; border-radius: 34px; border: 6px solid #2A2833; background: #000000; overflow: hidden; box-sizing: border-box">{e["html"]}</div>
<div style="font-size: 12px; color: {MU}; line-height: 1.45">{e["desc"]}</div>
</div>'''
nav = "".join(f'<a href="#w-{k.lower()}" style="text-decoration: none; padding: 12px 16px; border-radius: 12px; border: 1px solid {LINE}; background: #FFFFFF; font-size: 16px; font-weight: 700; color: {A}">{t}</a>' for k,t,_ in SEC)
secs = ""
for k,t,sub in SEC:
    items = "".join(f'<div style="zoom: {{{{z}}}}">{phone(k,e)}</div>' for e in sorted(V[k], key=lambda x: x["rank"]))
    secs += f'<section id="w-{k.lower()}" style="display: flex; flex-direction: column; gap: 14px; padding-top: 12px"><h2 style="margin: 0; font-size: 26px; font-weight: 800; letter-spacing: -0.3px">{t}</h2><p style="margin: 0; font-size: 16px; color: {MU}; line-height: 1.5">{sub}</p><div style="display: flex; flex-wrap: wrap; gap: 36px 28px; justify-content: center">{items}</div><a href="#w-oben" style="align-self: center; font-size: 15px; font-weight: 700; padding: 12px 16px">Nach oben</a></section>'
title = "Wiederwert: Entwürfe nach Ihrem Video"
intro = "37 Entwürfe in Handy-Größe für acht Bildschirme, nach Ihrem Video vom 9. Dezember. Platz 1 ist jeweils die Empfehlung. Alle Zahlen und Sachen sind Beispiele. Wichtig: „Verbunden“ und „laut eBay“ zeigen, wie es mit einer eBay-Verbindung aussehen würde. Die gibt es heute noch nicht, sie braucht ein Entwicklerkonto in Ihrem Namen und damit Ihr Ja. Bei Kleinanzeigen, Vinted und willhaben bleibt es bei der Übergabe von Hand, weil diese Börsen keinen Zugang für Apps anbieten."
html = f'''<!doctype html>
<html lang="de">
<head>
<meta charset="utf-8">
<title>{title}</title>
<script src="./support.js"></script>
</head>
<body>
<x-dc>
<helmet>
<link rel="stylesheet" href="https://fonts.googleapis.com/css2?family=Inter:wght@400;500;600;700;800&amp;display=swap">
<style>
body{{margin:0;background:#FFFFFF}}
a{{color:{A}}}a:hover{{color:#3B22B8}}
</style>
</helmet>
<div id="w-oben" style="box-sizing: border-box; max-width: 1400px; margin: 0 auto; padding: 20px 12px 60px; background: #FFFFFF; font-family: Inter, system-ui, sans-serif; color: {TX}; display: flex; flex-direction: column; gap: 28px">
<div style="display: flex; flex-direction: column; gap: 10px">
<h1 style="margin: 0; font-size: 30px; font-weight: 800; letter-spacing: -0.5px">{title}</h1>
<p style="margin: 0; font-size: 16px; color: {MU}; line-height: 1.5">{intro}</p>
<div style="display: flex; flex-wrap: wrap; gap: 8px">{nav}</div>
</div>
{secs}
</div>
</x-dc>
<script type="text/x-dc" data-dc-script data-props='{{"$preview":{{"width":1280,"height":{PAGE_H}}}}}'>
class Component extends DCLogic {{
fit() {{
var w = (typeof window !== 'undefined' && window.innerWidth) ? window.innerWidth : 1280;
var z = Math.min(1.45, Math.max(1, (w - 28) / 272));
if (!this.state || this.state.z !== z) this.setState({{ z: z }});
}}
componentDidMount() {{
this.onResize = () => this.fit();
window.addEventListener('resize', this.onResize);
this.fit();
}}
componentWillUnmount() {{
window.removeEventListener('resize', this.onResize);
}}
renderVals() {{
return {{ z: (this.state && this.state.z) || 1.4 }};
}}
}}
</script>
</body>
</html>'''
open(ROOT + "/Main.dc.html", "w").write(html)
canvas = {"v":3,"createdOnFiles":{"v":1,"at":datetime.datetime.now(datetime.UTC).strftime("%Y-%m-%dT%H:%M:%SZ")},"title":"Wiederwert – Entwürfe","launch":{"view":"focused","file":"Main.dc.html"},"pages":[],"boards":{"Main.dc.html":{"x":0,"y":0,"w":1280,"h":PAGE_H,"title":"Entwürfe nach dem Video","expand":"fill","is_interactive":True}},"order":["Main.dc.html"],"notes":{},"designSystems":[]}
json.dump(canvas, open(ROOT + "/canvas.json","w"), ensure_ascii=False, indent=1)
print(os.path.getsize(ROOT + "/Main.dc.html"), PAGE_H)
