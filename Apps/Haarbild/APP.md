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
| Gratis | 2 Haar-Checks |
| Aufbau | Zeile „Haarbild“ aus `docs/VARIANTEN.md` (Welle 2): schwebende Menüleiste, Balken, Zeilen, mittig, Plan dann App, Bezahlseite „Zeitleiste“, Analyse mit Ringen, Hochformat-Rahmen, Fahrplan als Karten, erhabene Karten, abgerundete Verlaufs-Knöpfe, gruppierter Hintergrund, Serifenschrift halbfett |
| Farben | Pflaume `#8E3B6B`, Kupfer `#D9825B` |

## Eigener Nutzen
- **Gleiche Perspektive:** Vor jeder Aufnahme zeigt die „Vorlage“ die drei Fotos vom letzten Mal und fünf Regeln
  (Ort, Licht, trockenes Haar, Abstand, Scheitel). Die Kamera nutzt den Hochformat-Rahmen.
- **Drei Zonen:** Haaransatz (Pflicht), Oberkopf und Wirbel (freiwillig). Dichte je Zone 1–10 auf einer eigenen
  „Kopfkarte“ (Kopf von oben, je dichter, desto kräftiger).
- **Stufe als Schätzung:** Norwood 1–7 (eher männlich) oder Ludwig I–III (eher weiblich) als Leiste mit Spanne und
  kurzer Erklärung; „keine Skala“, wenn kein Muster zu sehen ist.
- **Zeitreise:** zwei Checks derselben Zone überblenden (Schieberegler) oder nebeneinander; Veränderung je Zone,
  unter einem Punkt gilt als „gleich“ (Licht und Winkel).
- **Verlauf alle 4 Wochen** (wählbar 4/6/8) über ein Halbjahr: Kalenderblatt mit Countdown, Termine als Karten,
  Kurve je Zone, Erinnerung am Tag des Checks.
- **Pflegeplan:** Grund-Routine aus dem Fragebogen (Massage, mild waschen, je nach Haar Locken-Pflege, lockere Frisur),
  nach jedem Check Vorschläge der KI übernehmen; Wochen-Punkte, Serien, Abzeichen.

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
| `description` (freiwillig) | Eingabe vor der Auswertung | Frage oder Hinweis wie „Sind das Schuppen?“, „Haar war nass“ |
| `user_correction` (freiwillig) | „Nachfragen“ im Ergebnis | Frage zum Ergebnis oder Ergänzung; dieselben Fotos werden neu ausgewertet |
| Sprache, App-Kennung | App | Antwortsprache, Rezept |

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
- Hinweis „keine ärztliche Beratung“ auf jeder Seite mit Werten. Fotos nur auf dem iPhone.

## Offene Punkte
- Name „Haarbild“ ist ein Arbeitsname (Markenrecherche vor dem Start).
- App-Store-Einstufung 18+ und Fragebogen „Medizinische Informationen“ in App Store Connect.
- Datenschutzseite: Name und Anschrift eintragen (`docs/haarbild/privacy.html`). Kopffotos können Gesundheitsdaten
  sein (DSGVO Art. 9): Einwilligungstext vor dem Start rechtlich prüfen.
- App-ID und App in App Store Connect anlegen (macht der Apple-Thread).

## Wünsche an den Kern
- Neigungs-Hilfe in der Kamera (Wasserwaage aus dem Lagesensor, Vorbild HairKit), zusammen mit dem halb durchsichtigen letzten Foto als Vorlage je Zusatzfoto: macht P1 „deckungsgleiche Aufnahme“ erst vollständig. Haarbild kann das nicht selbst bauen, die Kamera liegt im Kern.
- Halbdurchsichtiges „Geisterbild“ des letzten Fotos im Kamerabild (`ScanFlowConfig.overlayImages`), damit Abstand und
  Winkel exakt gleich werden. Haarbild löst es vorerst mit der Vorlage-Seite vor der Kamera.
- Eigene Beschriftung je Zusatzfoto im Ergebnis (`ScanResult` liefert die Titel der `extraShots` mit).

## Widget

Startbildschirm- und Sperrbildschirm-Widget „Nächster Haar-Check“: liest aus der App-Gruppe `group.com.nielspiter.haarbild` nur den Termin des nächsten Checks und die Zahl der heute abgehakten Routine-Schritte. Keine Fotos, keine Einschätzung, nichts verlässt das iPhone. Für TestFlight müssen App-Gruppe und die Kennung `com.nielspiter.haarbild.widget` bei Apple angelegt sein (wie bei GainPlate).
