# Soll-Konzept: Fundwert

Stand: 2026-11-28 · Messlatte-Fassung: 1.1 · Punktzahl: 75 von 100 (A 24,8 + B 15,0 + Soll 35,0), Selbstmessung am Code,
Zweitprüfung an Bildschirmfotos steht aus

Quelle der Marktdaten: `docs/branche/05-besitz-zuhause.md`, Abschnitt „Fundwert“ und „Gruppenübergreifende Lehren“.
Alle Konkurrenzdaten stammen aus dem US-Store; eine deutsche Konkurrenz mit eigenem Profil wurde nicht gefunden.

## 1. Für wen und wofür (ein Satz)

Für Erben, Flohmarkt-Gänger und kleine Sammler in Deutschland, Österreich und der Schweiz, die per Foto wissen wollen,
was ein altes Stück ist, aus welcher Zeit, woran man das prüft, was es grob in Euro bringt und wann ein Gutachter lohnt.

## 2. Die drei stärksten Konkurrenten

| App | Größte Stärke | Größte Schwäche |
| --- | --- | --- |
| Curio – Antique Identifier (4,8 / 17.000, US) | Treffsichere, schnelle Erkennung; aktiver Support | Werte „way over blown“; keine eigene Eingabe vor oder nach der Analyse; Abbruch beim Verlassen der App |
| Relic – Antique Identifier (4,7 / 8.300, US) | Erkennt auch schwierige Stücke | Werte „bonkers“ gegen eBay; Wochenabo 5,99 $, 129 $ nach vergessener Testphase; Sammlung nur mit Abo |
| Google Lens (gratis) | Kostenlos, findet ähnliche Bilder | Nur Angebotspreise aus Shops, keine Einschätzung, keine Datierung |

Größte Lücke laut Bericht: Niemand erklärt den Wert nachvollziehbar (woran erkannt, wie sicher, welcher Markt), und es
gibt kein ernsthaftes deutsches Angebot mit Euro-Preisen.

## 3. Pflicht (ohne das wirkt die App unfertig)

| Nr. | Punkt | Woran ein Test es erkennt | Stand |
| --- | --- | --- | --- |
| P1 | Art, Epoche, Stil, Herkunft mit Begründung „woran erkannt“ | Ergebnis zeigt „Erkannt an: …“ unter dem Titel | erfüllt (`IdentityNote`, Feld `identification` in `antique.ts`) |
| P2 | Wertspanne in Euro statt Einzelzahl | Ergebnis zeigt „180–380 €“ | erfüllt (`Fundwert-4-ergebnis.jpg`) |
| P3 | Mehrere Fotos je Stück (Gesamt, Marke/Unterseite, Detail/Schaden) | Kamera bietet zwei Zusatzaufnahmen an | erfüllt (`Recipe.swift`, `extraShots`) |
| P4 | Sammlung der eigenen Funde mit Gesamtwert | Foto Sammlung | erfüllt (`Fundwert-5-sammlung.jpg`) |
| P5 | Einige Gratis-Einschätzungen vor dem Bezahlen | Rundgang ohne Kauf bis Ergebnis | erfüllt (3 gratis, Einstieg direkt zur Kamera, unbrauchbare Fotos zählen nicht) |
| P6 | Merkmal-Checkliste mit Stelle am Stück und Belegfoto | Detail: Punkte abhaken, Foto anhängen | erfüllt (`FindDetailView.swift`) |

## 4. Vorsprung (sichtbar besser als die Konkurrenz)

| Nr. | Punkt | Woran ein Test es erkennt | Stand |
| --- | --- | --- | --- |
| V1 | Sicherheit in Worten, getrennt für Bestimmung und Wert (sicher / wahrscheinlich / unklar) | Zwei Abzeichen im Ergebnis | erfüllt (`CertaintyTag`) |
| V2 | Zwei Preise: eigene Verkaufsspanne und „Händler verlangen etwa …“ mit Erklärung | Zeile unter der Spanne | erfüllt (`ValueEvidence`, Feld `dealer_price`) |
| V3 | Eigenes Wissen eintragen (Marke, Material, Maße, Herkunft) und neu einschätzen, ohne neues Foto | Detail: „Du weißt mehr?“ → neue Spanne | erfüllt (`RefineSheet.swift`, Kontext `owner_facts`) |
| V4 | Flohmarkt-Modus: Preis eingeben, Urteil und Vorschlag fürs eigene Angebot | Foto Flohmarkt-Urteil | erfüllt (`Fundwert-4-flohmarkt-urteil.jpg`) |
| V5 | Klare Ansage „ab hier lohnt ein Gutachter“ mit passendem Ansprechpartner und Mappe zum Teilen | Testfoto wertvolles Stück | erfüllt (`Valuation.appraisalAdvised`, `dossier`) |

## 5. Vermeiden (bekannte Fehler der Nische)

| Nr. | Fehler | Woran ein Test ihn erkennt | Stand |
| --- | --- | --- | --- |
| F1 | Wochenabo, versteckte Jahrespreise | Bezahlseite zeigt nur Jahr und Monat | erfüllt (Wochenabo entfernt, `Recipe.swift`) |
| F2 | Hohe Werte für Alltagsware | Testfoto Massenware: niedrige Spanne, „unklar“ | teilweise. Rezept verlangt Vorsicht und breite Spannen; keine Testfotos (Stufe 2) |
| F3 | Analyse bricht ab, wenn man die App kurz verlässt | Rundgang: App während der Analyse wechseln | teilweise. Liegt im Kern (`ScanFlow.swift`), nicht getestet |
| F4 | Wörter wie „Gutachten“ oder „Wert für die Versicherung“ für die eigene Schätzung | Textdurchsicht | erfüllt. Überall „Schätzung, kein Gutachten“; „Gutachten“ nur für das Ergebnis eines echten Fachmanns |
| F5 | Erfundene Marken oder berühmte Hersteller aus dem Stil geraten | Testfoto ohne Marke | teilweise. Im Rezept verboten; nicht mit Testfotos geprüft |

## 6. Punktzahl

Rechenweg wie bei den anderen Apps: Teil A 21 Punkte (2/1/0) auf 40 umgerechnet, Teil B 4 Punkte zu je 5,
eigenes Soll 16 Punkte zu je 2,5.

### Teil A

| Punkt | Stand | Beleg |
| --- | --- | --- |
| A1 ⛔ | erfüllt | Direkt zur Kamera, 3 gratis, Bezahlseite erst danach |
| A2 | teilweise | Begrüßung nennt „3 gratis, danach Abo, Preis siehst du vorher“, aber keinen Betrag (Betrag kommt aus dem Store; Wunsch an den Kern) |
| A3 ⛔ | teilweise | Kern-Bezahlseite; Abbuchungstag als Datum fehlt (Kern) |
| A4 ⛔ | teilweise | Kein Wochenabo mehr, Jahr vorausgewählt; am Foto ohne geladene Abos nicht belegt |
| A5 | teilweise | Keine Zusatzkäufe; Mindestwartezeit im Kern |
| A6 | teilweise | Kern-Profil, Kündigen nicht für alle erklärt |
| A7 | erfüllt | Spanne plus Sicherheitsstufe in Worten für Wert und Bestimmung |
| A8 | erfüllt | „Erkannt an“, Grundlage der Spanne, Echtheits-Anzeichen, „warum“ je Merkmal |
| A9 | teilweise | Ergebnisse gespeichert; Stabilität nicht gemessen |
| A10 | teilweise | Kein Fundstück → abgelehnt mit Tipp, zählt nicht; Unschärfe nicht eigens getestet |
| A11 | erfüllt | „Du weißt mehr? Angaben ergänzen“ mit Neu-Einschätzung |
| A12 ⛔ | teilweise | Keine Echtheitsgarantie, Marken nicht erfinden (Rezept); Testfotos mit Fallen fehlen |
| A13 | teilweise | „KI-Schätzung aus Fotos, keine echten Verkaufsdaten“ an der Zahl, Gutachten getrennt; kein Datenstand-Datum |
| A14 | erfüllt | „Als Nächstes“ auf dem Start, Fahrplan je Stück |
| A15 | teilweise | Zeitstrahl und Fortschritt je Stück, keine Erinnerung |
| A16 | erfüllt | Flohmarkt-Urteil und Angebot, Gesamtwert, Mappe und Bestandsliste rechnet das Gerät |
| A17 | teilweise | Ehrlicher Satz jetzt vor der Kamera (`scan.tip.privacy`), Bestandsliste frei; Text-Export statt PDF |
| A21 ⛔ | offen | Zustimmungs-Bildschirm fehlt im Kern |
| A18 | erfüllt | 3 Seiten, Lage und Interessen gehen in die Einschätzung |
| A19 ⛔ | teilweise | Bau und Bildschirmfotos ohne Fehler; der schwebende Knopf verdeckt in der Sammlung eine Zeile (Kern), große Schrift ungeprüft |
| A20 ⛔ | teilweise | Eigene Aufbau-Zeile; Abgrenzung zu Möbelwert und Wiederwert in `APP.md` |

Summe Teil A: 26 von 42 = **24,8 von 40**.

### Teil B (Gruppe B5)

| Punkt | Stand | Beleg |
| --- | --- | --- |
| B5.1 Spanne mit Sicherheitsstufe und Preisquelle, Gutachter-Hinweis | erfüllt | `ValueEvidence`, `AppraisalCard` |
| B5.2 Eigenes Wissen eingeben und neu auswerten | erfüllt | `RefineSheet.swift` |
| B5.3 Inventar: Beschreibung, Kaufpreis, Datum, Foto, Beleg; geschätzt und belegt getrennt | teilweise | Kaufpreis (Flohmarkt), Datum, Foto, Belegfotos, Gutachten getrennt; Kaufpreis für Erbstücke und Neuwert fehlen |
| B5.4 Export immer frei | teilweise | Bestandsliste und Mappe als Text frei teilbar; kein PDF |

Summe Teil B: **15,0 von 20**.

### Eigenes Soll

13 erfüllt (P1–P6, V1–V5, F1, F4), 3 teilweise (F2, F3, F5): **35,0 von 40**.

### Ergebnis

- **Summe: 75 von 100** (Grundniveau 70 erreicht, Einreichen ab 85)
- Offene Sperrpunkte: A21 (offen, Kern), A3, A4, A12, A19, A20 (teilweise)
- Offene Pflichtpunkte: keine

## 7. Nächste Runde: die wirksamsten Änderungen

1. Stufe 2: Testfotos mit bekannter Antwort (Meissen mit Marke, Massenware, Nachbildung, Gemälde ohne Signatur) gegen
   das Rezept; prüfen, dass Alltagsware „unklar“ und niedrig bewertet wird und keine Marken erfunden werden (F2, F5, A9, A12).
2. Kaufpreis und Kaufdatum für jedes Stück eintragbar, nicht nur am Flohmarkt (B5.3).
3. Erinnerung, wenn ein Stück lange auf „Merkmale prüfen“ steht (A15).

Wünsche an den Kern (gebündelt, siehe `APP.md`): Zustimmung vor dem ersten Foto (A21), Abbuchungstag als Datum (A3),
Preis am Ende der Begrüßung (A2), schwebender Knopf darf nichts verdecken (A19), PDF-Export-Baustein (B5.4, A17).

## 8. Verlauf der Runden

| Runde | Datum | Punktzahl | Was besser wurde |
| --- | --- | --- | --- |
| 0 (Erstbau) | 2026-11-28 | etwa 62 (nachträglich geschätzt) | Katalog-Ergebnis, Merkmal-Checkliste mit Belegfotos, Sammlung als Zeitstrahl, Flohmarkt-Modus |
| 1 | 2026-11-28 | 75 | Sicherheit in Worten, „Erkannt an“, Händlerpreis, eigenes Wissen mit Neu-Einschätzung, freie Bestandsliste, Wochenabo entfernt, ehrlicher Datenschutz-Satz vor der Kamera |
