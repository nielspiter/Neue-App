
# Design-Abstimmung Wortlaut · Runde 1 Ergebnis + Runde 2 (Konto 2 Teil 3, 14.12. ~22:50 Wien)

## Astra Runde 1 (docs/qualitaet/gegenlesen/frage-design-wortlaut-1.md, cznay1; Zuordnung `astra-zuordnung.json`)
Astra-Platz 1 (übersetzt): Start v3 (4,80) · Aufnahme v2 (4,35) · Abschrift v2 (4,20) · Ordner v4 (4,50) · Suche v5 (4,25) · Bezahl v5 (4,10) · Ich v5 (4,45).
Otter-Nachzeichnungen alle richtig erkannt. Abstand zu Otter 3–5/6 sichtbar, 4–6/6 Aufbau („ausreichend deutlich“).
Grundstile: 1 **Stenoblock „Design-Agentur“** (aber deutlich beruhigen: keine Stempel, weniger Versalien, keine Linien ohne Information, Rot nur Aufnahme/Stopp/Gefahr),
2 Plenarprotokoll (Agentur), 3 Tonband, 4 Untertitel, 5 Kassette (KI-Standard).

## Abgleich mit Claude (bewertung-runde2.md, Sprecherspur-Blindprüfung)
Einig: **Start v3**, **Abschrift v2**. Uneinig: Aufnahme (Claude v4 / Astra v2), Ordner (v3 / v4), Suche (v2 / v5), Bezahl (v4 / v5), Ich (v2 / v5).
Grundstil: Claude-Prüfer hielten Stenoblock für „KI-Standard (gehoben)“, Astra für „Agentur“ – beide nennen dieselben Störer (Stempel, Versalien, Linien).

## Runde 2 (läuft)
Neue Fassung „Stenoblock beruhigt“ (`bilder-v6/`, themes.js `steno` ★, CSS-Block „Stenoblock beruhigt (v6)“ in build.js): keine Stempel/Versalien/Schreiblinien,
Randlinie dunkelblau, Hauptknopf dunkelblau, Rot nur Aufnahme, Text 16,5 pt; Bezahlseite mit Satz „7 Tage kostenlos, danach 39,99 € pro Jahr …“ vor dem Knopf.
Astra: `frage-design-wortlaut-2` (strittige Bildschirme blind als A/B, Zuordnung `astra-zuordnung-2.json`; Stil X = Stenoblock beruhigt, Y = Sprecherspur).
Claude: Blindprüfung derselben Bilder (Unter-Agent). **Annahme bis zum Ergebnis:** Grundstil Stenoblock beruhigt; Start v3, Abschrift v2; bei Uneinigkeit Astras Wahl
(Ausrichtung auf Zielgruppe statt Eigenständigkeit, Abstand trotzdem ausreichend).

## Claude Runde 2 (Blindprüfung, Unter-Agent, nur Bilder `design-wortlaut-2/`) · 14.12. ~23:00 Wien
- **Stil X (Stenoblock beruhigt): „Agentur“** – erstmals bestanden (schwere schmale Titel in Marineblau auf Salbeigrün, durchgehende Zeitspalte, eckige Rahmen, Sprecherbalken als Zeichen).
  Stil Y (Sprecherspur): „KI-Standard“ (Inter-artige Schrift, weiße runde Karte, Pillen, Ampelpunkte).
- A/B: Aufnahme **A = v4** (4,45 : 4,10) · Ordner **A = v4** (4,00 : 3,20) · Suche **A = v2** (4,40 : 4,35) · Bezahl **A = v5** (4,40 : 3,70) · Ich **A = v2** (4,25 : 4,10).
- **Damit einig mit Astra R1:** Start v3, Abschrift v2, Ordner v4, Bezahl v5, Grundstil Stenoblock (beruhigt). **Noch offen:** Aufnahme (v4/v2), Suche (v2/v5), Ich (v2/v5) → Astra R2.
- Verbesserungen: ein Einstieg und ein Name („Gespräche“ statt „Mitschriften“), feste eindeutige Farbe je Ordner, Mindestschrift 13 pt (Sprecherschilder, „Zur Stelle“, Einwilligungshinweis dunkler).
- Fehler: 38 vs. 47 Gespräche; Balkenlängen in Ordner v3 falsch; Elterngespräch zugleich „angehalten“ und fertig; 07:42 vs. 00:07:42; „3 je Woche“ einheitlich; Kleingedrucktes zu klein.

## Wechsel auf den Projektstandard (15.12. ~00:00 Wien)
Inhaber 14.12. 23:25/23:35 (koordination/DESIGN_STANDARD.md): hell wie Cal AI, keine Grün-/Erdtöne als Grund, keine Serifen/Stempel, eine frische Akzentfarbe.
→ Stenoblock (Salbeigrün) entfällt trotz Einigung; Astra R2 gestrichen. Neuer Grundstil **Hellzeile** (`hell` ★, `bilder-v7/`), gleiche einig gewählte Aufbauten.
Astra R3 `frage-design-wortlaut-3` (Aufnahme A=v2/B=v4, Suche A=v5/B=v2, Ich A=v2/B=v5) und Claude-Blindtest nach Standard laufen.

## Claude-Blindtest Hellzeile nach Standard (15.12. ~00:10 Wien, Bilder design-wortlaut-3)
(a) leicht/modern wie Cal AI: **eher ja** (noch nicht ganz hochwertig) · (b) Studio oder KI: **gemischt, eher KI-Standard** (Inter + Hellgrau + weiße Karten + Standard-Orange
wirkt wie Vorlage; eigenständig: Zeitspalte mit Sprecherlinie, Datenkarte „Nirgendwohin. 0 Byte“) · (c) Otter-nah: **nein**. → Standard (b) noch **nicht bestanden**.
A/B: Aufnahme **v4** (4,45 : 3,40; v2 ohne Stopp) · Suche **v5** (4,00 : 3,95) · Ich **v2** (4,05 : 3,95; Datenkarte aus v2 über Liste aus v5).
Orange passt – aber Löschen nie orange (rot oder neutral); Ordnerstreifen-Bedeutung unklar.
Nächste Fassung (v8) – zu tun: eigene Zeichen stärker (Zeitspalte + „gesprochener Satz groß“ überall gleich, Datenkarte als Vertrauenszeichen), Ordner-Kürzel „GE/ST“ raus
(Symbole), Dauer „18 Min.“ statt „18:42“, Mindestschrift 15 pt (Sprecher, Zeitmarken, Menüleiste 12 pt+ dunkler), Aufnahme v4 + letzte zwei Sätze groß,
Beispieldaten stimmig (38 Gespräche = Summe Ordner; 09:10–09:28 = 18 Min.; Zitat in Suche wörtlich wie Abschrift; Speicherbalken 2,1/128 GB; „€“ nicht umbrechen).

## Hellzeile v8 (Teil 4, 14.12. ~23:55 Wien, `bilder-v8/`)
To-do-Liste aus v7 umgesetzt: Zeitspalte mit Uhrzeiten auf Start/Aufnahme/Abschrift/Suche, Aufnahme v4 mit den letzten zwei Sätzen groß, Ordner-Symbole statt Kürzel,
Dauer „18 Min.“, Mindestschrift 15 (Sprecher, Zeitmarken), Menüleiste 12 dunkler, Löschen rot, Beispieldaten stimmig (Ordner-Summe 38, 09:10–09:29, Zitat wörtlich).
Claude-Blindtest v8: (a) eher ja · (b) **gemischt** (Standard-Grotesk, Hellgrau + weiße Schattenkarten, „Signal-Orange“, Kreis-im-Kreis-Knopf, unterstrichene Links)
· (c) nicht Otter. Noten Start 4 · Aufnahme 4 · Abschrift 4 · Ordner 3 · Suche 4 · Bezahl 3 · Ich 4.

## Hellzeile v9 (Teil 4, 15.12. ~00:15 Wien, `bilder-v9/`, themes.js `hell` ★)
- **Akzent Tintenlila #8A2BD1** statt Orange: Orange ist im Stilregister schon an Estimaro (Fundwert, #E5470F, früher eingetragen) vergeben – Doppelung verboten
  (DESIGN_STANDARD §2). Lila = Farbe der Kopiertinte → passt zu Fonotinta („Ton wird Tinte“). Kontrast 6,0:1 auf Weiß.
- Eigene Schrift **Gantari** (OFL, kommt im Bau als TTF), fast weißer Grund #FAFAFB, Haarlinien #E6E7EB statt Schatten, Text #111827, Grau #5B6270 (≥ 4,5:1).
- Markenzeichen 2 **Zeilen-Zeichen** (senkrechter Strich + Punkt) im Aufnahmeknopf (Radius 14 statt rund) und in der Menüleiste; Stopp schwarz.
- Aufnahme: Pegel in Lila füllt die Leere; Bezahl: vier Leistungen mit Symbol und Nutzensatz; Ich: „Wortlaut belegt 2,1 GB“ statt irreführendem Speicherbalken.
- Fehler aus v8 behoben: Namen einheitlich „Übergabe Lindenstraße“, drei Markierungen auf der Zeitleiste, Umbrüche, Links ohne Unterstrich.
- Logo-Entwürfe Claude A–D (`marke/logo/`) auf Tintenlila; Astra `frage-logo-wortlaut-1` eingereiht (cznay1).
Claude-Blindtest v9: (a) eher ja · (b) **gemischt** (Violett „häufigste KI-Farbe“, schwarze Pillen, Aufnahme nah an Sprachmemos durch Wellenlinie) · (c) Otter nein,
Sprachmemos teilweise. Fehler: „gratis 2 Ordner“ vs. 5 Ordner, Uhrzeit vs. Stelle im Gespräch doppeldeutig, „2 Sprecher“ trotz „Wer?“.

## Hellzeile v10 (Teil 4, 15.12. ~00:30 Wien, `bilder-v10/`) – Claude-Runde 3 von 3, **Platz 1 (Annahme)**
- Akzent **„Kopiertinte“ #8C1C9A** (Purpur, weg vom Standard-Violett #7C3AED/#8B5CF6), Hauptknöpfe (Stopp, Testen) in Akzent statt Schwarz.
- **Sprecherspur** als Bildsprache: je Gespräch ein dünner Streifen „wer wann sprach“ (Start), live „Wer spricht – bis jetzt“ (Aufnahme) statt Wellenlinie → weg von Sprachmemos.
- Start mit großer Überschrift „Gespräche“; Suche „bei 07:36“ (Stelle im Gespräch); Abschrift „2 Sprecher + 1 unbekannt“; Bezahl ohne Ordner-Grenze
  (stattdessen „Wichtige Sätze und Zusammenfassung“); Einstellungen ohne Zeitspalte (nur wo Zeit vergeht).
- Nach 3 Claude-Runden bleibt (b) bei Claude-Prüfern „gemischt“ – jede Akzentfarbe wurde als „Standard“ bezeichnet (Orange, Violett); die eigenen Zeichen
  (Zeitspalte, Sprecherspur, „Nirgendwohin. 0 Byte“, „Wer?“) werden jedes Mal als eigenständig gelobt. Entscheidung: v10 ist Platz 1 und wird gebaut;
  Astra R3 (`frage-design-wortlaut-3`, Bilder auf v10 getauscht, Zuordnung unverändert: Aufnahme A=v2/B=v4, Suche A=v5/B=v2, Ich A=v2/B=v5) entscheidet Farbe
  und Restpunkte; Wechsel ist billig (Werte zentral in Recipe.swift).

## Astra Runde 3 + Logo-Runde 1 ausgewertet (Teil 3, 15.12. ~02:45 Wien; Teil 4 im Nutzungslimit)
- `frage-design-wortlaut-3.md` (22:40 UTC) bewertete noch die **v7-Bilder (Orange)** – Lauf vor dem Bildtausch auf v10. Urteil: (a) noch nicht Spitzenniveau (kleine Beschriftungen,
  uneinheitliche Bedienelemente, Kontraste), (b) „eher menschliches Studio, mit KI-typischen Resten“, (c) nicht Otter-nah. Abschrift 8,5/10 stärkster Bildschirm, Start 8, Bezahl 6,5, Ordner 6 (Kürzel raus).
- A/B (Zuordnung unverändert): **Aufnahme B = v4** (79 : 59) · **Suche B = v2** (83 : 74) · **Ich A = v2** (73 : 69).
- **Einigung Claude + Astra jetzt für alle 7:** Start v3 · Aufnahme v4 · Abschrift v2 · Ordner v4 · **Suche v2** (Claude-Hellzeile-Test 4,00 : 3,95 knapp v5, frühere Claude-Runden v2;
  Astra klar v2 → v2) · Bezahl v5 · Ich v2. **Änderung gegenüber Teil-4-Annahme: Suche v5 → v2.**
- Verbesserungen Astra: Aufnahme – Live-Abschrift (2–3 Zeilen groß), Stopp weniger dominant; Suche – ganze Trefferzeile antippbar, „Zur Stelle“-Links weg, Treffertext größer;
  Ich – Vertrauenskarte „Ton und Abschrift bleiben auf diesem iPhone.“, Einstellungszeilen groß wie v5, „Alle Gespräche löschen“ abgesetzt + Bestätigung; Ordner – Kürzel weg.
- Farbe: Astra hält Orange für richtig; Orange ist aber im Stilregister an Fundwert vergeben → Teil-4-Wahl **Kopiertinte #8C1C9A** bleibt. Kopiertinte-Frage an Astra offen (nächste Runde).
- **Logo (`frage-logo-wortlaut-1.md`):** Astra Gesamtplatz 1 **C – Tintentropfen** (22/25) = Claude-Favorit C → **Einigung Logo C**. Verbesserungen: Welle auf einen Wellenzug
  reduzieren, der rechts in eine gerade Schriftzeile übergeht; im Dunkelmodus Welle hell zeichnen (Kopiertinte auf #0B0B0F nur 2,6 : 1). Platz 2 G „Zitatzug“, 3 E „Sprechfeder“.
