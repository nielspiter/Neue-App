# Übergabe Wortfang (Sprachen lernen) – Projekt-id „sprachen“

Chat: „1 App-Programmierung › Sprachen lernen“ (seit 18.12. Konto 1, `besitzer`; kein Wecker, durchgehende Runde). Zweig: claude/sprachen-leitbild (von hebc7k).
Startauftrag: koordination/start/sprachen.md (cznay1). Entscheidungen: koordination/entscheidungen/sprachen.md. Projektseite: koordination/projektseite/projekte/sprachen.json.

## Stand 28.12.2026: FM1 Größeres Startpaket, Etappe 1 (Zweig claude/funktion-wortfang, noch nicht gebaut oder getestet)
- **Fertig**: 20 Szenen × 8 Wörter = 160 je Sprache (vorher 12 × 6 = 72). Acht neue Szenen mit freien Fotos: Wohnzimmer, Schreibtisch, Markt, gedeckter Tisch
  (Stufe 2), Berge, Bauernhof, Strand, Hafen (Stufe 3); dazu zwei Wörter je alter Szene. Bestehende Nutzer bekommen alles nachgeliefert (`ensureStarterPack`).
- **Offen (Ziel: 40 Szenen, rund 320 Wörter)**: 20 weitere Szenen. Themenideen: Bad, Schlafzimmer, Garten, Park, Spielplatz, Fahrrad, Auto, Flughafen, Museum, Bibliothek,
  Schule, Sport, Bäckerei, Eisdiele, Blumenladen, Werkstatt, Post, Zoo, Winter, Kinderzimmer.
- **Neue Wörter hinzufügen**: in `Startpaket.json` immer `"ab": 3` (nächste Fassung) setzen, sonst gelten sie bei bestehenden Nutzern als schon geliefert. Dazu Lage in
  `Startlagen.json`, Titel `starter.<id>` in 8 Sprachen, Anlass in `Anlass.vonStartszene`, Zeile in `LIZENZEN-Startbilder.md`, Zahlen in den Tests.
  Bild 1365 × 1024; Lagen am Bild messen und mit gezeichneten Kästen nachsehen. Kein Wort (Grundform) doppelt in einer Sprache.
- **Fotos suchen**: Lauf `beispielfotos.yml` über `qa/beispielfotos/anfrage.json` (Zweig claude/project-thread-3eas0q, nur Schlüssel „Wortfang“); Ergebnisse dort unter
  `qa/beispielfotos/Wortfang/kandidaten/`. Kurze Suchen aus zwei Wörtern mit `haslicense:unrestricted` gehen; lange Suchen finden nichts.
- **Geprüfte Kandidaten, brauchbar**: w2-strand-6, w2-berge-1, w2-berge-5, w2-schreibtisch-1/4/6, w2-wohnzimmer-3, w2-bibliothek-1/5, w2-blumenladen-5/6 (kyrillisches Schild
  wegschneiden), w1-fahrrad-1, w2-altstadt-3, w2-naehen-3/5, w2-garten-b-2, w1-spielplatz-6 (grau, nur zur Not), w1-spielplatz-2 (winziges Kind im Bild).
- **Geprüft und verworfen**: historische und schwarzweiße Bilder, Zeichnungen, Marken (w2-schreibtisch-3/5, Spielzeug 6), erkennbare Gesichter (w2-strand-5, Spielzeug 4), schmutzige Bäder.

## Stand 24.12.2026: Funktionsprüfung und neues Aussehen (auf neuem Kern, noch nicht auf einem Mac gebaut)
- **Plan und Tage**: Regeln siehe `APP.md`, Abschnitt „Regeln des Plans“. `WortSpeicher.jetzt` lesen, nicht `CoreClock.now`, wenn sich eine Ansicht beim
  Tageswechsel neu zeichnen soll. `RootView.neuerStand()` läuft beim Öffnen, um Mitternacht und nach Zeitumstellung.
- **Daten**: unlesbare Datei wird beiseitegelegt, nie überschrieben; misslungenes Sichern wird gemeldet; „Alle Daten löschen“ = `AppDaten.allesLoeschen`
  (neue Einstellungs-Schlüssel mit `learn.`, `trip.` oder `reminder.` beginnen lassen, sonst dort eintragen).
- **Erinnerung**: 14 einzelne Termine statt Wiederholung (`Erinnerung.termine`), heute keine, wenn schon geübt.
- **Bilder**: `Resources/Startbilder` (12 mit KI erzeugte Fotos + `Startlagen.json` mit Mitte und Größe je Ding; Herkunft in `BILDNACHWEISE.md`); Wortschilder in `Sources/Views/Szenenbild.swift`.
  Wörter ohne Lage bekommen kein Schild. Eigene Schriften (Staatliches, Assistant) entfernt, sie waren unbenutzt.
- **Texte mit Zahl**: `TN("schluessel", zahl)` braucht `schluessel`, `.one` und `.few` in allen 8 Sprachen.
- Neue Startargumente für Fotos: `-shotTask tippen|satz|paare|hoeren|sprechen|fertig`, `-shotOpen starter`.

## Stand 18.12.2026 ~21:10 Wien (Konto 1)
- **In TestFlight** (Lauf 50368726370, „Upload succeeded“). Letzte grüne Prüfläufe: 50265004249 (Artikel-Prüfung), 75dc317f (Marken, Demo-Foto).
- Nach Bildschirmfoto-Prüfung behoben: Marken saßen neben den Dingen (`SzenenFoto.punkt`, echter Fehler), Merktreppe ohne Stufen,
  Beispiel-Ergebnis nur deutsch (jetzt `DemoFang-<sprache>.json`), rote Platzhalter-Fläche (jetzt `Resources/DemoPhotos/demo-scan.jpg`),
  leeres erstes Heute-Foto (doppelte Zeile in `screenshots.txt`).
- Mac-Läufe: brechen nach 15 Min ohne Rechner ab; bei Fehlschlag einzelne Jobs neu starten (`rerun-failed-jobs`). Ablegen mit `aus_lauf`
  löscht die Fotos des fehlenden Teils – danach aus dem vorigen Stand wiederherstellen.

## Stand 18.12.2026 ~10:00 Wien (Konto 1)
- Design nach Projektstandard (`koordination/DESIGN_STANDARD.md`): Grundstil „Mohn leicht“ zentral in `Sources/Stil.swift` (Hellgrau, weiße Karten Radius 20/12,
  SF Pro, schwarze Pillen-Taste, Akzent Mohnrot #D52B23; „falsch“ Graphit). Schalter `-stil blau|tinte`. Neues App-Symbol (`marke/logo/v2/`).
  Blindprüfung (Claude-Unteragent) umgesetzt: Auswahl nur Rahmen+Tönung, Merktreppe zart getönt, Filter schwarz.
- Reise-Modus (`Reise.vorrang`, `RundenPlan.auswahl(vorrang:)`) mit Test.
- Store-Texte 8 Sprachen `docs/store-texte.md|json` (Skript im Chat erzeugt, Zeichen geprüft). Übersetzungen PT/NL/PL gegengelesen und korrigiert.
- `BEGRUENDUNG.md` und `VORSTELLUNG.md` geschrieben. Bildschirmfotos: `screenshots.txt` (+ Alternativen `a-*`, Store `s-*`), Lauf „Bildschirmfotos“ mit apps=Wortfang.
- Apple: Bundle-ID com.nielspiter.wortfang angelegt (Lauf 50254701869); **App-Eintrag in App Store Connect fehlt** → TestFlight erst danach
  (`gh api -X POST repos/nielspiter/neue-app/actions/workflows/testflight.yml/dispatches -f ref=claude/sprachen-leitbild -f inputs[app]=Wortfang`).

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

## Code-Stand (15.12.2026: Bau Runde 2 nach der Design-Abstimmung, auf Prägeband-Stand aus CI-Lauf 49393821965)
Kein Mac in der Arbeitsumgebung: Der Prägeband-Bau hat in CI-Lauf 49393821965 kompiliert und die Tests bestanden.
**Bau Runde 2** (Commit „Pictolex: Bau Runde 2 …“, `[skip ci]`) ist nur offline geprüft; der nächste CI-Lauf steht aus.

**Neu in Bau Runde 2** (Abstimmung Runde 2, `entwuerfe/abstimmung.md`; vom Inhaber vorab freigegeben; alles im Prägeband-Stil, keine Farben/Schriften von Astra):
- Szenen → Astra 4-b „Anlassindex“, Wörter → Astra 5-b „Persönliches Lexikon“, Ich → Astra 6-a „Persönlicher Reiseplan“,
  Bezahlseite → Astra 7-a „Der klare Vertrag“ (Kern-Bezahlseite mit neuen Texten + eigene Seite `VertragView` davor).
  Heute, Tagesrunde, Fangen bleiben V2 (Heute: Runde 3 offen).
- Astra-P0 alle umgesetzt: (1) „Vorschlag“ / „bitte prüfen“ / „geprüft“ statt „sicher/ziemlich“ (Schlüssel `catch.trust.*` gelöscht);
  neues Feld `WordCard.confirmed` (+ `istGeprueft`, `wiederholbar`), `CaughtWord.geprueft`; unsichere Wörter (`needsReview`) kommen erst nach
  „Stimmt so“ oder Bearbeiten in Runde und Fälligkeit (`RundenPlan.auswahl`, `faelligeZahl`, `SceneEntry.dueCount`).
  (2) „Runde: 15 Aufgaben“ + „danach noch 18 fällig, ohne Strafe“ getrennt (`RundenPlan.umfang` → `RundenUmfang`); Fehler verlängern
  die Runde nicht mehr, sondern landen in einem freiwilligen Extra-Block am Ende mit eigenem Zähler „Extra 1/3“ (`merkeFehler`, `extraBlock`).
  (3) Erklärsprache (`Erklaersprache`, Schlüssel `native.language`, leer = Sprache des iPhones) getrennt von der App-Sprache; geht als
  `native_language` an den Proxy und ins Startpaket; Wechsel übersetzt das Startpaket neu, Lernstand bleibt (`uebersetzeStartpaket`).
  (4) Vor dem ersten Hochladen: Zustimmungsseite des Kerns (`AIConsentView`) mit eigenem Satz `consentNote` = `consent.note`
  (verkleinertes Foto + Lernsprache, Erklärsprache, Niveau; nicht gespeichert). (5) Keine festen Knopfbreiten: Artikel-Spalte
  `minWidth`, Fangen-Platz in der Leiste `minWidth`, Wörter in Antworten und Reitern brechen um, `ViewThatFits` für Reiter/Aktionen.
- „Jetzt üben“ im Lexikon: `RoundView(einzelWort:)` mit `RundenPlan.einzel` (Bedeutung, Hören, Tippen, Satz), zählt nicht für Plan/Serie.
- Anlässe: `Anlass` (essen, unterwegs, zuhause, gesundheit, gespraech, andere); Startpaket fest zugeordnet, eigene Fotos nach gleichen
  Wörtern im Startpaket, in der Szene änderbar (`SceneEntry.anlass`, `setAnlass`). Lexikon-Gruppen: `Register`.
- 99 neue Text-Schlüssel in allen 8 Sprachen, 29 alte entfernt (333 Schlüssel). `docs/wortfang/privacy.html`: „Sprache der App“ → Erklärsprache.

**Was es gibt** (`Apps/Wortfang`, XcodeGen `project.yml`, Bundle `com.nielspiter.wortfang`, Proxy-ID `wortfang`):
- Einstieg über `CoreRoot`/`CoreServices`; Fragebogen (Lernsprache aus 8, Anlass, Niveau, Minuten/Tag), Plan-Seite, dann Hauptbereich.
  Aufbau-Variante im Rezept: shell floating · Fortschritt counter · Antworten tiles · Titel links · Bezahlseite calm · Analyse rings.
- **Grundstil Prägeband** (Platz 1, `entwuerfe/bewertung.md`) zentral in `Sources/Stil.swift`: Farben hell/dunkel (Kühlgrau #EDEEF0,
  Tinte #141414, Prägeband-Blau #1747A6, Rot #D7261E), Schrift-Rollen (Kopf 32 · Band-Zahl 22 · Titel/Wort 20 · Text 16 · Band 15 ·
  Notiz 13 · Etikett 11, alle mit Dynamic Type `relativeTo:`), 3-pt-Ecken, 2-pt-Linien statt Schatten, `PraegeBand` mit schrägem
  Anschnitt (`BandForm`), `PruefStempel`, `Etikett`, Tasten `WortTaste`/`WortRandTaste`/`WortLinkTaste`.
- **Schriften**: seit 24.12.2026 nur Systemschrift.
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
  Ersatzlagen, wenn sie fehlen), Wortliste mit Prüfstand („Vorschlag“, Stempel „bitte prüfen“, nach Ändern „geprüft“), Zeile antippen =
  ändern/löschen mit Spickzettel, Szenen-Name, „Als Szene sichern · n Wörter“. Text-Fotos zeigen die gelesenen Zeilen.
- **Szenen** (Astra 4-b „Anlassindex“, `ScenesView`): Suche „Ort, Szene oder Wort suchen“, Filter Alle · Eigene Fotos · Startpaket,
  Gruppen nach Anlass mit großer Nummer (01 Essen & Trinken, 02 Unterwegs, 03 Zu Hause …), Zeile mit Vorschaubild, Herkunft
  („Eigenes Foto · 7 Wörter“ / „Startpaket · il caffè, la tazza …“), „3 fällig“. Szene: Foto mit Nummern, Wörter, Spickzettel,
  Anlass ändern, „Für die Reise“, Umbenennen/Löschen. (Reiter Meine/Startpaket/Reise und Mini-Stapel entfallen.)
- **Wörter** (Astra 5-b „Persönliches Lexikon“, `WordsView`/`LexikonEintrag`): Suche in Erklär- und Lernsprache, Reiter A bis Z ·
  n fällig · Nach Szene · n prüfen, Register mit großen Buchstaben; aufgeklappter Eintrag: Wort mit Artikel, Übersetzung · Mehrzahl,
  Beispielsatz mit Übersetzung, Herkunfts-Szene (Link), Prüfstand, „Stufe 3 von 5 · 7-Tage-Stufe · heute fällig“, Anhören ·
  Stimmt so · Jetzt üben · Bearbeiten. Merktreppe nur noch auf Heute (passte nicht kompakt).
- **Ich** (Astra 6-a „Persönlicher Reiseplan“, `ProfileView`): „Ich lerne Italienisch für“ + Ort groß + rotes Datums-Band, „Reise ·
  Grundlagen · 10 Minuten täglich“, „Plan ändern“ (`PlanAendernSheet`: Anlass, Niveau, Minuten, Reise); „18 Tage Serie“ mit
  Wochenstreifen und Satz zum freien Tag; Einstellungen als Liste: App-Sprache, Erklärsprache, Lernsprache (je Unterseite
  `SprachWahlView`, eine Wahl, „Wie das iPhone“ + 8), Erinnerung, Fotos und Datenschutz (`DatenblattView`), Abo und Käufe
  (`VertragView`), Abo/Datenschutz/Hilfe (`CoreSettingsView`).
- Speicher nur auf dem iPhone: `WortSpeicher` (JSON in Application Support, Fotos als JPEG daneben), keine SwiftData. Neu je Wort `px/py`
  (Lage im Foto), je Szene `trip`; beide optional, ältere Daten bleiben lesbar.
- Startpaket `Resources/Startpaket.json`: 12 Szenen × 6 Wörter in **allen 8 Sprachen** (neu: pt in europäischem Portugiesisch, nl, pl;
  Polnisch ohne Artikel, Mehrzahl ohne Artikel). Prüfliste durch Muttersprachler steht vor der Freigabe noch aus (SOLL Abschnitt 4).
- Bezahlseite (Astra 7-a „Der klare Vertrag“): Kern-Seite `calm` mit Kopf „Deine Reise. Dein Wortschatz.“, Nutzen als Unterzeile,
  Vorteile (Speisekarten zuerst), beide Preise (Jahr vorausgewählt), Abbuchungstag, Erinnerung, Kündigen und „Gratis bleiben“ setzt der Kern.
  Was der Kern nicht kann (links bündiger Nutzen mit fetten Stichworten, „Heute zahlst du nichts. Erste Abbuchung: Datum · Preis“,
  „Gratis weitermachen“), zeigt die eigene Seite `VertragView` (Ich → Abo und Käufe) mit echten StoreKit-Preisen (sonst Beispielpreise,
  so benannt); ihr Knopf öffnet die Kern-Bezahlseite, dort wird gewählt und gekauft. Die Kern-Bezahlseite nach dem 3. Foto erscheint
  ohne diese Vorseite (Kern-Ablauf). `wortfang.premium.yearly` 49,99 €/Jahr, `wortfang.premium.monthly` 8,99 €/Monat (Beispielpreise),
  7 Tage Test, 3 Gratis-Fotos; Startpaket und Tagesrunde immer gratis.
- Texte: 333 Schlüssel (Bau Runde 2) in de, en, fr, es, it, pt, nl, pl (`Localizable.strings`, `InfoPlist.strings` mit Kamera-, Mikrofon-,
  Spracherkennungs-Text); alte Karteikasten-Texte entfernt.
- Proxy-Rezept `proxy/src/recipes/wortfang.ts` (Fassung 2: zusätzlich `x`, `y` je Wort) + Test `proxy/test/wortfang.test.ts`;
  `docs/wortfang/privacy.html`, `support.html` (Platzhalter für Name/E-Mail); `screenshots.txt`; Eintrag in `scripts/aktive_apps.txt`.

**Offline-Prüfungen (15.12., Bau Runde 2)**
- `python3 scripts/check_strings.py`: Übersetzungen OK (nur Hinweise „unbenutzt“ für dynamische Schlüssel `lang.*`, `starter.*`, `tab.*`,
  `hint.rule.*`, `gender.*`); kein pauschaler Datenschutz-Satz in Wortfang.
- `koordination/zugang1/kernimport.py HEAD Wortfang` (cznay1): 22 Dateien, 0 auffällig. `quellwaechter.py HEAD Wortfang`: 2 Treffer zu
  `DataSheetTests` wie vorher (gibt es in Wortfang nicht, nicht zutreffend).
- Syntax aller 22 Swift-Dateien (Quellen + Tests) mit tree-sitter-swift: 0 Fehler (ersetzt keinen Compiler). Proxy unverändert.
- Neue Tests: Runde vs. fällig (`testRoundSizeAndDueWordsAreCountedSeparately`), Vorschläge warten auf OK, Extra-Block/Einzel-Übung,
  Erklärsprache getrennt von der App-Sprache (inkl. `native_language` im Kontext), Anlassindex, Register, Speicher (bestätigen, Anlass,
  Startpaket neu übersetzen).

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

**Risiken für den nächsten Kompilierlauf (Bau Runde 2)**
- Neu und nie kompiliert: `VertragView` (`import StoreKit`, `Product.displayPrice`, `price / Decimal(12)` mit `priceFormatStyle`,
  `Double.formatted(.currency(code:))`), `Picker(selection:content:label:)` mit `Binding(get:set:)` in der Szene, `ViewThatFits` mit
  `@ViewBuilder`-Eigenschaften, `fullScreenCover(item:)` für `RoundView(einzelWort:)`, `NavigationLink(value:)` im Lexikon-Eintrag,
  Memberwise-Init `RoundView(einzelWort:onClose:)`, neue Felder mit Standardwert in `WordCard`/`CaughtWord`/`SceneEntry`.
- Laufzeit: `RundenPlan.umfang` baut die Runde bei jedem Zeichnen von „Heute“ (klein, aber beobachten).

**Risiken für den nächsten Kompilierlauf (Prägeband-Bau, in CI-Lauf 49393821965 bestanden)**
- Neu und nie kompiliert: `Spracherkennung.swift` (`AVAudioApplication`, `SFSpeechRecognizer`, `installTap`), `Font.custom(…, relativeTo:)`
  mit `.width(.condensed)`-Ersatz, `switch` über `Font.Weight`, `.textCase(nil)` im Ternär, Tupel-Listen in `SzenenFoto`,
  `Menu { Picker }` im Lernausweis, `Text + Text` mit `.font`/`.foregroundColor`.
- Achtung Zweig: Die Entwurfs-Commits 1123a10d und baeba4a8 haben Code, Proxy-Rezept und den CI-Eintrag versehentlich gelöscht
  (wiederhergestellt mit 46aab916 und 16d6d298). Vor jedem Entwurfs-Commit nur `Apps/Wortfang/entwuerfe/` aufnehmen
  (`git commit -- Apps/Wortfang/entwuerfe`) und danach prüfen: `git ls-tree -r --name-only HEAD Apps/Wortfang/Sources | wc -l` muss mindestens 20 sein (seit dem Prägeband-Bau).
