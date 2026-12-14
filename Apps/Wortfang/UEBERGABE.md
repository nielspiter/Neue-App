# Übergabe Wortfang (Sprachen lernen) – Projekt-id „sprachen“

Chat: „1 App-Programmierung › Sprachen lernen“ (Konto 2). Zweig: claude/sprachen-leitbild (von hebc7k). Wecker: „Wecker › Sprachen lernen (stündlich)“ (von der Steuerung angelegt).
Startauftrag: koordination/start/sprachen.md (cznay1). Entscheidungen: koordination/entscheidungen/sprachen.md. Projektseite: koordination/projektseite/projekte/sprachen.json.

## Stand 14.12.2026 ~20:00 Wien
- Erledigt: Branchenführer bestimmt (Duolingo, Abgleich Babbel), LEITBILD.md, SOLL.md (eigener Nutzen: eigene Fotos als Szenen, Wiederholung ohne Strafe), Aufbau-Variante.
- Nächster Schritt: Entwürfe – STILREGISTER lesen, ≥ 5 eigene Grundstile, je Bildschirm (Heute, Tagesrunde, Fangen/Kamera-Ergebnis, Szenen, Wörter, Ich, Bezahlseite)
  5 Varianten (1 Marktführer-Nachzeichnung + 4 eigene), Astra-Auftrag design-wortfang-entwurf-auftrag.md, Abstimmung, Platz 1 bauen.
- Danach Bau: Apps/Wortfang (XcodeGen nach docs/NEUE_APP_HINZUFUEGEN.md), Proxy-Rezept wortfang.ts, 8 Sprachen.

## Stand 14.12.2026 ~18:05 Wien
- Entwürfe fertig: Platz 1 überall Variante 2, Grundstil „Prägeband“; blinde Gegenprobe (Claude-Unter-Agent) bestanden: 7/7 „klar andere App“, „Agentur“. Werte in entwuerfe/bewertung.md.
- Astra: Entwurfslauf (frage-design-wortfang-entwurf-1) scheiterte am leeren OpenAI-Guthaben (Lauf 49336021762); Guthaben laut SOLL 20:20 wieder da, Zeile bleibt offen
  in anfrage.txt, dazu frage-name-wortfang-1. Läufe nie parallel starten (nur dispatch, wenn kein Lauf „Konzept-Gegenlesen“ läuft). Ergebnisse: docs/qualitaet/gegenlesen/<frage>.md auf cznay1.
- Name: „Wortfang“ fällt nach SOLL 19:50 durch; Claude-Vorschlag „Etiqo“ (marke/namen.md). Nach Astra-Einigung: Anzeigename, Texte, Logo umstellen (Ordner/Bundle intern egal).
- CI-Lauf 49336086454 (erste Übersetzung des Swift-Codes) wartet auf macOS-Rechner. Danach Fehler beheben, dann Prägeband in Stil.swift einbauen.

## Meilensteine (Schätzungen)
| Meilenstein | Datum | Schätzung |
|---|---|---|
| Leitbild + Soll | 14.12.2026 | erledigt |
| Entwürfe + Astra-Abstimmung, Platz 1 | 16.12.2026 | ja |
| Bau erste Fassung (8 Sprachen) | 21.12.2026 | ja |
| Prüflauf + TestFlight | 23.12.2026 | ja |
| Rückmeldung eingearbeitet | 08.01.2027 | ja |
| App-Store-Texte/Bilder 8 Sprachen | 15.01.2027 | ja |
| Veröffentlichung im App Store (nach Ja des Inhabers) | 29.01.2027 | ja |

## Code-Stand (14.12.2026 abends: Prägeband gebaut, nach CI-Lauf 49336086454)
Kein Mac in der Arbeitsumgebung: Die erste Fassung hat in CI-Lauf 49336086454 kompiliert und die Tests bestanden.
Der Prägeband-Bau (Commits ab 42bfe0ae, alle `[skip ci]`) ist nur offline geprüft; der nächste CI-Lauf steht aus.

**Was es gibt** (`Apps/Wortfang`, XcodeGen `project.yml`, Bundle `com.nielspiter.wortfang`, Proxy-ID `wortfang`):
- Einstieg über `CoreRoot`/`CoreServices`; Fragebogen (Lernsprache aus 8, Anlass, Niveau, Minuten/Tag), Plan-Seite, dann Hauptbereich.
  Aufbau-Variante im Rezept: shell floating · Fortschritt counter · Antworten tiles · Titel links · Bezahlseite calm · Analyse rings.
- **Grundstil Prägeband** (Platz 1, `entwuerfe/bewertung.md`) zentral in `Sources/Stil.swift`: Farben hell/dunkel (Kühlgrau #EDEEF0,
  Tinte #141414, Prägeband-Blau #1747A6, Rot #D7261E), Schrift-Rollen (Kopf 32 · Band-Zahl 22 · Titel/Wort 20 · Text 16 · Band 15 ·
  Notiz 13 · Etikett 11, alle mit Dynamic Type `relativeTo:`), 3-pt-Ecken, 2-pt-Linien statt Schatten, `PraegeBand` mit schrägem
  Anschnitt (`BandForm`), `PruefStempel`, `Etikett`, Tasten `WortTaste`/`WortRandTaste`/`WortLinkTaste`.
- **Schriften** in `Resources/Fonts` (SIL OFL, Lizenztexte daneben), in `project.yml` unter `UIAppFonts`: Staatliches-Regular und
  Assistant 400/600/800 (feste Schnitte aus der variablen Schrift von google/fonts mit fontTools erzeugt). Fehlt eine Schrift, nimmt die
  App die Systemschrift in derselben Rolle. Assistant hat ą, ć, ń, ź, ż nicht: bei Polnisch (App- oder Lernsprache) Systemschrift für Text.
- Eigene Fünfer-Leiste (`Views/RootView.swift`): Heute · Szenen · Fangen (Kamera, Mitte, blaues Feld mit Tinte-Rand) · Wörter · Ich.
- **Heute** (Entwurf Heute V2): Kopf mit Datum, Lernsprache, Serie als Zahl + 7 Striche (freier Tag rot); Tagesrunde oben
  („14 KARTEN FÄLLIG“, aus welchen Szenen, ca. Minuten, ohne Strafpunkte, ein Tipp); **Merktreppe** (`MerktreppeBild`, 5 Stufen
  1–3–7–14–30 Tage mit Wortzahl auf Bändern, ersetzt den Karteikasten); eigene Foto-Szenen mit Wort-Etiketten; Reise-Streifen
  („BOLOGNA · 12.04.2027 · noch 119 Tage“), sobald im Lernausweis eine Reise eingetragen ist.
- **Tagesrunde** (Entwurf Runde V2, `Views/RoundView.swift`, Logik `Lernlogik.swift`): Zähler „5/14“ + Bandleiste; Aufgaben im Wechsel
  Bild/Bedeutung → Wort (eigenes Foto mit roter Markierung am Ding, wenn die Lage bekannt ist; Antwort-Streifen mit Artikel-Spalte,
  erst wählen, dann „Prüfen“), Hören, Satz aus Bändern legen, **Tippen** (Artikel freiwillig, Akzente egal), **Sprechen**
  (`Spracherkennung.swift`: `SFSpeechRecognizer` mit `requiresOnDeviceRecognition = true`; ohne Erkennung oder Erlaubnis wird übersprungen,
  „Kann gerade nicht sprechen“ macht weitere Sprech-Aufgaben zu Hör-Aufgaben), Paare. Fehler: kein Abzug, das Wort kommt am Ende
  der Runde noch einmal und morgen wieder; Abschluss nennt die wiederholten Fehler.
- Wiederholung 1–3–7–14–30 Tage (`Wiederholung`, `Merktreppe`), Plan-Vorschau heute/morgen/diese Woche (`Planvorschau`),
  Serie mit einem freien Tag je Kalenderwoche (`Serie`, Wochenansicht `Serie.woche`).
- **Fangen** (Entwurf Fangen V2): `ScanFlowView` → Ergebnis mit nummerierten Marken am Foto (Lage `x`, `y` aus dem Proxy-Rezept,
  Ersatzlagen, wenn sie fehlen), Wortliste mit Sicherheit als Wort („sicher“, „ziemlich“, Stempel „bitte prüfen“), Zeile antippen =
  ändern/löschen mit Spickzettel, Szenen-Name, „Als Szene sichern · n Wörter“. Text-Fotos zeigen die gelesenen Zeilen.
- **Szenen** (Entwurf Szenen V2): Reiter Meine · Startpaket · Reise; Zeilen mit Foto-Ausschnitt, Wortzahl, fällig, Datum, Mini-Stapel;
  Startpaket zusätzlich als zweispaltige Liste. Szene: Foto mit Nummern, Wörter, Spickzettel, „Für die Reise“, Umbenennen/Löschen.
- **Wörter** (Entwurf Wörter V2): Merktreppe groß, Plan-Kasten heute/morgen/diese Woche, Suche, Filter, Liste mit „Stufe 3 · 21.12.“;
  Wort antippen = Bearbeiten mit Spickzettel (Artikel + Geschlecht, Mehrzahl, Regel der Lernsprache) und Stufe/Termin.
- **Ich** (Entwurf Ich V2): Lernausweis (Lerne, Niveau, Anlass, Abreise, Pro Tag, Erinnerung – jedes Feld direkt änderbar), Serie als
  7 Kästchen der Woche mit freiem Tag, App-Sprache „Wie das iPhone“ + 8 in zwei Spalten (sofort), Datenblatt, Abo, `CoreSettingsView`.
- Speicher nur auf dem iPhone: `WortSpeicher` (JSON in Application Support, Fotos als JPEG daneben), keine SwiftData. Neu je Wort `px/py`
  (Lage im Foto), je Szene `trip`; beide optional, ältere Daten bleiben lesbar.
- Startpaket `Resources/Startpaket.json`: 12 Szenen × 6 Wörter in **allen 8 Sprachen** (neu: pt in europäischem Portugiesisch, nl, pl;
  Polnisch ohne Artikel, Mehrzahl ohne Artikel). Prüfliste durch Muttersprachler steht vor der Freigabe noch aus (SOLL Abschnitt 4).
- Bezahlseite (Kern, Aufbau `calm`): Titel „Ehrlich gerechnet.“, zuerst was gratis bleibt (`paywall.free`), Vorteile, beide Preise
  (Jahr vorausgewählt), Abbuchungstag, Erinnerung und Kündigen-Hinweis setzt der Kern. `wortfang.premium.yearly` 49,99 €/Jahr,
  `wortfang.premium.monthly` 8,99 €/Monat (Beispielpreise), 7 Tage Test, 3 Gratis-Fotos; Startpaket und Tagesrunde immer gratis.
  Die Beleg-Optik des Entwurfs (gestrichelter Ablauf-Kasten) kann der Kern nicht; dafür wäre ein Kern-Wunsch nötig.
- Texte: 264 Schlüssel in de, en, fr, es, it, pt, nl, pl (`Localizable.strings`, `InfoPlist.strings` mit Kamera-, Mikrofon-,
  Spracherkennungs-Text); alte Karteikasten-Texte entfernt.
- Proxy-Rezept `proxy/src/recipes/wortfang.ts` (Fassung 2: zusätzlich `x`, `y` je Wort) + Test `proxy/test/wortfang.test.ts`;
  `docs/wortfang/privacy.html`, `support.html` (Platzhalter für Name/E-Mail); `screenshots.txt`; Eintrag in `scripts/aktive_apps.txt`.

**Offline-Prüfungen (14.12. abends, Prägeband-Bau)**
- `python3 scripts/check_strings.py`: Übersetzungen OK (nur Hinweise „unbenutzt“ für dynamische Schlüssel `lang.*`, `starter.*`, `tab.*`,
  `hint.rule.*`, `gender.*`); kein pauschaler Datenschutz-Satz in Wortfang.
- `cd proxy && npm test`: 95 von 95 grün; `npm run typecheck`: ohne Fehler.
- `koordination/zugang1/kernimport.py HEAD Wortfang`: 21 Dateien, 0 auffällig.
- `koordination/zugang1/quellwaechter.py HEAD Wortfang`: 2 Treffer zu `DataSheetTests` wie vorher (gibt es in Wortfang nicht, nicht zutreffend).
- Syntax aller 21 Swift-Dateien mit tree-sitter-swift geparst: 0 Fehler (ersetzt keinen Compiler).
- Tests ergänzt: Startpaket vollständig in allen 8 Sprachen (12 × 6, erlaubte Artikel), Merktreppe-Zählung, Plan-Vorschau, Wochen-Serie
  mit freiem Tag, Tippen/Sprechen-Vergleich, Spickzettel, Reise-Tage, Lage im Foto, Runde mit/ohne Sprech-Aufgabe.

**Offen**
- CI-Lauf für den Prägeband-Bau (Kompilierfehler möglich, siehe Risiken). Danach Bildschirmfotos mit dem neuen Stil.
- „3 Fotos je Tag gratis“ (SOLL V2): der Kern kennt nur eine Gesamtzahl → jetzt 3 insgesamt (Wunsch an den Kern in APP.md).
- Prüfliste 200 Alltagswörter je Sprache (Artikel/Geschlecht) und Muttersprachler-Durchsicht des Startpakets (besonders pt, nl, pl).
- Proxy mit Fassung 2 des Rezepts veröffentlichen (`proxy.yml`), sonst fehlen die Lagen und die App nutzt Ersatzlagen.
- Name („Etiqo“?) und App-Symbol (Platzhalter); Fragebogen-Texte des Kerns folgen der iPhone-Sprache (Kern hat nur de/en).

**Risiken für den nächsten Kompilierlauf**
- Neu und nie kompiliert: `Spracherkennung.swift` (`AVAudioApplication`, `SFSpeechRecognizer`, `installTap`), `Font.custom(…, relativeTo:)`
  mit `.width(.condensed)`-Ersatz, `switch` über `Font.Weight`, `.textCase(nil)` im Ternär, Tupel-Listen in `SzenenFoto`,
  `Menu { Picker }` im Lernausweis, `Text + Text` mit `.font`/`.foregroundColor`.
- Schriften: Die PostScript-Namen (`Staatliches-Regular`, `Assistant-Regular/-SemiBold/-ExtraBold`) sind in den Dateien gesetzt;
  stimmen sie nicht, greift still die Systemschrift (kein Absturz).
- Achtung Zweig: Die Entwurfs-Commits 1123a10d und baeba4a8 haben Code, Proxy-Rezept und den CI-Eintrag versehentlich gelöscht
  (wiederhergestellt mit 46aab916 und 16d6d298). Vor jedem Entwurfs-Commit nur `Apps/Wortfang/entwuerfe/` aufnehmen
  (`git commit -- Apps/Wortfang/entwuerfe`) und danach prüfen: `git ls-tree -r --name-only HEAD Apps/Wortfang/Sources | wc -l` muss mindestens 20 sein (seit dem Prägeband-Bau).
