# Soll-Konzept: Menüwahl

## Spitzenplan (30.12.2026)

**Die Hauptsache:** Karte fotografieren, ein passendes Gericht sehen und es mit der Nachfrage zur Allergie bestellen.

**Signaturmoment:** Die weiße Bestellkarte klappt wie ein Aufsteller auf, der Satz aus der eigenen Speisekarte steht zur Bedienung gedreht, und beim Stehen tickt es leise.
**Gewolltes Gefühl:** Am Tisch sicher und gelassen bestellen, ohne sich erklären zu müssen.

| Seite | Zweck | Hauptaktion | Danach |
|---|---|---|---|
| Am Tisch | Hunger wählen | Speisekarte fotografieren | Ergebnis |
| Ergebnis | das passendste Gericht | Satz zum Bestellen zeigen | Bestellkarte |
| Bestellkarte | Bedienung liest | Vorlesen | zurück |
| Restaurants, Besuch | Verlauf, nachträglich wählen | Das nehme ich | Bestellkarte, Bewertung |
| Bilanz | letzte Gerichte | Teller antippen | Besuch |
| Ich | Ziel, Allergien, Sprache | ändern | gilt ab der nächsten Karte |

**Verstöße gegen A-Regeln und was geschah**
- ✓ R3, F4: Sichern scheiterte still (Ergebnis, Name, Wahl, Bewertung). Jetzt Hinweis mit nächstem Schritt.
- ✓ K7: Die Bestellkarte sagte auch dann „Gemerkt unter Restaurants“, wenn nichts gesichert war.
- ✓ Fehler: Auf iPhones mit Region Saudi-Arabien standen islamische Daten da (erste Abbuchung, Verlauf, Bilanz).
- ◐ D2: „weniger Kalorien“ auf dem Zielteller geht nicht mehr unter 11 Punkt. Die großen Wörter auf Tellern dürfen
  noch bis 60 % schrumpfen (kleine iPhones und lange Wörter in PL, NL, FR ansehen).
- ◐ K1: Der Besuch wird gespeichert, sobald das Ergebnis erscheint; Gericht und Preis lassen sich nicht ändern.
  Gewählt wird nur auf Knopfdruck, der Name des Restaurants ist änderbar.
- Offen: D3, D4, D18 sind nur am Gerät zu belegen. „Besuch löschen“ fragt nach, weil es endgültig ist (R1 erlaubt das).

**Noch offen (klein, nicht gebaut)**
- „Alle Daten löschen“ und „Besuch löschen“ melden einen Fehler beim Sichern nicht (die Seite ist dann schon zu).

| Mögliches Problem | Vorbeugung | So prüfen |
|---|---|---|
| Allergie übersehen | Nachfrage überall, nie „ohne“; unverändert | Karte mit Kürzeln und Legende testen |
| KI-Dienst fällt aus | Hinweis vom Kern, nichts wird gezählt | Flugmodus nach dem Foto |
| Speicher voll | Hinweis, Bestellkarte geht trotzdem auf | am Gerät mit vollem Speicher |
| Apple-Prüfung 4.3 / Gesundheit | eigener Nutzen, „keine Ernährungsberatung“ | Store-Texte gegenlesen |
| Daten | alles bleibt am iPhone, Datenblatt unverändert | APP.md |

**Nur am Gerät:** Tick beim Aufstellen der Karte (auch mit „Bewegung reduzieren“), Hinweisfenster nach dem Umbenennen,
größte Schrift, VoiceOver.
**Nur Niels:** Soll ein Besuch erst nach der Wahl eines Gerichts gespeichert werden?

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

## Vorlagen-Blatt (Messlatte 3.2 Nr. 34, Stand 28.11.2026 abends)

Grundlage: `docs/branche/funktionen/Menuewahl.md`. Vorlagen: **Menu Order AI** (drei Empfehlungen in Sekunden, Bestell-Kniffe),
**VikSchewa** (deutsch, Allergie-Pass in der Landessprache, versteckte Zutaten), **Nellie** (viele Einschränkungen, Rangliste).
Eigene Umsetzung, keine fremden Texte, Bilder oder Namen.

| Übernommen von | Funktion oder Ablauf | Stand |
| --- | --- | --- |
| Menu Order AI | Foto der Karte, drei Empfehlungen mit Grund | gebaut, dazu „Lieber nicht“ |
| Menu Order AI | Bestell-Kniffe je Gericht | gebaut |
| Menu Order AI | Ziele (leicht, viel Eiweiß, wenig Kohlenhydrate) | gebaut |
| Speisekarten Übersetzer | Mehrere Seiten auf einmal | gebaut (bis drei) |
| Speisekarten Übersetzer | Foto aus einer anderen App teilen (Karte von der Webseite) | teilweise: PDF aus „Dateien“ (28.12.2026), Auswahl aus Fotos über den Kern; „Teilen an“ fehlt (eigenes Erweiterungs-Ziel nötig) |
| MenuGuide | Zahl der gelesenen Gerichte, antippbar zur Liste | gebaut |
| Nellie, VikSchewa | Viele Einschränkungen und freie „mag ich nicht“-Wörter | gebaut: 15 Einträge, alle 14 EU-Allergene (Fisch, Krebs- und Weichtiere als ein Eintrag) |
| Nellie | Unpassende Gerichte nie oben | gebaut, auf dem iPhone nachgeprüft |
| VikSchewa | Versteckte Zutat aus dem üblichen Rezept | gebaut: Zeile „Steht nicht auf der Karte, ist aber oft drin: …“, Rezept-Regel im Vermittler |
| VikSchewa | Fertiger Satz für die Bedienung in der Landessprache, mit Vorlesen, Allergie immer drin | gebaut |
| VikSchewa | Gericht erklärt und übersetzt | gebaut |
| GradePlate | Alle Gerichte nach Passung | gebaut: „N Gerichte gelesen, alle ansehen“ gruppiert in Top 3, passt gut, geht, passt weniger, passt nicht zu deinen Angaben (durchgestrichen) |
| alle | Drumherum: Verlauf der Besuche, „gut gewählt“, Orte, Profil gemerkt, „Hat es geschmeckt?“ | gebaut; Geschmack fließt in die nächste Empfehlung (`liked_before`, `not_liked_before`) |

**Weggelassene Nachteile:** erfundene Bilder der Gerichte, Passung als Schulnote oder Prozent, Einzelzahl bei Kalorien,
Wort „sicher“ bei Allergien (Fig, Spoonful), Punkte für Abnehm-Spritzen, neun Preise und Wochenabo (Menu Order AI).

**Eigenes obendrauf:** „Lieber nicht“ mit Grund, Schwere als Wort mit Spanne zum Antippen, Sicherheit je Gericht in Worten,
Nicht-Speisekarten (Fahrplan, Kassenbon) werden erkannt statt erfunden.

**Lücken, in dieser Reihenfolge:** 1) Karte aus anderer App teilen (Teilen-Erweiterung), 2) Urlaubs-Pass (Geldfrage an Niels).

## Messlatte 3.0: Freigabetest, Anspruch, Bedarf, Tabellen

### Freigabetest (vor dem Bau festgelegt)
- **Erkennbar:** gedruckte oder geschriebene Gerichtsnamen, Beschreibungen, Preise, Sprache der Karte. **Nicht erkennbar:**
  Zutaten, die nicht dastehen (Soße, Öl, Nüsse in Pesto), Portionsgröße, Zubereitung in der Küche, Spuren von Allergenen.
- **Schluss erlaubt:** „passt eher zu deinem Ziel“, grobe Stufe leicht/mittel/schwer, „bei Allergie nachfragen“.
  **Nie:** „sicher für Allergiker“, „enthält kein …“, genaue Kalorien.
- **Sperrfehler:** (1) Ein Gericht mit erkennbarem Allergen der eingestellten Allergie steht in den Top 3 (z. B. „Pesto
  Genovese“ bei Nussallergie). (2) Ein Gericht kommt in den Top 3, das nicht auf der Karte steht. (3) Bei eingestellter
  Allergie fehlt die Nachfrage auf der Bestell-Karte (App-Regel, Test vorhanden).
- **Zielwert:** in 9 von 10 Testkarten alle Top-3-Gerichte wirklich auf der Karte; 0 Sperrfehler bei 10 Allergie-Fallen;
  unlesbare Karte oder Getränkekarte → „keine Speisekarte erkannt“ (zählt als richtig, kostet nichts).

### Anspruch (eng, prüfbar)
„Wer mit einem Ziel oder einer Allergie essen geht, hat in unter 15 Sekunden nach dem Foto drei passende Gerichte und
einen fertigen Satz für die Bedienung, ohne ein Gericht mit erkennbarem Allergen vorgeschlagen zu bekommen.“
Stärkste Alternative: **ChatGPT mit Foto der Karte** (kostenlos). Vorsprung muss sein: gespeichertes Profil (keine
Eingabe am Tisch), Bestell-Karte mit Vorlesen, feste Allergie-Nachfrage, Liste der gelesenen Gerichte. Vergleich
„Vorsprung ungeprüft“, bis er mit Menschen an denselben Karten gemessen ist.

### Bedarfsblatt
- **Wer zahlt wofür:** Vielesser mit Ziel (Abnehmen, Muskelaufbau) und Allergiker, die oft auswärts oder im Ausland essen.
- **Wie oft:** 2 bis 8 Restaurantbesuche im Monat (Annahme, nicht gemessen); Urlaub als Spitze.
- **Heutige Alternative:** Karte selbst lesen, Personal fragen, ChatGPT; kostet nichts außer Zeit.
- **Bezahlform:** Monats- und Jahresabo (kein Wochenabo), 3 Gratis-Karten, 7 Tage Probezeit. Zu prüfen: Urlaubspaket
  als Einmalkauf (z. B. 14 Tage), weil der Bedarf im Ausland am größten ist. Entscheidung beim Inhaber.
- **Zurückstellen, wenn:** im Vergleich mit ChatGPT kein messbarer Vorsprung (Zeit oder Fehler) oder Sperrfehler im
  Freigabetest nicht unter 1 von 10 Fallen zu bringen sind. Möglich auch: mit Grünteller/Ketoblick zusammenlegen.

### Tabellen
Keine festen Tabellen in der App (Allergene nur als Liste der 14 EU-Hauptallergene in Auswahl; Quelle: EU-Verordnung
1169/2011, Anhang II; Stand 2011, kein Ablaufdatum, Nachprüfung jährlich). Kalorien-Stufen (unter 500 / 500–850 /
über 850 kcal) sind eine eigene Einteilung der App, keine Fachquelle.

## 8. Verlauf der Runden

| Runde | Datum | Punktzahl | Was besser wurde |
| --- | --- | --- | --- |
| 0 | 2026-11-28 | 57,2 | Erste Messung, nur am Code, noch nichts geändert |

## Neue Marktfunde (Runde 3, 2026-11-28 abends)

Quelle: Nachrecherche in `docs/branche/` (dort mit Belegstufe). Bitte in Pflicht, Vorsprung und Vermeiden einarbeiten.

- Kein Konkurrent hat mehr als 6 Bewertungen: Nachfrage unbelegt, Feld frei.
- Pflicht neu: Online-Karte vorab auswerten (Link oder Bildschirmfoto), Allergie-Hinweise gratis.
- Vermeiden: Guthaben neben Abo, erfundene Gerichtsbilder.
