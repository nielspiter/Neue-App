# Soll-Konzept: Spurenfrei

Stand: 2026-11-28 · Messlatte-Fassung: 1.1 · Punktzahl: 75 von 100 (nur am Code gemessen, Runde 0)

Quelle der Marktdaten: `docs/branche/02-etiketten-familie.md`, Abschnitt „Spurenfrei“.

**Wichtig:** Noch keine Bildschirmfotos und kein Rundgang im Simulator (Stufe 1), keine Testfotos gegen die KI
(Stufe 2). Was nur am Bild zu prüfen ist, zählt als „nicht prüfbar“ (0).

## 1. Für wen und wofür (ein Satz)

Für Menschen mit Lebensmittelallergien oder -unverträglichkeiten und Eltern allergischer Kinder in Europa, die bei
jedem Produkt, Gericht und auf Reisen schnell und ehrlich sehen wollen, ob ihre Allergene drin sind, auch wenn die
Packung in einer fremden Sprache ist.

## 2. Die drei stärksten Konkurrenten

| App | Größte Stärke | Größte Schwäche |
| --- | --- | --- |
| Fig: Food Scanner (4,7 bei rund 17.000 Bewertungen, US) | Viele Ernährungsformen, Familienprofile, Team antwortet | Barcode-Datenbank (USA); fehlende Angabe wurde als „passt“ gewertet (Erdnussbutter); Spuren-Problem |
| Soosee (nur Suchtreffer) | Liest die Zutatenliste live, kommt unserem Prinzip am nächsten | Stand nicht geprüft |
| Yuka (nur Suchtreffer) | Sehr bekannt, werbefrei | Bewertet „gesund“, nicht „für mich geeignet“; kein Allergie-Scanner |

## 3. Pflicht (ohne das wirkt die App unfertig)

| Nr. | Punkt | Woran ein Test es erkennt | Stand |
| --- | --- | --- | --- |
| P1 | Profil mit den 14 EU-Allergenen plus eigene Stoffe | Profil zeigt 14 Schalter mit Beispielen und Buchstaben A–R, eigene Einträge hinzufügbar | erfüllt. `Allergens.swift`, `ProfileScreen.swift` |
| P2 | Mehrere Profile (Kind, Partner) | Person hinzufügen, umschalten, Ergebnis ändert sich | erfüllt (laut Code). `Household.swift`, `PersonPicker` |
| P3 | „Kann Spuren enthalten“ als eigene Stufe, einstellbar | Eigener Abschnitt „Spuren von“; bei „schwere Allergie“ zählen Spuren als meiden | erfüllt. `AllergenCheck.verdict`, Tests |
| P4 | Gelesenen Text zeigen, Fundstelle markieren | Zutatenliste Zeile für Zeile mit Markierung; Fundstelle im Foto | teilweise. Text und Markierung ja, Markierung im Foto fehlt |
| P5 | Verlauf und Merkliste „passt für mich“ | Produktliste, Stern, Filter „Merkliste“ | erfüllt (laut Code) |
| P6 | Erste Prüfung gratis, vor jeder Bezahlseite | Rundgang ohne Kauf bis zum Bericht | erfüllt (laut Code). 3 Gratis-Prüfungen, direkt zur Kamera |

## 4. Vorsprung (sichtbar besser als die Konkurrenz)

| Nr. | Punkt | Woran ein Test es erkennt | Stand |
| --- | --- | --- | --- |
| V1 | Foto der Zutatenliste statt Barcode: jedes Produkt, jedes Land, mit Übersetzung | Spanisches Etikett ergibt deutsche Treffer und Übersetzung je Zutat | erfüllt (laut Code), Stufe 2 offen |
| V2 | Allergie-Karte in neun Sprachen, ohne Internet, je Person | Karte wechselt Sprache, Vollbild hell, englische Zeile darunter | erfüllt (laut Code). `CardTexts.swift` |
| V3 | Rezeptur-Wächter: erneute Prüfung zeigt geänderte Allergene; Erinnerung nach drei Monaten | Gleiches Produkt zweimal prüfen ergibt „Anders als …“ | erfüllt. `ShelfInsights.changes`, Tests |
| V4 | Decknamen erkennen (Molke, Kasein, Lecithin, Grieß …) | Testfoto mit Decknamen | teilweise. In der KI-Anweisung, Stufe 2 offen |

## 5. Vermeiden (bekannte Fehler der Nische)

| Nr. | Fehler | Woran ein Test ihn erkennt | Stand |
| --- | --- | --- | --- |
| F1 | Grün bei abgeschnittener, unscharfer oder fehlender Liste | „Nichts gefunden“ nur bei vollständig lesbarer Packungsliste | erfüllt. Regel auf dem Gerät, getestet |
| F2 | „Sicher“ bei einem fertigen Gericht | Gerichte und Speisekarten enden immer bei „unklar, bitte nachfragen“ | erfüllt |
| F3 | Das Wort „sicher“ als Urteil, grünes Häkchen | Texte und Farben | erfüllt. Bestes Urteil „Keine deiner Allergene gefunden“, Pflaume statt Grün |
| F4 | Falsche Gruppen (Kokos als Baumnuss) | Testfoto mit Kokos | teilweise. In der KI-Anweisung, Stufe 2 offen |

## 6. Punktzahl

- Allgemeine Messlatte (Teil A, 40 Punkte): **25,7** (27 von 42 Einzelpunkten)
- Nische (Teil B, Gruppe B2, 20 Punkte): **13,3** (B2.4 passt sachlich nicht und zählt nicht)
- Eigenes Soll (Abschnitte 3 bis 5, 40 Punkte): **35,7** (14 Punkte; erfüllt 11, teilweise 3)
- **Summe: 74,7.** Grundniveau 70 erreicht, Einreichen ab 85.
- Offene Pflichtpunkte: P4 teilweise (Markierung im Foto).

**Sperrpunkte, die nicht voll erfüllt sind: A3, A19, A21** (A3 und A21 hängen am Kern, A19 an Bildschirmfotos).

### Teil A einzeln

| Punkt | Stand | Beleg |
| --- | --- | --- |
| A1 ⛔ | erfüllt | Direkt zur Kamera, 3 Gratis-Prüfungen |
| A2 | offen | Preis nicht vor der Bezahlseite genannt |
| A3 ⛔ | teilweise | Kern: kein Abbuchungstag als Datum |
| A4 ⛔ | erfüllt (laut Code) | Kein Wochenabo, Jahresabo mit Test |
| A5 | erfüllt | Nur zwei Abos |
| A6 | teilweise | Kern: Kündigen nur bei aktivem Abo erklärt |
| A7 | teilweise | Stufen enthält/Spuren/möglich statt Zahl; keine eigene Sicherheitsstufe der Lesung außer „lesbar ganz/teilweise“ |
| A8 | erfüllt | Fundstelle („Gefunden: …“) je Treffer, Gericht mit Grund |
| A9 | teilweise | Prüfungen gespeichert und mit aktuellem Profil neu bewertet; KI-Stabilität nicht gemessen |
| A10 | erfüllt (laut Code) | Kein Lebensmittel: kostet nichts, Tipp; unlesbare Liste: „Besseres Foto machen“ |
| A11 | teilweise | Profil ändern bewertet alte Prüfungen neu; Zutaten selbst berichtigen fehlt |
| A12 ⛔ | erfüllt (laut Code) | Kein „sicher“, Regeln auf dem Gerät; Fallen-Fotos stehen aus |
| A13 | teilweise | Fundstelle im Originaltext; Quelle „EU-Verordnung“ im Profil-Hinweis, kein Stand-Datum |
| A14 | erfüllt | Ein Knopf je Lage: Karte zeigen, besser fotografieren oder fertig |
| A15 | erfüllt (laut Code) | Produktliste, Rezeptur-Vergleich, „erneut prüfen“ nach drei Monaten (ohne Mitteilung) |
| A16 | erfüllt | Urteil, Spuren-Regel, Rezeptur-Vergleich und Karte rechnet das Gerät ohne KI |
| A17 | teilweise | Ehrlicher Satz in der Begrüßung; Export der Liste fehlt |
| A18 | erfüllt | Zwei Fragen, beide steuern das Urteil |
| A19 ⛔ | nicht prüfbar | Keine Bildschirmfotos |
| A20 ⛔ | erfüllt | Eigene Zeile in `docs/VARIANTEN.md`, Hinweise, keine Bewertung von Menschen |
| A21 ⛔ | offen | Kern: Zustimmungs-Bildschirm fehlt; Datenschutzseite nennt den Dienst |

### Teil B (B2) einzeln

| Punkt | Stand | Beleg |
| --- | --- | --- |
| B2.1 Gelesenen Text zeigen | erfüllt | Zutatenliste mit Übersetzung |
| B2.2 Ampel mit Grund, Gelb „kommt darauf an“ | erfüllt | Vier Stufen mit Begründung; Spuren je nach Stärke |
| B2.3 Fehler melden, Fachquelle | teilweise | Beides vorhanden; „Fehler melden“ führt nur zur Hilfeseite (Support-Adresse fehlt noch) |
| B2.4 Einmalpreis für Lebensphasen | zählt nicht | Allergien sind keine begrenzte Lebensphase |

## 7. Nächste Runde: die wirksamsten Änderungen

1. Bildschirmfotos und Stufe 1 (A19).
2. Stufe 2: Testfotos mit Decknamen, Kokos, Spuren-Satz, abgeschnittener Liste, fremder Sprache (V4, F4, A12).
3. Fundstelle im Foto markieren (P4), am besten mit der Texterkennung des iPhones.
4. Produktliste als Text oder PDF teilen (A17), Erinnerung „erneut prüfen“ als Mitteilung (A15).
5. Kern: Zustimmung vor dem ersten Foto (A21), Abbuchungstag (A3), Kündigen im Profil (A6), Preis früh (A2).

## 8. Verlauf der Runden

| Runde | Datum | Punktzahl | Was besser wurde |
| --- | --- | --- | --- |
| 0 | 2026-11-28 | 74,7 | Erste Messung nach Einarbeitung der Messlatte: mehrere Personen, Merkliste, Fehler melden, ehrlicher Datenschutz-Satz, kein Wochenabo, Decknamen in der KI-Anweisung |
