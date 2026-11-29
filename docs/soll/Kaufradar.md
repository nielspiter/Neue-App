# Soll-Konzept (Vorab, Bauvorgabe): Kaufradar

Stand: 2026-11-28 · Messlatte-Fassung: 1.1 · Punktzahl: noch nicht bewertet (die App ist in diesem Zweig noch nicht gebaut)

Quelle der Marktdaten: `docs/branche/04-verkaufen-preise.md`, Abschnitt „Kaufradar“ und „Gruppenübergreifende
Lehren“. Steckbrief: `docs/WELLE2.md`, Zeile 22. Gruppe der Messlatte: B4.

Dieses Papier ist die Vorgabe für den Bau. Sobald die App im Zweig liegt, zieht es nach `Apps/Kaufradar/SOLL.md` um
und wird dort bewertet.

**Datenlage: dünn, vorläufig, wird nachrecherchiert.** Für Kaufradar wurde keine eigene Seite geöffnet. Die Aussagen
stützen sich auf die Scanner-Apps aus dem Abschnitt Wiederwert (ThriftAI und Price Snap wurden geöffnet) und auf
Suchtreffer. Deutscher Store und Reddit fehlen.

## Funktionsvergleich (Stand 2026-11-28)

Ganze Tabelle: `docs/branche/funktionen/Kaufradar.md` (12 Apps, 17 Funktionen). Das Soll deckt 7 von 8
Muss-Funktionen des Feldes ab; gebaut ist noch nichts.

- **Neu aus dem Vergleich:** Alle gefundenen Apps denken vom Verkäufer aus (ThriftAI „Profitfinder“: 20.902
  Bewertungen USA, geschrieben 2,6, „zu Fehlkäufen verleitet“). Ein Urteil zum verlangten Preis aus Käufersicht
  hat niemand. Deutsch und nah dran: FlohmarktDealer, Price Snap, Rescalu.
- **Ins Soll aufnehmen:** Zeile „Neu etwa … €“ neben der Gebraucht-Spanne (Vorbild What's It Worth); Link direkt
  auf verkaufte Artikel; Knopf „Selbst verkaufen?“ zu Verkaufsklar.
- **Preis:** Pass für ein Wochenende statt Abo prüfen (Rescalu: 4,99 € für 7 Tage). Entscheidung Niels.
- **Vorsprung laut Soll:** Urteil in drei Stufen (P1), Bildschirmfoto der Anzeige (P3), Verhandlungs-Satz und
  Zielpreis (V1, V2), Prüfliste (V3), Betrugs-Warnzeichen (V4).
- **Weglassen:** Gewinn-Rechner, Verkaufstexte, Preisalarm, Feed, Guthaben, Prozent-Angaben.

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
| P1 | Klares Urteil in drei Stufen (guter Preis, fair, zu teuer) mit üblicher Preisspanne in Euro. Das Urteil rechnet das Gerät aus verlangtem Preis und Spanne | Ergebnis zeigt Stufe, Spanne „von … bis … €“ und den verlangten Preis darin; gleicher Preis und gleiche Spanne ergeben immer dieselbe Stufe | offen (noch nicht bewertet) |
| P2 | Sehr schnelle Antwort und nie ein stummer Abbruch | Zeit vom Foto bis zum Urteil messen (Zielwert festlegen, Vorschlag des Marktberichts 00: unter 8 Sekunden); ohne Netz klare Meldung | offen (noch nicht bewertet) |
| P3 | Zwei Eingänge: Foto vom Gegenstand und Bildschirmfoto einer Kleinanzeige (Preis und Text werden gelesen) | Beide Wege auf der Startseite; beim Bildschirmfoto ist der Preis schon ausgefüllt und änderbar | offen (noch nicht bewertet) |
| P4 | Sicherheitsstufe der Einschätzung; bei „unsicher“ kein Urteil „guter Preis“ | Testfoto Nischenware (Designer-Möbel, Sammelfigur) ergibt „unsicher“ mit Rat, selbst zu vergleichen | offen (noch nicht bewertet) |
| P5 | Zustand abfragen und in den Preis einrechnen (neu, gut, Gebrauchsspuren, defekt) | Zustand ändern verschiebt die Spanne sichtbar | offen (noch nicht bewertet) |
| P6 | Merkliste: geprüfte Angebote mit Foto, Preis, Urteil und Datum | Ergebnis speichern; Liste zeigt es wieder, ohne neue Auswertung | offen (noch nicht bewertet) |
| P7 | Preisquelle ehrlich: „KI-Schätzung“ steht an der Spanne, dazu Links zum Selbst-Nachsehen bei Kleinanzeigen, eBay, Vinted | Kein „echte Verkäufe“, kein „live“; Kennzeichnung und Datum sichtbar | offen (noch nicht bewertet) |

## 4. Vorsprung (sichtbar besser als die Konkurrenz)

| Nr. | Punkt | Woran ein Test es erkennt | Stand |
| --- | --- | --- | --- |
| V1 | Fertiger Verhandlungs-Satz auf Deutsch zum Vorlesen oder Kopieren, höflich, mit sachlichem Grund (Zustand, übliche Preise) | Ergebnis zeigt ein bis zwei Sätze mit Kopier-Knopf; kein Druck, keine Unwahrheit; bei „guter Preis“ steht dort „einfach nehmen“ statt eines Drück-Satzes | offen (noch nicht bewertet) |
| V2 | Zielpreis und Schmerzgrenze („biete 35, geh bis 45“), vom Gerät aus der Spanne gerechnet | Zwei Zahlen in Euro; gleiche Spanne ergibt immer dieselben Zahlen | offen (noch nicht bewertet) |
| V3 | Prüfliste für genau diesen Gegenstand („Akku testen“, „Reißverschluss prüfen“) zum Abhaken am Stand | Drei bis fünf Punkte passend zur Warengruppe; abhakbar | offen (noch nicht bewertet) |
| V4 | Warnzeichen für Betrug bei Kleinanzeigen (viel zu billig, nur Vorkasse, Versand ins Ausland) aus einer festen Liste auf dem Gerät | Test-Bildschirmfoto mit „nur Vorkasse“ löst einen Warnkasten aus; ohne Treffer steht nie „sicher“, nur „kein Warnzeichen erkannt, bleib trotzdem vorsichtig“ | offen (noch nicht bewertet) |

## 5. Vermeiden (bekannte Fehler der Nische)

| Nr. | Fehler | Woran ein Test ihn erkennt | Stand |
| --- | --- | --- | --- |
| F1 | Zu optimistische Werte, die zu Fehlkäufen führen | KI-Anweisung „im Zweifel niedriger“; Testfotos mit bekanntem Preis: Schätzung nie deutlich darüber | offen (noch nicht bewertet) |
| F2 | „Profit“-Sprache für Händler | Texte DE und EN ohne „Profit“, „Flip“, „Marge“ im Vordergrund | offen (noch nicht bewertet) |
| F3 | Echtheitsversprechen bei Markenware | Bei Marken steht „Echtheit lässt sich aus einem Foto nicht prüfen“, dazu Prüfpunkte | offen (noch nicht bewertet) |
| F4 | Druck erzeugende oder unfaire Verhandlungstexte | Kein Schlechtreden, keine erfundenen Mängel, kein „letztes Angebot“ | offen (noch nicht bewertet) |
| F5 | Übertriebene Sicherheit („90 % sicher“) | Keine Prozentwerte; nur „sicher / mittel / unsicher“ | offen (noch nicht bewertet) |
| F6 | Wochenabo, Zusatzkäufe, künstlich langsame Auswertung | Kein Wochen-Produkt, keine Scan-Pakete | offen (noch nicht bewertet) |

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

## 10. Punktzahl und Verlauf

Noch keine Punktzahl. Erste Messung, sobald die App im Zweig liegt und Bildschirmfotos vorhanden sind.

| Runde | Datum | Punktzahl | Was besser wurde |
| --- | --- | --- | --- |
| Vorab | 2026-11-28 | keine | Bauvorgabe geschrieben |

## Neue Marktfunde (Runde 3, 2026-11-28 abends)

Quelle: Nachrecherche in `docs/branche/` (dort mit Belegstufe). Bitte in Pflicht, Vorsprung und Vermeiden einarbeiten.

- Kleinanzeigen hat am 17.11.2026 einen eigenen Foto-Scanner für Wert und Nachfrage angekündigt.
- Verhandlungshilfe hat Underpriced schon. Vorsprung ist: für private Käufer, Deutsch, Euro, plattformübergreifend.
