# Soll-Konzept: Ketoblick

Stand: 2026-11-28 · Messlatte-Fassung: 1.1 · Punktzahl: **ca. 66 von 100** (Selbsteinschätzung beim Bau; Grundniveau 70 knapp
nicht erreicht, Sperrpunkte A3, A4, A12, A19, A21 noch nicht voll belegt)

Quelle der Marktdaten: `docs/branche/01-essen-ziele.md`, Abschnitt „Ketoblick“ und „Gruppenübergreifende Lehren“.

Hinweis zum Ist-Stand: bewertet am Code beim ersten Bau. Bildschirmfotos (`docs/screenshots/Ketoblick-*.jpg`) entstehen
erst nach dem ersten CI-Lauf; echte KI-Qualität (Stufe 2) und Rundgang-Roboter (Stufe 1) sind noch nicht gelaufen.

## 1. Für wen und wofür (ein Satz)

Für Erwachsene, die Keto oder Low-Carb essen: Mahlzeit vor dem Essen fotografieren und sofort wissen, ob sie ins
Tagesbudget von 20 bis 100 g Netto-Kohlenhydraten passt und womit man sie leichter macht.

## 2. Die drei stärksten Konkurrenten

| App | Größte Stärke | Größte Schwäche |
| --- | --- | --- |
| Carb Manager | Platzhirsch (4,8 Sterne, 737.000 Bewertungen US), riesige Datenbank, Barcode, Netto-Carbs | Kein echtes Foto-Logging, Gratis-Teil mit Werbung „absichtlich verkrüppelt“, Handarbeit für die Budget-Frage |
| Cronometer | Beste Datenqualität | Kein Keto-Gefühl, viele Werte, viel Eintippen |
| Kleine Keto-Foto-Apps (KetoSnap, Ketofy It, Carbsnap) | Richtige Idee: Foto zu Keto | Qualität ungeprüft, im Marktbericht nicht geöffnet |

Größte Lücke laut Bericht: die eine Antwort „passt das noch in mein Budget?“ vor dem Essen, ehrlich bei versteckten
Kohlenhydraten (Soße, Panade, Dressing), statt zu raten.

## 3. Pflicht (ohne das wirkt die App unfertig)

| Nr. | Punkt | Woran ein Test es erkennt | Stand |
| --- | --- | --- | --- |
| P1 | Netto-Kohlenhydrate als Hauptzahl, dazu Fett und Eiweiß | Ergebnis-Foto | **erfüllt.** `KetoResultView` (große Zahl, Bestandteile, Energie-Aufteilung) |
| P2 | Tagesbudget mit Restanzeige, frei einstellbar | Start-Foto, Profil | **erfüllt.** 20/30/50/100 g im Fragebogen, Profil 15–150 g, „noch X g übrig“ |
| P3 | Portion und Zutaten mit einem Tipp korrigieren | Rundgang Ergebnis | **erfüllt.** Portion ½–2×, Bestandteil weglassen per Tipp, Zuschlag für Soße |
| P4 | Etikett oder Barcode für Verpacktes | Testfoto Nährwerttabelle | **teilweise.** KI liest Nährwerttabellen (Rezept, Kamera-Tipp), Eintrag ohne Foto; kein Barcode |
| P5 | Verlauf über Tage | Foto Woche | **erfüllt.** Balken je Tag in Ampelfarbe, Tagebuch 14 Tage |
| P6 | Erstes Ergebnis vor der Bezahlseite (A1) | Rundgang Start bis Ergebnis | **erfüllt.** Einstieg „Plan, dann App“, 3 Gratis-Analysen, Bezahlseite erst danach |
| P7 | Schutz: 18+, Diabetes-Medikamente, Schwangerschaft, Essstörung | Fragebogen, Plan | **erfüllt.** Eigene Fragen, Hinweiskarten, Budget ≥ 100 g in der Schwangerschaft, keine Kalorien/kein Defizit bei Essstörung (Tests) |

## 4. Vorsprung (sichtbar besser als die Konkurrenz)

| Nr. | Punkt | Woran ein Test es erkennt | Stand |
| --- | --- | --- | --- |
| V1 | Ampel vor dem Essen: wie steht der Tag *nach* dieser Mahlzeit? | Ergebnis-Foto „Danach heute“ mit Ampel | **erfüllt.** |
| V2 | Low-Carb-Tausch, sofort eingerechnet und gezählt | Tausch antippen, Zahl sinkt | **erfüllt.** Bis zu 3 Tausche, „gespart“ in Woche und Abzeichen |
| V3 | Versteckte Kohlenhydrate ehrlich: Hinweise der KI plus Nachfrage mit Zuschlag | Ergebnis-Foto | **erfüllt.** Karte immer sichtbar, Zuschlag 0/5/10/20 g |
| V4 | Kein Konto, keine Werbung, alles lokal | Profil, Datenschutzseite | **erfüllt.** |

## 5. Vermeiden (bekannte Fehler der Nische)

„Erfüllt“ heißt: Der Fehler wird vermieden.

| Nr. | Fehler | Woran ein Test ihn erkennt | Stand |
| --- | --- | --- | --- |
| F1 | So tun, als sähe das Foto den Zucker in der Soße | Ergebnis zeigt Spanne und Nachfrage | **erfüllt.** Spanne nach Sicherheit und Mischgericht, Soßen-Nachfrage |
| F2 | Grundfunktionen hinter die Schranke | Gratis nutzbar ohne Abo | **erfüllt.** Eintragen ohne Foto, Ampel, Woche, Weg bleiben frei |
| F3 | Medizinische Versprechen (Ketose-Garantie, Diabetes) | Texte | **erfüllt.** „Die Ampel zeigt das Budget, keine Messung“; kein Rat zu Medikamenten (App und KI-Anweisung) |
| F4 | Überladene Oberfläche | Start-Foto | **erfüllt.** Start: Ampel, Rest-Gramm, drei Kacheln, Liste |

## 6. Punktzahl (Selbsteinschätzung, vor Stufe 1 bis 3)

- Allgemeine Messlatte (Teil A, 40): **ca. 25** (A1, A5, A14, A15, A16, A20 erfüllt; A7, A8, A11, A10, A12, A13, A17,
  A18, A19 teilweise; A2, A6, A9, A21 offen bzw. Kern-Sache; A3/A4 im Kern, ohne Foto mit Preisen nicht belegbar)
- Nische (Teil B1, 20): **ca. 17,5** (B1.1, B1.3, B1.4 erfüllt; B1.2 teilweise: Regel in der KI-Anweisung und breitere
  Spanne, noch nicht mit Testfotos geprüft)
- Eigenes Soll (40): **ca. 37,5** (P4 teilweise)
- Offene Sperrpunkte: A21 (Zustimmung vor erstem Foto, Kern), A3/A4 (Belegfoto mit Preisen, Kern), A12 und A19
  (Testfotos und Rundgang ausstehend)

## Nächste Runde

1. Stufe 2: Testfotos (Etikett, Mischgericht, Pizza, Salat mit Dressing, unscharf) gegen `keto.ts`, Abweichung messen.
2. Barcode für Verpacktes prüfen (Kosten/Datenquelle frei? z. B. Open Food Facts auf dem Gerät).
3. Export des Tagebuchs als Liste (A17 „Daten nie eingesperrt“).
4. Kern: Zustimmungs-Seite (A21), Preis im Fragebogen (A2), „So kündigst du“ im Profil (A6).

## 7. Verlauf der Runden

| Runde | Datum | Punktzahl | Was besser wurde |
| --- | --- | --- | --- |
| 0 (Bau) | 2026-11-28 | ca. 66 | Erster Bau mit Spanne, Zutaten weglassen, Soßen-Zuschlag, „nochmal eintragen“ nach Messlatte 1.1 |
