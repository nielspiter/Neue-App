# Zeilenweise (ManuLinea) · claude/uebersetzer-leitbild · f1213f46
**Urteil:** Der Ablauf Foto → Zeilen → Mappe ist echt gebaut, aber die Kernleistung (alte Schrift lesen) wurde nie an einer echten Seite geprüft; die KI ist zudem derzeit „pausiert“.

| Funktion | Soll-Quelle | Stufe | Beleg |
|---|---|---|---|
| Kurrent/Sütterlin/Latein lesen | SOLL 1, 4 | halb | Rezept proxy/src/recipes/zeilenweise.ts vollständig; Freigabetest (≥ 70 %) nie gelaufen (VORSTELLUNG „Erkennungs-Probe … offen“); alles Gezeigte ist die mitgelieferte Beispielseite `DemoReading.json` |
| Drei Ebenen je Zeile, umschaltbar | P4 | geht | ReadingView.swift lineRow/layerToggles |
| Bildstreifen über der Zeile | V1 | halb | Ausschnitt echt (Models.swift LineGeometry), Lage aber nur von der KI geschätzt, ungeprüft und nicht verschiebbar |
| Unsichere Wörter, Lesart wählen | P5 | halb | Wahl ändert nur „heute“: ReadingView.swift lineRow/plainText lassen Abschrift und Übersetzung stehen; Ersetzen per Textsuche (Models.swift Readings.apply) trifft auch Wortteile und bleibt wirkungslos, wenn das Wort nur in der Abschrift so steht |
| Namen und Daten herausziehen | V3 | halb | FolderView, Genealogy.events; gewählte Lesart ändert Namen/Daten nicht |
| Lesbarkeits-Lineal | V2 | geht | Parts.swift LegibilityRuler |
| Wörterbuch offline | V4 | geht | 40 Begriffe (glossary.json), 8 Sprachen – klein |
| Mappe nach Person | SOLL 3.5 | geht | SavedDocument, Folder |
| „Weiterlesen ab Zeile X“ | Start | Schein | ReadingView: Zeilen in normalem `VStack`, `onAppear` läuft für alle Zeilen sofort → `lastLine` springt beim Öffnen auf die letzte Zeile der Seite 1 |
| Vorlesen, Kopieren, PDF, Teilen | P6 | geht | ReadingView Speaker, PDFExport |
| Bis 4 Seiten | P7 | geht | Recipe.swift extraShots |
| Sprachpaar mit Tausch | P3 | fehlt | Zielsprache nur unter „Ich“; gespeicherte Seite nicht neu übersetzbar |
| Sicher markierte, aber falsche Zeile berichtigen | Alltag | fehlt | nur unsichere Wörter sind änderbar |
| 300 Seiten/Monat im Abo | Bezahlseite | unsicher (nicht gezählt) | in den durchsuchten Teilen von Kern und Proxy keine Zählung gefunden |

Zählung: geht 6 · halb 4 · Schein 1 · fehlt 2
Tests: 12, prüfen Zerlegen, Ausschnitt, Wörterbuch, Texte. Keiner prüft echte Handschrift; `testChosenReadingReplacesWord` nur am Beispiel; „Weiterlesen“ nur die Fensterberechnung, nicht das Setzen der Zeile.

## Aufgaben
- **Zeilenweise-P1** Freigabetest nachholen: 10 gemeinfreie Seiten mit bekannter Abschrift (Kurrent, Sütterlin, Latein), Wortgenauigkeit, stille Fehler und Zeilenlage messen. Abnahme: Tabelle; unter 70 % Kurrent gilt laut SOLL §2 „zurückstellen“. Inhaber: ja (OpenAI-Guthaben)
- **Zeilenweise-P2** Gewählte Lesart durchziehen: im Rezept Wortstelle für Abschrift und „heute“ getrennt liefern, nur ganze Wörter ersetzen, Übersetzung als „mit alter Lesart“ kennzeichnen oder neu holen, Namen/Daten mitändern. Abnahme: Test mit Wort, das auch als Wortteil vorkommt, und mit Name im Ereignis. Inhaber: nein
- **Zeilenweise-P3** Lesestand richtig: `LazyVStack` oder gemessene Rollposition, auch für Seite 2–4. Abnahme: öffnen, sofort schließen → Zeile unverändert; bis Zeile 5 rollen → „ab Zeile 5“ (±1). Inhaber: nein
- **Zeilenweise-P4** Jede Zeile von Hand berichtigen können (lange drücken → ändern). Abnahme: Änderung steht in Mappe, PDF und Kopie. Inhaber: nein
- **Zeilenweise-P5** Bildstreifen je Zeile nach oben/unten verschiebbar. Abnahme: Verschiebung bleibt gespeichert. Inhaber: nein
- **Zeilenweise-P6** Zielsprache am Ergebnis wählbar, erneut übersetzen. Abnahme: Seite DE→EN auf FR umstellen. Inhaber: nein
- **Zeilenweise-P7** App-Eintrag bei Apple (TestFlight-Upload 18.12. gescheitert). Inhaber: ja
