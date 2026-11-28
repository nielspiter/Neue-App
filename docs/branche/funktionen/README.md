# Funktionsvergleiche je Nische

Auftrag des Inhabers (28.11.2026): Für jede App ein handfester Vergleich aller bestehenden Apps zum Thema. Jede
Funktion ist eine Zeile: Wer hat sie, wie ist sie umgesetzt, wie gut, und was machen wir daraus. Ziel: alle guten
Funktionen einbringen, Verwirrendes und schlecht Gemachtes weglassen oder besser machen.

Eine Datei je App: `docs/branche/funktionen/<App>.md`. Die Folgerungen stehen zusätzlich in `Apps/<App>/SOLL.md`,
Abschnitt „Funktionsvergleich“. Die Berichte der Runde 1 (`docs/branche/01` bis `06`) bleiben die Quelle für Lob und
Klagen im Fließtext; hier steht die Tabelle.

## Woher die Daten kommen

- Apples Store-Daten für **Deutschland und USA**: Suche nach mehreren Begriffen je Nische, Beschreibung, Preise der
  Käufe in der App, Sterne und Anzahl, Datum der letzten Fassung, die hilfreichsten geschriebenen Bewertungen (bis 50
  je Land), Bildschirmfotos der Store-Seite.
- Dazu, was Runde 1 schon belegt hat (Testberichte, Foren, Presse).
- **Keine fremde App wurde installiert oder bedient.** Das ist in der Arbeitsumgebung nicht möglich. Was eine App
  „kann“, heißt hier: Sie sagt es im Store, zeigt es auf ihren Fotos oder Nutzer beschreiben es.

## Belegstufe je Zeile

| Kürzel | Bedeutung | Wie belastbar |
| --- | --- | --- |
| **S** | steht im Store-Text der App | Werbeaussage; ob es funktioniert, ist offen |
| **F** | auf einem Bildschirmfoto der Store-Seite zu sehen | Umsetzung sichtbar, aber geschönt |
| **B** | Nutzer beschreiben es in Bewertungen (Lob oder Klage) | am stärksten |
| **V** | Versionshinweis der App (neu eingeführt) | wie S |
| **R1** | aus den Berichten der Runde 1 | siehe dort |

## Noten für eine Umsetzung

| Note | Bedeutung |
| --- | --- |
| 3 | vorbildlich: am Foto klar gelöst oder von Nutzern gelobt |
| 2 | vorhanden: beschrieben, weder gelobt noch beklagt |
| 1 | vorhanden, aber beklagt (ungenau, hinter Aufpreis, verwirrend) |
| – | nicht genannt |

Design und Bedienung werden nur an den Store-Fotos bewertet (1 bis 5): Klarheit des Ergebnisses, Ruhe, Eigenständigkeit,
Vertrauen. Store-Fotos sind Werbung; die echte App kann schlechter sein.

## Urteile

- **übernehmen**: gute Funktion, wir bauen sie (die Funktion, nicht Aussehen, Texte oder Namen der fremden App).
- **besser machen**: Funktion ist gefragt, aber bei allen schwach; dabei steht, wie.
- **weglassen**: verwirrt, passt nicht zur Zielperson oder ist unehrlich.
- **haben wir**: schon vorhanden, mit Hinweis, ob die Umsetzung mithält.

„Wir heute“ beruht auf `Apps/<App>/SOLL.md` und den Bildschirmfotos in `docs/screenshots/`. Die Muss-Funktionen
(mit ★) zählen für Kennzahl N5 in `docs/ERLEBNIS_KENNZAHLEN.md`.

## Stand der ersten Welle (2026-11-28)

N5 = Anteil der Muss-Funktionen der Nische, die unsere App heute ganz erfüllt (Stand der Soll-Konzepte und Fotos,
vor den laufenden Umsetzungsrunden).

| App | Verglichene Apps | N5 heute | Direkter Vergleich | Wichtigste Lücke | Freier Platz |
| --- | --- | --- | --- | --- | --- |
| Pfotencheck | 12 | 8 von 10 | VetGPT, Voyage (USA); in Deutschland keine | Profil mit Vorerkrankungen, Blatt für die Praxis | Dringlichkeit auf Deutsch, Notfall-Liste, Kontrollfoto |
| Handfest | 14 | 7 von 10 | Toolbox (USA), BauBudget, BauSmart | Angebot Posten für Posten prüfen, Annahmen zeigen | neutral für den Auftraggeber, Hilfen für Mieter |
| Restlos | 14 | 8 von 13 | Foodoholic, Restlos Glücklich | Rezepte in zwei Gruppen, Rezept-Güte messen | Vorrat ohne Tippen, Euro-Bilanz |
| Briefklar | 15 | 6 von 10 | Brief verstanden, Postklar, Amtwise | Angaben abdecken, Frist mit Rechenweg, Antwort als Brief | geprüfte Textbausteine, Beratungsstellen |
| Verkaufsklar | 12 | 6 von 11 | Vendoo, SellRaze, VintSnap | Antipp-Fragen zu Zustand und Mängeln, Preis nach Tempo | Kopier-Weg statt Einstellen, Antworten an Käufer |
| Wiederwert | 12 | 8 von 16 | Underpriced, SnapFlip, RKFY | Angaben berichtigen und neu rechnen, Urteil „Lohnt sich das?“ oben | Ausmist-Runde, Vinted, Preis nach Geduld |
| GainPlate | 11 | 5 von 11 | BULKR, MacroFactor | Ziel passt sich wöchentlich ans Gewicht an | Hilfe für Wenig-Esser |
| Formwerk | 13 | 5 von 12 | GainFrame, Vscale | Bezahlseite erst nach dem ersten Ergebnis | erst sehen, dann zahlen; Ehrlichkeit |
| Rotstift | 12 | 3 von 9 | GradeUp; für Eltern keine | Punkte ändern, Handschrift bestätigen, Namen abdecken | App für Eltern |
| Kartenwert | 14 | 3 von 12 | Collectr, PriceCharting, Dragon Shield | Laien-Urteil oben, Sprache der Karte erkennen, Preis-Herkunft ehrlich nennen | altes Album für Laien auf Deutsch |

Was sich durch alle zehn Nischen zieht, steht in `docs/ERKENNTNISSE.md`, Zeilen 14 bis 21.
