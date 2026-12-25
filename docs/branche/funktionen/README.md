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

## Stand der zweiten Welle (2026-11-28)

Sechs Apps sind schon gebaut (N5 wie oben). Bei den vierzehn anderen ist noch nichts gebaut; dort steht, wie viele
Muss-Funktionen das Soll-Konzept (`docs/soll/<App>.md`) abdeckt.

| App | Verglichene Apps | N5 heute | Direkter Vergleich | Wichtigste Lücke | Freier Platz |
| --- | --- | --- | --- | --- | --- |
| Menüwahl | 12 | 5 von 9 | Menu Order AI, MenuWizard (DE) | versteckte Allergene je Gericht, Karte für die Reise | Entscheidung statt Übersetzung |
| Wandklar | 13 | 7 von 9 | ein Dutzend gleicher Schimmel-Erkenner | „Soll ich jetzt lüften?“, Taupunkt | Mieter-Hilfe auf Deutsch, Verlauf |
| Fundwert | 14 | 9 von 11 | AntiqSnap, Curio; „Antiquitäten erkennen per Foto“ | einzelne Auswertung kaufen | zwei Preise, ehrliche Grenze |
| Haarbild | 14 | 8 von 10 | Hair Snap (geschrieben 2,0 bis 2,6) | Ergebnis vor der Bezahlseite | ehrliche Vorschau, Blatt für den Friseur |
| Rasenrat | 14 | 8 von 10 | RasenCoach (DE) | Kalender nach Ort und Wetter | Diagnose mit deutschem Mittel-Recht |
| Stilfaden | 14 | 10 von 12 | Cladwell, Acloset, Whering | Schrank füllen aus Outfit-Fotos | wenig Tippen, kein Konto |

| App (noch nicht gebaut) | Verglichene Apps | Im Soll abgedeckt | Direkter Vergleich | Ins Soll aufnehmen | Freier Platz |
| --- | --- | --- | --- | --- | --- |
| Bauchgefühl | 13 | 9 von 9 | Tagebuch-Apps; KI-Apps mit Bezahl-Ärger | Einmal-Kauf | Muster ohne Diagnose |
| Entdeckerfuchs | 10 | 8 von 8 | Seek (gratis, Maßstab) | muss mehr bieten als Seek | Familien-Entdeckerheft |
| Fangbuch | 14 | 9 von 10 | ALLE ANGELN, LogIT | Preis höchstens etwa 20 € im Jahr | Schonzeit und Maß je Bundesland |
| Farbsaison | 12 | 8 von 8 | viele, alle mit schlechtem Ruf | Einmal-Kauf | ehrliches „zwischen zwei Typen“ |
| Grünteller | 11 | 8 von 9 | GapPlate, MyNutriTracker (neu, gratis) | Lücken-Ansicht gratis | deutsche Lebensmittel, Foto |
| Habgut | 14 | 9 von 10 | Home Contents (6,99 € einmalig) | Sicherung gegen Datenverlust | Liste für die Versicherung |
| Haltungscheck | 12 | 7 von 8 | FormLens, FORMA | Video auf dem Gerät ist nicht mehr einzigartig | ein Hinweis statt zwanzig |
| Kaufradar | 12 | 7 von 8 | nur Verkäufer-Apps | „Neu etwa … €“ | Sicht des Käufers |
| Ketoblick | 13 | 8 von 9 | Carb Manager (Riese) | deutsche Produkte | Etikett statt Datenbank |
| Lächelcheck | 11 | 7 von 7 | Enamel (neu); Feld fast leer | spät bauen | Verlauf ohne Diagnose |
| Leichtraum | 10 | 7 von 8 | Clean AI, Zimmer aufräumen, Mopkin; Tody | Einmal-Kauf | 15-Minuten-Plan aus dem Foto |
| Möbelwert | 11 | 8 von 8 | Marcel; Antik-Apps aus Fundwert | eigene App oder Teil von Fundwert klären | behalten, herrichten oder verkaufen |
| Spurenfrei | 12 | 9 von 9 | SafeBite, Gluten Free Scanner, Ampelo | falsche Packungsseite erkennen | nie „sicher“, mehrere Profile |
| Zutatenklar | 12 | 8 von 9 | TagHalal (4.182 in DE), KosherScan | Strenge-Fragen, Einmal-Kauf | kein Urteil, Frage an den Hersteller |

Was sich durch die zweite Welle zieht, steht in `docs/ERKENNTNISSE.md`, Zeilen 22 bis 28.

## Vorlagen-Blätter (Stand 2026-11-28)

Jede App-Datei endet mit dem Abschnitt **„Vorlagen-Blatt“** (Messlatte Nr. 34, „beste Vorlage“): die drei Vorlagen
mit Begründung, der Ablauf der Hauptvorlage Bildschirm für Bildschirm, das Drumherum als Pflicht-Umfang, die
Nachteile, die wir weglassen, und die Übernahme-Liste für das Soll. Ohne eigenes Blatt: Verkaufsklar und Kaufradar
(stehen im Blatt von Wiederwert), Möbelwert (steht im Blatt von Fundwert).

Grenzen: Keine fremde App wurde installiert, es gab keine Videos. Abläufe stammen aus Store-Fotos, Store-Texten,
Versionshinweisen und Bewertungen; die Zahl der Tipper ist geschätzt. Vor dem Bau eines Ablaufs lohnt ein Blick in
die echte App auf einem iPhone.

| App | Hauptvorlage | Weitere Vorlagen |
| --- | --- | --- |
| Wiederwert | Vendly | Bidstitch, Flippr |
| Habgut | Home Contents | Retinelle, Under My Roof |
| Rotstift | GradeUp | ZipGrade, teachify |
| GainPlate | BULKR | MacroFactor, Yazio |
| Restlos | Foodoholic | FoodShiner, SuperCook |
| Formwerk | GainFrame | Progress, Body tracker |
| Briefklar | Postklar | Brief verstanden, DocuWhale |
| Handfest | BauSmart | Toolbox, BauBudget |
| Pfotencheck | FellAkte | VetGPT, Pawrate |
| Kartenwert | Collectr | Dragon Shield, PokéCardex |
| Menüwahl | Menu Order AI | MenuWizard, VikSchewa |
| Wandklar | Mold Finder AI | Lüften- und Taupunkt-Apps |
| Fundwert | Curio | Collectibles.com, Antiquitäten erkennen |
| Haarbild | Kera | Hair Snap, Hairly |
| Rasenrat | RasenCoach | Lawn Dominator, Yard Mastery |
| Stilfaden | Alta Daily | Whering, Indyx |
| Bauchgefühl | MamaCheck | SafeMom, PregnancyPlate |
| Entdeckerfuchs | Seek | BioSnap, Naturblick |
| Fangbuch | LogIT | ALLE ANGELN, AngelStratege |
| Farbsaison | Dressika (Umfang, nicht Güte) | Show My Colors |
| Grünteller | GapPlate | Foodnoms, Cronometer |
| Haltungscheck | FormLens | Sculptor, SetBuddy |
| Ketoblick | Carb Manager | Stupid Simple Keto, Senza |
| Lächelcheck | Enamel | Tooth Shade Scanner, Dental Monitoring |
| Leichtraum | Mopkin | Tody, Clean AI |
| Spurenfrei | Ampelo | SafeBite, ALLiCANEAT |
| Zutatenklar | TagHalal | Halal AI, KosherScan |
