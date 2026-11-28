# Soll-Konzept: Kaufradar

Stand: 2026-11-28 · Messlatte-Fassung: 1.1 · Punktzahl: 71 von 100 (A 23,8 + B 13,3 + Soll 34,7), Selbstmessung beim Bau

Quelle der Marktdaten: `docs/branche/04-verkaufen-preise.md`, Abschnitt „Kaufradar“ (Belegstand dünn) und
„Gruppenübergreifende Lehren“. Deutsche Store-Daten und Reddit fehlen noch.

## 1. Für wen und wofür (ein Satz)

Für Privatleute in Deutschland, die auf dem Flohmarkt, im Second-Hand-Laden oder bei Kleinanzeigen etwas kaufen
wollen und am Stand in Sekunden wissen möchten: Ist der Preis gut, was biete ich, wie viel zahle ich höchstens?

## 2. Die drei stärksten Konkurrenten

| App | Größte Stärke | Größte Schwäche |
| --- | --- | --- |
| Google Lens (kostenlos) | Erkennt fast alles, jeder hat es | Zeigt Händler-Angebotspreise, kein Urteil, keine Verhandlungshilfe |
| ThriftAI (4,8 Sterne, 21.000 Bewertungen, US) | Größte Spezial-App für den Einkauf im Laden | Zu hohe Schätzungen führen zu Fehlkäufen, Dollar, Abo-Pflicht nach 3 Tagen, Zusatzkäufe |
| Underpriced (klein, Eigenangabe) | Urteil „kaufen oder lassen“, Gewinn nach Gebühren | Nur USA, nur für Händler |

Lücke laut Bericht: Niemand bedient den normalen Käufer, und keine App liefert einen fertigen, höflichen
Verhandlungs-Satz auf Deutsch.

## 3. Pflicht (ohne das wirkt die App unfertig)

| Nr. | Punkt | Woran ein Test es erkennt | Stand |
| --- | --- | --- | --- |
| P1 | Klares Urteil in Stufen (Schnäppchen, guter Preis, okay und handeln, zu teuer) mit Preisspanne in Euro | Ergebnis: Stempel auf dem Foto, Skala mit vier Zonen und drei Beträgen | erfüllt (`Deal.verdict`, `DealMeter`) |
| P2 | Sehr schnelle Antwort am Stand | Zeit vom Auslösen bis zum Ergebnis | teilweise. Ein Foto genügt, Zusatzfotos freiwillig; der Kern wartet aber mindestens 2,4 s, nicht gemessen |
| P3 | Foto vom Gegenstand oder Bildschirmfoto einer Anzeige; verlangter Preis wird abgelesen | Testfoto mit Preisschild: Feld „Verlangter Preis“ ist ausgefüllt, Hinweis „vom Preisschild abgelesen“ | erfüllt (`seen_price` im Rezept, `CheckResultView`) |
| P4 | Sicherheit der Einschätzung in Worten | Ergebnis zeigt „Erkennung: sicher / mittel / unsicher“ | erfüllt |
| P5 | Verlangten Preis ändern, Urteil und Angebot rechnen sich sofort neu (auf dem Gerät) | Rundgang: Preis ändern, Stempel und Skala wechseln | erfüllt (Test `testVerdictZones`) |

## 4. Vorsprung (sichtbar besser als die Konkurrenz)

| Nr. | Punkt | Woran ein Test es erkennt | Stand |
| --- | --- | --- | --- |
| V1 | Fertiger, höflicher Verhandlungs-Satz in drei Tönen mit echtem Grund aus dem Foto, zum Kopieren, Teilen oder Sagen | Ergebnis: Satz mit Betrag und „Mir ist aufgefallen: …“, Knopf „Satz kopieren“ | erfüllt (`Deal.message`) |
| V2 | Eigenes Angebot und Obergrenze („biete 100, zahl höchstens 115“) passend zum Zweck | Zwei Kacheln „Dein Angebot“ und „Höchstens zahlen“; Zweck „Weiterverkaufen“ senkt die Obergrenze | erfüllt (`Deal.openingOffer`, `Deal.walkAway`, Tests) |
| V3 | Prüfliste für genau diesen Gegenstand zum Abhaken | Ergebnis: 3 bis 5 Punkte mit Haken | erfüllt |
| V4 | Warnzeichen für Fälschung und Betrug (zu billig, nur Vorkasse) | Testfoto Anzeige: Kasten „Sicher kaufen bei Online-Anzeigen“; Preis unter 60 % des schnellen Verkaufspreises: roter Hinweis | erfüllt. KI meldet sichtbare Zeichen (`red_flags`), dazu fester Kasten bei Anzeigen und Warnung bei Unterpreis (`Deal.isSuspiciouslyCheap`) |

## 5. Vermeiden (bekannte Fehler der Nische)

| Nr. | Fehler | Woran ein Test ihn erkennt | Stand |
| --- | --- | --- | --- |
| F1 | Zu optimistische Werte führen zu Fehlkäufen | Testfotos mit bekanntem Preis | teilweise. Anweisung „vorsichtig schätzen, nicht vom verlangten Preis leiten lassen“; nicht getestet |
| F2 | „Profit“-Sprache für Privatkäufer | Zweck „für mich“: Verhandeln steht vor dem Weiterverkauf | erfüllt |
| F3 | Echtheitsversprechen bei Markenware | Kein Text sagt „echt“ oder „garantiert“ | erfüllt |
| F4 | Druck erzeugende oder unfaire Verhandlungstexte, erfundene Mängel | Sätze freundlich, Argumente nur aus dem Foto | erfüllt (Rezept verbietet erfundene Mängel) |
| F5 | Wochenabo | Bezahlseite zeigt nur Monat und Jahr | erfüllt (kein Wochenabo eingetragen) |
| F6 | Schwankende Werte für dasselbe Angebot | Dasselbe Testfoto zweimal | nicht prüfbar (keine Testfotos, Stufe 2) |

## 6. Punktzahl

### Teil A (je 2 / 1 / 0, 42 Rohpunkte auf 40)

| Punkt | Stand | Beleg |
| --- | --- | --- |
| A1 ⛔ | erfüllt | Direkt zur Kamera, 3 Prüfungen gratis |
| A2 | offen | Begrüßung nennt keinen Preis |
| A3 ⛔ | teilweise | Kern-Bezahlseite „Spotlight“; Abbuchungstag fehlt (Kern) |
| A4 ⛔ | teilweise | Kein Wochenabo, Jahresabo vorausgewählt; nicht mit geladenen Abos belegt |
| A5 | teilweise | Keine Zusatzkäufe; 2,4 s Mindestwartezeit im Kern |
| A6 | teilweise | Wie Kern-Profil |
| A7 | erfüllt | Spanne und „Erkennung: sicher / mittel / unsicher“ |
| A8 | erfüllt | „Weil: …“ am Marktwert, Grund je Marktplatz, Argumente beim Verhandeln |
| A9 | teilweise | Funde werden gespeichert; Stabilität nicht gemessen |
| A10 | teilweise | Falsches Motiv wird abgelehnt und zählt nicht; unscharf nicht getestet |
| A11 | teilweise | Preis änderbar mit sofortiger Neuberechnung; Marke/Modell nicht korrigierbar |
| A12 ⛔ | teilweise | Keine Garantie-Wörter; ohne Testfotos mit Fallen |
| A13 | teilweise | „KI-Schätzung, keine echten Verkaufsdaten“ und Gebühren-Stand sichtbar; kein Datum der Preisdaten |
| A14 | erfüllt | Konkreter Betrag zum Bieten plus fertiger Satz; Fahrplan je Fund |
| A15 | teilweise | Merkliste und Bilanz; keine Erinnerung |
| A16 | erfüllt | Urteil, Angebot, Obergrenze, Gewinn nach Gebühren rechnet das Gerät (`Deal.swift`, 10 Tests) |
| A17 | teilweise | Ehrlicher Satz in der Begrüßung; kein Export |
| A21 ⛔ | offen | Zustimmungs-Bildschirm fehlt im Kern |
| A18 | erfüllt | 3 Seiten; Zweck ändert Obergrenze und Reihenfolge, Orte gehen an die KI |
| A19 ⛔ | teilweise | Kein Bericht Stufe 1 |
| A20 ⛔ | teilweise | Eigene Aufbau-Zeile und eigene Ansichten; Abgrenzung zu Wiederwert/Verkaufsklar: Kaufen statt Verkaufen. Noch keine Zweitprüfung |

Summe: 25 von 42 = **23,8 von 40**.

### Teil B (Gruppe B4, B4.3 Inseratstexte passt nicht und zählt nicht)

| Punkt | Stand | Beleg |
| --- | --- | --- |
| B4.1 Euro und deutsche Plattformen | erfüllt | Kleinanzeigen, eBay, Vinted in Euro |
| B4.2 Schätzung von echten Preisen trennen | teilweise | Klar als KI-Schätzung benannt, Links zum Nachprüfen; keine echten Vergleichsverkäufe |
| B4.4 keine harte Schranke | teilweise | 3 gratis, gespeicherte Funde bleiben nutzbar |

Summe: 4 von 6 = **13,3 von 20**.

### Eigenes Soll

12 erfüllt, 2 teilweise, 1 nicht prüfbar von 15: 26 von 30 = **34,7 von 40**.

### Ergebnis

- **Summe: 71 von 100** (Grundniveau erreicht, nicht einreichbar)
- Offene Sperrpunkte: A21 (offen, Kern), A3, A4, A12, A19, A20 (teilweise)
- Offene Pflichtpunkte: P2 (teilweise)

## 7. Nächste Runde

1. Marke und Modell im Ergebnis korrigierbar machen und neu auswerten (A11).
3. Erinnerung für gemerkte Funde („Noch im Gespräch?“) und Export der Merkliste (A15, A17).
4. Testfotos mit bekanntem Preis für Stufe 2 (F1, F6, A9, A12).
5. Kern: Zustimmung vor dem ersten Foto (A21), Abbuchungstag (A3), Mindestwartezeit (A5, P2), Preis in der Begrüßung (A2).

## 8. Verlauf der Runden

| Runde | Datum | Punktzahl | Was besser wurde |
| --- | --- | --- | --- |
| 0 (erste Messung) | 2026-11-28 | 70 | Erste Fassung beim Bau, schon mit Sicherheitsstufe, Begründung, ehrlichem Datenschutz-Satz, ohne Wochenabo |
| 1 | 2026-11-28 | 71 | Fester Betrugsschutz-Kasten bei Online-Anzeigen, Warnung bei ungewöhnlich billigen Angeboten (V4) |
