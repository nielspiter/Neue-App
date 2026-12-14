# Erzeugt Entwürfe v1 für Medizin-Wissen („Lernvisite“): v1.json (Projektseiten-Format 15:40), quellen/*.html.
# Bilder: render_v1.py (Playwright). Alle Farben/Schriften nur über CSS-Variablen der Grundstile.
import json, os, pathlib

HERE = pathlib.Path(__file__).parent

STILE = [
 dict(name="Karteikasten", marke="empfehlung",
  inspiration="Leitner-Lernkartei mit Reitern und Textmarker im Uni-Skript",
  text="Lernen heißt hier Karten ziehen: Linierte Karteikarten mit roter Randlinie, farbige Reiter je Fach und Textmarker-Gelb für das Wichtige. Übernommen ist nur die Idee der Kartei; eigen sind Violett als Kopierstift-Farbe, die Grotesk-Schrift und harte 2-px-Ecken. Kein Klinik-Look, weil es um Prüfungen geht, nicht um Patienten.",
  vars={"--bg":"#FFFFFF","--fg":"#16131F","--mute":"#6A6577","--ac":"#6C2BD9","--ac2":"#FFD400","--card":"#FFFFFF","--line":"#D9D4E6","--rule":"#E8434B","--radius":"2px","--font":"'Bricolage Grotesque',sans-serif","--font-head":"'Bricolage Grotesque',sans-serif","--font-num":"'IBM Plex Mono',monospace"},
  fonts="<link href='https://fonts.googleapis.com/css2?family=Bricolage+Grotesque:wght@400;600;800&family=IBM+Plex+Mono:wght@500&display=swap' rel='stylesheet'>"),
 dict(name="Überwachungsmonitor", marke="",
  inspiration="Patientenmonitor auf der Intensivstation (Kurven auf Schwarz)",
  text="Für Nachtlernende und Famulatur-Pausen: Schwarz blendet nicht, Phosphor-Grün und Alarm-Rosa wie auf dem Monitor. Eigen: schmale Mono-Zahlen als Hauptelement, Lernkurve als laufende Linie statt Ring.",
  vars={"--bg":"#050807","--fg":"#E6F2EC","--mute":"#7E9A8C","--ac":"#3DFF8C","--ac2":"#FF4D6D","--card":"#0E1512","--line":"#1F2E27","--rule":"#FF4D6D","--radius":"0px","--font":"'Archivo',sans-serif","--font-head":"'Archivo Narrow',sans-serif","--font-num":"'Martian Mono',monospace"},
  fonts="<link href='https://fonts.googleapis.com/css2?family=Archivo:wght@400;600&family=Archivo+Narrow:wght@600;700&family=Martian+Mono:wght@500&display=swap' rel='stylesheet'>"),
 dict(name="Anatomie-Atlas", marke="",
  inspiration="Handkolorierte Atlas-Tafeln: Arterien rot, Venen blau, Beschriftungslinien",
  text="Rot und Blau wie Arterie und Vene, feine Beschriftungslinien mit Nummern statt Kästen. Weißes Papier (nicht Creme), Serifen-Titel nur als Tafelüberschrift. Eigen: Nummern-Legenden statt Symbole.",
  vars={"--bg":"#FFFFFF","--fg":"#1A1A1A","--mute":"#6E6E6E","--ac":"#D7263D","--ac2":"#2546C7","--card":"#FFFFFF","--line":"#CFCFCF","--rule":"#2546C7","--radius":"0px","--font":"'Instrument Sans',sans-serif","--font-head":"'Instrument Serif',serif","--font-num":"'Instrument Sans',sans-serif"},
  fonts="<link href='https://fonts.googleapis.com/css2?family=Instrument+Sans:wght@400;600&family=Instrument+Serif&display=swap' rel='stylesheet'>"),
 dict(name="Antwortbogen", marke="",
  inspiration="Maschinenlesbarer Prüfungs-Antwortbogen (Kästchen zum Ankreuzen)",
  text="Wie der Bogen im Staatsexamen: Kästchen, Kreuze, Korrekturrot. Wer übt, gewöhnt sich an das Prüfungsgefühl. Eigen: Kästchen als einzige Form, Mono-Zahlen, kühles Blaupapier.",
  vars={"--bg":"#F3F7FF","--fg":"#0D1A3A","--mute":"#5A6890","--ac":"#1238A8","--ac2":"#F05A28","--card":"#FFFFFF","--line":"#B9C8EA","--rule":"#F05A28","--radius":"0px","--font":"'Overpass',sans-serif","--font-head":"'Overpass',sans-serif","--font-num":"'Overpass Mono',monospace"},
  fonts="<link href='https://fonts.googleapis.com/css2?family=Overpass:wght@400;700;900&family=Overpass+Mono:wght@600&display=swap' rel='stylesheet'>"),
 dict(name="Blister", marke="",
  inspiration="Tablettenblister aus Aluminium (Pharmakologie-Lernen)",
  text="Silbergrau wie Aluminiumfolie, Lernportionen als Blister-Mulden: jede gedrückte Mulde ist eine erledigte Karte. Eigen: runde Mulden nur für Portionen, sonst eckig; Sora als technische Schrift.",
  vars={"--bg":"#DADFE4","--fg":"#14202B","--mute":"#5B6B78","--ac":"#0078E0","--ac2":"#FF8A00","--card":"#EEF1F4","--line":"#B8C1CA","--rule":"#0078E0","--radius":"6px","--font":"'Sora',sans-serif","--font-head":"'Sora',sans-serif","--font-num":"'Sora',sans-serif"},
  fonts="<link href='https://fonts.googleapis.com/css2?family=Sora:wght@400;600;800&display=swap' rel='stylesheet'>"),
]

BASE = ("<style>*{box-sizing:border-box;margin:0;padding:0}body{width:390px;height:844px;overflow:hidden;background:var(--bg);color:var(--fg);"
        "font-family:var(--font);font-size:15px;position:relative}.h{font-family:var(--font-head);font-weight:800}.n{font-family:var(--font-num)}"
        ".m{color:var(--mute)}.sb{height:44px;display:flex;justify-content:space-between;padding:14px 22px 0;font-size:13px;font-weight:600}"
        ".tab{position:absolute;bottom:0;left:0;right:0;height:84px;border-top:1px solid var(--line);display:flex;justify-content:space-around;padding-top:10px;font-size:11px;background:var(--bg)}"
        ".tab b{display:block;width:22px;height:22px;margin:0 auto 4px;border:2px solid currentColor;border-radius:var(--radius)}.on{color:var(--ac)}"
        ".p{padding:0 20px}.ln{border-bottom:1px solid var(--line)}.btn{background:var(--ac);color:var(--bg);font-weight:700;text-align:center;padding:15px;border-radius:var(--radius)}"
        ".hl{background:var(--ac2);color:#111;padding:0 3px}</style>")

def tabs(names, on=0):
    return "<div class=tab>" + "".join(f"<div class='{ 'on' if i==on else 'm'}'><b></b>{n}</div>" for i,n in enumerate(names)) + "</div>"

T_LF = ["Suche","Bibliothek","Qbank","Notizen","Konto"]          # Marktführer-Aufbau
T_OWN = ["Heute","Stapel","Foto","Analyse","Profil"]

def page(body): return BASE + "<div class=sb><span class=n>9:41</span><span>●●●</span></div>" + body

# ---------- Bildschirme ----------
S = {}
S["Start"] = [
 ("So macht es der Marktführer (AMBOSS)", "marktfuehrer", "Großes Suchfeld oben, darunter zuletzt gelesene Artikel und Empfehlungen; Lernen erst über den Fragen-Reiter.",
  page("<div class=p><div class=h style='font-size:28px;margin:10px 0 14px'>Suche</div><div style='border:1px solid var(--line);border-radius:var(--radius);padding:14px' class=m>Krankheiten, Medikamente, Leitsymptome …</div>"
  "<div class=h style='font-size:17px;margin:24px 0 8px'>Zuletzt gelesen</div>" + "".join(f"<div class=ln style='padding:12px 0'>{t}<div class=m style='font-size:12px'>Artikel · Innere Medizin</div></div>" for t in ["Herzinsuffizienz","Akutes Nierenversagen","Betablocker"]) +
  "<div class=h style='font-size:17px;margin:24px 0 8px'>Für dich empfohlen</div><div class=ln style='padding:12px 0'>Pneumonie</div></div>" + tabs(T_LF,0))),
 ("Stapel-Kante (Empfehlung)", "empfehlung", "Die heute fälligen Karten als echter Stapel, Höhe = Menge; darunter das Prüfungs-Lineal mit Tagen bis zum Examen. Ein breiter Knopf „Ziehen“.",
  page("<div class=p><div class=m style='font-size:13px;margin-top:8px'>Mittwoch · M2-Examen</div><div style='display:flex;align-items:flex-end;gap:14px;margin:14px 0'>"
  "<div class='h n' style='font-size:96px;line-height:.85;color:var(--ac)'>37</div><div style='font-size:15px;line-height:1.3'><b>Karten fällig</b><br><span class=m>davon 9 neu aus<br>„Nephro Skript S. 12–14“</span></div></div>"
  "<div style='position:relative;height:150px;margin:6px 0 18px'>" + "".join(f"<div style='position:absolute;left:{i*5}px;right:{40-i*5}px;top:{i*9}px;height:110px;background:var(--card);border:1px solid var(--line);border-top:3px solid var(--rule);border-radius:var(--radius)'></div>" for i in range(5)) +
  "<div style='position:absolute;left:25px;right:15px;top:45px;height:110px;padding:14px;background:var(--card);border:1px solid var(--fg);border-radius:var(--radius)'><span class=m style='font-size:11px'>NEPHRO · KARTE 1/37</span><div style='font-weight:600;margin-top:6px'>Welche Elektrolytstörung droht bei <span class=hl>akutem Nierenversagen</span> zuerst?</div></div></div>"
  "<div class=btn>Karten ziehen</div><div style='margin-top:22px;font-size:12px' class=m>PRÜFUNGS-LINEAL · noch 46 Tage</div>"
  "<div style='display:flex;height:26px;border:1px solid var(--fg);margin-top:6px'>" + "".join(f"<div style='flex:1;border-right:1px solid var(--line);background:{'var(--ac)' if i<9 else 'transparent'}'></div>" for i in range(23)) + "</div>"
  "<div style='display:flex;justify-content:space-between;font-size:11px;margin-top:4px' class=m><span>Kardio ✓</span><span>Nephro ▸</span><span>Pharma</span><span>Examen</span></div></div>" + tabs(T_OWN,0))),
 ("Fächer-Reiter", "", "Oben Reiter je Fach wie im Karteikasten, darunter nur der heutige Zug pro Fach als Zahl; Foto-Knopf rechts oben.",
  page("<div class=p><div style='display:flex;justify-content:space-between;align-items:center;margin:10px 0'><span class=h style='font-size:26px'>Heute</span><span class=btn style='padding:8px 12px;font-size:13px'>+ Skript</span></div>"
  "<div style='display:flex;gap:4px'>" + "".join(f"<div style='padding:8px 10px;border:1px solid var(--line);border-bottom:0;{'background:var(--ac);color:var(--bg)' if i==1 else ''};border-radius:var(--radius) var(--radius) 0 0;font-size:13px'>{t}</div>" for i,t in enumerate(["Kardio","Nephro","Pharma","Neuro"])) + "</div>"
  "<div style='border:1px solid var(--line);padding:16px'>" + "".join(f"<div class=ln style='display:flex;justify-content:space-between;padding:14px 0'><span>{a}</span><span class=n style='font-size:20px'>{b}</span></div>" for a,b in [("Fällig","14"),("Neu","9"),("Falsch beantwortet","5"),("Prüfungsmodus (20 Fragen)","▸")]) + "</div>"
  "<div class=m style='margin-top:16px;font-size:13px'>Examen in 46 Tagen · Plan: 40 Karten/Tag</div></div>" + tabs(T_OWN,0))),
 ("Tagesliste ohne Grafik", "", "Nur eine Liste der Lerneinheiten mit Zeitschätzung, sehr ruhig.",
  page("<div class=p><div class=h style='font-size:30px;margin:12px 0 4px'>Heute 25 min</div><div class=m style='margin-bottom:18px'>3 Einheiten · Examen in 46 Tagen</div>" +
  "".join(f"<div class=ln style='padding:16px 0;display:flex;gap:14px'><span class=n style='color:var(--ac);font-size:22px'>{i+1}</span><div><b>{a}</b><div class=m style='font-size:13px'>{b}</div></div></div>" for i,(a,b) in enumerate([("Wiederholen: 28 Karten","Kardio, Nephro · 12 min"),("Neu: 9 Karten","Nephro Skript S. 12–14 · 8 min"),("Probefragen: 5","Fallbeispiele · 5 min")])) +
  "<div class=btn style='margin-top:20px'>Los</div></div>" + tabs(T_OWN,0))),
 ("Kamera zuerst", "", "Start ist halb Kamera-Sucher fürs nächste Skript, darunter die fälligen Karten als schmale Leiste.",
  page("<div style='height:380px;background:var(--fg);margin:0 0 0;position:relative'><div style='position:absolute;inset:40px;border:2px dashed var(--bg)'></div><div style='position:absolute;bottom:14px;width:100%;text-align:center;color:var(--bg);font-size:13px'>Skriptseite ins Feld legen</div></div>"
  "<div class=p><div class=btn style='margin:-28px auto 0;width:72px;height:72px;border-radius:50%;padding:0;border:4px solid var(--bg)'></div><div style='display:flex;justify-content:space-between;margin-top:20px'><b>37 fällig</b><span class=m>Examen in 46 T.</span></div>"
  "<div style='display:flex;gap:6px;margin-top:10px'>" + "".join(f"<div style='flex:1;height:60px;border:1px solid var(--line);border-top:3px solid var(--rule)'></div>" for _ in range(5)) + "</div></div>" + tabs(T_OWN,2))),
]

S["Ablauf"] = [
 ("So macht es der Marktführer (AMBOSS)", "marktfuehrer", "Kein Foto-Ablauf; Sitzung erstellen mit Filtern (Fach, Schwierigkeit, Status), dann Modus wählen.",
  page("<div class=p><div class=h style='font-size:24px;margin:10px 0 16px'>Sitzung erstellen</div>" + "".join(f"<div class=ln style='padding:14px 0;display:flex;justify-content:space-between'><span>{a}</span><span class=m>{b} ›</span></div>" for a,b in [("Fächer","Alle"),("Schwierigkeit","Alle"),("Status","Ungelöst"),("Anzahl Fragen","40")]) +
  "<div style='display:flex;gap:8px;margin:20px 0'><div style='flex:1;padding:12px;border:2px solid var(--ac);text-align:center'>Lernmodus</div><div style='flex:1;padding:12px;border:1px solid var(--line);text-align:center'>Prüfungsmodus</div></div><div class=btn>Sitzung starten</div></div>" + tabs(T_LF,2))),
 ("Vom Foto zum Stapel (Empfehlung)", "empfehlung", "Foto oben klein mit markierten Stellen, darunter die erzeugten Karten als Liste mit Quelle-Zeile; „Alle übernehmen“ unten breit.",
  page("<div class=p><div class=m style='font-size:12px;margin-top:6px'>AUS 2 FOTOS · NEPHRO SKRIPT S. 12–14</div><div class=h style='font-size:26px;margin:4px 0 12px'>14 Karten, 6 Fragen</div>"
  "<div style='display:flex;gap:8px'>" + "".join(f"<div style='width:70px;height:90px;border:1px solid var(--line);background:repeating-linear-gradient(var(--card) 0 9px,var(--line) 9px 10px);position:relative'><div style='position:absolute;left:8px;top:{18+i*20}px;width:46px;height:8px;background:var(--ac2)'></div></div>" for i in range(2)) + "</div>"
  + "".join(f"<div class=ln style='padding:12px 0'><div style='font-weight:600'>{q}</div><div style='font-size:12px;margin-top:3px'><span style='color:var(--ac)'>Quelle: Foto {s}</span> <span class=m>{x}</span></div></div>" for q,s,x in [("Leitparameter der Nierenfunktion?","1, Zeile 4",""),("Hyperkaliämie: typische EKG-Zeichen?","1, Zeile 11",""),("Prärenal vs. renal: FeNa-Grenzwert?","2, Kasten","· Ergänzung, bitte im Lehrbuch prüfen"),("Fallfrage: 68 J., Kreatinin ↑ nach Kontrastmittel …","2, unten","")]) +
  "<div class=btn style='margin-top:16px'>Stapel speichern</div><div class=m style='font-size:11px;margin-top:8px;text-align:center'>Lernhilfe aus Ihrem Material · keine Diagnose</div></div>" + tabs(T_OWN,2))),
 ("Karte für Karte prüfen", "", "Jede erzeugte Karte einzeln mit Foto-Ausschnitt; nach rechts wischen = behalten, links = verwerfen.",
  page("<div class=p><div class=m style='margin:10px 0'>Karte 3 von 14 prüfen</div><div style='border:1px solid var(--fg);padding:18px;height:420px'><div style='height:110px;background:repeating-linear-gradient(var(--card) 0 9px,var(--line) 9px 10px);border:1px solid var(--line)'><div style='margin:40px 20px;height:10px;background:var(--ac2)'></div></div>"
  "<div class=h style='font-size:21px;margin:18px 0 10px'>Prärenal vs. renal: Grenzwert der FeNa?</div><div>&lt; 1 % spricht für prärenal, &gt; 2 % für renal.</div><div style='margin-top:14px;font-size:12px;color:var(--ac2);background:var(--fg);padding:6px'>Ergänzung, nicht im Foto</div></div>"
  "<div style='display:flex;gap:10px;margin-top:16px'><div style='flex:1;padding:14px;border:1px solid var(--line);text-align:center'>✕ Weg</div><div class=btn style='flex:1'>✓ Behalten</div></div></div>" + tabs(T_OWN,2))),
 ("Zwei Spalten Foto | Karte", "", "Links Foto-Streifen, rechts die Karten daneben auf gleicher Höhe – Quelle sofort sichtbar.",
  page("<div class=p><div class=h style='font-size:22px;margin:10px 0'>Skript → Karten</div><div style='display:flex;gap:10px'><div style='width:120px;height:600px;background:repeating-linear-gradient(var(--card) 0 11px,var(--line) 11px 12px);border:1px solid var(--line)'></div><div style='flex:1'>" +
  "".join(f"<div style='border-left:3px solid var(--ac);padding:8px 10px;margin-bottom:{12+i*6}px;font-size:14px'>{t}</div>" for i,t in enumerate(["Kreatinin & GFR","Hyperkaliämie im EKG","FeNa prärenal/renal","Kontrastmittel-Nephropathie","Diuretika-Wirkorte"])) + "</div></div></div>" + tabs(T_OWN,2))),
 ("Analyse als Abhak-Liste", "", "Während der Auswertung hakt sich eine Liste ab (Text erkannt, Begriffe, Karten, Fragen), danach direkt „Lernen“.",
  page("<div class=p><div class=h style='font-size:24px;margin:30px 0 20px'>Ihr Skript wird gelesen</div>" + "".join(f"<div class=ln style='padding:16px 0;display:flex;gap:12px'><span style='width:22px;height:22px;border:2px solid var(--ac);background:{'var(--ac)' if i<3 else 'transparent'}'></span>{t}</div>" for i,t in enumerate(["Text erkannt (2 Seiten)","31 Fachbegriffe gefunden","14 Karten geschrieben","6 Fallfragen mit Erklärung","Quellen zugeordnet"])) + "<div class=m style='margin-top:20px;font-size:13px'>Keine Namen oder Patientendaten fotografieren.</div></div>" + tabs(T_OWN,2))),
]

def q_opts(sel=None, right=2):
    o = ["Hyponatriämie","Hypokalzämie","Hyperkaliämie","Hypermagnesiämie","Metabolische Alkalose"]
    return "".join(f"<div style='padding:11px 12px;margin-bottom:7px;border:{'2px solid var(--ac)' if i==right else '1px solid var(--line)'};border-radius:var(--radius)'><span class=n>{'ABCDE'[i]}</span>  {t}</div>" for i,t in enumerate(o))

S["Lernen"] = [
 ("So macht es der Marktführer (AMBOSS)", "marktfuehrer", "Fallfrage oben, fünf Antworten, nach dem Tippen Erklärung je Antwort mit Links in Bibliotheksartikel; Leiste mit Fragennummer.",
  page("<div class=p><div class=m style='font-size:12px;margin:6px 0'>Frage 12 / 40 · Lernmodus</div><div style='margin-bottom:14px'>Ein 68-jähriger Patient entwickelt 48 h nach Kontrastmittelgabe einen Kreatininanstieg. Welche Störung ist am wahrscheinlichsten zuerst gefährlich?</div>" + q_opts() +
  "<div style='margin-top:10px;font-size:13px'>Erklärung … siehe Artikel <u style='color:var(--ac)'>Akutes Nierenversagen</u></div></div>" + tabs(T_LF,2))),
 ("Karte mit Quellen-Kante (Empfehlung)", "empfehlung", "Karteikarte mit roter Randlinie, unten die Quelle (Foto-Ausschnitt) als Kante; drei breite Bewertungsknöpfe „nochmal / knapp / sicher“ für die Wiederholung.",
  page("<div class=p><div style='display:flex;justify-content:space-between;font-size:12px;margin:6px 0 12px' class=m><span>NEPHRO · 12 von 37</span><span class=n>▮▮▮▮▮▯▯▯▯▯</span></div>"
  "<div style='border:1px solid var(--fg);border-left:4px solid var(--rule);padding:16px;background:var(--card)'><div style='font-weight:600;margin-bottom:12px'>68 J., 48 h nach Kontrastmittel Kreatinin ↑. Welche Störung wird zuerst gefährlich?</div>" + q_opts() +
  "<div style='margin-top:10px;font-size:13px'><b>Richtig: C.</b> Kalium wird nicht mehr ausgeschieden → Rhythmusstörungen.</div></div>"
  "<div style='border:1px solid var(--line);border-top:0;padding:8px 12px;font-size:12px;display:flex;gap:10px;align-items:center'><span style='width:44px;height:22px;background:repeating-linear-gradient(var(--card) 0 4px,var(--line) 4px 5px)'></span><span>Aus Ihrem Foto: Nephro Skript S. 13</span></div>"
  "<div style='display:flex;gap:8px;margin-top:14px'>" + "".join(f"<div style='flex:1;padding:13px 0;text-align:center;border:1px solid var(--fg);{st}'>{t}<div style='font-size:11px' class=n>{d}</div></div>" for t,d,st in [("nochmal","10 min",""),("knapp","2 T",""),("sicher","6 T","background:var(--ac);color:var(--bg)")]) + "</div></div>" + tabs(T_OWN,1))),
 ("Umdrehen", "", "Klassische Karte: Vorderseite Frage, Tippen dreht um; ohne Antwortauswahl.",
  page("<div class=p><div style='margin:40px 0;height:420px;border:1px solid var(--fg);display:flex;align-items:center;justify-content:center;padding:30px;text-align:center'><div class=h style='font-size:26px'>Typische EKG-Zeichen der Hyperkaliämie?</div></div><div class=m style='text-align:center'>Tippen zum Umdrehen</div></div>" + tabs(T_OWN,1))),
 ("Prüfungsbogen", "", "Prüfungsmodus wie im Examen: oben Zeit, unten Antwortbogen mit Kästchen aller Fragen.",
  page("<div class=p><div style='display:flex;justify-content:space-between;margin:6px 0 12px'><b class=n>38:12</b><span class=m>Frage 7 / 20</span></div><div style='margin-bottom:12px'>Welcher Wirkstoff hemmt den Na-K-2Cl-Kotransporter?</div>" +
  "".join(f"<div style='display:flex;gap:10px;padding:10px 0' class=ln><span style='width:18px;height:18px;border:2px solid var(--ac)'></span>{t}</div>" for t in ["Hydrochlorothiazid","Furosemid","Spironolacton","Amilorid","Acetazolamid"]) +
  "<div style='display:grid;grid-template-columns:repeat(10,1fr);gap:4px;margin-top:20px'>" + "".join(f"<div class=n style='font-size:10px;text-align:center;border:1px solid var(--line);padding:4px 0;{'background:var(--ac);color:var(--bg)' if i<6 else ''}'>{i+1}</div>" for i in range(20)) + "</div></div>" + tabs(T_OWN,1))),
 ("Lückentext im Skript", "", "Der Originalsatz aus dem Foto mit Lücke; antworten durch Tippen auf eins von drei Wörtern.",
  page("<div class=p><div class=m style='margin:16px 0 8px;font-size:12px'>AUS IHREM SKRIPT, S. 13</div><div style='font-size:21px;line-height:1.5'>Beim akuten Nierenversagen ist die <span style='border-bottom:3px solid var(--ac);padding:0 40px'></span> die gefährlichste frühe Elektrolytstörung.</div>"
  "<div style='display:flex;gap:8px;margin-top:30px'>" + "".join(f"<div style='flex:1;padding:14px 4px;border:1px solid var(--fg);text-align:center;font-size:13px'>{t}</div>" for t in ["Hyponatriämie","Hyperkaliämie","Hypokalzämie"]) + "</div></div>" + tabs(T_OWN,1))),
]

S["Menue"] = [
 ("So macht es der Marktführer (AMBOSS)", "marktfuehrer", "Fünf Reiter: Suche, Bibliothek, Qbank, Notizen, Konto.", page("<div class=p style='padding-top:300px' class=m>Menüleiste</div>" + tabs(T_LF,0))),
 ("Heute · Stapel · Foto · Analyse · Profil (Empfehlung)", "empfehlung", "Lernen zuerst; Foto in der Mitte als Karteikarten-Schlitz statt rundem Plus.",
  page("<div class=p style='padding-top:300px'></div><div class=tab><div class=on><b></b>Heute</div><div class=m><b></b>Stapel</div><div><span style='display:block;width:58px;height:34px;background:var(--ac);margin:-4px auto 4px;border-radius:var(--radius)'></span>Skript</div><div class=m><b></b>Analyse</div><div class=m><b></b>Profil</div></div>")),
 ("Drei Reiter", "", "Nur Lernen, Skripte, Ich; Foto als Knopf im Lernen-Bildschirm.", page("<div style='padding-top:300px'></div>" + tabs(["Lernen","Skripte","Ich"],0))),
 ("Seitenreiter wie Karteikasten", "", "Fächer als Reiter am rechten Rand statt unten.",
  page("<div style='position:absolute;right:0;top:120px'>" + "".join(f"<div style='writing-mode:vertical-rl;padding:14px 6px;margin-bottom:4px;border:1px solid var(--line);{'background:var(--ac);color:var(--bg)' if i==0 else ''}'>{t}</div>" for i,t in enumerate(["Kardio","Nephro","Pharma","Neuro"])) + "</div>")),
 ("Vier Reiter mit Textmarke", "", "Heute, Stapel, Analyse, Profil; aktiver Reiter mit Textmarker unterlegt, Foto oben rechts.",
  page("<div style='padding-top:300px'></div><div class=tab>" + "".join(f"<div style='{'background:var(--ac2);color:#111;padding:0 8px;height:20px' if i==0 else ''}'>{t}</div>" for i,t in enumerate(["Heute","Stapel","Analyse","Profil"])) + "</div>")),
]

S["Analyse"] = [
 ("So macht es der Marktführer (AMBOSS)", "marktfuehrer", "Prozent richtig als Balken je Fach, Punkte-Vorhersage im Vergleich mit anderen Nutzern.",
  page("<div class=p><div class=h style='font-size:24px;margin:10px 0'>Analyse</div><div style='border:1px solid var(--line);padding:16px;margin-bottom:14px'><div class=m>Vorhersage</div><div class=h style='font-size:34px'>Perzentil 64</div></div>" +
  "".join(f"<div style='margin:12px 0'>{f}<div style='height:8px;background:var(--line)'><div style='width:{p}%;height:8px;background:var(--ac)'></div></div></div>" for f,p in [("Kardiologie",72),("Nephrologie",48),("Pharmakologie",61)]) + "</div>" + tabs(T_LF,4))),
 ("Fächer-Regal (Empfehlung)", "empfehlung", "Jedes Fach ist ein Kartenstapel im Regal: Höhe = Karten, Farbe unten = sicher, oben = wackelig. Darunter „Als Nächstes“ mit einem Satz.",
  page("<div class=p><div class=h style='font-size:26px;margin:10px 0 2px'>Ihr Regal</div><div class=m style='font-size:13px'>412 Karten · 71 % sicher</div><div style='display:flex;align-items:flex-end;gap:12px;height:260px;margin:18px 0 6px;border-bottom:3px solid var(--fg)'>" +
  "".join(f"<div style='flex:1;height:{h}px;border:1px solid var(--fg);display:flex;flex-direction:column'><div style='flex:{100-s};background:repeating-linear-gradient(var(--card) 0 5px,var(--line) 5px 6px)'></div><div style='flex:{s};background:var(--ac)'></div></div>" for h,s in [(210,80),(150,45),(240,66),(90,30)]) +
  "</div><div style='display:flex;gap:12px;font-size:12px'>" + "".join(f"<div style='flex:1;text-align:center'>{t}</div>" for t in ["Kardio","Nephro","Pharma","Neuro"]) + "</div>"
  "<div style='margin-top:22px;border-left:4px solid var(--rule);padding:6px 12px'><div class=m style='font-size:12px'>ALS NÄCHSTES</div><b>Nephro: 18 wackelige Karten zu Elektrolyten</b></div></div>" + tabs(T_OWN,3))),
 ("Wochenstreifen", "", "Sieben Tagesfelder mit gelernten Karten als Striche, darunter schwache Themen als Liste.",
  page("<div class=p><div class=h style='font-size:24px;margin:10px 0 14px'>Diese Woche</div><div style='display:flex;gap:4px'>" + "".join(f"<div style='flex:1;height:120px;border:1px solid var(--line);display:flex;flex-wrap:wrap;align-content:flex-end;gap:1px;padding:3px'>" + "".join("<i style='width:4px;height:10px;background:var(--ac)'></i>" for _ in range(n)) + "</div>" for n in [12,18,0,22,9,15,4]) + "</div>" +
  "<div class=h style='font-size:17px;margin:24px 0 8px'>Schwache Themen</div>" + "".join(f"<div class=ln style='padding:12px 0'>{t}</div>" for t in ["Elektrolyte","Diuretika","Herzrhythmus"]) + "</div>" + tabs(T_OWN,3))),
 ("Prüfungs-Lineal groß", "", "Das Lineal bis zum Examen als Hauptelement, Fächer als Abschnitte mit Stand.",
  page("<div class=p><div class=h style='font-size:24px;margin:10px 0'>46 Tage bis M2</div>" + "".join(f"<div style='margin:16px 0'><div style='display:flex;justify-content:space-between'><b>{f}</b><span class=n>{p}%</span></div><div style='display:flex;height:18px;border:1px solid var(--fg);margin-top:4px'>" + "".join(f"<div style='flex:1;border-right:1px solid var(--line);background:{'var(--ac)' if i*10<p else 'transparent'}'></div>" for i in range(10)) + "</div></div>" for f,p in [("Kardio",80),("Nephro",45),("Pharma",66),("Neuro",30)]) + "</div>" + tabs(T_OWN,3))),
 ("Trefferquote als Zahlenwand", "", "Große Zahlen je Fach untereinander, keine Grafik.",
  page("<div class=p>" + "".join(f"<div class=ln style='display:flex;justify-content:space-between;align-items:baseline;padding:14px 0'><span>{f}</span><span class='h n' style='font-size:44px'>{p}</span></div>" for f,p in [("Kardio","80"),("Nephro","45"),("Pharma","66"),("Neuro","30")]) + "</div>" + tabs(T_OWN,3))),
]

S["Profil"] = [
 ("So macht es der Marktführer (AMBOSS)", "marktfuehrer", "Konto mit E-Mail, Mitgliedschaft, Einstellungen, Abmelden.",
  page("<div class=p><div class=h style='font-size:24px;margin:10px 0 14px'>Konto</div>" + "".join(f"<div class=ln style='padding:14px 0'>{t}</div>" for t in ["E-Mail und Passwort","Mitgliedschaft","Offline-Inhalte","Einstellungen","Hilfe","Abmelden"]) + "</div>" + tabs(T_LF,4))),
 ("Karteikarte „Ich“ (Empfehlung)", "empfehlung", "Oben eine Karteikarte mit Prüfung, Datum, Tagesziel; darunter Gruppen Sprache, Erinnerung, Abo, Datenschutz, Hinweis „Lernhilfe, keine Diagnose“.",
  page("<div class=p><div style='border:1px solid var(--fg);border-top:4px solid var(--rule);padding:16px;margin:10px 0 18px;background:var(--card)'><div class=m style='font-size:11px'>MEINE PRÜFUNG</div><div class=h style='font-size:24px'>M2-Examen</div><div class=n style='margin-top:6px'>15.04.2027 · 40 Karten/Tag</div></div>" +
  "".join(f"<div class=ln style='padding:13px 0;display:flex;justify-content:space-between'><span>{a}</span><span class=m>{b}</span></div>" for a,b in [("Sprache","Wie das iPhone"),("Erinnerung","19:30"),("Premium","Gratis · 2 von 3 Fotos"),("Datenschutz","Fotos nur zur Auswertung"),("Hinweis","Lernhilfe, keine Diagnose")]) + "</div>" + tabs(T_OWN,4))),
 ("Kurz und flach", "", "Nur Liste ohne Kopf.", page("<div class=p>" + "".join(f"<div class=ln style='padding:15px 0'>{t}</div>" for t in ["Prüfung","Sprache","Erinnerung","Premium","Datenschutz","Hilfe"]) + "</div>" + tabs(T_OWN,4))),
 ("Stundenplan-Kopf", "", "Oben Wochenplan mit Lerntagen zum Antippen, darunter Einstellungen.",
  page("<div class=p><div style='display:flex;gap:4px;margin:12px 0 18px'>" + "".join(f"<div style='flex:1;padding:10px 0;text-align:center;border:1px solid var(--line);{'background:var(--ac);color:var(--bg)' if d in 'MoDiDoFr' and d!='Mi' else ''}'>{d}</div>" for d in ["Mo","Di","Mi","Do","Fr","Sa","So"]) + "</div>" + "".join(f"<div class=ln style='padding:14px 0'>{t}</div>" for t in ["Sprache","Erinnerung","Premium","Datenschutz"]) + "</div>" + tabs(T_OWN,4))),
 ("Ausweis", "", "Studierendenausweis-Optik mit Semester und Prüfung.", page("<div class=p><div style='margin:16px 0;padding:18px;background:var(--ac);color:var(--bg)'><div class=h style='font-size:22px'>Lernausweis</div><div>Medizin · 10. Semester</div></div></div>" + tabs(T_OWN,4))),
]

S["Gesamtbild"] = [
 ("So macht es der Marktführer (AMBOSS)", "marktfuehrer", "Nachschlagewerk zuerst: Suche, Artikel, getrennte Fragen-App.", S["Start"][0][3]),
 ("Kartei aus eigenem Skript (Empfehlung)", "empfehlung", "Alles dreht sich um den heutigen Stapel aus dem eigenen Material; Quelle immer sichtbar.", S["Start"][1][3]),
 ("Ruhige Liste", "", "Wie Tagesliste, sehr schlicht.", S["Start"][3][3]),
 ("Kamera-App", "", "Skript fotografieren steht im Vordergrund.", S["Start"][4][3]),
 ("Fächer-Kasten", "", "Fächer-Reiter als Ordnung.", S["Start"][2][3]),
]

def main():
    out = {"app": "medizinwissen", "fassung": "v1", "datum": "2026-12-14", "stile": [], "bildschirme": []}
    for s in STILE:
        out["stile"].append({k: s[k] for k in ("name","text","vars","fonts","marke","inspiration")})
    q = HERE / "quellen"; q.mkdir(exist_ok=True)
    titles = {"Start":"Startseite","Ablauf":"Kernablauf: Foto → Stapel","Lernen":"Lernen: Frage","Menue":"Menüleiste","Analyse":"Analyse","Profil":"Profil","Gesamtbild":"Gesamtbild"}
    for key, vars_ in S.items():
        b = {"titel": titles[key], "varianten": []}
        for i, (name, marke, text, html) in enumerate(vars_, 1):
            fn = f"{key}-{i}.html"
            (q / fn).write_text(html)
            b["varianten"].append({"name": name, "text": text, "html": html, "marke": marke,
                                   "bild_repo": f"Apps/MedizinWissen/entwuerfe/bilder/{key}-{i}.jpg", "zweig": "claude/medizinwissen-leitbild"})
            assert len(html.encode()) < 9000, (fn, len(html.encode()))
        out["bildschirme"].append(b)
    (HERE / "v1.json").write_text(json.dumps(out, ensure_ascii=False, indent=1))
    print("ok", sum(len(b["varianten"]) for b in out["bildschirme"]))

if __name__ == "__main__":
    main()
