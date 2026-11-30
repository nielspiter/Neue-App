# Abgleich: unsere Soll-Tabellen gegen Astras eigenen Markt-Scan (GainPlate, Wiederwert)

Stand 30.11.2026. Auftrag Niels (13:23 und 13:24 UTC): OpenAI mit dem stärksten Modell scannt den Markt selbst, wir
gleichen beide Fassungen ab, diskutieren Unterschiede und überarbeiten die Anforderungsliste.

Unterlagen: unsere Tabellen `docs/branche/soll-tabellen/daten/GainPlate.txt` und `Wiederwert.txt`; Astras Urteil über
unsere Tabellen `tabelle-gainplate-1.md`, `tabelle-wiederwert-1.md`; Astras eigener Scan mit Websuche (ohne unsere
Tabelle zu kennen) `markt-gainplate-1.md`, `markt-wiederwert-1.md`. Kosten Astra: 5,23 $.

Entscheidung jeweils durch Claude (Fable 5.2). „Übernommen“ heißt: steht jetzt in der Tabelle und im Soll.

## Was beide unabhängig gleich sehen (das ist gesichert)

- GainPlate: Der Kaufgrund ist nicht „Foto ergibt Kalorien“ (kann jeder), sondern die Hilfe für Menschen, die zu wenig
  schaffen: die Lücke füllen, kleine machbare Vorschläge, Ziel passt sich behutsam an, ohne Druck, ohne rote Zahlen.
- GainPlate: ehrliche Schätzung statt Scheinzahl, kein Konto, Schutz ab 18 mit Hinweis bei Essstörung, zwei klare
  Preisstufen mit 7 Tagen Test, Export auch ohne Abo.
- Wiederwert: Die Lücke ist die Privatperson, die ausmistet. Entscheidend sind: Preis mit Herkunft (verkauft, angeboten
  oder nur geschätzt), ein Teil für drei Plattformen, ehrlicher Zustand je Plattform, nie „online“ vortäuschen, kein Konto.
- Wiederwert: kein Echtheits-Urteil, keine Marktplatz-Passwörter, kein verdecktes Auslesen fremder Plattformen.

## GainPlate

### Konkurrenz-Spalten

| Punkt | Entscheidung |
|---|---|
| Astra-Scan nennt BulkMate als engsten direkten Gegner (Modus für wenig Appetit, Ideen für die Restmenge, wöchentliche Anpassung). Hatten wir nicht. | Übernommen, wenn die Store-Seite es bestätigt: BulkMate ersetzt MyFitnessPal als Spalte. MyFitnessPal wird Nebenverweis. |
| Astra-Urteil: SnapCalorie statt MyFitnessPal | Nebenverweis (Vorbild für Genauigkeit), keine eigene Spalte: der direkte Gegner BulkMate ist wichtiger. |
| Astra-Scan: Fddb, Foodvisor, ProTrack AI als Vorbilder | Nebenverweise im Einleitungstext und als „Vorbild:“ in den Zeilen (Fddb: deutsche Lebensmittel und guter Gratis-Teil; Foodvisor: Foto-Genauigkeit im BR-Test; ProTrack AI: Auswertung ohne Netz; Klyo: Vorschläge nach Aufwand). Yazio und Cal AI bleiben, weil sie in Deutschland und weltweit die Größten sind und Niels „nur Top-Apps“ verlangt. |
| „Einzige ernsthafte Zunehm-App ist BULKR“ | Gestrichen. Der Text nennt jetzt BULKR und BulkMate (und Klyo am Rand). „Hat sonst niemand“ bei der Auffüll-Hilfe wird zu „in dieser Verbindung bei keinem belegt“. |

### Neue oder geschärfte Anforderungen (übernommen)

| Nr. | Anforderung | Herkunft | Stand bei uns |
|---|---|---|---|
| G-A1 | Gegessen statt serviert: nach dem Foto „alles / etwa die Hälfte / Rest fotografieren“; nur das Gegessene zählt | Scan (Zusatznutzen 1, Rang 2) | prüfen, vermutlich neu (rot); Portions-Regler deckt einen Teil |
| G-A2 | „Heute geht nur wenig“: höchstens zwei Vorschläge nach klein, kalt, weich, trinkbar, ohne Kochen, aus eigenen gut vertragenen Speisen; „heute nichts vorschlagen“ gleichwertig | Scan + Urteil | teilweise (Auffüll-Ideen gibt es, persönliche Verträglichkeit nicht) |
| G-A3 | Fehlender Tag ist nie null: App fragt „War der Tag vollständig?“, zu wenige brauchbare Tage = Ziel bleibt | beide | prüfen |
| G-A4 | Ziel sperren (mit Arzt oder Beratung vereinbart), Abgleich überschreibt es nie | Scan | prüfen, vermutlich neu |
| G-A5 | Zwei Einstiege: „Muskelaufbau“ und „wenig Appetit / Gewicht zurückgewinnen“; bei Warnzeichen keine automatische Steigerung | Scan (Rang 1) | prüfen (Appetit-Frage gibt es im Fragebogen) |
| G-A6 | Nach dem Zunehmen auf „Halten“ wechseln, Ziel pausieren | beide | prüfen, vermutlich neu |
| G-A7 | Herkunft je Wert sichtbar: Etikett, Liste, eigener Wert oder Foto-Schätzung | beide | prüfen |
| G-A8 | Eigenes Produkt anlegen, wenn der Strichcode unbekannt ist (Etikett fotografieren, privat speichern) | beide | prüfen (Etikett-Foto ist gebaut) |
| G-A9 | Gekochtes Gericht nach Gewicht aufteilen (Topf wiegen, Portion wiegen) | Urteil | neu |
| G-A10 | Datum und Uhrzeit eines Eintrags ändern, nach Mitternacht „zu gestern?“ anbieten; mehrere Einträge kopieren oder verschieben, rückgängig | beide | prüfen |
| G-A11 | Einseitiger Bericht fürs Arztgespräch (Gewichtstrend, „wenig gegessen“ getrennt von „nicht notiert“), nur nach Auswahl | beide | neu |
| G-A12 | Sicherung als verschlüsselte Datei für den Gerätewechsel, ohne Konto | beide | neu |
| G-A13 | Zahlenarmer Modus: „Mahlzeit notiert“ statt Zahlen, wählbar | Scan | prüfen, vermutlich neu |
| G-A14 | Genauigkeit belegen: Prüfsatz aus gewogenen Mahlzeiten, Fehler für Kalorien und Eiweiß getrennt, Spanne daran geeicht | beide | teilweise (Messung mit Testmodell; kein gewogener Satz) |
| G-A15 | Tempo messen statt behaupten: Sekunden bis zum Ergebnis am ältesten unterstützten iPhone | beide | offen (Gerätetest) |
| G-A16 | VoiceOver und große Schrift im Kernablauf geprüft | Scan | prüfen |
| G-A17 | Nach Testende ohne Abo: lesen, exportieren, löschen bleibt | Scan (Rang 9) | prüfen |
| G-A18 | Schutz greift überall: bei Essstörungs-Hinweis pausieren auch Erinnerungen, Auffüll-Vorschläge und Zielsteigerung | Urteil | prüfen |
| G-A19 | Ausschlüsse (ohne Fleisch, Milch, Nüsse) gelten überall, auch bei Auffüll-Ideen und Zugaben | Urteil | bisher rot nur für den Wochenplan; Zeile erweitern |
| G-A20 | Erinnerungen frei wählbar, leise, pausierbar, nie mehrere Mahnungen | beide | teilweise (feste Zeiten) |
| G-A21 | Persönliche Appetit-Zeiten: nach „ging leicht / ging schwer“ schlägt die App eine eigene Erinnerungszeit vor | Scan (Zusatznutzen 4) | neu, später |

### Soll-Formulierungen geändert

- „So verlässlich wie ChatGPT“ gestrichen. Neu: an gewogenen Mahlzeiten gemessen, Spanne geeicht (G-A14).
- „Alles lokal“ war ungenau. Neu: „Gespeichert wird nur auf dem iPhone. Das Foto geht zur Auswertung an die KI und
  wird dort nicht gespeichert; das steht vor dem ersten Foto.“ Stand der Zeile bleibt, die Aussage wird ehrlich.
- „Etwa 10 % unter BULKR“ stimmt nur für den Monat. Gestrichen; Preis bleibt laut docs/PREISE.md.
- Vier Zeilen vom Zweig rszyxa standen auf „umgesetzt“, obwohl der CI-Lauf aussteht: zurück auf „gebaut, Prüfung offen“,
  sofern der Lauf nicht inzwischen grün ist.
- Doppelte Zeile „Essen nach der Uhr“ entfällt (steht schon bei „Erinnerung zur Essenszeit“).
- Bedarfskurve nach MacroFactor: Soll ergänzt um „bei dünner Datenlage: geschätzter Bedarf und keine Änderung“.

### Gestrichen oder zurückgestuft (Astra hat recht)

- Apple Watch: von „neu aufgenommen“ auf „bewusst nicht zum Start“.
- Tiefensensor: keine Pflicht mehr. „Später prüfen“ (bleibt als Wunsch, Rang ganz unten); die engere Spanne soll zuerst
  über Rückfragen („Milch oder Wasser?“) und „gegessen statt serviert“ kommen.
- Serie und Abzeichen: bleibt gebaut, aber Soll heißt jetzt „abschaltbar, nie Verlust zeigen“.
- Körpermaße und Fortschrittsfotos: bleiben gebaut, aber freiwillig und nicht im Einstieg.
- Makro-Balken auf dem Start: Soll heißt „Kalorien und Eiweiß zuerst, Fett und Kohlenhydrate in den Details“.
- Teilen-Knopf: nicht auffällig, nur nach bewusster Auswahl.

### Nicht übernommen (mit Grund)

| Astra-Vorschlag | Warum nicht |
|---|---|
| Foto-Auswertung komplett auf dem iPhone, ohne Netz (wie ProTrack AI) | Niels' Maßstab: Die Kernleistung muss verlässlich sein. Ein Modell auf dem Gerät ist heute deutlich ungenauer, braucht neueste iPhones und einen großen Download. Wir bleiben bei „gespeichert wird nur lokal, das Foto wird nur zur Auswertung übertragen“. Als späterer Prüfpunkt notiert. |
| Deutsche Lebensmittel-Liste (Bundeslebensmittelschlüssel) fest in die App | Gute Idee, als „geplant“ aufgenommen statt sofort: braucht Lizenz- und Größenprüfung. Suche bleibt bis dahin über die offene Liste. |
| Preis 6,99 € / 39,99 € | Preis ist Niels' Entscheidung (docs/PREISE.md: 5,99 € / 30,99 €). Bleibt; geht mit der Modellwahl vor dem Einreichen erneut an ihn. |
| Kein Wochenplan, keine Rezepte-Menge | Wochenplan ist gebaut und beim direkten Gegner BULKR eine Stärke; bleibt, aber schmal. |
| Health nur lesen | So gebaut, kein Unterschied. |

### Reihenfolge für den GainPlate-Strang (Wirkung zuerst)

1. G-A1 gegessen statt serviert · 2. G-A2 „heute geht nur wenig“ mit eigenen Speisen · 3. G-A3 fehlender Tag ist nie
null, G-A4 Ziel sperren · 4. G-A18 und G-A19 Schutz und Ausschlüsse überall · 5. G-A14 Prüfsatz gewogener Mahlzeiten ·
6. G-A10 Einträge verschieben, G-A7 Herkunft je Wert · 7. G-A20 Erinnerung frei wählbar mit fehlender Menge ·
8. G-A11 Bericht, G-A12 Sicherung · 9. G-A5, G-A6, G-A13 · 10. Rest.

## Wiederwert

### Konkurrenz-Spalten

| Punkt | Entscheidung |
|---|---|
| Astra-Scan: Postfast ist der nächste direkte Gegner (Foto, Preis, alle drei deutschen Plattformen, Verkaufsliste, Gratis-Kontingent). Hatten wir nicht. | Übernommen, wenn die Store-Seite es bestätigt: Postfast wird Spalte. |
| Astra-Scan: VintSnap als beste Vorlage für den Kleiderschrank | Übernommen als Spalte (stand bei uns schon in sechs Zeilen als „Vorbild“). |
| Astra-Urteil: ThriftAI und Flippr nur Nebenverweise | Flippr wird Nebenverweis (Stärke „viele Teile aus einem Foto“ ist ohnehin zurückgestellt). ThriftAI bleibt als größte App der Nische (Niels: Top-Apps), Bidstitch wird Nebenverweis (kein Inserat, USA). Neue Spalten: Postfast, Vendly, VintSnap, Underpriced, ThriftAI. |
| Astra-Urteil: Kleinanzeigen und Rescalu als Vergleich | Nebenverweise im Text: Kleinanzeigen und Vinted sind die Plattformen selbst (wir übergeben an sie); Rescalu und RESAVO als weitere Ausmister-Apps genannt, ebenso ResellEngine (eBay direkt), Vendoo (Bestand), Selltag (ohne Konto). |
| „Niemand bedient gut die Person, die ausmistet“ | Gestrichen. Neu: „Mehrere Apps versuchen es (Postfast, VintSnap, Rescalu); keine beantwortet belegt die Frage, ob sich das Einstellen überhaupt lohnt.“ |

### Neue oder geschärfte Anforderungen (übernommen)

| Nr. | Anforderung | Herkunft | Stand bei uns |
|---|---|---|---|
| W-A1 | Herkunft an jeder Preiszahl: „verkauft“, „angeboten“ oder „nur geschätzt“, sichtbar getrennt; ohne Belege keine Zahl, sondern „nicht belastbar“ | beide (Rang 1) | teilweise („weil“-Zeile und Link gibt es) |
| W-A2 | Dein Einstellpreis und deine Untergrenze statt drei Preise und Tage; Untergrenze aus deinem Preis | Urteil | teilweise (Satz geschrieben, nicht angezeigt) |
| W-A3 | Zustand je Plattform (Entwurf, übergeben, online, reserviert, verkauft) mit Zeitpunkt; Rückkehr aus der fremden App gilt nie als „online“ | beide (Rang 4) | prüfen |
| W-A4 | Nach dem Verkauf: „Noch auf Kleinanzeigen und eBay online, bitte beenden“; Storno und Rückgabe korrigieren die Summe | Scan | prüfen, vermutlich neu |
| W-A5 | Pflichtfelder je Plattform und Art vor der Übergabe zeigen; Titel-Länge je Plattform zählen | beide | teilweise |
| W-A6 | Geführtes Einfügen Feld für Feld: nach dem Wechsel zur Plattform beim nächsten Feld weitermachen | beide (Postfast, VintSnap) | prüfen |
| W-A7 | „Lohnt meine Zeit?“ mit eigener Grenze („mindestens 8 € je Einzelverkauf“): einzeln, als Paket oder abgeben; Pakete wirklich bilden (Größe, Saison) und als ein Inserat schreiben | beide (Zusatznutzen 1, Rang 5) | teilweise (Urteil je Teil; Paket nicht gebaut, Grenze nicht einstellbar) |
| W-A8 | Bestätigter Mangel gilt für alle Plattform-Fassungen und geht beim Neuschreiben nie verloren; Mangel-Foto gehört dazu | Scan (Zusatznutzen 3, Rang 6) | prüfen |
| W-A9 | Originalfoto und bearbeitetes Verkaufsfoto getrennt behalten; für Vinted nur echte Fotos | beide | prüfen |
| W-A10 | Eigenes Preisgedächtnis: vorgeschlagen, eingestellt, erhalten, Tage; beim nächsten ähnlichen Teil „deine eigenen Verkäufe“ | Scan (Zusatznutzen 4) | teilweise („geschätzt → erzielt“ je Teil) |
| W-A11 | Erwartet, vereinbart, erhalten getrennt; echte Auszahlung nach Gebühren und Porto | beide (Rang 7) | teilweise |
| W-A12 | Ausmist-Runde, die weitergeht: Entwürfe sichern sich nach jedem Foto, Runde fortsetzen, Abschluss mit Verkaufen / Paket / Spenden | beide | teilweise |
| W-A13 | Ziel in Stück oder Platz („20 Teile raus“), nicht nur in Euro | beide | neu |
| W-A14 | Sicherung mit Fotos als Datei, wieder einlesbar; „nur lokal“ und „geht nicht verloren“ getrennt versprechen | beide | neu |
| W-A15 | Blind-Preistest vor dem Einreichen: mindestens 100 echt verkaufte Teile, Zielwert festgelegt | Urteil | offen (bisher 20 Teile, 6 Treffer) |
| W-A16 | Tempo messen: Zeit vom ersten Foto bis zur fertigen Übergabe | beide | offen (Gerätetest) |
| W-A17 | VoiceOver und große Schrift im ganzen Ablauf | beide | prüfen |
| W-A18 | Ehrliche Knopf-Texte: „Zu Vinted wechseln und einfügen“ statt „Bei Vinted einstellen“, solange der Nutzer selbst veröffentlicht | Urteil | prüfen |
| W-A19 | Ohne KI weiterarbeiten: fällt der Dienst aus, bleibt ein Formular von Hand | Scan | prüfen |
| W-A20 | Kaufcheck aus Käufersicht: Gesamtpreis mit Versand, fehlende Angabe als fertige Frage; Bildschirmfoto über „Teilen“ | Scan (Rang 8) | teilweise |
| W-A21 | Nach Testende ohne Abo: Bestand lesen, Verkauf abschließen, exportieren, löschen | Scan (Rang 10) | prüfen |
| W-A22 | Sicherheitsfälle (Kindersitz, Helm, Elektro, Fälschung) als Freigabe-Regel mit Prüflauf | Urteil | teilweise |
| W-A23 | Kaufcheck gegen eigenes Lieblingsstück (Maße einer gut sitzenden Jeans hinterlegen) | Scan (Zusatznutzen 2) | neu, später |

### Gestrichen oder zurückgestuft (Astra hat recht)

- Maße mit der Kamera nehmen: „bewusst nicht“ (fehleranfällig). Stattdessen zwei Maße von Hand, mit Anleitung.
- Viele Teile aus einem einzigen Foto: nicht zum Start (bleibt als „später“ in der Bemerkung, Stand „bewusst nicht zum Start“).
- Alter, Seltenheit, Besonderheit und Neupreis-Zeile automatisch: nur, wenn der Nutzer es bestätigt oder ein Beleg da
  ist; sonst nicht. Beide Zeilen auf „bewusst nicht ohne Beleg“.
- Strichcode für Medien, willhaben, Vestiaire, englische Fassung: zurückgestellt bis nach dem Start (Kleidung zuerst).
- Wert-Kurve über die Zeit: gestrichen (Händler-Denke). Stattdessen W-A13.
- Emoji-Schalter und Nachricht an Merker: zurückgestellt; sachlich bleibt Standard.
- Tägliche Abend-Erinnerung als Voreinstellung: aus. Erinnerungen nur nach eigener Wahl.
- Drei Preise nach Geduld: ersetzt durch W-A2 (Schnellpreis bleibt als zweite Zahl möglich).
- „Angebot prüfen“ als eigener Punkt der Menüleiste: bleibt vorerst (Kaufradar ist in Wiederwert aufgegangen, Niels'
  Entscheidung), wird aber als offene Frage geführt: nach dem iPhone-Test entscheiden, ob es ins Profil wandert.

### Nicht übernommen (mit Grund)

| Astra-Vorschlag | Warum nicht |
|---|---|
| Fotos gar nicht an eine KI schicken, alles auf dem Gerät erkennen | Wie bei GainPlate: Verlässlichkeit der Erkennung geht vor. Gespeichert wird nur lokal; die Übertragung zur Auswertung steht im Datenblatt und vor dem ersten Foto. |
| Lizenzierte deutsche Preisdaten als Datenpakete kaufen | Kostet Geld und braucht Verträge. Niels hat am 29.11. entschieden: grobe Orientierung plus Link zu echten Verkäufen, kein eBay-Datenzugang. Als spätere Geld-Frage notiert. |
| eBay direkt veröffentlichen über die offizielle Anbindung | Bleibt „später möglich“. Braucht ein eBay-Entwicklerkonto in Niels' Namen und eine Anmeldung in der App; nicht vor dem Start. |
| Preis 4,99 € / 29,99 € | Fast gleich mit unserem (4,99 € / 30,99 €). Bleibt laut docs/PREISE.md. |
| Einmal-Pass zum Start | Bleibt offene Frage an Niels (Geld). Astra und unser Bedarfsblatt empfehlen ihn beide; Postfast und VintSnap bieten Gratis-Kontingent oder Einzelkauf. Das stärkt die Empfehlung. |

### Reihenfolge für den Wiederwert-Strang (Wirkung zuerst)

1. W-A1 Herkunft an jeder Preiszahl · 2. W-A3 und W-A4 Zustand je Plattform, nie „online“ vortäuschen · 3. W-A7 „Lohnt
meine Zeit?“ mit Paket · 4. W-A8 Mangel bleibt überall, W-A9 Originalfoto · 5. W-A5 und W-A6 Pflichtfelder und geführtes
Einfügen · 6. W-A2 Einstellpreis und Untergrenze, W-A11 echte Auszahlung · 7. W-A12 Runde fortsetzen · 8. W-A15
Blind-Preistest · 9. W-A14 Sicherung, W-A13 Ziel in Stück · 10. Rest.

## Offene Fragen an Niels (nur Geld, nicht eilig)

1. Wiederwert: Einmal-Pass für eine Ausmist-Runde zusätzlich zum Abo? (Beide Prüfer empfehlen ihn.)
2. Später: bezahlte deutsche Preisdaten für Wiederwert, falls die grobe Orientierung im Test nicht reicht.
