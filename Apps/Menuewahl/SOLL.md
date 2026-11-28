# Soll-Konzept: Menüwahl

Stand: 2026-11-28 · Messlatte-Fassung: 1.1 · Punktzahl: 57 von 100 (genau 57,2, nur am Code gemessen)

## Geprüft (unabhängige Gegenprüfung)

Prüfer: Strang „Apps unabhängig gegenprüfen“ · 2026-11-28 · Messlatte 2.0 · Stand: Sammelzweig `fcac965` · kein Bildschirmfoto vorhanden

Art der Prüfung: Kurzprüfung. Geprüft wurden alle Bildschirmfotos, die Texte, das Rezept und die gesendeten Angaben. Die
Stände der einzelnen Punkte stammen aus der Bewertung unten; „erfüllt“ blieb nur stehen, wo ein Foto oder ein Test es
zeigt. Nur Code zählt als „teilweise“, eine nachweislich falsche Aussage als „offen“. Nur diese Zahl zählt für die Übersicht.

**Geprüfte Punktzahl: 44,6 von 100** (bisher: 57) · Teil A 17,1 (18 von 42) · Teil B 7,5 (3 von 8) · Eigenes Soll 20,0 (15 von 30)

Nicht voll erfüllte Sperrpunkte: A1, A3, A4, A12, A19, A20, A21. Bezahlseite ist im Foto ohne Preis, deshalb sind A3 und A4 nicht belegbar.

**Die drei wichtigsten Mängel**
1. Es gibt kein einziges Bildschirmfoto; A19 offen.
2. Falsche Datenschutz-Aussage in der Begrüßung: „Alles bleibt auf deinem iPhone“ (`q.welcome.b3`). Foto der Karte, Hunger und Unverträglichkeiten gehen an die KI. A17 offen.
3. Wochenabo angelegt und nur 3 Tage Testphase.


Quelle der Marktdaten: `docs/branche/01-essen-ziele.md`, Abschnitt „Menüwahl“.

**Wichtig, zweimal:**
- Der Marktbericht ist für Menüwahl dünn. Keine Seite eines Speisekarten-Scanners wurde geöffnet; Bewertungen,
  Preise und Nutzerstimmen fehlen. Alles zur Konkurrenz ist **vorläufig**.
- Für Menüwahl gibt es **keine Bildschirmfotos** in `docs/screenshots/` (die Liste `Apps/Menuewahl/screenshots.txt`
  ist vorbereitet). Alles hier ist nur am Code geprüft, ohne Rundgang (Stufe 1) und ohne Testfotos (Stufe 2).
  Was nur am Bild zu prüfen wäre, ist „nicht prüfbar“ und zählt 0.

## Funktionsvergleich (Stand 2026-11-28)

Ganze Tabelle: `docs/branche/funktionen/Menuewahl.md` (12 Apps, 19 Funktionen). N5: 5 von 9 Muss-Funktionen ganz.

- **Neu aus dem Vergleich:** Direkter Konkurrent ist Menu Order AI (USA, 80 Bewertungen, nicht deutsch); in Deutschland
  MenuWizard (seit 10/2026, 9 Bewertungen). Fünf kleine Karten-Übersetzer empfehlen nichts.
- **Übernehmen (Muss):** Satz „Gerichte, die nicht passen, schlage ich nicht vor“ streichen; alle 14 Allergene und freie
  „mag ich nicht“-Einträge; eigene Zeile „steht nicht auf der Karte, ist aber oft drin“ (Vorbild VikSchewa);
  „so viele Gerichte gelesen“.
- **Übernehmen (Kür):** Allergie immer im Satz für die Bedienung, auch ohne Netz; ganze Karte nach Passung sortiert;
  Foto aus anderer App teilen; Urlaubs-Pass statt Wochenabo (Entscheidung Niels).
- **Vorsprung:** Empfehlen und Übersetzen in einer App; „Lieber nicht“; drei ganze Karten gratis ohne Konto.
- **Weglassen:** erfundene Gericht-Bilder, Punkte für Abnehm-Spritzen, Tagebuch, Sammelkarten, das Wort „sicher“.

## 1. Für wen und wofür (ein Satz)

Für Menschen, die oft essen gehen und dabei auf ein Ziel achten (leichter, mehr Eiweiß, ausgewogen) oder etwas
meiden, und die am Tisch in wenigen Sekunden wissen wollen: Was bestelle ich, und wie sage ich es.

## 2. Die drei stärksten Konkurrenten

| App | Größte Stärke | Größte Schwäche |
| --- | --- | --- |
| Cal AI / MyFitnessPal (Randkonkurrent; 4,8 Sterne bei 377.000 Bewertungen) | Stärkste Marke; laut Bericht Daten von über 380 Restaurantketten | Protokolliert, was man gegessen hat; berät nicht vor der Bestellung |
| Junge Menü-Scanner: NutriSnap, DishPic, ScanMyMenu, WellMenu (nur Suchtreffer, vorläufig) | Gleiche Idee: Speisekarte per KI auswerten, zum Teil mit Makros | Nicht geprüft; alle klein, kein Marktführer erkennbar (Einschätzung) |
| Allergie-Spezialisten: DishCheck, Equal Eats (nur Suchtreffer, vorläufig) | Enger, klarer Nutzen für Allergiker | Nicht geprüft |

Größte Lücke laut Bericht (Einschätzung, keine Nutzerstimme): eine Antwort statt einer Tabelle, mit ehrlicher
grober Einordnung statt erfundener Kalorienzahlen.

## 3. Pflicht (ohne das wirkt die App unfertig)

| Nr. | Punkt | Woran ein Test es erkennt | Stand |
| --- | --- | --- | --- |
| P1 | Karte zuverlässig lesen, auch mehrere Seiten und fremde Sprachen | Testkarten (deutsch, italienisch, Tafel, Handschrift): Gerichte stimmen; App zeigt, wie viele Gerichte sie gelesen hat | teilweise. Bis zu drei Seiten, Originalname plus Übersetzung (`Recipe.swift`, `menu.ts`). Nicht mit Testkarten geprüft; die App zeigt nicht, was sie gelesen hat |
| P2 | Profil einmal einstellen: Ziel, Allergien, was man nicht mag | Profil mit Ziel, den häufigen Allergenen und freien „mag ich nicht“-Einträgen | teilweise. Drei Ziele, sieben feste Einschränkungen (`Models.swift`). Es fehlen freie Einträge und Allergene wie Ei, Soja, Sesam, Sellerie |
| P3 | Top 3 mit je einem Satz Begründung, dazu „Lieber nicht“ | Ergebnis zeigt drei Gerichte mit Grund und bis zu drei zum Meiden | erfüllt (laut Code). `MenuResultView.swift`, `MenuAnalysis.cleaned` |
| P4 | Schnell am Tisch | Höchstens drei Seiten bis zur Kamera; Zeit vom Foto bis zum Ergebnis gemessen und unter etwa 10 Sekunden | teilweise. Drei Seiten, dann direkt zur Kamera (`entry: .straightToScan`). Die Zeit wurde nie gemessen |
| P5 | Allergie-Hinweis: immer das Personal fragen | Satz am Ergebnis und im Profil | erfüllt. `result.allergen.ask`, `profile.restrictions.footer`, „Nachfragen: …“ je Gericht |
| P6 | Erste Speisekarte gratis, vor jeder Bezahlseite | Rundgang ohne Kauf bis zum Ergebnis | erfüllt (laut Code). 3 Speisekarten gratis |

## 4. Vorsprung (sichtbar besser als die Konkurrenz)

| Nr. | Punkt | Woran ein Test es erkennt | Stand |
| --- | --- | --- | --- |
| V1 | Bestell-Tipps statt nur Auswahl („Dressing extra“, „Gemüse statt Pommes“) | Ein bis drei Tipps je Gericht | erfüllt (laut Code). `order_tips`, Karte „So bestellst du es besser“ |
| V2 | Fertiger Satz für die Bedienung bei Allergien, in der Sprache der Karte, mit Vorlesen | Bei eingestellter Allergie enthält der Satz immer die Nachfrage dazu | teilweise. Bestell-Karte mit Übersetzung und Vorlesen vorhanden (`WaiterCardView.swift`). Der Satz enthält „den nützlichsten Tipp“, nicht verlässlich die Allergie-Frage |
| V3 | Grobe Stufen statt Scheinzahlen | Passung und Kalorien als Stufen (leicht / mittel / schwer), keine Zahl von 0 bis 100 | teilweise. Eiweiß als Stufe, Passung auch als Wort. Aber Passung steht groß als Zahl von 0 bis 100, Kalorien als Zahlen |
| V4 | Ziel aus GainPlate, Ketoblick oder Grünteller übernehmen | Ziel lässt sich aus einer Schwester-App übernehmen | offen. Gibt es nicht |

## 5. Vermeiden (bekannte Fehler der Nische)

| Nr. | Fehler | Woran ein Test ihn erkennt | Stand |
| --- | --- | --- | --- |
| F1 | Genaue Kalorien pro Gericht behaupten | Nur Spanne oder Stufe, nie eine einzelne Zahl | teilweise. Spanne mit „ca.“ und Hinweis „grobe Schätzung“. Aber Zahlen aus einer bloßen Zeile der Karte; bei gleicher Unter- und Obergrenze erscheint eine Einzelzahl (`dish.kcal.one`) |
| F2 | „Sicher für Allergiker“ sagen oder nahelegen | Kein Text verspricht, dass ein Vorschlag passt | teilweise. „Sicher“ steht nirgends. Aber der Fragebogen sagt „Gerichte, die nicht passen, schlage ich nicht vor“ (`q.restrictions.sub`); bei Nuss-Allergie liest sich das wie ein Versprechen. Nicht mit Fallen-Karten geprüft |
| F3 | Langer Fragebogen vor dem ersten Foto | Höchstens zwei Fragen | erfüllt. Begrüßung plus zwei Fragen |
| F4 | Wochenabo | Bezahlseite ohne Wochenpreis | offen. `menuewahl.premium.weekly` (2,49 €) ist eingerichtet. Der Bericht rät hier wegen seltener Nutzung zu einem günstigen Jahr |
| F5 | Abnehm-Versprechen oder Druck | Keine Versprechen; Hilfe-Adressen bei Essstörungen | erfüllt. Hilfe im Profil eingeschaltet (`showsEatingDisorderHelp`), „keine Ernährungsberatung“ |

## 6. Punktzahl

- Allgemeine Messlatte (Teil A, 40 Punkte): **21,9** (23 von 42 Einzelpunkten)
- Nische (Teil B, Gruppe B1, 20 Punkte): **10,0**
- Eigenes Soll (Abschnitte 3 bis 5, 40 Punkte): **25,3** (15 Punkte, je 2,67; erfüllt 6, teilweise 7, offen 2)
- **Summe: 57,2.** Grundniveau 70 nicht erreicht, Einreichen ab 85.
- Offene Pflichtpunkte: P1, P2, P4 teilweise.

**Sperrpunkte, die nicht voll erfüllt sind: A3, A4, A12, A19 (nicht prüfbar), A21.**

### Teil A einzeln

| Punkt | Stand | Beleg |
| --- | --- | --- |
| A1 ⛔ Ergebnis vor Bezahlseite | erfüllt | Nach drei Seiten direkt zur Kamera, 3 Speisekarten gratis (`Recipe.swift`, `ScanFlow.swift`). Rundgang steht aus |
| A2 Preis früh genannt | offen | Vor der Bezahlseite steht nirgends ein Preis |
| A3 ⛔ Bezahlseite vollständig | teilweise | Laut Code: Preis, Zeitraum, Testtage, Schließen, Wiederherstellen (`PaywallView.swift`). Kein Abbuchungstag als Datum. Kein Foto |
| A4 ⛔ Preis ehrlich | teilweise | Jahresabo vorausgewählt, kein zweites Angebot. Aber Wochenabo wird angeboten, Jahreszeile zeigt „pro Woche“. Kein Foto |
| A5 Keine Zusatzkäufe, keine Wartezeit | erfüllt | Nur die drei Abos |
| A6 Kündigen im Profil erklärt | teilweise | „Abo verwalten“ nur bei aktivem Abo, keine Erklärung (`CoreSettingsView.swift`) |
| A7 Spanne und Sicherheitsstufe | teilweise | Kalorien als Spanne. Passung als genaue Zahl von 0 bis 100. Keine Angabe, wie sicher die Einschätzung ist |
| A8 Begründung je Aussage | erfüllt | Grund je Gericht (`why`), Grund je „Lieber nicht“ |
| A9 Gleiches Foto, gleiches Ergebnis | teilweise | Besuch wird gespeichert. Ob dieselbe Karte zweimal dieselben Top 3 ergibt, ist nicht gemessen |
| A10 Schlechte Fotos abgelehnt | teilweise | „Keine Speisekarte erkannt“, zählt nicht. Halb lesbare Karten nicht geprüft |
| A11 Ergänzen und korrigieren | teilweise | Ziel und Einschränkungen im Profil, Hunger-Regler, Notiz vor dem Foto, Restaurantname änderbar. Kein „dieses Gericht stimmt nicht“ und kein neu Auswerten |
| A12 ⛔ Nicht mehr behaupten als das Foto hergibt | teilweise | „Bei Allergien immer nachfragen“. Aber F2 (liest sich wie ein Versprechen) und Passung „Passt super“ nur aus einer Zeile der Karte. Fallen-Karten nicht geprüft |
| A13 Quelle und Stand | teilweise | „Grobe Schätzungen anhand der Speisekarte“ ist markiert. Keine Quelle, kein Stand |
| A14 Konkreter nächster Schritt | erfüllt | Bestell-Tipps und fertiger Satz für das Personal |
| A15 Verlauf, Vergleich, Erinnerung | teilweise | Restaurants, Besuche, Bilanz der Passung. Keine Erinnerung |
| A16 Mehr als ChatGPT | teilweise | Bestell-Karte mit Vorlesen und die Bilanz baut das Gerät. Keine geprüfte Tabelle, keine Rechnung, die das Ergebnis absichert; den Satz liefert die KI |
| A17 Datenschutz-Satz, Export frei | offen | Begrüßung sagt pauschal „Alles bleibt auf deinem iPhone“ (`q.welcome.b3`), obwohl das Foto zur Auswertung gesendet wird. Genau das schließt die Messlatte aus. Kein Export, kein Teilen |
| A21 ⛔ Zustimmung vor dem ersten Foto | offen | Kein Zustimmungs-Bildschirm im Kern. Datenschutzseite nennt den Dienst (`docs/menuewahl/privacy.html`) |
| A18 Fragebogen kurz und nützlich | erfüllt | Zwei Fragen, beide gehen in die Auswahl |
| A19 ⛔ Technik sauber | nicht prüfbar (0) | Keine Bildschirmfotos, kein Stufe-1-Bericht. DE und EN als Dateien vorhanden |
| A20 ⛔ Eigenständig, Schutz | erfüllt | Eigene Zeile in `docs/VARIANTEN.md`, Abgrenzung zu den Essens-Apps in `APP.md`, Essstörungs-Hilfe und Hinweis eingeschaltet |

### Teil B (B1) einzeln

Die Punkte nennen das Essen auf dem Teller; für die Speisekarte gelten sie sinngemäß.

| Punkt | Stand | Beleg |
| --- | --- | --- |
| B1.1 Nach verstecktem Fett fragen, Portion anpassbar | teilweise | Tipps wie „Soße extra“ und der Hunger-Regler. Kein Hinweis je Gericht „Soße und Öl unbekannt“, keine halbe Portion in der Einordnung |
| B1.2 Gemischte Gerichte als unsicherer kennzeichnen | offen | Keine Sicherheitsstufe je Gericht |
| B1.3 Schnelles Wiederholen ohne Foto | teilweise | „Wieder hier?“ zeigt das Lieblingsgericht und frühere Besuche. Ein neuer Besuch ohne Foto lässt sich nicht anlegen |
| B1.4 Essstörungs-Hilfe, keine Abnehm-Versprechen, klares Ziel | erfüllt | Hilfe im Profil, kein Versprechen in den Texten, Ziel im Profil sichtbar |

## 7. Nächste Runde: die fünf wirksamsten Änderungen

In der App:
1. Bildschirmfotos erzeugen und Stufe 1 laufen lassen; Testkarten mit bekannter Antwort auswerten und die Zeit messen (A19, P1, P4, alle „laut Code“-Punkte).
2. Falsche Sätze ersetzen: „Alles bleibt auf deinem iPhone“ durch den ehrlichen Datenschutz-Satz; „Gerichte, die nicht passen, schlage ich nicht vor“ durch „Ich sortiere nach deinen Angaben vor. Bei Allergien immer nachfragen“ (A17, A12, F2).
3. Stufen statt Scheinzahlen: Passung als Wort mit Balken statt 0 bis 100, Kalorien als „leicht / mittel / schwer“ mit Spanne nur zum Aufklappen, je Gericht „wie sicher“ (gemischtes Gericht, Soße unbekannt) (V3, F1, A7, B1.1, B1.2).
4. Allergie ernst nehmen: mehr Allergene und freie „mag ich nicht“-Einträge; bei eingestellter Allergie baut die App die Nachfrage fest in den Satz für das Personal ein; Liste der gelesenen Gerichte zeigen, mit „stimmt nicht, neu auswerten“ (P2, V2, P1, A11).

Wunsch an den Kern:
5. Zustimmung vor dem ersten Foto mit Namen des KI-Dienstes (A21). Außerdem: kein Wochenabo (hier eher ein günstiges Jahr), Abbuchungstag als Datum, „so kündigst du“ im Profil, Preis schon in der Begrüßung (A2, A3, A4, A6, F4). Für V4: ein gemeinsamer Weg, das Ziel aus einer Schwester-App zu übernehmen.

Außerdem vor Runde 1: Konkurrenz nachrecherchieren (zwei Menü-Scanner im Store öffnen), sonst bleibt Abschnitt 2 vorläufig.

## 8. Verlauf der Runden

| Runde | Datum | Punktzahl | Was besser wurde |
| --- | --- | --- | --- |
| 0 | 2026-11-28 | 57,2 | Erste Messung, nur am Code, noch nichts geändert |

## Neue Marktfunde (Runde 3, 2026-11-28 abends)

Quelle: Nachrecherche in `docs/branche/` (dort mit Belegstufe). Bitte in Pflicht, Vorsprung und Vermeiden einarbeiten.

- Kein Konkurrent hat mehr als 6 Bewertungen: Nachfrage unbelegt, Feld frei.
- Pflicht neu: Online-Karte vorab auswerten (Link oder Bildschirmfoto), Allergie-Hinweise gratis.
- Vermeiden: Guthaben neben Abo, erfundene Gerichtsbilder.
