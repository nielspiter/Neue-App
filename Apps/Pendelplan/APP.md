# Pendelplan (Ordner; Anzeigename „Alternio“, Projekt-id `eltern`)

**Zweck:** Für getrennte Eltern: Umgangsplan (Wechselmodell-Vorlagen, Ferien je Bundesland), Übergaben, gemeinsame Ausgaben mit Saldo,
Absprachen und Kinder-Infos an einem Ort – nur auf dem eigenen iPhone, ohne Konto. Foto von Elternbrief oder Kassenbon wird zu Termin oder Ausgabe.
Weitergabe nur selbst ausgelöst (PDF, Kalenderdatei, Text).

**Zielgruppe:** getrennte Eltern mit Kindern 0–17 in DE/AT/CH (später EU), Residenz- und Wechselmodell.

| Was | Wert |
|---|---|
| Ordner / Anzeigename | `Apps/Pendelplan` / „Alternio“ (Abstimmung 15.12.2026, `marke/NAME.md`; ändern in `project.yml`, `Sources/Brand.swift` und `Resources/*.lproj/InfoPlist.strings`) |
| Bundle-ID (Vorschlag) | `com.nielspiter.alternio` |
| Proxy-Rezept | `proxy/src/recipes/pendelplan.ts` (Rezept-id `pendelplan`) |
| Abos (Annahme A4) | Monat 3,99 €, Jahr 29,99 €, 7 Tage gratis; kein Wochenabo |
| Gratis | Plan, Heute, Kinder-Infos |
| Sprachen | DE, EN, FR, ES, IT, PT, NL, PL mit Sprachauswahl im Profil |

## Aufbau-Variante (Vorschlag für docs/VARIANTEN.md, Eintrag durch die Steuerung; endgültig nach Entwurfs-Abstimmung)
| App | Menü | Fortschritt | Antworten | Titel | Einstieg | Bezahlseite | Analyse | Rahmen | Fahrplan | Karten | Knöpfe | Hintergrund | Schrift |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| Pendelplan (getrennte Eltern) | classic | eigene Seite | rows | links | planThenMain | eigene Seite | beam | portrait | timeline | outlined | capsule, solid | grouped | default, semibold |

Bild der App „Zwei Häuser“ (Meisterentwurf 25.12.2026, `Sources/Views/House.swift`, Farben und Maße nur in `Sources/Style.swift`): Ein Haus
ist ein ganzer Aufenthalt, seine Breite sind die Nächte (oder der Anteil in Euro), jedes Fenster ist eine Nacht. Satteldach in Zinnober = du,
Pultdach in Blau = die andere Person, flache Wände ohne Glanz. Gelb ist nur das Licht der heutigen Nacht, am Wechseltag also schon im neuen
Zuhause. Schwarzer Kreis = Termin, Strich = Feiertag, gestrichelt = noch nicht vereinbart, leer oder nicht nötig.
Weißer Grund, keine Karten, Knöpfe schwarz; Blau bedeutet immer nur die andere Person. Dunkel sind „Du“-Tage dunkelrot, nicht braun.

Regeln der Seiten:
- Heute: Unter jedem Haus fasst ein helles Band in seiner Farbe die Tage zusammen. Dann Packliste (offene Sachen zuerst), dann die Anfrage, auf jedem iPhone in dieser Reihenfolge; nur bei mehr als zwei Sachen steht auf niedrigen Bildschirmen die Anfrage davor.
- Brief: je unsicherer Angabe eine Frage mit der Stelle aus dem Foto (Texterkennung nur auf dem iPhone, `LetterFinder`; `LetterStrip` rückt sie
  gerade und misst Zeilen und Wortlücken im Foto, die gelbe Markierung folgt ganzen Wörtern; auf hohen iPhones je zwei Zeilen darüber und darunter; darunter steht die Angabe mit den Wörtern davor noch einmal groß und kräftiger; während der Suche und wenn nichts gefunden ist: Foto und gelesener Satz), dann „Wer geht hin?“, dann alle Termine über der Straße. Erst deren Knopf trägt sie in den Plan ein.
- Tausch: Anfragen trägt man selbst ein, auch die des anderen Elternteils. Jede nennt, wer die Kinder dann hat und was dafür zurückkommt
  (`returnDay`; `PlanCalculator.settled` zählt nur Nächte, die laut Plan wirklich wechseln, und gibt genauso viele zurück). Frage und Antwort gehen nur über das Teilen-Menü hinaus. Die Zahl am Reiter „Plan“ = offene Anfragen.
- Ausgaben: „Als bezahlt markieren“ fragt nach und ist nur der eigene Eintrag; die App überweist nichts.
- Bericht und Kalenderdatei gehen an Dritte: Dort stehen Namen (`publicNames`), nie „ich“ oder „mir“. Ohne eigenen Namen „Elternteil 1“.
  Notizen zu Übergaben und Absprachen kommen nur nach Auswahl im Bericht vor (jedes Mal neu aus), nie in die Kalenderdatei. Die Kalenderdatei
  aus dem Plan nennt auch Termine (nur Titel, Tag, Uhrzeit, Kinder, wer sich kümmert), die aus dem Bericht nur Übergaben. Die große
  Vorschau zeigt Wort für Wort, was hinausgeht. „Offen“ im Bericht zählt nur den Zeitraum und sagt das.
- Foto: Ohne Adresse des Vermittlungs-Dienstes sagt die App, dass die Auswertung nicht möglich ist; kein Beispiel, nichts gilt als verbraucht.
  Der Beispielbrief kommt nur im Testbau mit `-shotScan YES`. Beleg ohne Datum: erst nach Wahl des Tages zu sichern. Fremde Währung: Betrag leer.
- Assistent: Namen zuerst, dann Rhythmus, Beginn, Uhrzeit und Ort, Vorschau.
- Kinder: jede Seite gleich aufgebaut; leere Angaben sind Zeilen zum Eintragen. Nur der geteilte Ausweis sagt „keine Angabe“.
- Größte Schrift: höchstens Stufe A3 (`Style.largestType`), fester Fuß nur für den Hauptknopf auf „Heute“ und beim Prüfen des Briefs, lange Wörter begrenzen ihre Zeile (`keepsWords`).

Wortwahl: Richtungen statt Schulden („77,95 € von Jana an dich“), „passt nicht“ statt „abgelehnt“ beim Antworten.

## Neue Gestaltung zum Vergleich (`LookVariant.bold`, nur Testversionen)
Startargument `-lookVariant bold` oder „Ich“, „Gestaltung zum Testen“; im App Store gilt immer die bisherige. Zwei leere Seiten (31.12.2026, `StartPages.swift`):
„Heute“ ohne Plan zeigt vier Rhythmen als Straßen zum Antippen (`PlanWizard.startModel`), „Ausgaben“ ohne Ausgabe zwei Häuser: Antippen legt eine Ausgabe mit
dieser Person an. Vor dem Einreichen `LookVariant.inThisBuild` auf `false`.

## Datenblatt (geprüft in `Tests/DataSheetTests.swift`)
- Zur Foto-Auswertung (Vermittlungs-Dienst, speichert nichts): die 1–2 Fotos des Dokuments, die Sprache und das Land
  (beides setzt der Kern automatisch) und das heutige Datum (`today`, damit Termine ohne Jahr richtig eingeordnet werden).
  Keine Namen, kein Plan, keine Ausgaben, keine Kinder-Infos.
- Nur auf dem Gerät: Plan, Tausch, Übergabe-Notizen, eigener Name (freiwillig), Termine, Ausgaben, Belegfotos, Kinder-Infos, Einstellungen
  (JSON-Datei in „Application Support“, Dateischutz „complete“, von der Geräte-Sicherung ausgenommen, kein iCloud).
- Datensicherung nur als verschlüsselte Datei (AES-GCM, Kennwort) über das Teilen-Menü.

- Erinnerung am Vorabend von Übergaben und Terminen: lokale Mitteilung (`Sources/HandoverReminders.swift`), ohne Namen und ohne
  Titel des Termins, nur nach Einschalten. Je 20 Übergaben und 20 Tage mit Terminen.
- Wiederkehrende Termine (`repeatWeeks` 1 oder 2): eine Reihe, je Tag eine Kopie mit derselben Kennung. Eine Änderung gilt ab dem geöffneten
  Tag, davor bleibt alles stehen.

## Schulferien
`Resources/Schulferien.json` kommt aus `tools/schulferien.py` (Tabelle mit Prüfungen, `--check` vergleicht). Alle 16 Bundesländer von
Weihnachten 2026 bis Sommer 2028. Einmal im Jahr ergänzen. Bewegliche Ferientage der Schulen fehlen bewusst.

## Regeln der Rechnung
- Gezählt werden Nächte: Ein Tag gehört dem Elternteil, bei dem die Kinder übernachten. Am Übergabetag gilt bis zur Uhrzeit noch der vorige.
- Zugestimmter Tausch geht vor Ferienaufteilung, die geht vor dem Muster. Geteilt werden Ferien ab 5 Tagen.
- Ein neuer Plan ab einem späteren Tag archiviert den alten (`PastPlan`). Vor dem ersten Plan wird nichts gezählt.
- Beim Ändern ist der nächste Wechsel vorbelegt, die Reihenfolge der Tage läuft bei gleichem Rhythmus weiter (`PlanDraft.keepsRhythm`). Ein Beginn vor
  heute zeigt, wie viele Nächte sich ändern, und wird eigens bestätigt.
- Ferienteilung, Bundesland und eigene Ferien gelten bei Änderung ab heute (`AppData.pastHolidays`); vergangene Nächte bleiben.
- Anteile rechnet nur `Expense.parts` (ganze Cent, zusammen immer der Betrag). Termine können mehrere Tage dauern (`FamilyEvent.endDay`).
