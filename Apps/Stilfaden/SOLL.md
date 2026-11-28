# Soll-Konzept: Stilfaden

Stand: 2026-11-28 · Messlatte-Fassung: 1.1 · Punktzahl: 75 von 100 (A 23,8 + B 16,7 + Soll 34,3), Selbsteinschätzung des
Bau-Strangs, noch ohne Teststufe 1 bis 3

Quelle der Marktdaten: `docs/branche/04-verkaufen-preise.md`, Abschnitt „Stilfaden“. Belegstand dort sehr dünn
(nur Vorwissen und Suchtreffer). Vor einer Einreichung nachprüfen.

## 1. Für wen und wofür (ein Satz)

Für Menschen, die morgens schneller entscheiden und mehr aus ihrem vorhandenen Schrank tragen wollen: ein Foto vom
Outfit liefert sofort ehrliche Rückmeldung zur Kleidung, und der Schrank füllt sich dabei nebenbei.

## 2. Die drei stärksten Konkurrenten

| App | Größte Stärke | Größte Schwäche |
| --- | --- | --- |
| Acloset | KI-Vorschläge, Freistellen, Wetter | Teile-Obergrenze und Abo-Druck, mühsames Einpflegen [Vorwissen] |
| Whering | Kostenlos, „Outfit würfeln“ | Technische Fehler, Synchronisation [Vorwissen] |
| Indyx | Unbegrenzter Schrank gratis, echte Stylisten | Wenig KI, Beratung teuer [Vorwissen] |

## 3. Pflicht

| Nr. | Punkt | Woran ein Test es erkennt | Stand |
| --- | --- | --- | --- |
| P1 | Nutzen beim ersten Foto, ohne vorher den Schrank anzulegen | Rundgang: Fragebogen, Plan, Kamera, Ergebnis | erfüllt (`planThenMain`, 3 gratis) |
| P2 | Teile aus dem Outfit-Foto erkennen und mit einem Tipp in den Schrank legen | `Stilfaden-4-ergebnis.jpg`, Liste „Erkannte Teile“ | erfüllt |
| P3 | Kombis nur aus eigenen Teilen | KI bekommt die Schrankliste (`outfit.ts`), Planer auf dem Gerät (`Planner.swift`) | erfüllt |
| P4 | Ehrlicher Datenschutz-Satz, alles lokal, Export frei | Plan und Profil; „Schrank als Tabelle teilen“ | erfüllt |
| P5 | Erkannte Teile korrigierbar (Name, Kategorie, Farbe, Wärme, Anlässe, Preis) | Detailansicht eines Teils | erfüllt |

## 4. Vorsprung

| Nr. | Punkt | Woran ein Test es erkennt | Stand |
| --- | --- | --- | --- |
| V1 | Bewertet nur Kleidung, nie den Körper; Rückmeldung freundlich mit „weil …“ je Faden | Anweisung in `outfit.ts`, Hinweis unter jedem Ergebnis | erfüllt |
| V2 | „Heute anziehen“ nach Anlass und Wetter, drei Vorschläge, ohne Internet | `Stilfaden-3-heute.jpg`, Tests in `StilfadenTests.swift` | erfüllt |
| V3 | Kosten pro Tragen, 30-mal-Ziel, Schläfer wecken | `Stilfaden-6-bilanz.jpg`, Detailansicht | erfüllt |
| V4 | Schrank füllt sich nebenbei aus Outfit-Fotos (größte Lücke der Nische) | Ergebnis speichern legt neue Teile an und zählt sie als getragen | erfüllt |

## 5. Vermeiden

| Nr. | Fehler | Woran ein Test ihn erkennt | Stand |
| --- | --- | --- | --- |
| F1 | Teile-Obergrenze hinter der Bezahlschranke | Schrank, Planer und Export funktionieren ohne Abo | erfüllt |
| F2 | Vorschläge, die nicht zusammenpassen | Farb- und Anlass-Regeln mit Tests; echte Nutzerprüfung fehlt | teilweise |
| F3 | Datenverlust bei Gerätewechsel | Export als Tabelle; kein Import, keine Sicherung | teilweise |
| F4 | Noten für das Aussehen, die verletzen | Anweisung verbietet es; nicht mit Testfotos geprüft | teilweise |
| F5 | Falsch erkannte Teile | Teile sind bearbeitbar; Erkennung nicht mit Testfotos gemessen | teilweise |

## 6. Punktzahl

Rechenweg wie bei den anderen Apps: Teil A 21 Punkte (2/1/0), auf 40 umgerechnet. Teil B: B4.3 (Inseratstexte)
passt sachlich nicht, die übrigen drei teilen sich 20. Eigenes Soll 14 Punkte, auf 40 umgerechnet.

### Teil A

| Punkt | Stand | Beleg |
| --- | --- | --- |
| A1 ⛔ | erfüllt | Einstieg Fragen → Plan → App, Bezahlseite erst nach 3 Gratis-Checks; unbrauchbare Fotos zählen nicht |
| A2 | offen | Fragebogen nennt keinen Preis (Kern) |
| A3 ⛔ | teilweise | Kern-Bezahlseite; Abbuchungstag als Datum fehlt |
| A4 ⛔ | teilweise | Laut Kern Jahresabo vorausgewählt, kein zweites Angebot; nicht im Rundgang belegt |
| A5 | teilweise | Keine Zusatzkäufe; Mindestwartezeit im Kern |
| A6 | teilweise | Kern-Profil, Erklärung zum Kündigen fehlt |
| A7 | teilweise | Sicherheitsstufe „gut / teilweise erkennbar / unsicher“ am Ergebnis; Stil-Note bleibt eine Zahl |
| A8 | erfüllt | Jeder der drei Fäden hat ein „weil …“, dazu Stärken und Tausch-Vorschläge |
| A9 | teilweise | Looks werden gespeichert; Stabilität nicht gemessen |
| A10 | teilweise | Kein Kleidungsstück erkannt → Ablehnung mit Tipp, zählt nicht; unscharfe Fotos über Sicherheitsstufe |
| A11 | teilweise | Teile im Schrank korrigierbar, Beschreibungsfeld vor dem Foto; kein „neu auswerten“ mit Korrektur |
| A12 ⛔ | teilweise | Anweisung „never claim more than the photo shows“; keine Testfotos mit Fallen |
| A13 | teilweise | Hinweis „Einschätzungen der KI“ unter jedem Ergebnis; Planer-Werte als eigene Rechnung erkennbar |
| A14 | erfüllt | Tausch-Vorschlag mit konkretem Teil; „Trage ich heute“ |
| A15 | erfüllt | Looks-Verlauf, Tragen-Serie, Morgen-Erinnerung 7:15 |
| A16 | erfüllt | Kombi-Planer, Kosten pro Tragen, Export rechnen auf dem Gerät |
| A17 | teilweise | Satz steht im Plan und im Profil, nicht direkt vor der Kamera (Kern); Export frei |
| A21 ⛔ | offen | Zustimmungs-Bildschirm fehlt im Kern; Datenschutzseite nennt OpenAI |
| A18 | erfüllt | 5 Fragen, alle fließen in Anlass, Kontext an die KI oder Fahrplan-Ziel |
| A19 ⛔ | teilweise | Kein Bericht Stufe 1; große Schrift nicht geprüft |
| A20 ⛔ | teilweise | Keine Note für Menschen, eigene Aufbau-Zeile; Altersfreigabe in App Store Connect noch nicht gesetzt |

Summe: 25 von 42 Rohpunkten = **23,8 von 40**.

### Teil B (Gruppe B4)

| Punkt | Stand | Beleg |
| --- | --- | --- |
| B4.1 Euro und Deutsch zuerst | erfüllt | Kosten pro Tragen in Landeswährung, Texte DE zuerst |
| B4.2 Schätzung als Schätzung benennen | teilweise | Ergebnis als KI-Einschätzung gekennzeichnet; Stil-Note ohne Spanne |
| B4.3 Inseratstexte | passt nicht | Stilfaden verkauft nicht |
| B4.4 Kernnutzen nicht hinter harter Schranke | erfüllt | Schrank, Planer, Bilanz und Export ohne Abo |

Summe: 5 von 6 = **16,7 von 20**.

### Eigenes Soll

10 erfüllt, 4 teilweise: 24 von 28 = **34,3 von 40**.

### Ergebnis

- **Summe: 75 von 100** (Grundniveau erreicht, Einreichen noch nicht)
- Offene Sperrpunkte: A21 (offen, Kern), A3, A4, A12, A19, A20 (teilweise)
- Offene Pflichtpunkte: keine

## 7. Nächste Runde

1. Testfotos (Stufe 2): Outfits bei schlechtem Licht, Person ohne erkennbare Kleidung, Fallen für Körper-Kommentare.
2. „Korrigieren und neu auswerten“ im Ergebnis (A11).
3. Sicherung und Import des Schranks (F3).
4. Wetter automatisch (WeatherKit) statt Auswahl, wenn der Nutzer zustimmt.
5. Wünsche an den Kern: Zustimmung vor dem ersten Foto (A21), Datenschutz-Satz vor der Kamera (A17), Preis am Ende des
   Fragebogens (A2), Abbuchungstag (A3), Kündigen erklären (A6).

## 8. Verlauf der Runden

| Runde | Datum | Punktzahl | Was besser wurde |
| --- | --- | --- | --- |
| 0 | 2026-11-28 | 75 | Erste Fassung nach Messlatte 1.1: Einstieg ohne Bezahlseite vorab, „weil“ je Faden, Sicherheitsstufe, freier Export, ehrlicher Datenschutz-Satz |
