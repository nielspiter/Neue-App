# Haarbild (Arbeitsname)

**Zweck:** Haar und Kopfhaut fotografieren und über Monate ehrlich vergleichen: Haardichte je Zone,
Norwood-/Ludwig-Stufe als Schätzung, Kopfhaut-Zustand und eine Pflege-Routine zum Abhaken.

**Zielgruppe:** Erwachsene (18+) in Deutschland und Österreich, die lichter werdendes Haar beobachten oder ihre Kopfhaut
pflegen wollen, ohne jeden Tag im Spiegel zu suchen.

| Was | Wert |
|---|---|
| Bundle-ID | `com.nielspiter.haarbild` |
| Proxy-ID | `hair` (`proxy/src/recipes/hair.ts`) |
| Abos | `haarbild.premium.yearly` (Vorschlag 34,99 €, 7 Tage gratis), `haarbild.premium.monthly` (7,99 €). Bewusst kein Wochen-Abo (Haar ändert sich über Monate) |
| Gratis | 3 Haar-Checks; Verlauf, Vergleich und Bericht bleiben immer frei |
| Aufbau | flache Leiste mit drei Wörtern (Heute, Vergleich, Ich), Fragebogen mit Zähler, Zeilen, links, Plan dann App, Bezahlseite „ruhig“, Analyse ruhig, Kamera ohne Rahmen mit Umriss, eine Schrift ohne Serifen, keine Karten, kein Verlauf |
| Farben | Seite `#F6F7F9`, Schrift `#17181C`, Knopf `#1C1F26`, Signalton `#FF5A36` nur für „heute dran“ und „verändert“ |
| Sprachen | DE, EN, FR, ES, IT, PT, NL, PL, Umschalter unter „Ich“. Texte nur in `tools/texte_a.py` und `tools/texte_b.py` ändern, dann `python3 tools/texte.py` |

## Eigener Nutzen
- **Das Haarfeld:** drei Felder aus feinen Strichen (Ansatz, Oberkopf, Wirbel). Je Stufe 12, 24, 42 oder 68 Striche. Neue Striche
  stehen im Signalton, fehlende gestrichelt. Es ist Urteil, Verlauf und Zeichen der App zugleich (`Sources/Haarfeld.swift`,
  feste Plätze aus `tools/haarfeld.py`).
- **Gleiche Aufnahme:** Vor der Kamera stehen die Fotos vom letzten Mal und vier Regeln. In der Kamera liegt das eigene letzte Foto
  oder beim ersten Mal ein gezeichneter Umriss (`Sources/HeadOutline.swift`), dazu die Wasserwaage.
- **Ehrliches Urteil in einem Satz:** „Kein Unterschied erkennbar“, „Etwas dichter“, „Etwas lichter“ oder „Nicht vergleichbar“.
  Stufen nur in Worten, keine Zahl. Eine Veränderung zählt erst ab 1,5 Punkten auf der inneren Skala.
- **Stufe als Schätzung:** ähnelt Norwood 1–7 oder Ludwig I–III, als Spanne; sonst „kein typisches Muster“.
- **Vergleich:** zwei Fotos derselben Zone überblenden oder nebeneinander, darunter alle Checks als kleine Haarfelder, die Termine
  des Halbjahres (alle 4, 6 oder 8 Wochen, danach beginnt das nächste) und was sich geändert hat (neues Shampoo, Behandlung).
- **Pflege zum Abhaken** aus dem Fragebogen und aus dem letzten Check, Bericht für die Praxis als PDF (A4, mehrere Seiten).

## Abstand zu den Geschwistern (Apple 4.3)
- **Stilfaden** bewertet Kleidung und baut einen Kleiderschrank, **Farbsaison** bestimmt einmal den Farbtyp und zeigt Paletten.
  Haarbild bewertet kein Aussehen und gibt keine Stil-Tipps: Es misst denselben Kopf über Monate an drei festen Stellen und lebt vom
  Vergleich zweier gleicher Fotos. Eigene Daten (Checks mit Zonen, Termine, Behandlungen), eigene Kamera-Vorlage, eigener Bericht,
  eigenes Bild (Haarfeld statt Fäden oder Farbflächen), andere Leiste, andere Farben und andere Schrift.

## Datenblatt (was das Gerät verlässt)

Gespeichert wird nur auf dem iPhone. Zur Auswertung gehen erst nach der Zustimmung im Kern, je Check einmal, über den
Vermittler (Cloudflare Worker, speichert nichts) an den KI-Dienst (derzeit OpenAI):

| Feld | Woher | Warum |
| --- | --- | --- |
| 1 bis 3 Fotos (Ansatz, Oberkopf, Wirbel), verkleinert, ohne Ort und Kameradaten | Kamera | Auswertung |
| `sex`, `age` | Fragebogen | Skala (Norwood/Ludwig), 18+-Prüfung |
| `concern`, `onset` | Fragebogen | Zonen-Fokus, Hautarzt-Hinweis bei plötzlichem Ausfall |
| `hair_type`, `washes_per_week` | Fragebogen | Pflege-Vorschläge mit Grund |
| `has_previous` (nur „yes“) | Gerät | Vergleichbarkeit der Aufnahme beurteilen |
| `photos` (fester Satz zur Reihenfolge) | App | Zuordnung der Fotos |
| `user_correction` (freiwillig) | „Nachfragen“ im Ergebnis | Frage zum Ergebnis oder Ergänzung; dieselben Fotos werden neu ausgewertet |
| Sprache, Region, App-Kennung | App | Antwortsprache, Rezept |
| zufällige Gerätekennung (Kopfzeile) | App | Grenze der Anfragen je Minute |

Nicht gesendet: frühere Werte und Stufen, Behandlungen, Pflege-Protokoll, Korrekturen, Name, Kontaktdaten. Behandlungen
würden das Urteil färben (Messlatte 3.0). Prüfung am gebauten Stand: `Tests/DataSheetTests.swift` fängt eine echte Anfrage ab
und vergleicht Felder und Kopfzeilen mit dieser Liste (A17). Offen: kein Aufruf vor Zustimmung, keine Fotos in Protokollen
des Vermittlers (Kern und Vermittler).

## Schutz
- Ab 18 über das Geburtsjahr; die KI wertet keine Fotos aus, auf denen jemand minderjährig wirken könnte.
- Keine Medikamente, Wirkstoffe, Präparate, Transplantationen oder Kliniken (in der KI-Anweisung verboten).
  Wer schon eine ärztliche Behandlung hat, kann sie nur abhaken.
- Hautarzt-Hinweis bei Angabe „plötzlich“ im Fragebogen und wenn die KI kreisrunde Stellen, Rötung, Schuppung,
  Wunden oder büschelweisen Ausfall sieht.
- Check früher als zwei Wochen nach dem letzten: freundlicher Hinweis, dass man noch kaum etwas sieht.
- Hinweis „keine ärztliche Beratung“ auf jeder Seite mit Werten.
- Keine Zusage zu Haarwuchs: Beim Schritt Massage steht ausdrücklich, dass Haarwuchs dadurch nicht belegt ist.
- Das Beispiel-Ergebnis gibt es nur in Test-Builds. In der echten App kommt ohne eingerichteten Dienst eine Fehlermeldung, nie eine erfundene Einschätzung.
- Beispielbilder sind selbst gezeichnet (keine echten Personen).

## Offene Punkte
- Name „Haarbild“ ist ein Arbeitsname (Markenrecherche vor dem Start).
- App-Store-Einstufung 18+ und Fragebogen „Medizinische Informationen“ in App Store Connect.
- Datenschutzseite: Name und Anschrift eintragen (`docs/haarbild/privacy.html`). Kopffotos können Gesundheitsdaten
  sein (DSGVO Art. 9): Einwilligungstext vor dem Start rechtlich prüfen.
- App-ID und App in App Store Connect anlegen (macht der Apple-Thread).

## Widget

Startbildschirm- und Sperrbildschirm-Widget „Nächster Haar-Check“: liest aus der App-Gruppe `group.com.nielspiter.haarbild` nur den Termin des nächsten Checks und die Zahl der heute abgehakten Routine-Schritte. Keine Fotos, keine Einschätzung, nichts davon wird verschickt. Zeigt die Tage bis zum nächsten Check als große Zahl, am Tag selbst das Zeichen im Signalton, und spricht die in der App gewählte Sprache. Für TestFlight müssen App-Gruppe und die Kennung `com.nielspiter.haarbild.widget` bei Apple angelegt sein (wie bei GainPlate).
