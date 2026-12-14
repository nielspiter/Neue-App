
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
