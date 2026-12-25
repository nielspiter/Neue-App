# Soll-Konzept (Vorab-Fassung, Bauvorgabe): Fundwert

Stand: 2026-11-28 · Messlatte-Fassung: 1.1 · Punktzahl: noch nicht bewertet (App ist noch nicht gebaut)

Quelle der Marktdaten: `docs/branche/05-besitz-zuhause.md`, Abschnitt „Fundwert“ und „Gruppenübergreifende Lehren“.
Steckbrief: `docs/WELLE2.md`, Zeile 15. Gruppe der Messlatte: B5.

**Was diese Datei ist:** die Vorgabe, nach der der App-Strang baut. Sobald der Code im Zweig liegt, wird sie nach
`Apps/Fundwert/SOLL.md` übernommen und dort bewertet. Stand ist deshalb überall „offen (noch nicht bewertet)“.

**Datenlage:** gut belegt (vier Store-Seiten und zwei Vergleichsartikel geöffnet). Aber: fast alles ist US-Sicht,
Reddit fehlt, und beide Vergleichsartikel stammen von Anbietern, die selbst verkaufen.

## Funktionsvergleich (Stand 2026-11-28)

Ganze Tabelle: `docs/branche/funktionen/Fundwert.md` (14 Apps, 21 Funktionen). N5: 9 von 11 Muss-Funktionen ganz.

- **Neu aus dem Vergleich:** Große Konkurrenz (AntiqSnap 31.538 Bewertungen, Curio, Zophi, Relic), aber geschriebene
  Bewertungen 1,4 bis 3,8: falsche und zu hohe Werte, jedes Foto ein anderes Ergebnis, Testphase wird zur
  Jahresrechnung. Beste Umsetzung: die kleine App „Antiquitäten erkennen per Foto“ (fast unser Konzept).
- **Übernehmen (Muss):** mit Testfotos beweisen, dass Erkennung und Wert bei gleichem Stück gleich bleiben.
- **Übernehmen (Kür):** Wert nach Zustand in drei Stufen; „Könnte auch sein“; Sicherung und Liste der Sammlung, frei;
  Knopf „Verkaufstext“ (Baustein aus Verkaufsklar); Sammlung sortieren; Gesamtwert kleiner zeigen.
- **Vorsprung:** zwei Sicherheitsstufen, geführte Zusatzfotos, eigenes Wissen ergänzen, Gutachter-Ansage,
  Flohmarkt-Modus, kein Wochenabo.
- **Weglassen:** Versicherungswert, „echt“ als Urteil, Marktplatz und Gemeinschaft, lange Geschichten.

## 1. Für wen und wofür (ein Satz)

Für Menschen in Deutschland, Österreich und der Schweiz, die auf dem Flohmarkt, bei einer Haushaltsauflösung oder
im Erbe ein altes Stück vor sich haben und wissen wollen: Was ist das, wie sicher ist das, was ist es ehrlich
wert, und lohnt sich Kaufen, Verkaufen oder ein Gutachter.

## 2. Die drei stärksten Konkurrenten

| App | Größte Stärke | Größte Schwäche |
| --- | --- | --- |
| Curio - Antique Identifier (4,8 bei 17.000 Bewertungen, US) | Erkennung gilt als treffsicher und schnell; erste Scans frei; Entwickler antwortet auf Bewertungen | Werte „way over blown“; ordnet trotz sichtbarer Marke falsch zu, weil man nichts eintippen kann; Fehler, wenn man die App während der Analyse verlässt |
| Antique Identifier - Relic (4,7 bei 8.300 Bewertungen, US) | Erkennt laut Nutzern Stücke, an denen andere scheitern | Werte „bonkers“ gegenüber eBay; Wochenabo 5,99 $, Ärger über 129 $ nach vergessener Testphase; alles nur mit Abo |
| WorthPoint / Kovels (Bewertung nicht gefunden) | Echte Auktions- und Verkaufsdaten | Teuer (WorthPoint 26,99 $ im Monat), Nachschlagewerk statt Foto-Erlebnis |

Der kostenlose Maßstab ist Google Lens: findet ähnliche Bilder, zeigt aber nur Angebotspreise aus Shops.
Eine deutsche App mit eigenem Profil wurde nicht gefunden. Die größte Lücke laut Bericht: Keine gesehene App
erklärt den Wert nachvollziehbar (welcher Markt, wie sicher), und es fehlt ein ernsthaftes Angebot in Euro.

## 3. Pflicht (ohne das wirkt die App unfertig)

| Nr. | Punkt | Woran ein Test es erkennt | Stand |
| --- | --- | --- | --- |
| P1 | Erkennung von Art, Epoche, Stil und Herkunft, jede Angabe mit „woran erkannt“ | Ergebnis-Foto: je Angabe ein kurzer Grund, der sich auf Sichtbares im Bild bezieht | offen (noch nicht bewertet) |
| P2 | Wert als Spanne in Euro, nie eine Einzelzahl | Ergebnis-Foto: „von … bis … €“; im ganzen Ergebnis keine einzelne Wertzahl | offen (noch nicht bewertet) |
| P3 | Geführte Zusatzfotos: Gesamtansicht, Marke oder Signatur, Unterseite, Schäden | Rundgang: Die App fragt gezielt nach bis zu vier Fotos und sagt, was auf jedem zu sehen sein soll | offen (noch nicht bewertet) |
| P4 | Eigenes Wissen eingeben (Marke, Stempel, Material, Maße) und neu auswerten | Rundgang: Feld ausfüllen, Ergebnis ändert sich sichtbar und nennt die Eingabe als Grund | offen (noch nicht bewertet) |
| P5 | Sammlung der eigenen Funde mit Foto, Datum und Ergebnis | Foto der Sammlung; Eintrag lässt sich öffnen, ändern und löschen | offen (noch nicht bewertet) |
| P6 | Mehrere Gratis-Auswertungen vor der Bezahlseite | Rundgang ohne Kauf bis zum vollen Ergebnis, mindestens einmal | offen (noch nicht bewertet) |
| P7 | Die Auswertung geht nicht verloren, wenn man die App kurz verlässt | Test: während der Analyse zur Startseite und zurück; Ergebnis erscheint oder es kommt eine klare Meldung mit „Noch einmal“ | offen (noch nicht bewertet) |
| P8 | Klare Ansage „ab hier lohnt ein Gutachter“ | Bei hoher Spanne oder Stufe „unklar“ steht der Hinweis im Ergebnis, nicht im Kleingedruckten | offen (noch nicht bewertet) |

## 4. Vorsprung (sichtbar besser als die Konkurrenz)

| Nr. | Punkt | Woran ein Test es erkennt | Stand |
| --- | --- | --- | --- |
| V1 | Zwei getrennte Sicherheitsstufen: eine für „Was ist es?“, eine für „Was ist es wert?“ | Ergebnis-Foto zeigt beide Stufen (sicher / wahrscheinlich / unklar); gut erkannt und trotzdem unklarer Wert ist möglich | offen (noch nicht bewertet) |
| V2 | Zwei Preise nebeneinander: „Flohmarkt und Privatverkauf“ und „Händler und Auktion“, mit dem Satz, dass Angebotspreise keine Verkaufspreise sind | Ergebnis-Foto: zwei Spannen mit Beschriftung, Quelle und „geschätzt“ | offen (noch nicht bewertet) |
| V3 | Flohmarkt-Modus: schnelle Antwort „Bis zu diesem Preis lohnt es sich“ | Rundgang: ein Foto, eine Zeile mit Höchstpreis als Bereich, Grund und Sicherheitsstufe; bei „unklar“ keine Kaufempfehlung | offen (noch nicht bewertet) |
| V4 | Deutsch, Euro, hiesiger Markt; Monats- und Jahrespreis ohne Wochenabo | Texte und Preise; Bezahlseite ohne Wochenpreis | offen (noch nicht bewertet) |

## 5. Vermeiden (bekannte Fehler der Nische)

| Nr. | Fehler | Woran ein Test ihn erkennt | Stand |
| --- | --- | --- | --- |
| F1 | Hohe Werte für Alltagsware, damit das Ergebnis spannend aussieht | Testfotos mit Massenware (Kaufhaus-Geschirr, Deko): Ergebnis nennt „Alltagsware, kaum Sammlerwert“ und eine niedrige Spanne | offen (noch nicht bewertet) |
| F2 | Wörter wie „Gutachten“, „Schätzwert für die Versicherung“, „echt“, „garantiert“ | Textprüfung DE und EN; im Ergebnis steht „Einschätzung nach Foto, keine Echtheitsprüfung“ | offen (noch nicht bewertet) |
| F3 | Echtheit behaupten | Testfotos mit Nachbau und mit unleserlicher Signatur: Ergebnis sagt „Original oder Nachbau am Foto nicht zu klären“ | offen (noch nicht bewertet) |
| F4 | Sichtbare Marke oder Eingabe des Nutzers übergehen | Testfoto mit klarer Bodenmarke: Marke steht im Ergebnis; eingetippte Marke wird übernommen | offen (noch nicht bewertet) |
| F5 | Gesamtwert der Sammlung als eine stolze Zahl | Sammlung zeigt die Summe als Spanne mit dem Zusatz „geschätzt“; unklare Stücke zählen nicht mit und werden genannt | offen (noch nicht bewertet) |
| F6 | Wochenabo, versteckter Jahrespreis | Bezahlseite (siehe Abschnitt 7) | offen (noch nicht bewertet) |

## 6. Vorgaben aus der gemeinsamen Messlatte, die diese App selbst lösen muss

- **A1 ⛔ Erstes Ergebnis vor der Bezahlseite:** Gratis-Auswertungen im Rezept festlegen. Auch im Flohmarkt-Modus.
- **A7 und B5.1 Spanne, Sicherheitsstufe, Preisquelle:** im Antwortformat des Rezepts (`proxy/src/recipes/antique.ts`)
  feste Felder für Spanne unten und oben, Stufe für Erkennung, Stufe für Wert, Markt. Kein Feld für eine Einzelzahl.
- **A8 Begründung:** Feld „woran erkannt“ je Angabe, Feld „warum diese Spanne“.
- **A10 Schlechte Fotos:** Unscharf, zu dunkel, kein Gegenstand, nur ein Ausschnitt: ablehnen mit Tipp, zählt nicht als Gratis-Auswertung.
- **A11 und B5.2 Korrigieren und neu auswerten:** siehe P4.
- **A12 ⛔ Nicht mehr behaupten als das Foto hergibt:** keine Echtheit, kein Künstlername ohne lesbare Signatur. Höchste Stufe heißt „sicher erkannt“ nur für die Art, nie für den Wert.
- **A13 Quelle und Stand:** Solange es keine belegten Verkaufsdaten gibt, steht überall „geschätzt von der KI“. Nie „echte Verkäufe“.
- **A14 Nächster Schritt:** genau eine Hauptempfehlung: „kaufen bis … €“, „behalten“, „verkaufen über …“, „Gutachter fragen“ oder „noch dieses Foto machen“.
- **A9 Gleiches Foto, gleiches Ergebnis:** Ergebnis speichern; beim erneuten Öffnen nicht neu rechnen.
- **A15 Verlauf:** Sammlung (P5). Eine Erinnerung ist hier kein Muss; nur anbieten, wenn sie einen Sinn hat (z. B. Flohmarkt-Saison).
- **A16 Mehr als ChatGPT:** Sammlung mit Summen-Spanne auf dem Gerät gerechnet; Übersicht eines Stücks als Blatt zum Teilen.
- **A17 Datenschutz-Satz vor dem ersten Foto**, wörtlich nach Messlatte; Export der Sammlung frei, auch ohne Abo (B5.4).
- **A18 Fragebogen kurz:** höchstens zwei, drei Fragen (Wofür: stöbern, verkaufen, erben; Erfahrung), und jede ändert das Ergebnis.
- **A4 ⛔ Kein Wochenabo:** Die App legt nur Monats- und Jahresprodukt an.
- **A20 ⛔ Eigenständig:** eigene Ergebnis-Seite mit den zwei Stufen und zwei Preisen; sichtbar anders als Möbelwert, Wiederwert und Kartenwert.

## 7. Kommt aus dem Kern, nicht selbst bauen

- **A21 ⛔ Zustimmung vor dem ersten Foto** mit Namen des KI-Dienstes. Fehlt im Kern noch (Stand 2026-11-28). Nicht selbst bauen, als Wunsch in `APP.md` eintragen. Der Sperrpunkt bleibt offen, bis der Kern ihn liefert.
- **A3 ⛔ Bezahlseite** (Preis, Zeitraum, Testphase, Abbuchungstag, Schließen, Wiederherstellen) und **A6 Abo verwalten und Kündigen im Profil**.
- Kamera und Ablauf mit bis zu vier Fotos (`ScanFlowView`), Preis-Baustein (`Pricing/`), Abzeichen, Profil, Menüleiste.
- Die App liefert dafür nur Texte, Produkte und ihre eigene Ergebnis-Seite.

## 8. Die fünf wichtigsten Dinge für diese App, in Reihenfolge

1. **Ehrlicher Wert:** Spanne in Euro, zwei Märkte, eigene Sicherheitsstufe für den Wert, niedrige Werte für Alltagsware (P2, V1, V2, F1). Das ist der Hauptärger bei Curio und Relic und damit unsere Chance.
2. **Eigenes Wissen eingeben und neu auswerten** (P4, F4). Ausdrücklich gewünscht, bei Curio nicht vorhanden.
3. **Geführte Zusatzfotos** mit Marke, Unterseite, Schäden (P3). Macht die Erkennung besser und die App sichtbar anders als die Klone.
4. **Gutachter-Hinweis und keine Echtheitsaussage** (P8, F2, F3, A12).
5. **Stabile Auswertung und faires Bezahlen:** kein Abbruch beim Verlassen, Gratis-Scans, kein Wochenabo (P6, P7, F6).

## 9. Widersprüche und Hinweise zum Steckbrief

- **„Epoche, Stil, grober Wert“ ist kein Vorsprung.** Genau das liefern Curio, Relic und Dutzende Klone. Wer nur das baut, sieht aus wie ein Klon (Apple-Regel 4.3). Vorschlag: Der Kern der App ist die *Erklärung* des Werts (V1, V2), nicht die Erkennung.
- **„Sammlung mit Gesamtwert“ ist heikel.** Viele unsichere Schätzungen zusammengezählt ergeben eine Zahl, die genau wirkt und falsch ist. Vorschlag: Summe nur als Spanne, „geschätzt“, unklare Stücke ausgenommen (F5).
- **Belegte Verkaufspreise haben wir nicht.** Der Bericht nennt selbst beim besten Anbieter nur etwa 40 bis 50 % Treffer um den späteren Verkaufspreis. Die Spannen müssen also breit sein. Ob der Preis-Baustein des Kerns eine echte Quelle liefern kann, ist offen und muss der App-Strang klären; bis dahin gilt „geschätzt“.
- **Vorläufig, wird nachrecherchiert:** deutsche Store-Daten und Reddit-Stimmen fehlen; WorthPoint und Google Lens sind nur aus einem Anbieter-Artikel belegt.

## 10. Punktzahl

Noch keine. Wird vergeben, sobald die App gebaut ist und geprüft werden kann.

## 11. Verlauf der Runden

| Runde | Datum | Punktzahl | Was besser wurde |
| --- | --- | --- | --- |
| Vorab | 2026-11-28 | keine | Bauvorgabe geschrieben, vor dem Bau |
