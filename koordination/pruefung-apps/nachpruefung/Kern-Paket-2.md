# Nachprüfung Kern-Paket 2 (28.12.2026)

Geprüft: `claude/pruef-kern-paket2` `e628bc3ed0dad2a0d96becc75608721b0d97d823` gegen Paket 1 `e192a9dbcde3c51c50b347997dbdcf55f5aea83c`.

**Ergebnis: übernehmen JA, aber erst wenn die Kern-Tests (Lauf 52284302332) grün sind.** Die Oberfläche wurde bisher nirgends gebaut. Kein schwerer Mangel gefunden. Vor der Übernahme je App: Liste „Sicherheitsrat“ unten.

Art der Prüfung: Code gelesen, Zusammenführung mit git nachgerechnet, Preis-, Datums- und Schlüsselcode unter Linux ausgeführt, alle 59 App-Stände auf ihren Arbeitszweigen durchsucht. Kein Lauf gestartet, nichts auf einem iPhone oder im Simulator gesehen.

## 1. Preise: in Ordnung
- Eigener Test von `Money.store`: 3440 Fälle (über 45 Währungen und Länder, 8 Sprachen, 5 iPhone-Regionen), 0 Abweichungen bei Betrag oder Währung. Darunter JPY, KRW, CLP, VND (keine Nachkommastellen) und KWD, TND, BHD (drei).
- Die Tests aus `TextLanguageTests` laufen unter Linux ohne Fehler, außer dem Test zur Sprachwahl über `CoreText`; der braucht das iPhone-Paket.
- Wochen- und Monatspreis: gleiche Rechnung und Rundung wie vorher, nur andere Schreibweise. Probezeit: Logik unverändert. Rabatt: Der Kern zeigt keinen Rabattpreis, nur „günstiger pro Monat“ aus den echten Beträgen.
- Eigene Bezahlseiten der Apps nutzen weiter `displayPrice`. Sie ändern sich durch Paket 2 nicht von selbst.

## 2. Zwischenspeicher
- Neue App-Fassung: nie eine alte Antwort, die Build-Nummer steht im Schlüssel.
- Neue Rezeptfassung: alte Antwort bis zu 14 Tage möglich, bis das iPhone irgendeine neue Antwort dieses Rezepts bekommen hat (vom Bauer genannt).
- **Nicht genannt:** Rezepte ohne `version` melden immer „1“. Dort wird eine Rezeptänderung nie bemerkt: resale (Wiederwert), repair (Handfest), fishing (Fangbuch), antique und furniture (Fundwert), cards und coins (Kartenwert), correction (Rotstift), halal (Zutatenklar), kids (Entdeckerfuchs), colortype (Farbsaison), inventory (Habgut), lawn (Rasenrat), fridge (Restlos). Auch ein Wechsel des Modells oder der gemeinsamen Regeln im Proxy zählt nicht als neue Fassung.

### Apps mit Sicherheitsrat (vollständig)
Kein Arbeitszweig setzt `reusesAnswers` bisher.

| Stand | Apps |
|---|---|
| Von selbst aus | Bauchgefuehl, Formwerk, GainPlate, Gruenteller, Haarbild, Haltungscheck, Ketoblick, Laechelcheck, MedizinWissen, Menuewahl, Spurenfrei, Wandklar |
| **Braucht `reusesAnswers: false`, fehlt** | **Autolupe** (Bremsen, Warnleuchten), **Blattkunde** (Giftigkeit), **Entdeckerfuchs** (Kinder: nicht anfassen, Pilze, Beeren), **Handfest** (Strom, Gas, Asbest), **Leichtraum** (Gefahrgruppen beim Entsorgen: Gas, Munition, Arznei), **Nachgefragt** (Gesundheit, Notfall), **Pfotencheck** (giftiges Futter, Notfall beim Tier), **Rasenrat** (Feld „toxic“), **Restlos** (Allergien, Haltbarkeit), **Zutatenklar** (Allergene) |
| Grenzfall, Empfehlung: auch aus | Astrologie (Krisenhinweis), Vorfahrt (Verkehrszeichen), Briefklar (Fristen) |
| Nicht nötig, steht aber in der Anleitung | Fangbuch (Rezept nennt keine Maße und Schonzeiten), JagdKarte (keine KI), Schaltpult (nur Gerätemodell) |

In der Anleitung fehlen: Entdeckerfuchs, Leichtraum, Nachgefragt, Restlos.

Texte, die danach nicht mehr stimmen: Datenschutz von Nachgefragt, Entdeckerfuchs und Menuewahl; Löschtexte von Autolupe, Bauchgefuehl und Formwerk nennen gemerkte Antworten.

### Zählen und Kosten
- Kern: Ein Foto zählt einmal je neuer Antwort, nicht bei Abbruch oder Fehler.
- Ohne Speicher zählt und kostet dasselbe Foto beim zweiten Mal erneut (gewollt, dokumentiert).
- Nach „Abbrechen“ wird nichts gespeichert: Der nächste Versuch kostet beim Dienst erneut, zählt für den Nutzer aber nur einmal.
- Geerbt: Bei Serverfehler oder unlesbarer Antwort folgt eine zweite Anfrage. Preiswacht und GainPlate rufen an eigenen Stellen `analyze` und zählen danach selbst, auch bei gespeicherter Antwort.

## 3. Ladebildschirm
- „Abbrechen“ ist sofort da. Keine späte Antwort nach Abbruch: Prüfung vor dem Zählen und in jedem Fehlerweg.
- Dunkle Ansicht: Hintergrund und Schrift folgen dem System (nur gelesen, nicht gesehen).
- **Große Schrift (geerbt, nicht behoben):** kein Scrollen. Rechnerisch schiebt die Checkliste bei größter Schrift „Abbrechen“ aus dem Bild; der Text bei Strahl und Ringen ist fest 90 Punkte hoch und wird abgeschnitten. Vorschlag: Inhalt scrollbar, „Abbrechen“ unten fest.
- Geerbt, jetzt leichter erreichbar: Abbruch einer erneuten Auswertung führt zur Kamera, das alte Ergebnis ist weg.
- Übersetzungsfehler: beim Lesen keiner gefunden, alle Dateien sind syntaktisch in Ordnung. Typfehler in der Oberfläche kann nur der Mac-Lauf ausschließen.

## 4. Zusammenführung: nichts verloren
- `f007f6ccb` ist genau die mechanische Zusammenführung von Paket 1 und `a6d6bd54c`, ohne Abweichung.
- `e628bc3ed`: vier Konfliktdateien (AppConfig, L10n, PaywallView, CoreSettingsView), beide Seiten erhalten. Außerhalb von `Packages/PhotoCore` ist nichts geändert.

## Mängel
**Schwer:** keine.

**Mittel**
1. Zehn Apps mit Sicherheitsrat brauchen `reusesAnswers: false`; vier davon fehlen in der Anleitung.
2. Rezepte ohne `version`: Änderungen bleiben bis zu 14 Tage unbemerkt. Jedes braucht eine Fassung, die bei Änderungen steigt.
3. Große Schrift auf dem Ladebildschirm (geerbt).
4. Anleitung: Wiederwert hat einen nicht genannten Konflikt in `AnalysisClient.swift` (drei Stellen, eigene Teil-Ergebnisse). `StreamingAnalysis.swift` dort liest und schreibt den Speicher selbst, ohne `reusesAnswers`, Rezeptfassung und `noteRecipe`; git meldet das nicht. Von Hand anpassen, sonst passen die Schlüssel nicht zusammen.

**Klein**
1. Anleitung, Weg B: Wiederwert, Paketlotse und Monatsrest fehlen in der Liste (17 statt 14). Der Suchbefehl der Anleitung entscheidet richtig.
2. `currencySymbol` in `PriceViews.swift` folgt noch der iPhone-Region; `Money.format(cents: true)` zeigt auch bei JPY zwei Nachkommastellen. Beides geerbt, betrifft keine Apple-Preise.
3. `core.recipe.<id>` bleibt nach „Alle Daten löschen“ stehen (nur die Fassungsnummer).

## Lauf 52284302332 (nur angesehen)
„Übersetzungen und Proxy“ rot, vom Bauer vorhergesagt (Restitu-Texte, Commit 41a6a9c07 fehlt). Kern-Tests, GainPlate und Wiederwert waren beim letzten Blick noch offen.
