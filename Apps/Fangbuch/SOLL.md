# Soll-Konzept: Fangbuch

Stand: 2026-11-28 · Messlatte-Fassung: 1.1 · Punktzahl: 73 von 100 (genau 72,7, nur am Code gemessen)

Quelle der Marktdaten: `docs/branche/06-alltag-natur-schrift.md`, Abschnitt „Fangbuch“.

**Wichtig:** Noch keine Bildschirmfotos und kein Rundgang im Simulator (Stufe 1), keine Testfotos gegen die KI
(Stufe 2). Alles ist am Code geprüft; was nur am Bild prüfbar ist, zählt 0.

## 1. Für wen und wofür (ein Satz)

Für Angler in Deutschland, Österreich und der Schweiz, die am Wasser in einem Schritt wissen wollen: Was für ein
Fisch ist das, wie lang ist er, darf ich ihn in meinem Bundesland mitnehmen, und die ihr Fangbuch privat führen.

## 2. Die drei stärksten Konkurrenten

| App | Größte Stärke | Größte Schwäche |
| --- | --- | --- |
| Fishbuddy (4,5 bei 793 Bewertungen, DE) | Arterkennung, Messen per Kamera, privates Fangbuch, örtliche Mindestmaße | Schwerpunkt Skandinavien, sammelt laut Store Geräte-IDs und Tracking-Daten, 9,99 €/Monat |
| Fishbrain (4,7 bei etwa 78.000, US) | Größte Gemeinschaft, Karten, Wetter | Anderes Ziel (soziales Netz), Abstürze, Robo-Kundendienst, Ärger über Jahresabbuchung |
| Angel App - Fishing Plus (4,6 bei 755, DE) | Schonzeiten aller 16 Bundesländer mit Erinnerung | Keine Kamera, kein Fangbuch, laut Beschreibung keine Schonmaße, Werbung |

## 3. Pflicht (ohne das wirkt die App unfertig)

| Nr. | Punkt | Woran ein Test es erkennt | Stand |
| --- | --- | --- | --- |
| P1 | Schonmaß und Schonzeit je Bundesland mit Stand-Datum und Hinweis auf strengere Vereinsregeln | Fangkarte zeigt Schonmaß, Schonzeit, Region, Stand und „bitte selbst prüfen“ | teilweise. Werte kommen von der KI (Region und Datum gehen mit), Stand = Datum der Einschätzung, ausdrücklich „keine amtliche Tabelle“. Geprüfte Tabelle fehlt |
| P2 | Fangeintrag in wenigen Tipps, auch ohne Netz | „Ohne Foto eintragen“ auf „Am Wasser“ und im Fangbuch | erfüllt (laut Code). `ManualEntryView.swift` |
| P3 | Jahresstatistik (Arten, Größen, Angeltage) | Fangbuch-Kopf und Rekorde | erfüllt (laut Code). `LogView.swift`, `RecordsView.swift` |
| P4 | Art mit Verwechslungshinweis und Berichtigung | „Verwechslungsgefahr: doch eher …“ als Knöpfe, Art von Hand änderbar | erfüllt (laut Code). Nach Berichtigung gelten die KI-Regeln nicht mehr, die App sagt das |
| P5 | Erstes Ergebnis gratis vor jeder Bezahlseite | Fragen → Plan → App, 3 Gratis-Fänge | erfüllt (laut Code). `entry: .planThenMain` |

## 4. Vorsprung (sichtbar besser als die Konkurrenz)

| Nr. | Punkt | Woran ein Test es erkennt | Stand |
| --- | --- | --- | --- |
| V1 | Sofort-Ampel am Wasser: maßig, knapp (nachmessen), untermaßig, Schonzeit, geschützt | Messbrett mit roter Schonmaß-Linie und farbigem Band; Einordnung rechnet das Gerät | erfüllt (laut Code). `Verdict.evaluate`, Tests |
| V2 | Fangbuch privat: kein Konto, kein Standort, keine Gemeinschaft | Keine Ortsfreigabe, Gewässer nur als Name | erfüllt |
| V3 | Fangliste für Verein oder Fangkarte | „Fangliste teilen“: je Gewässer und Art Anzahl, entnommen, Längen | erfüllt (Text, noch kein PDF) |
| V4 | Ehrliche Längenschätzung als Bereich mit Bezugsgegenstand, „selbst nachgemessen“ | Spanne auf dem Messbrett, Grundlage der Schätzung, Zusatzfoto mit Maßband | erfüllt (laut Code) |

## 5. Vermeiden (bekannte Fehler der Nische)

| Nr. | Fehler | Woran ein Test ihn erkennt | Stand |
| --- | --- | --- | --- |
| F1 | Soziales Netz nachbauen | Keine Gemeinschaft | erfüllt |
| F2 | Regeln ohne Stand-Datum | Stand an jeder Fangkarte | teilweise. Stand vorhanden, aber nur KI-Einschätzung |
| F3 | Jahresabbuchung, die wie ein Monatspreis aussieht | Bezahlseite | teilweise. Kein Wochenabo mehr; Darstellung liegt im Kern, kein Foto |
| F4 | Tracking und Standort-Weitergabe | Keine Ortsabfrage, kein Tracking | erfüllt |

## 6. Punktzahl

- Allgemeine Messlatte (Teil A, 40 Punkte): **24,8** (26 von 42 Einzelpunkten)
- Nische (Teil B, Gruppe B6, 20 Punkte): **12,5**
- Eigenes Soll (Abschnitte 3 bis 5, 40 Punkte): **35,4** (13 Punkte: erfüllt 10, teilweise 3)
- **Summe: 72,7.** Grundniveau erreicht, Einreichen ab 85.
- Offene Pflichtpunkte: P1 teilweise.
- **Sperrpunkte nicht voll erfüllt: A3, A4, A12, A19, A21.**

### Teil A einzeln

| Punkt | Stand | Beleg |
| --- | --- | --- |
| A1 ⛔ | erfüllt | `planThenMain`, 3 Gratis-Fänge; Rundgang steht aus |
| A2 | offen | Kein Preis vor der Bezahlseite |
| A3 ⛔ | teilweise | Kern-Bezahlseite; Abbuchungstag nicht als Datum; kein Foto |
| A4 ⛔ | teilweise | Kein Wochenabo; Kern-Darstellung ungeprüft |
| A5 | erfüllt | Nur zwei Abos |
| A6 | teilweise | Kern: Abo verwalten nur bei aktivem Abo |
| A7 | erfüllt | Längen-Spanne, Sicherheitsstufe der Art |
| A8 | teilweise | „Erkannt an“, Grundlage der Längenschätzung; Regeln ohne Begründung |
| A9 | teilweise | Fänge gespeichert; Stabilität der KI nicht gemessen |
| A10 | teilweise | „Kein Fisch erkannt“ zählt nicht; unscharfe Fotos ungeprüft |
| A11 | erfüllt | Länge, Art, Köder, Gewässer berichtigen; Einordnung rechnet neu |
| A12 ⛔ | teilweise | Ohne-Gewähr-Hinweise, Spanne; keine Fallen-Fotos geprüft (Rotauge/Rotfeder, Döbel/Aland) |
| A13 | teilweise | „KI-Einschätzung vom …, keine amtliche Tabelle“; keine belegte Quelle |
| A14 | erfüllt | Einordnung mit Handlung (zurücksetzen, nachmessen) und Umgang mit dem Fisch |
| A15 | teilweise | Fangbuch und Rekorde; keine Erinnerung |
| A16 | erfüllt | Einordnung auf dem Gerät, Statistik, Fangliste |
| A17 | erfüllt (laut Code) | Ehrlicher Satz in Begrüßung und Kamera-Tipps; Fangliste frei |
| A21 ⛔ | offen | Kern-Wunsch |
| A18 | teilweise | Sechs Seiten; alle Antworten werden genutzt, aber eher lang |
| A19 ⛔ | nicht prüfbar (0) | Keine Bildschirmfotos |
| A20 ⛔ | erfüllt | Eigene Zeile in `docs/VARIANTEN.md`, keine Bewertung von Menschen |

### Teil B (B6) einzeln

| Punkt | Stand | Beleg |
| --- | --- | --- |
| B6.1 | erfüllt | Foto, Regeln je Region, Fangliste zum Teilen |
| B6.2 | teilweise | Stand und „bitte selbst prüfen“ ja; keine geprüfte Tabelle |
| B6.3 | teilweise | Einordnung rechnet das Gerät; das Schonmaß selbst kommt von der KI |
| B6.4 | teilweise | 3 Gratis-Fänge insgesamt; Fangbuch und Statistik bleiben frei |

## 7. Nächste Runde: die wirksamsten Änderungen

1. **Geprüfte Schonmaß- und Schonzeit-Tabelle** für die häufigsten 25 Arten in allen 16 Bundesländern, Österreich
   (je Land) und Schweiz, mit Quelle (Landesfischereiverordnung) und Stand-Datum, auf dem Gerät. Die KI liefert nur
   noch die Art; Regeln kommen aus der Tabelle, KI nur als Rückfall mit Kennzeichnung (P1, B6.2, B6.3, A13, F2).
   Braucht sorgfältige Recherche mit Quellen, keine Schätzwerte.
2. Bildschirmfotos und Stufe 1; Testfotos mit Verwechslungs-Paaren (A19, A12).
3. Schonzeit-Erinnerung je Lieblingsart (A15) und Fangliste als PDF (V3).
4. Kern-Wünsche: Zustimmung vor dem ersten Foto (A21), tägliche Gratis-Auswertung (B6.4), Preis früh nennen (A2).

## 8. Verlauf der Runden

| Runde | Datum | Punktzahl | Was besser wurde |
| --- | --- | --- | --- |
| 0 | 2026-11-28 | 72,7 | Erste Messung nach Umstellung auf planThenMain, ohne Wochenabo, mit Art-Berichtigung, Eintrag ohne Foto und ehrlichem Datenschutz-Satz |
