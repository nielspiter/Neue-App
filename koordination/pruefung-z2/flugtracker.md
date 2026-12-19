# Prüfung Zugang 2 · flugtracker (Avinota)

## 19.12.2026 · TestFlight Build 261 (Commit 13ff6bf5) · Zugang 2
Grundlage: docs/screenshots/Startbahn-*.jpg (13 Bilder), Texte aller 8 Sprachen, STORE.md. Blindprüfung Aussehen durch Unter-Agenten ohne Vorwissen: **66/100**.

**Vor dem Einreichen (Pflicht)**
1. STORE.md Z. 17, Werbetext DE: „Ihre Flüge mit Zeiten, Gate und Umstieg … sofort“ verspricht Live-Daten, die es noch nicht gibt (verstößt gegen die eigene Regel Z. 6). → Bis zum Datenanbieter auf Rechte-Prüfer/Logbuch umstellen; EN–PL ebenso prüfen.
2. `add.privacy` sagt „Zur Suche gehen Flugnummer und Tag an den Flugdaten-Dienst“, in Fassung 1 verlässt aber nichts das iPhone (VORSTELLUNG.md). → Erst mit echtem Anbieter so lassen; Apple-Datenblatt muss dazu passen.
3. Entwickler-/Platzhaltertexte in der Kundenfassung: „Noch ohne Live-Daten: Treffer sind Beispielflüge.“ (Suche), „Beispielflüge neu laden“ (Ich). → Nur im Testmodus zeigen.
4. Benennung uneinheitlich: „Premium“ (Ich) / „Avinota Plus“ (Bezahlseite) / „Plus“ (Logbuch) → überall „Plus“.

**Abgeschnitten / Darstellung**
5. Flüge (hell + dunkel) und Ich: letzte Zeile bzw. grüne Freischalt-Fläche unter der Menüleiste verdeckt → unteren Innenabstand.
6. Größte Schrift: Menüleiste „Suc…/Rec…/Log…“, „Morgen · Wi…“, „Umstieg Fra…“; Rechte: „Jetzt fordern“ nicht sichtbar (Text füllt den Bildschirm) → Knopf über den Erklärtext oder Text einklappen; Menüleisten-Beschriftung begrenzen.
7. Detail: „Gepäckband –“, „Terminal bei Ankunft –“ → ausblenden, solange leer; „A320“ in Überschrift „Ihr Flugzeug kommt aus“ doppelt.

**Stimmigkeit**
8. Beispieldaten: LH 400 (19.12., kommend, „Planmäßig“ auf Flüge) steht in Rechte mit „+15 min“ → kommende Flüge ohne Verspätung (FlightData.swift Z. 46).
9. Suche: Reiter „Suche“, Titel „Flug eintragen“ → gleich benennen. „Oder“ + Textlink „Von Hand eintragen“ wirkt unfertig → Umriss-Pille.
10. Rechte: Spalte „Stand“ (grau „kein Anspruch“ / schwarz „● nicht gefordert“) unklar → Status-Pillen. Reiter-Symbol „Rechte“ (Waage) unklar → Paragraf oder €.
11. Logbuch: Abschnitt „Orte“ enthält Airlines → „Überblick“; „Als Tabelle teilen (CSV) · Plus“ → „Als Tabelle teilen“ + Schloss; Erd-Balken-Markierung sieht wie Fehler aus.
12. Start-Variante B (2c) schwächer als A (kein Markenzeichen, 40 % leer) → A behalten.

**Kern (an Steuerung, nicht im App-Zweig lösbar)**: Bezahlseite duzt („Wenn du Mitteilungen erlaubst …“, PhotoCore paywall.trialNote.ask), Avinota siezt – schon in BEGRUENDUNG.md vermerkt. Bezahlseite und Fragebogen in Systemschrift mit eckigen Knöpfen und Verlaufs-Symbol (Blindnoten 6/4 und 5/3).

**In Ordnung**: 211 Schlüssel × 8 Sprachen vollständig, Platzhalter stimmig, check_strings ohne Fehler für Startbahn; EU-261-Store-Text überall mit „voraussichtlich“ und „keine Rechtsberatung“; Logbuch-Rechnung stimmt; Dunkelmodus gut (8/8).
