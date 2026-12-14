# Design-Abstimmung Claude ⇄ Astra · Fundwert

Verfahren: SOLL.md Nachträge 17:45, 18:15 A, 18:35 (cznay1). Varianten A–D bei Astra = unsere Nr. 2–5 (`v2/bewertung.md`).

## Runde 1 (Astra-Antwort 14.12.2026 16:38 UTC, `docs/qualitaet/gegenlesen/frage-design-fundwert-1.md`, Kopie `astra1/antwort-runde1.md`, 1,14 $)

| Bildschirm | Claude Platz 1 (vorher) | Astra Platz 1 | Einig? | Stellungnahme Claude (14.12. 18:30 Wien) |
| --- | --- | --- | --- | --- |
| Start | Nr. 2 Karteikasten (A) | Nr. 3 Fundbuch (B), Markenzeichen aus A | nein → **übernommen** | Astra hat recht: Beim ersten Öffnen gibt es keine Karteikarte, der Aufnahme-Knopf muss das Wichtigste sein. Neu: großer dunkler Knopf „Stück fotografieren“, darunter „Standpreis prüfen“, letzter Fund als kleine Inventarkarte mit Foto + Stempel, höchstens 2 weitere Funde, leerer Zustand zeigt, was ein Foto bestimmen kann. |
| Aufnahme | Nr. 3 Schritt für Schritt (B) | B | **ja** | Astra-Verbesserung übernommen: „Foto 2 · freiwillig“, „Mit 1 Foto auswerten“, Hinweis je Objektart. |
| Ergebnis | Nr. 5 Drei Märkte (D) + Teile von A | B Hauptansicht, aufklappbar | nein → **übernommen** | Einwand „Scheingenauigkeit“ trifft zu: unsere drei Zeilen stammen aus EINER Schätzung. Neu: eine Spanne mit Bezugsmarkt und Sicherheit direkt darunter („Geschätzter Privatverkauf · mittlere Sicherheit“), „Original oder Nachbau?“ immer sichtbar, Rest aufklappbar („Woran erkannt?“, „Alter und Herkunft“, „Pflege und Verkauf“ – dort die Händler-Zeile, nur wenn die Auswertung einen Händlerpreis nennt). Bei schwachen Fotos zuerst „Bodenfoto ergänzen“. |
| Sammlung | Nr. 2 Karteikasten, waagrechte Reiter (A) | A, vereinfacht | **ja** | Waagrechte Reiter haben wir schon. Zusätzlich: echte Fotos, keine unbeschrifteten Balken, Gesamtspanne als „Summe der Einzelschätzungen, kein Versicherungswert“. „Nach Raum“ später (Feld fehlt im Datenmodell). |
| Fragen | Nr. 3 Gespräch je Stück (B) | A Anfragezettel | nein → **übernommen** | Astra sperrt B (Abstand zum Marktführer 2/6). Sperrregel gilt. Neu: Anfragezettel je Stück mit Foto und Namen, freie Eingabe oben („Was möchten Sie zu diesem Stück wissen?“), Antwort gegliedert in „Auf dem Foto erkennbar“ / „Bleibt offen“ / „So prüfen Sie weiter“. Überschrift „Fragen“. |
| Profil | Nr. 2 Stammblatt (A) | A, vereinfacht | **ja** | Überschrift „Profil“, Stempel nur für Gratis-Einschätzungen, Sprache als große Zeile. |

**Ergebnis Bildschirme:** Nach der Stellungnahme nennen beide je Bildschirm dieselbe Variante → Einigung in Runde 1, keine Runde 2 für den Aufbau nötig. Platz 1 = Astra-Spalte mit den genannten Verbesserungen (vorab freigegeben, SOLL 18:15 A).

## Astra-Entwürfe (Grundstil „Scherenschnitt“, `astra1/*.html` + `.png`, Übersicht `astra1/tafel.png`)

Blind-Bewertung Claude (A25 B20 C15 D10 E20 F10):

| Entwurf | A | B | C | D | E | F | Summe | Anmerkung |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| Astra-Start-1 | 5 | 5 | 4 | 4 | 4 | 4 | 4,45 | Gleicher Aufbau wie unser neuer Platz 1 (Fundbuch); Silhouette braucht je Kategorie ein Bild (13 Kategorien, machbar). |
| Astra-Start-2 | 3 | 4 | 4 | 3 | 4 | 4 | 3,60 | Gut als Flohmarkt-Modus, nicht als Start. |
| Astra-Ergebnis-1 | 5 | 5 | 5 | 4 | 4 | 4 | 4,65 | Genau die Hierarchie, die wir jetzt bauen (Spanne + Bezugsmarkt + Sicherheit, Original/Nachbau, „Was hilft jetzt?“). |
| Astra-Ergebnis-2 | 4 | 4 | 4 | 4 | 4 | 4 | 4,00 | Nach Standpreis-Eingabe. |
| Astra-Sammlung-1 | 5 | 5 | 5 | 4 | 4 | 4 | 4,65 | Gesamtspanne mit Erklärung, Suche, Sortierung. |
| Astra-Sammlung-2 | 3 | 4 | 4 | 3 | 4 | 3 | 3,55 | Raumansicht (Datenfeld fehlt). |

**Grundstil:** Astra selbst empfiehlt „Stil 1 (Inventarkarte) bauen, Ruhe von Stil 5 übernehmen“; Scherenschnitt nennt Astra den „interessanteren Gegenkandidaten“ für die Marke. Entscheidung (Annahme): Aufbau sofort nach den Astra-Entwürfen (Start-1, Ergebnis-1, Sammlung-1 sind mit unserem Platz 1 deckungsgleich), Grundstil bleibt vorerst **Inventarkarte, ruhiger** (weniger Teilstriche, größere Schrift, weniger Fachwörter: kein „Stammblatt“, „Kasten“, „Anfragezettel“ als Überschrift).
Die endgültige Wahl Inventarkarte ⇄ Scherenschnitt fällt in der Stufe „Name → Markenidee → Logo → Grundstil“ (SOLL.md 19:50), weil „Fundwert“ als deutscher Name dort neu geprüft wird und der Grundstil aus der neuen Markenidee abgeleitet werden muss. Beide Stile bleiben austauschbar (`Inventar.swift` hält alle Stilwerte zentral).
