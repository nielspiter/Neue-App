# Soll-Tabelle: Bauchgefühl

Stand 2026-11-30 · erzeugt aus `daten/Bauchgefuehl.txt` mit `qa/soll_tabellen.py` (nicht von Hand ändern).

**Nische:** Schwanger: Darf ich das essen? Foto vom Gericht, von der Packung, vom Etikett oder von der Speisekarte

Es gibt viele kleine Prüf-Apps für Schwangere, aber keine eingeführte; die größte hat in den USA 301 Bewertungen, in Deutschland hat keine mehr als ein paar. Überall ärgert, dass man für die Auskunft selbst zahlen soll und dass die Verbotslisten übertrieben sind. Verglichen wird mit der einzigen deutschen App mit genau unserer Aufgabe (MamaCheck), der größten reinen Prüf-App (Pregnancy Safe Food), der App mit der tiefsten Begründung und „mehr als Essen“ (SafeMom), dem Vorbild für „Zutaten erst bestätigen“ (PregnancyPlate) und dem Vorbild für „Quelle je Urteil“ (Prenascan).

**Unser Preis:** Vorschlag laut Datenblatt der App: Monat 5,99 €, Jahr 29,99 €, 7 Tage kostenlos (fehlt in PREISE.md; 10 % unter MamaCheck wären 2,69 € im Monat; Einmalpreis 19,99–24,99 € liegt Niels vor) · **Geprüfte Punktzahl:** 65,5 von 100 (unabhängiger Prüfer, 28.11., Fassung 3.0), gesperrt bis zum Lauf mit Fallen-Fotos (roher Fisch, Rohmilch, rohes Ei)

Zeichen: ●●● vorbildlich · ●● vorhanden · ● schwach oder beklagt · – fehlt · k. A. nicht belegt.

## Vergleichs-Apps

| App | Markt | Bewertung | Preise | Warum |
|---|---|---|---|---|
| MamaCheck | Deutschland | 4,8 Sterne (4 DE) | Monat 2,99 €, einmalig 19,99 € | Einzige deutsche App mit unserer Aufgabe, Hauptvorlage |
| Pregnancy Safe Food | USA | 4,7 Sterne (301 USA), geschrieben 1,8 | Monat 6,99–9,99 $, einmalig 44,99–49,99 $ | Größte reine Prüf-App |
| SafeMom | USA / Deutschland | 4,7 Sterne (116 USA) | Monat 9,99–14,99 €, Jahr 59,99–79,99 € | Zutat markiert, auch Kosmetik und Mittel |
| PregnancyPlate | USA | 4,4 Sterne (82 USA), geschrieben 2,5 | Monat 9,99 €, Schwangerschaft 39,99 € | Zutaten vor dem Urteil bestätigen |
| Prenascan | USA | 4,9 Sterne (10 USA) | Woche 5,99 €, Jahr 39,99 €, einmalig 79,99 € | Quelle und Grund je Zutat |

## Design und Optik

| Unterkategorie | Merkmal | MamaCheck | Pregnancy Safe Food | SafeMom | PregnancyPlate | Prenascan | Soll unsere App | Stand | Bemerkung |
|---|---|---|---|---|---|---|---|---|---|
| Erscheinungsbild | Ruhig, warm, nicht verspielt | k. A. | k. A. | k. A. | k. A. | k. A. | Rosé und Apricot, Ampel klar getrennt | **Gebaut, Test offen** | Dunkle Ansicht und „Heute“ nicht am neuen Stand belegt; Urteil von Niels steht aus |
| Erscheinungsbild | Urteil in Worten, nie „sicher“ | ● „sicher“ als Urteil | k. A. | ●● drei Stufen | k. A. | ●●● vier Stufen | „Passt“, „In Maßen“ oder „Je nachdem“, „Lieber nicht“; das Wort „sicher“ kommt nicht vor | **Umgesetzt** |  |
| Tonfall | Beruhigend statt Verbotsliste | k. A. | k. A. | k. A. | k. A. | k. A. | Gelb mit Frage statt Verbot; nie Angst machen | **Umgesetzt** |  |

## Usability

| Unterkategorie | Merkmal | MamaCheck | Pregnancy Safe Food | SafeMom | PregnancyPlate | Prenascan | Soll unsere App | Stand | Bemerkung |
|---|---|---|---|---|---|---|---|---|---|
| Einstieg | Auskunft ohne Bezahlen | ●● 3 einfache Prüfungen am Tag | ● Gratis-Scans gestrichen | k. A. | k. A. | k. A. | 3 Foto-Prüfungen, Liste und Koffein-Zähler immer frei | **Umgesetzt** |  |
| Einstieg | Ohne Konto | k. A. | k. A. | k. A. | k. A. | k. A. | Kein Konto | **Umgesetzt** |  |
| Einstieg | Deutsch | ●●● | – | ●● | – | – | Deutsch und Englisch, Texte von Hand | **Umgesetzt** |  |
| Einstieg | Woche einmal eintragen | – | k. A. | k. A. | k. A. | ●● | Woche oder Termin im Fragebogen, danach rechnet die App weiter | **Umgesetzt** | Mit Bild belegt |
| Ablauf | Ein Foto-Knopf für Teller, Packung, Speisekarte | ●●● vier Einstiege | k. A. | ●●● drei Wege | ●● | ●● | Ein runder Knopf, die App erkennt die Art | **Umgesetzt** |  |
| Ablauf | Wenige Tipper bis zur Antwort | ●●● 1–3 | k. A. | k. A. | k. A. | k. A. | Höchstens 3 Tipper: Knopf, Auslöser, „Ja, stimmt“ | **Teilweise** | Am Gerät nicht gezählt |
| Ablauf | Zutaten vor dem Urteil bestätigen | – | k. A. | k. A. | ●●● | k. A. | „Stimmen die Zutaten?“, dann erst die Ampel | **Umgesetzt** | Mit Bild belegt |

## Technik, Tempo, Verlässlichkeit

| Unterkategorie | Merkmal | MamaCheck | Pregnancy Safe Food | SafeMom | PregnancyPlate | Prenascan | Soll unsere App | Stand | Bemerkung |
|---|---|---|---|---|---|---|---|---|---|
| Auswertung | Ergebnis in Sekunden | k. A. | k. A. | k. A. | k. A. | k. A. | Ampel in wenigen Sekunden | **Gebaut, Test offen** | Am echten iPhone nicht gemessen |
| Auswertung | Urteil stimmt, nie Entwarnung bei Rohem | k. A. | k. A. | ● „meiste Produkte nicht erkannt“ | ● Scanner geht nicht | k. A. | Rohmilch, roher Fisch, rohes Ei nie grün; feste Tabelle setzt die Mindeststufe | **Teilweise** | Lauf mit Fallen-Fotos fehlt; Modellwahl vor dem Einreichen |
| Auswertung | Unlesbares Etikett gibt kein Urteil | k. A. | k. A. | k. A. | k. A. | k. A. | „Nicht lesbar“, kein Raten | **Umgesetzt** | Mit Test belegt |
| Auswertung | Gelesenen Text zeigen und berichtigen | k. A. | k. A. | k. A. | ●●● | k. A. | Zutatenliste im Text ändern, dasselbe Foto neu auswerten, kostet nichts | **Umgesetzt** |  |
| Daten | Daten nur auf dem iPhone | k. A. | k. A. | k. A. | k. A. | k. A. | Woche, Verlauf, Koffein bleiben lokal | **Umgesetzt** |  |
| Daten | Liste ohne Netz | k. A. | k. A. | k. A. | k. A. | k. A. | Lebensmittel-Liste liegt auf dem iPhone | **Umgesetzt** |  |

## Funktionsumfang

| Unterkategorie | Merkmal | MamaCheck | Pregnancy Safe Food | SafeMom | PregnancyPlate | Prenascan | Soll unsere App | Stand | Bemerkung |
|---|---|---|---|---|---|---|---|---|---|
| Prüfen | Urteil in Stufen mit Grund je Zutat | ●● | k. A. | ●●● Zutat markiert | k. A. | ●●● bis zur einzelnen Zutat | Strengste Zutat zuerst, mit Grund und Namen des Risikos | **Umgesetzt** | Mit Test belegt |
| Prüfen | Quelle und Stand je Aussage | – | k. A. | k. A. | k. A. | ●●● EFSA, FDA, WHO | Deutsche Empfehlung mit Stand und Prüfdatum je Eintrag | **Teilweise** | Quelle steht da, ist aber nicht antippbar; Quellen von 2015 und 2018, fachlich nicht gegengelesen |
| Prüfen | Bessere Wahl im Ergebnis | ●●● | k. A. | k. A. | k. A. | k. A. | Je Zutat ein Satz, wie es sicherer geht oder was stattdessen | **Umgesetzt** |  |
| Prüfen | „Worauf du achten solltest“ | ●●● | k. A. | k. A. | k. A. | k. A. | Gelb mit der einen Frage, die sofort Grün oder Rot ergibt | **Umgesetzt** |  |
| Prüfen | Gericht fotografieren | ● nur bezahlt | k. A. | k. A. | ●●● | k. A. | Teller-Foto, ohne vorzutäuschen, man sehe die Garstufe | **Umgesetzt** |  |
| Prüfen | Etikett oder Zutatenliste fotografieren | ●● | k. A. | ●●● | ● | ●● | Foto der Zutatenliste, gelesener Text sichtbar | **Umgesetzt** |  |
| Prüfen | Strichcode scannen | ●●● | k. A. | ●●● | ● | ●● | Bewusst nicht: braucht fremde Datenbank, deutsche Abdeckung unsicher | **Bewusst nicht** |  |
| Prüfen | Speisekarte als Liste mit Punkt je Gericht | ●●● | k. A. | k. A. | k. A. | k. A. | Bis zu acht Gerichte mit Ampel, dazu die Frage an die Bedienung | **Umgesetzt** |  |
| Prüfen | Suche nach Name, gratis | ●● von Hand | ● alles kostet | k. A. | k. A. | k. A. | Lebensmittel-Liste mit Suche, ohne Netz | **Teilweise** | 89 Einträge statt der geplanten 400 |
| Prüfen | Ohne Foto: Gericht und Zutaten eintippen | ●● Produkt und Zutaten | k. A. | k. A. | k. A. | k. A. | Name und Zutaten eintippen, die App prüft wie beim Foto | **Neu aufgenommen** | Bisher nicht geplant; heute nur Suche in der festen Liste |
| Prüfen | Nachfrage zum Ergebnis („und durchgebraten?“) | k. A. | k. A. | k. A. | k. A. | k. A. | Eine Nachfrage mit Bezug zum Ergebnis | **Geplant** | Im Vorlagen-Blatt geplant; braucht einen Baustein im Kern |
| Schwangerschaft | Nach Woche und Drittel anpassen | – | k. A. | k. A. | k. A. | ●● | Woche geht in die Auswertung, Tipps je Drittel | **Umgesetzt** | Mit Test belegt |
| Schwangerschaft | Toxoplasmose-Status berücksichtigen | k. A. | k. A. | k. A. | k. A. | k. A. | Einmal fragen, Urteil passt sich an | **Umgesetzt** |  |
| Schwangerschaft | Koffein-Zähler mit Tagesrest | – | – | – | – | – | Zählt Kaffee, Tee, Cola; sagt, wie viel heute noch geht | **Teilweise** | Prüfdatum der Quelle im Zähler fehlt |
| Schwangerschaft | Folsäure und Jod abhaken, Erinnerung | k. A. | k. A. | k. A. | k. A. | k. A. | Täglich abhaken, Erinnerung zur Wunschzeit | **Umgesetzt** |  |
| Schwangerschaft | Kosmetik und Nahrungsergänzung prüfen | – | ●● | ●● | k. A. | k. A. | Kosmetik später; Nahrungsergänzung nicht | **Geplant** | In funktionen/Bauchgefuehl.md als „später“ vermerkt |
| Schwangerschaft | Medikamente prüfen | k. A. | ●● | ●● rezeptfreie Mittel | k. A. | k. A. | Bewusst nicht: immer Ärztin oder Apotheke; das steht sichtbar da | **Bewusst nicht** |  |
| Schwangerschaft | Nährstoffe zählen (Folsäure, Eisen, DHA) | k. A. | k. A. | k. A. | ● DHA zählt falsch | k. A. | Bewusst nicht: anderes Produkt | **Bewusst nicht** |  |
| Schwangerschaft | Wochen-Begleiter, Bauchfotos, Tritte | k. A. | ●● | k. A. | ●● | k. A. | Bewusst nicht: dafür gibt es große Apps | **Bewusst nicht** |  |

## Drumherum

| Unterkategorie | Merkmal | MamaCheck | Pregnancy Safe Food | SafeMom | PregnancyPlate | Prenascan | Soll unsere App | Stand | Bemerkung |
|---|---|---|---|---|---|---|---|---|---|
| Verlauf und Weitergeben | Verlauf aller Prüfungen | ●●● „Meine Checks“ | ●● | ●● | k. A. | k. A. | Verlauf mit Filter, ohne Netz lesbar | **Umgesetzt** |  |
| Verlauf und Weitergeben | Merkliste für Restaurant und Einkauf | – | k. A. | – | k. A. | k. A. | „Für später merken“ aus Ergebnis und Liste | **Geplant** | In funktionen/Bauchgefuehl.md als eigenes Obendrauf geplant, nicht gebaut |
| Verlauf und Weitergeben | Ergebnis teilen | – | k. A. | – | k. A. | k. A. | Text an Partner oder Hebamme | **Gebaut, Test offen** | Teilen-Knopf gebaut; Übergabe an andere Apps nur am iPhone prüfbar |
| Verlauf und Weitergeben | Verlauf als Text weitergeben | k. A. | k. A. | k. A. | k. A. | k. A. | Ganzer Verlauf als Text, ohne Fotos | **Gebaut, Test offen** | Gebaut; Übergabe an andere Apps nur am iPhone prüfbar |

## Preis und Bezahlmodell

| Unterkategorie | Merkmal | MamaCheck | Pregnancy Safe Food | SafeMom | PregnancyPlate | Prenascan | Soll unsere App | Stand | Bemerkung |
|---|---|---|---|---|---|---|---|---|---|
| Preis | Preis im Monat | 2,99 € | 6,99–9,99 $ | 9,99–14,99 € | 9,99 € | – (Woche 5,99 €) | Vorschlag 5,99 € | **Gebaut, Test offen** | Nicht in PREISE.md; bei Apple prüfen |
| Preis | Preis im Jahr | einmalig 19,99 € | einmalig 44,99–49,99 $ | 59,99–79,99 € | Schwangerschaft 39,99 € | 39,99 € | Vorschlag 29,99 € | **Gebaut, Test offen** | Teurer als MamaCheck; Niels entscheidet |
| Fairness | Kostenlos testen, Abbuchungstag sichtbar | k. A. | k. A. | k. A. | k. A. | k. A. | 7 Tage kostenlos, Datum der ersten Abbuchung | **Umgesetzt** |  |
| Fairness | Preis für die Dauer der Schwangerschaft | ●●● einmalig 19,99 € | ● viele Stufen | – | ●● 39,99 € | ●● einmalig | Einmal zahlen für die ganze Schwangerschaft | **Geplant** | Im Soll gewünscht, Kern kann noch keinen Einmalkauf; Niels entscheidet |
| Fairness | Kein Wochenabo, wenige Stufen | ●●● | k. A. | ● vier Preise | ● „cash grab“ | – Wochenabo | Zwei Stufen, kein Wochenabo | **Umgesetzt** |  |
| Fairness | Gratis-Umfang fest zugesagt | ●● | – nachträglich gestrichen | k. A. | k. A. | k. A. | Liste, Koffein, Erinnerung und Verlauf bleiben frei | **Teilweise** | Bezahlseite sagt noch nicht, was davon gratis ist |

## Schutz

| Unterkategorie | Merkmal | MamaCheck | Pregnancy Safe Food | SafeMom | PregnancyPlate | Prenascan | Soll unsere App | Stand | Bemerkung |
|---|---|---|---|---|---|---|---|---|---|
| Verantwortung | „Ersetzt nicht Hebamme oder Ärztin“ im Ergebnis | ●●● Kasten im Ergebnis | k. A. | k. A. | ●● | k. A. | Hinweis im Ergebnis selbst, Fehler melden | **Umgesetzt** |  |
| Verantwortung | Alkohol immer „lieber nicht“ | k. A. | k. A. | k. A. | k. A. | k. A. | Keine Menge gilt als unbedenklich | **Umgesetzt** | Mit Test belegt |
| Verantwortung | Fachliche Prüfung der Liste | k. A. | k. A. | k. A. | k. A. | k. A. | Hebamme oder Ernährungsberatung liest die Liste einmal gegen | **Neu aufgenommen** | Bisher nicht geplant; kostet Geld, Niels entscheidet |

## Nischen-Zusatznutzen (das rechtfertigt die Spezialisierung)

| Unterkategorie | Merkmal | MamaCheck | Pregnancy Safe Food | SafeMom | PregnancyPlate | Prenascan | Soll unsere App | Stand | Bemerkung |
|---|---|---|---|---|---|---|---|---|---|
| Was ChatGPT oder ein allgemeiner Scanner nicht bietet | Gelb mit der einen entscheidenden Frage | – | – | – | – | – | „Steht ‚pasteurisiert‘ drauf?“ ergibt sofort Grün oder Rot | **Umgesetzt** | Mit Test belegt |
| Was ChatGPT oder ein allgemeiner Scanner nicht bietet | „In Maßen“ bei Mengen-Risiken | – | – | – | – | ●● vierte Stufe | Koffein, Quecksilber, Vitamin A, Kräuter, Süßstoff | **Umgesetzt** |  |
| Was ChatGPT oder ein allgemeiner Scanner nicht bietet | Deutsche Empfehlungen mit Prüfdatum | – | – | – | – | – US und EU | Deutsche Quellen, „zu prüfen bis Ende 2027“ | **Teilweise** | Quellen alt, fachliche Gegenlesung fehlt |
| Was ChatGPT oder ein allgemeiner Scanner nicht bietet | Speisekarte mit fertiger Frage an die Bedienung | – | – | – | – | – | „Frag, ob der Käse aus pasteurisierter Milch ist“ | **Umgesetzt** |  |
| Was ChatGPT oder ein allgemeiner Scanner nicht bietet | Schneller als ein neuer Chat | – | – | – | – | – | Woche, Toxoplasmose, Koffein des Tages sind gemerkt | **Umgesetzt** |  |

## Widersprüche und Auswahl

- Strichcode-Datenbank (MamaCheck, SafeMom) gegen Verlässlichkeit: Ohne gute deutsche Datenbank gäbe es viele „nicht erkannt“. Das Foto der Zutatenliste deckt denselben Zweck.
- Kosmetik und Mittel prüfen (SafeMom, Pregnancy Safe Food) gegen Verantwortung: Medikamente nie, Kosmetik vielleicht später; das sagen wir offen.
- Einmalpreis für die Schwangerschaft (MamaCheck, PregnancyPlate) gegen Abo-Vorgabe: Niels hat 7 Tage gratis und Abo vorgegeben; der Einmalpreis liegt ihm vor.
- Vier Farben (Prenascan) gegen klare Ampel: Drei Farben; Gelb heißt bei Mengen-Risiken „In Maßen“.
