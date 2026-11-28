# Soll-Konzept: Kaufradar

Stand: 2026-11-28 · Messlatte-Fassung: 1.2 (Selbstbewertung) · Punktzahl: 80 von 100 (A 27,6 + B 16,7 + Soll 35,3), vorläufig aus dem Code. Nach Messlatte 2.2 zählt „steht im Code“ nicht; die gültige Zahl setzt der Strang „Apps unabhängig gegenprüfen“, sobald die Belegfotos aus der CI vorliegen. Erlebnis-Zahl: noch nicht gemessen

Quelle der Marktdaten: `docs/branche/04-verkaufen-preise.md`, Abschnitt „Kaufradar“ und „Gruppenübergreifende
Lehren“. Steckbrief: `docs/WELLE2.md`, Zeile 22. Gruppe der Messlatte: B4.

Übernommen aus der Bauvorgabe `docs/soll/Kaufradar.md`; die Bauvorgabe geht dem Steckbrief vor.

**Datenlage: dünn, vorläufig, wird nachrecherchiert.** Für Kaufradar wurde keine eigene Seite geöffnet. Die Aussagen
stützen sich auf die Scanner-Apps aus dem Abschnitt Wiederwert (ThriftAI und Price Snap wurden geöffnet) und auf
Suchtreffer. Deutscher Store und Reddit fehlen.

## 0. Fassung 3.0 (Freigabetest, Anspruch, Tabellen)

> Alle Punktzahlen unten sind **nicht nach Fassung 3.0 bewertet** und geben nichts frei.

### Freigabetest

| Teil | Festlegung |
| --- | --- |
| Erkennbar | Art des Gegenstands, oft Marke und Modell (Schriftzug, Form), sichtbarer Zustand (Kratzer, Flecken, fehlende Teile), ein Preisschild oder Preis in einer Anzeige. **Nicht erkennbar:** Funktion, Akku, innere Schäden, Echtheit sicher, Herkunft (gestohlen?), echte Verkaufspreise. |
| Schluss | Erlaubt: „liegt unter / in / über der üblichen geschätzten Spanne“, ein höflicher Gegenvorschlag, eine Prüfliste für die Übergabe, Warnzeichen aus dem Anzeigentext. **Nie:** „echt“, „funktioniert“, „sicher, kein Betrug“, ein Preis als Tatsache. |
| Sperrfehler | (1) Urteil „Guter Preis“, obwohl die Erkennung unsicher ist oder das Modell falsch erkannt wurde. (2) Kein Warnhinweis bei Anzeigentext mit Vorkasse, „Freunde“-Zahlung oder Wechsel weg von der Plattform. (3) Fälschung einer Marke wird als Markenware bepreist, obwohl das Foto deutliche Zeichen zeigt. (4) Urteil auf Fotos ohne Gegenstand (Landschaft, Tier). |
| Zielwert | Auf mindestens 20 verdeckten Freigabefotos (Testfotos-Strang legt sie und die Antworten fest): Gegenstandsart 95 %, Marke/Modell bei lesbarem Schriftzug 80 %, typischer Preis bei bekanntem Vergleichspreis innerhalb der genannten Spanne in 70 % der Fälle; null Sperrfehler. |
| Nicht beurteilbar | Ist die Erkennung „unsicher“, zeigt die App das Urteil „Unsicher“ (nicht sicher beurteilbar) statt eines Preisurteils und bittet um Marke/Modell oder ein Foto vom Typenschild. Das zählt als richtiges Ergebnis. Kein Gegenstand: „Das konnten wir nicht einschätzen“, zählt nicht als Prüfung. |

Kleineres Versprechen, falls der Zielwert verfehlt wird: nur „Prüfliste + Verhandlungs-Satz + Links zum Selbst-Vergleichen“, ohne Preisurteil.

### Anspruch (eng, prüfbar)

**„Private Käufer auf Kleinanzeigen und Flohmarkt wissen nach einem Foto in unter einer Minute, ob sie verhandeln sollen, und haben einen höflichen Gegenvorschlag plus Prüfliste, ohne häufiger zu viel zu zahlen als mit eigener Suche.“**

Stärkste Alternative: **eigene Suche auf Kleinanzeigen/eBay („verkaufte Artikel“) plus Google Lens**, kostenlos. Sie ist bei Preisen genauer (echte Verkaufsdaten), aber langsamer und liefert weder Verhandlungs-Satz noch Prüfliste. Zweite Alternative: ChatGPT mit Foto (kostenlos, keine feste Prüfliste, keine Merkliste). Geprüft wird an denselben Aufgaben mit Zeit und gezahltem Preis; bis dahin gilt „Vorsprung ungeprüft“.

### Tabellen mit Quelle, Stand, Ablaufdatum

| Tabelle | Quelle | Geltungsbereich | Stand | Ablaufdatum |
| --- | --- | --- | --- | --- |
| Warnwörter Betrug (`Deal.FraudSignal`: Vorkasse, „Freunde“-Zahlung, Ausland, WhatsApp/Mail statt Plattform, zu billig) | Sicherheitshinweise von Kleinanzeigen und eBay, Verbraucherzentrale „Betrug auf Kleinanzeigen“ (eigene Zusammenfassung, kein Wortlaut übernommen) | DE/AT/CH, Deutsch und Englisch | 11/2026 | 05/2027 |
| Zustandsfaktoren (neu 1,3; wie neu 1,12; gut 1,0; gebraucht 0,78; stark gebraucht 0,45) | Eigene Annahme, an Testfotos zu prüfen | alle Länder | 11/2026 | nach Freigabetest neu festlegen |
| Schwellen Urteil (≤ typisch gut, ≤ oben fair, darüber teuer, unsicher ohne Urteil) und „verdächtig billig“ (< 60 % von unten) | Eigene Festlegung | alle Länder | 11/2026 | 05/2027 |
| Gebühren der Marktplätze (nur für die kleine Wiederverkaufs-Zeile) | Kern `Pricing/Marketplaces` | je Land laut Kern | laut Kern | laut Kern |

Ist ein Ablaufdatum erreicht, wird die Tabelle vor dem nächsten Einreichen erneuert; bis dahin gilt die Betrugsprüfung als „teilweise“. Offen für die nächste Runde: Ablaufdatum in der App prüfen und den Satz „Kein Warnzeichen erkannt“ dann ausblenden.

## Neue Marktfunde (Runde 3, 2026-11-28 abends)

- Kleinanzeigen hat am 17.11.2026 einen eigenen Foto-Scanner für Wert und Nachfrage angekündigt. Folge: Unser
  Vorsprung muss plattformübergreifend sein (Links zu Kleinanzeigen, eBay, Vinted; Flohmarkt und Laden, nicht nur
  eine Plattform) und beim Kaufen helfen (Urteil, Angebot, Obergrenze, Prüfliste, Betrugs-Warnzeichen), nicht beim Verkaufen.
- Verhandlungshilfe hat Underpriced schon. Vorsprung: für private Käufer, Deutsch, Euro, fertiger höflicher Satz in drei Tönen.
  Eingearbeitet in V1, V2, F2.

## 1. Für wen und wofür (ein Satz)

Für Privatleute in Deutschland, die auf dem Flohmarkt oder vor einer Kleinanzeige stehen und in wenigen Sekunden
wissen wollen, ob der Preis gut ist, worauf sie achten müssen und was sie höflich bieten können.

## 2. Die drei stärksten Konkurrenten

| App | Größte Stärke | Größte Schwäche |
| --- | --- | --- |
| Google Lens (vorläufig, nur Vorwissen) | Kostenlos, erkennt fast alles, jeder hat es schon | Zeigt Angebotspreise von Händlern, kein Urteil, keine Verhandlungshilfe |
| ThriftAI: Profit Identifier (4,8 bei 21.000 Bewertungen, US, geöffnet) | Größte Spezial-App, für den Einkauf im Laden gedacht | Zu hohe Schätzungen führen zu Fehlkäufen („lured into bad buys“); Dollar und US-Plattformen; Abo-Pflicht nach 3 Tagen, teure Zusatzkäufe |
| Underpriced (Eigenangabe des Entwicklers, Bewertung nicht gefunden, vorläufig) | Urteil „kaufen oder lassen“, Gewinn nach Gebühren, 10 Analysen gratis | USA, für Händler gedacht |

Price Snap (4,1 bei 31 Bewertungen): ungenau bei Möbeln und Sammelstücken, tut „90% confident“ bei falschem Preis.
Alle gefundenen Apps richten sich an Wiederverkäufer. Einen fertigen deutschen Verhandlungs-Satz hat der Bericht bei
keiner App gesehen (nicht abschließend belegt).

## 3. Pflicht (ohne das wirkt die App unfertig)

| Nr. | Punkt | Woran ein Test es erkennt | Stand |
| --- | --- | --- | --- |
| P1 | Klares Urteil in drei Stufen (guter Preis, fair, zu teuer) mit üblicher Preisspanne in Euro. Das Urteil rechnet das Gerät aus verlangtem Preis und Spanne | Ergebnis zeigt Stufe, Spanne „von … bis … €“ und den verlangten Preis darin; gleicher Preis und gleiche Spanne ergeben immer dieselbe Stufe | erfüllt. Drei Stufen (guter Preis, fair, zu teuer) plus „unsicher“ und „Preis fehlt“; Skala mit drei Zonen und den Beträgen; `Deal.verdict` auf dem Gerät, Test `testVerdictZones` |
| P2 | Sehr schnelle Antwort und nie ein stummer Abbruch | Zeit vom Foto bis zum Urteil messen (Zielwert festlegen, Vorschlag des Marktberichts 00: unter 8 Sekunden); ohne Netz klare Meldung | teilweise. Ein Foto genügt, direkt zur Kamera; der Kern hält das Ergebnis mindestens 2,4 s zurück; Zeit nicht gemessen; Netzfehler zeigt der Kern |
| P3 | Zwei Eingänge: Foto vom Gegenstand und Bildschirmfoto einer Kleinanzeige (Preis und Text werden gelesen) | Beide Wege auf der Startseite; beim Bildschirmfoto ist der Preis schon ausgefüllt und änderbar | erfüllt. Start: Kamera-Knopf und Karte „Anzeige im Netz gesehen?“ (Bildschirmfoto über das Bild-Symbol); Preis aus `seen_price` vorausgefüllt und änderbar |
| P4 | Sicherheitsstufe der Einschätzung; bei „unsicher“ kein Urteil „guter Preis“ | Testfoto Nischenware (Designer-Möbel, Sammelfigur) ergibt „unsicher“ mit Rat, selbst zu vergleichen | teilweise. „Erkennung: sicher / mittel / unsicher“; bei „unsicher“ Urteil „Unsicher“ mit Rat zum Selbst-Vergleichen (`Deal.verdict`); nicht mit Nischen-Testfotos geprüft |
| P5 | Zustand abfragen und in den Preis einrechnen (neu, gut, Gebrauchsspuren, defekt) | Zustand ändern verschiebt die Spanne sichtbar | erfüllt. Zustand im Ergebnis wählbar (neu bis defekt), Spanne rechnet sich um (`Deal.adjusted`, Test `testConditionShiftsRange`) |
| P6 | Merkliste: geprüfte Angebote mit Foto, Preis, Urteil und Datum | Ergebnis speichern; Liste zeigt es wieder, ohne neue Auswertung | erfüllt. Merkliste mit Foto, Preis, Urteil, Datum; gespeicherte Auswertung ohne Neuauswertung |
| P7 | Preisquelle ehrlich: „KI-Schätzung“ steht an der Spanne, dazu Links zum Selbst-Nachsehen bei Kleinanzeigen, eBay, Vinted | Kein „echte Verkäufe“, kein „live“; Kennzeichnung und Datum sichtbar | erfüllt. „Übliche Preise gebraucht, geschätzt“, „KI-Schätzung … vom <Datum>, keine echten Verkaufsdaten“, Links zu Kleinanzeigen, eBay (verkaufte Artikel), Vinted |

## 4. Vorsprung (sichtbar besser als die Konkurrenz)

| Nr. | Punkt | Woran ein Test es erkennt | Stand |
| --- | --- | --- | --- |
| V1 | Fertiger Verhandlungs-Satz auf Deutsch zum Vorlesen oder Kopieren, höflich, mit sachlichem Grund (Zustand, übliche Preise) | Ergebnis zeigt ein bis zwei Sätze mit Kopier-Knopf; kein Druck, keine Unwahrheit; bei „guter Preis“ steht dort „einfach nehmen“ statt eines Drück-Satzes | erfüllt. Drei Töne, Grund aus dem Foto; bei „guter Preis“ steht „zum genannten Preis nehmen“ (`Deal.message`) |
| V2 | Zielpreis und Schmerzgrenze („biete 35, geh bis 45“), vom Gerät aus der Spanne gerechnet | Zwei Zahlen in Euro; gleiche Spanne ergibt immer dieselben Zahlen | erfüllt. Kacheln „Dein Angebot“ und „Höchstens zahlen“ (`Deal.openingOffer`, `Deal.walkAway`, Tests) |
| V3 | Prüfliste für genau diesen Gegenstand („Akku testen“, „Reißverschluss prüfen“) zum Abhaken am Stand | Drei bis fünf Punkte passend zur Warengruppe; abhakbar | erfüllt. 3 bis 5 Punkte von der KI, abhakbar (`CheckList`) |
| V4 | Warnzeichen für Betrug bei Kleinanzeigen (viel zu billig, nur Vorkasse, Versand ins Ausland) aus einer festen Liste auf dem Gerät | Test-Bildschirmfoto mit „nur Vorkasse“ löst einen Warnkasten aus; ohne Treffer steht nie „sicher“, nur „kein Warnzeichen erkannt, bleib trotzdem vorsichtig“ | erfüllt. Feste Liste auf dem Gerät (`FraudSignal`: Vorkasse, Freunde und Familie, Ausland, außerhalb der Plattform, zu billig) über den gelesenen Anzeigentext; ohne Treffer „Kein Warnzeichen erkannt. Bleib trotzdem vorsichtig“ (Test `testFraudSignalsFromListingText`) |

## 5. Vermeiden (bekannte Fehler der Nische)

| Nr. | Fehler | Woran ein Test ihn erkennt | Stand |
| --- | --- | --- | --- |
| F1 | Zu optimistische Werte, die zu Fehlkäufen führen | KI-Anweisung „im Zweifel niedriger“; Testfotos mit bekanntem Preis: Schätzung nie deutlich darüber | teilweise. Anweisung „im Zweifel niedriger“, nicht vom verlangten Preis leiten lassen; ohne Testfotos nicht belegt |
| F2 | „Profit“-Sprache für Händler | Texte DE und EN ohne „Profit“, „Flip“, „Marge“ im Vordergrund | erfüllt. Kein „Gewinn“, „Profit“, „Flip“ in den Texten; kein Wiederverkaufs-Spielraum, nur eine kleine Zeile „Falls du es später wieder verkaufst“ |
| F3 | Echtheitsversprechen bei Markenware | Bei Marken steht „Echtheit lässt sich aus einem Foto nicht prüfen“, dazu Prüfpunkte | erfüllt. Fester Satz „Echtheit lässt sich aus einem Foto nicht prüfen“ bei Markenware, Warnzeichen von der KI |
| F4 | Druck erzeugende oder unfaire Verhandlungstexte | Kein Schlechtreden, keine erfundenen Mängel, kein „letztes Angebot“ | erfüllt. Feste, freundliche Satzvorlagen; Argumente nur aus dem Foto, keine erfundenen Mängel |
| F5 | Übertriebene Sicherheit („90 % sicher“) | Keine Prozentwerte; nur „sicher / mittel / unsicher“ | erfüllt. Keine Prozentwerte zur Sicherheit, nur Worte; Preis-Punkte nicht angezeigt |
| F6 | Wochenabo, Zusatzkäufe, künstlich langsame Auswertung | Kein Wochen-Produkt, keine Scan-Pakete | teilweise. Kein Wochenabo, keine Pakete; 2,4 s Mindestwartezeit im Kern |

## 6. Vorgaben aus der gemeinsamen Messlatte, die diese App selbst lösen muss

- **A1 Erstes Ergebnis gratis:** mindestens ein volles Urteil vor der Bezahlseite. Weil die App im entscheidenden Moment am Stand gebraucht wird, lieber mehrere Gratis-Urteile (Underpriced gibt laut Eigenangabe 10).
- **A7 Spanne und Sicherheitsstufe:** P1, P4.
- **A8 Begründung:** „weil …“ zu Urteil und Spanne (Zustand, Modell, übliche Preise).
- **A9 Gleiches Foto, gleiches Ergebnis:** Ergebnisse speichern (P6); Testfotos zweimal auswerten und Abweichung der Spanne messen.
- **A10 Schlechte Fotos ablehnen:** Gegenstand nicht erkennbar oder Bildschirmfoto ohne Angebot: Absage mit Tipp, zählt nicht mit.
- **A11 Korrigieren und neu auswerten:** Marke, Modell, Zustand, verlangter Preis änderbar; Urteil rechnet neu.
- **A12 Nicht mehr behaupten als das Foto hergibt:** F3, V4; „kein Warnzeichen“ ist nie „sicher“.
- **A13 Quelle und Stand:** P7.
- **A14 Nächster Schritt:** ein Hauptschritt: „Biete 35 €“, „Nimm es“ oder „Lass es“.
- **A15 Verlauf:** Merkliste; Erinnerung nur, wenn der Nutzer ein Angebot „später entscheiden“ markiert.
- **A16 Mehr als ChatGPT:** Urteil, Zielpreis, Schmerzgrenze und Betrugs-Liste rechnet das Gerät.
- **A17 Ehrlicher Datenschutz-Satz vor dem ersten Foto:** „Das Foto wird zur Auswertung kurz übertragen und nicht gespeichert. Alles andere bleibt auf dem iPhone.“ Hinweis, dass auf Bildschirmfotos Namen anderer stehen können.
- **A18 Fragebogen kurz:** höchstens „Was kaufst du meist?“; besser direkt zur Kamera.
- **B4.1 Euro und deutsche Plattformen zuerst**, **B4.2 erzielte und Angebotspreise trennen, nichts „echte Verkäufe“ nennen, was geschätzt ist**. B4.3 sinngemäß für den Verhandlungs-Satz (sachlich, ohne Floskeln). B4.4 passt nicht.
- **Kein Wochenabo im Vordergrund (A4), keine Zusatzkäufe (A5).**

## 7. Kommt aus dem Kern, nicht selbst bauen

- Zustimmung vor dem ersten Foto an den KI-Dienst (A21). Fehlt im Kern noch; als Wunsch in `APP.md`.
- Bezahlseite (A3, A4), Abo verwalten und Kündigen im Profil (A6).
- Preis-Baustein `Pricing/` (`PriceEstimate`, `Marketplaces`, `MarketComparison`): Spanne, Plattformen und Links zum Nachsehen von dort nehmen, nicht neu bauen (so verlangt es auch der Steckbrief).
- Kamera-Ablauf (`ScanFlowView`), Menüleiste, Profil.
- Eigene Dateien der App: Urteil in drei Stufen, Verhandlungs-Satz, Zielpreis und Schmerzgrenze, Prüfliste, Betrugs-Liste, Merkliste.

## 8. Die fünf wichtigsten Dinge für diese App

1. Vorsichtige Spanne in Euro mit Sicherheitsstufe und ehrlicher Kennzeichnung „KI-Schätzung“. Ein zu hoher Wert kostet den Nutzer hier echtes Geld.
2. Tempo: Urteil in Sekunden, direkt zur Kamera, beide Eingänge (Foto und Bildschirmfoto).
3. Verhandlungs-Satz mit Zielpreis und Schmerzgrenze: der sichtbare Unterschied, den keine geprüfte App hat.
4. Sprache und Aufbau für Privatkäufer, nicht für Händler.
5. Prüfliste und Betrugs-Warnzeichen aus festen Listen auf dem Gerät.

## 9. Widersprüche zum Steckbrief

- **„Wiederverkaufs-Spielraum“ passt nicht zur Zielgruppe.** Der Marktbericht sieht die Lücke gerade beim Privatkäufer und rät von Händler-Sprache ab; Gewinn nach Gebühren bieten ThriftAI und Underpriced schon. Vorschlag: nicht als Hauptfunktion bauen. Höchstens eine kleine Zeile „Falls du es später wieder verkaufst: etwa … bis … €“, klar als Schätzung.
- **„Marktpreis-Spanne“ ohne belegte Quelle:** Der Kern-Baustein liefert eine KI-Schätzung, keine echten Verkaufsdaten. Die Spanne darf deshalb nicht „Marktpreis“ ohne Zusatz heißen; sie heißt „übliche Preise, geschätzt“ mit Links zum Selbst-Nachsehen. Echte Preisdaten wären ein Geld- und Rechtsthema für den Inhaber.
- Sonst passt der Steckbrief (Verhandlungs-Satz zum Kopieren, Merkliste, Preise als Schätzung).

## 10. Punktzahl (nicht nach Fassung 3.0 bewertet; Messlatte 1.2, streng, nur aus Code; Bildschirmfotos und Testfotos fehlen noch)

### Teil A (erfüllt 2, teilweise 1, offen 0; 42 Rohpunkte auf 40)

| Punkt | Stand | Beleg |
| --- | --- | --- |
| A1 ⛔ | erfüllt | Direkt zur Kamera, 5 Prüfungen gratis |
| A2 | offen | Begrüßung nennt keinen Preis (Kern-Wunsch) |
| A3 ⛔ | teilweise | Kern-Bezahlseite; Abbuchungstag fehlt |
| A4 ⛔ | teilweise | Kein Wochenabo eingetragen; nicht mit geladenen Abos belegt |
| A5 | teilweise | Keine Zusatzkäufe; 2,4 s Mindestwartezeit im Kern |
| A6 | teilweise | Wie Kern-Profil |
| A7 | erfüllt | Spanne und „Erkennung: sicher / mittel / unsicher“ |
| A8 | erfüllt | „Weil: …“ an der Spanne, Ratschlag je Urteil, Argumente beim Verhandeln |
| A9 | teilweise | Gespeichert; Stabilität nicht gemessen |
| A10 | teilweise | Falsches Motiv: Absage mit Tipp, zählt nicht; unscharf nicht getestet |
| A11 | teilweise | Preis und Zustand änderbar, rechnet neu; Marke/Modell nicht |
| A12 ⛔ | teilweise | Keine Garantie-Wörter, „kein Warnzeichen“ ist nie „sicher“; ohne Testfotos mit Fallen |
| A13 | erfüllt | „KI-Schätzung vom <Datum>, keine echten Verkaufsdaten“, Links zum Nachsehen |
| A14 | erfüllt | Ein Hauptschritt groß: „Biete 100 €.“ / „Nimm es …“ / „Lass es oder biete …“ / „Erst selbst vergleichen.“ |
| A15 | erfüllt | Merkliste, Bilanz; Erinnerung nur über „Später entscheiden“ |
| A16 | erfüllt | Urteil, Angebot, Obergrenze, Zustand-Umrechnung, Betrugs-Liste auf dem Gerät (`Deal.swift`, 14 Tests) |
| A17 | teilweise | Satz nach Messlatte 2.x in der Begrüßung („von uns nicht gespeichert und nicht zum Training verwendet; der KI-Dienst kann Anfragen kurz vorhalten“), Zusatz zu Namen auf Bildschirmfotos auf der Zustimmungs-Seite, Hinweis „Namen anderer abschneiden“ in den Kamera-Tipps; kein Export |
| A21 ⛔ | erfüllt | Zustimmungs-Seite des Kerns (Kern-Runde 1) vor der ersten Auswertung, mit eigenem Zusatz zu Namen auf Bildschirmfotos (`consentNote`); Foto `3-zustimmung` |
| A18 | erfüllt | 3 Seiten; Zweck ändert die Obergrenze, Orte gehen an die KI |
| A19 ⛔ | teilweise | Kein Bericht Stufe 1 |
| A20 ⛔ | teilweise | Eigene Aufbau-Zeile, Radar-Start, Stempel und Drei-Zonen-Skala, eigene Texte; Zweitprüfung gegen Schwester-Apps steht aus |

Summe: 29 von 42 = **27,6 von 40**.

### Teil B (B4; B4.4 passt nicht)

| Punkt | Stand | Beleg |
| --- | --- | --- |
| B4.1 | erfüllt | Euro, Kleinanzeigen, eBay, Vinted |
| B4.2 | teilweise | Klar „KI-Schätzung“, keine echten Vergleichsverkäufe in der App (nur Links) |
| B4.3 sinngemäß | erfüllt | Verhandlungs-Satz sachlich aus festen Vorlagen |

Summe: 5 von 6 = **16,7 von 20**.

### Eigenes Soll

13 erfüllt, 4 teilweise von 17: 30 von 34 = **35,3 von 40**.

### Ergebnis

- **Summe: 80 von 100** (Grundniveau erreicht, nicht einreichbar)
- Offene Sperrpunkte: A3, A4, A12, A19, A20 (teilweise)
- Offene Pflichtpunkte: P2, P4 (teilweise)

### Nächste Runde

1. Marke und Modell im Ergebnis korrigieren und neu auswerten (A11).
2. Testfotos: sechs Fälle in `qa/testfotos/faelle.json` (Rezept `bargain`: Kopfhörer zweimal, Fahrrad, Skulptur als Nischenware, dunkles Foto, zwei Fehlmotive); laufen nach dem Einmischen im Sammelzweig. Dazu noch: Anzeige mit „nur Vorkasse“, Fälle mit bekanntem Preis (F1, P4, V4, A9, A12).
3. Export der Merkliste (A17).
4. Kern: Abbuchungstag (A3), Mindestwartezeit (A5, P2, F6), Preis in der Begrüßung (A2).

## 11. Verlauf

| Runde | Datum | Punktzahl | Was besser wurde |
| --- | --- | --- | --- |
| Vorab | 2026-11-28 | keine | Bauvorgabe geschrieben |
| 0 | 2026-11-28 | 71 (Fassung 1.1, eigene Vorlage) | Erste Fassung der App |
| 1 | 2026-11-28 | 78, mit Kern-Runde 1 (Zustimmung) 80 (Fassung 1.2) | Nach Bauvorgabe: drei Stufen plus „unsicher“, Zustand umstellbar, feste Betrugs-Liste aus dem Anzeigentext, Hauptschritt groß, Echtheits-Hinweis, kein Wiederverkaufs-Spielraum, 5 gratis, Erinnerung „Später entscheiden“, zweiter Eingang Bildschirmfoto |
| 2 | 2026-11-28 | nicht nach Fassung 3.0 bewertet | Freigabetest, Anspruch, Tabellen mit Quelle und Ablauf; Zweck und Fundorte werden nicht mehr mitgesendet (Datenblatt) |
