#!/usr/bin/env python3
"""GP-Pakete aus einem Nachschub-Block in Apps/GainPlate/AUFGABEN.md (rszyxa) anlegen.
Aufruf (im cznay1-Arbeitsbaum, nach git pull): python3 koordination/zugang1/gp_pakete.py <erste D> <letzte D>
Nummern: nächste freie GP-Nummer über alle Ordner (auch der Koordinator legt GP-Pakete an). Vorher prüfen, ob eine D-Aufgabe schon als Paket existiert.
"""
import re,subprocess,sys,glob,datetime
d0,d1=map(int,sys.argv[1:3])
g0=max(int(re.search(r"GP-(\d{4})",f).group(1)) for f in glob.glob("koordination/aufgaben/*/GP-*.md"))+1
subprocess.run(["git","fetch","-q","origin","claude/project-thread-rszyxa"],check=True)
H=subprocess.run(["git","rev-parse","FETCH_HEAD"],capture_output=True,text=True).stdout.strip()
t=subprocess.run(["git","show",H+":Apps/GainPlate/AUFGABEN.md"],capture_output=True,text=True).stdout
tmpl=open(sorted(glob.glob("koordination/aufgaben/*/GP-0097*"))[0]).read()
abn=re.sub(r'^.*?(Nur Stufe 2)',r'\1',re.search(r'\| Abnahmekriterien \| (.*?) \|\n',tmpl).group(1))
now=datetime.datetime.now(datetime.timezone.utc).strftime("%d.%m.%Y %H:%M")
for i,d in enumerate(range(d0,d1+1)):
    m=re.search(rf'- \[ \] D{d} (.*?) \| Z2',t)
    if not m: print("fehlt D%d"%d); continue
    txt=m.group(1); title=re.split(r'[:(]',txt)[0].strip(); n=g0+i
    p=f"koordination/aufgaben/offen/GP-{n:04d}-d{d}-stufe2.md"
    open(p,"w").write(f"""# GP-{n:04d} GainPlate: {title} (D{d})

| Feld | Inhalt |
| --- | --- |
| Ziel | {txt} |
| Abnahmekriterien | {abn} Datei-übergreifende Prüftests beachten und vor dem PR auf dem aktuellen rszyxa-Kopf laufen lassen: D237 (`SurfaceStyle.isStage2`), D283 (Animationen nur über `Z2Motion`), D276 (Werte nur aus `SurfaceStyle`); neue solche Tests im PR-Text nennen. Tests nie mit der echten Uhrzeit (`Date()`), immer fester Zeitpunkt und feste Zeitzone. |
| Eingaben | Aufgabe D{d} in `Apps/GainPlate/AUFGABEN.md` (rszyxa {H[:8]}), letzter Abschnitt „Nachschub Z2“. |
| Klasse und Modell | S (Sonnet) |
| Abhängigkeiten | keine (sofort nehmbar) |
| Bearbeiter und Prüfer | Zugang 2, Übernahme durch den GainPlate-Strang |
| Ergebnis | |

Angelegt von Zugang 1 am {now} UTC (Nachschub des GainPlate-Strangs). Eigener Zweig `claude/zugang2-gp-{n:04d}`, PR nach `claude/project-thread-rszyxa`; Übernahme durch den GainPlate-Strang.
""")
    print(n,d,title[:50])
