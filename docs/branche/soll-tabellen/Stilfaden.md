# Soll-Tabelle: Stilfaden

Stand 2026-11-30 · erzeugt aus `daten/Stilfaden.txt` mit `qa/soll_tabellen.py` (nicht von Hand ändern).

**Nische:** Outfit fotografieren: freundliche Rückmeldung zur Kleidung, und der eigene Kleiderschrank füllt sich nebenbei

Das ist die am dichtesten besetzte Nische aller unserer Apps. Gut gelitten sind die ehrlichen Schrank-Apps, schlecht die „KI-Stylisten“ mit Bezahlseite nach dem Fragebogen. Die größte Klage im Feld ist die Fleißarbeit beim Anlegen des Schranks, die zweite sind Guthaben und Obergrenzen. Verglichen wird mit Alta Daily (beste Noten im Feld, Hauptvorlage), Whering (deutsch, Schrank-Zahlen, Wetter-Planer), Fits (aus Deutschland, Freistellen, Kalender), Indyx (Kosten pro Tragen, ruhige Oberfläche) und Acloset (Kauf-Check gegen den eigenen Schrank).

**Unser Preis:** Vorschlag: Monat 5,49 €, Jahr 29,99 €, 7 Tage kostenlos (etwa 10 bis 15 % unter GetWardrobe; fehlt in PREISE.md, im Steckbrief 5,99 € / 29,99 €) · **Geprüfte Punktzahl:** 80,7 von 100 (unabhängiger Prüfer, 30.11.), nicht einreichbar: kein gültiger Lauf für die Erkennung

Zeichen: ●●● vorbildlich · ●● vorhanden · ● schwach oder beklagt · – fehlt · k. A. nicht belegt.

## Vergleichs-Apps

| App | Markt | Bewertung | Preise | Warum |
|---|---|---|---|---|
| Alta Daily | international | 4,9 Sterne (21.346 USA), 4,9 (1.777 DE), geschrieben 4,8 / 4,4 | nicht auslesbar | Beste Noten; Outfits für heute, Schrank aus einem Outfit-Foto |
| Whering | Europa, auf Deutsch | 4,5 Sterne (1.598 DE), geschrieben 4,4 | gratis; Guthaben 2,99–11,99 € | Schrank-Zahlen, Wetter-Planer |
| Fits | Deutschland | 4,4 Sterne (1.877 DE), geschrieben 4,1 | Pro 9,99 / 24,99 / 44,99 €, Guthaben 1,99–79,99 € | Deutsch; Freistellen, Trage-Kalender |
| Indyx | international | 4,7 Sterne (144 DE), 4,8 (1.689 USA), geschrieben 4,7 | Monat 13,99 €, Jahr 84,99 € | Kosten pro Tragen, ruhige Oberfläche |
| Acloset | international, auf Deutsch | 4,4 Sterne (1.087 DE), geschrieben 2,9 | Monat 3,99–29,99 €, Jahr 29,99–179,99 €, dazu Guthaben | Kauf-Check gegen den eigenen Schrank |

## Design und Optik

| Unterkategorie | Merkmal | Alta Daily | Whering | Fits | Indyx | Acloset | Soll unsere App | Stand | Bemerkung |
|---|---|---|---|---|---|---|---|---|---|
| Erscheinungsbild | Ruhige, aufgeräumte Oberfläche | k. A. | ●● Gemeinschaft im Vordergrund | ● „zugemüllt“ nach Umbau | ●●● gelobt | ● voller geworden | Heute, Schrank, Bilanz; keine Gemeinschaft, keine Läden | **Umgesetzt** | Bilder „3-heute“, „5-schrank“ |
| Erscheinungsbild | Kombi als Bild aus eigenen Fotos | ●●● Teile lose nebeneinander | k. A. | ●●● schöne Collagen | k. A. | k. A. | Fotos der eigenen Teile oben in jeder Kombi-Karte | **Umgesetzt** | Bild „3-heute“ |
| Erscheinungsbild | Eigenes Gesicht (Farbe, Aufbau) | k. A. | k. A. | k. A. | ●●● | k. A. | Serifenschrift, getönter Hintergrund, eigener Aufbau | **Gebaut, Test offen** | Urteil von Niels am iPhone steht aus |
| Erscheinungsbild | Kopfzeile beim Scrollen ruhig | k. A. | k. A. | k. A. | k. A. | k. A. | Uhrzeit und Kopfknöpfe mit Hintergrund über den Fotos | **Teilweise** | Prüfer: wirkt beim Scrollen unruhig |
| Tonfall | Rückmeldung zur Kleidung, nie zum Körper, ohne Note | k. A. | k. A. | k. A. | ● schließt Menschen aus | k. A. | Drei Stufen mit „weil …“, kein Satz über Figur oder Gewicht | **Teilweise** | KI-Anweisung verbietet es; Testfotos verschiedener Figuren fehlen |

## Usability

| Unterkategorie | Merkmal | Alta Daily | Whering | Fits | Indyx | Acloset | Soll unsere App | Stand | Bemerkung |
|---|---|---|---|---|---|---|---|---|---|
| Einstieg | Nutzen ab dem ersten Foto, ohne Schrank anzulegen | ●● | k. A. | k. A. | k. A. | k. A. | Erstes Outfit-Foto ergibt Rückmeldung | **Umgesetzt** | Erstes Ergebnis im Bild ist noch ein Beispiel |
| Einstieg | Ohne Konto | ● Konto | k. A. | ● Daten weg | k. A. | k. A. | Kein Konto | **Umgesetzt** |  |
| Einstieg | Deutsch | – | ●●● | ●●● | – | ●● | Deutsch und Englisch | **Umgesetzt** |  |
| Einstieg | Start-Auswahl „Das trage ich oft“ | k. A. | k. A. | k. A. | k. A. | k. A. | Häufige Teile antippen, Schrank ist sofort gefüllt | **Umgesetzt** | Test |
| Alltag | Outfits für heute stehen schon auf dem Start | ●●● 0 bis 1 Tipper | ●● | k. A. | k. A. | k. A. | Drei Vorschläge nach Anlass und Wetter auf „Heute“ | **Umgesetzt** | Bild „3-heute“ |
| Alltag | Ein Teil in der Kombi tauschen | ●●● je Art wischen | k. A. | k. A. | k. A. | k. A. | Zeile antippen, andere Teile derselben Art, beste zuerst | **Umgesetzt** | Bild „3c-tauschen“, Test |
| Alltag | Eigene Kombi von Hand bauen | k. A. | k. A. | k. A. | ●●● Outfit-Tafeln | k. A. | „Kombi bauen“, je Art ein Teil | **Umgesetzt** | Bild „3b-kombi-bauen“ |
| Alltag | Wunsch in einem Satz („Feier am Samstag“) | ●●● | k. A. | k. A. | k. A. | k. A. | Satz tippen, Vorschläge aus dem Schrank | **Geplant** | Übernahme-Liste Nr. 2; nicht gebaut, heute Anlass und Wetter zum Antippen |

## Technik, Tempo, Verlässlichkeit

| Unterkategorie | Merkmal | Alta Daily | Whering | Fits | Indyx | Acloset | Soll unsere App | Stand | Bemerkung |
|---|---|---|---|---|---|---|---|---|---|
| Erkennung | Teile aus dem Outfit-Foto richtig erkannt | k. A. | k. A. | ●●● Freistellen gelobt | ●●● „unordentliche Fotos reichen“ | k. A. | Art und Farbe stimmen, unsichere Teile mit „Prüfen“ | **Teilweise** | Kein gültiger Lauf seit der letzten Änderung der KI-Anweisung |
| Erkennung | Teil wiedererkennen statt doppelt anlegen | k. A. | k. A. | k. A. | k. A. | k. A. | Bekanntes Teil zählt nur als getragen; Doppelte zusammenlegen | **Teilweise** | Sieben Testfotos ohne Doppelte nicht gemessen |
| Erkennung | Unsicher bleibt überall unsicher | k. A. | k. A. | k. A. | k. A. | k. A. | „Prüfen“ in Schrank, Heute, Bilanz und Export, bis bestätigt | **Umgesetzt** | Test |
| Erkennung | Ergebnis in Sekunden | k. A. | k. A. | k. A. | k. A. | k. A. | Rückmeldung in wenigen Sekunden | **Gebaut, Test offen** | Am echten iPhone nicht gemessen |
| Daten | Kein Datenverlust, Sicherung frei | k. A. | k. A. | ● alle Outfits weg | k. A. | k. A. | Sicherung als Datei mit Fotos, Einlesen ohne Doppelte, ohne Abo | **Umgesetzt** | Test |
| Daten | Nur Datenblatt-Felder gehen an die KI | k. A. | k. A. | k. A. | ● liest das Postfach | k. A. | Abfang-Test vergleicht jede Anfrage mit dem Datenblatt; Kauf-Check ohne Preise | **Umgesetzt** | Test |
| Daten | Alle Daten löschen mit einem Knopf | k. A. | k. A. | k. A. | k. A. | k. A. | Löscht Schrank, Fotos, Kalender, Pläne | **Umgesetzt** |  |

## Funktionsumfang

| Unterkategorie | Merkmal | Alta Daily | Whering | Fits | Indyx | Acloset | Soll unsere App | Stand | Bemerkung |
|---|---|---|---|---|---|---|---|---|---|
| Schrank füllen | Mehrere Teile aus einem Outfit-Foto | ●● | k. A. | k. A. | k. A. | k. A. | „Erkannte Teile“, ein Knopf legt alle an | **Umgesetzt** | Vorbild Cladwell |
| Schrank füllen | Teil einzeln fotografieren, Hintergrund weg | k. A. | ●● | ●●● | k. A. | ●● | Freistellen auf dem iPhone, Rückfall auf das Foto | **Umgesetzt** |  |
| Schrank füllen | Serie fotografieren (Kamera bleibt offen) | k. A. | k. A. | k. A. | k. A. | k. A. | Art vorwählen, Teil für Teil, nichts wird übertragen | **Umgesetzt** | Bild „5b-serie“ |
| Schrank füllen | Schrank mit Filtern, Sortierung und Suche | ●● | ●● | k. A. | ●● | k. A. | Nach Art filtern, sortieren, nach Namen suchen | **Teilweise** | Filter nach Art und Sortierung da; Suche nach Namen fehlt, neu aufgenommen |
| Schrank füllen | Keine Obergrenze, kein Guthaben | k. A. | ● Guthaben | ● „ruiniert es“ | k. A. | ● Guthaben | Schrank unbegrenzt, Gratis-Grenze nur bei neuen KI-Rückmeldungen | **Umgesetzt** |  |
| Schrank füllen | Teile aus dem Netz oder aus Kauf-Mails holen | ●● Belege weiterleiten | ●● | k. A. | ●●● liest das Postfach | ●● | Bewusst nicht: Zugriff aufs Postfach passt nicht zum Datenschutz | **Bewusst nicht** |  |
| Anziehen | Vorschläge nur aus eigenen Teilen | ●●● | ●●● | k. A. | k. A. | k. A. | Nur Schrankteile; fehlt etwas, steht es als Lücke ohne Kauftipp | **Umgesetzt** | Test |
| Anziehen | Nach Anlass und Wetter | ●●● Wetter oben | ●●● Wetter-Planer | k. A. | k. A. | k. A. | Anlass und Wetter wählen | **Umgesetzt** | Wetter wird gewählt, nicht abgerufen; reicht laut Funktionsvergleich |
| Anziehen | Grund zu jedem Vorschlag | k. A. | k. A. | k. A. | k. A. | k. A. | Jeder Vorschlag mit „weil …“ | **Umgesetzt** | Test |
| Anziehen | Abwechslung („nicht schon wieder“) | k. A. | k. A. | k. A. | k. A. | k. A. | Teile der letzten zwei Tage nach hinten, lange Ungetragenes nach vorn | **Umgesetzt** | Test |
| Anziehen | Outfit für morgen vormerken | ●● | ●● | k. A. | k. A. | k. A. | Morgens mit einem Tipp tragen | **Umgesetzt** | Test |
| Anziehen | Wochenplan | ●● Wochenleiste | ●●● | k. A. | k. A. | k. A. | Sieben Tage, Anlass je Tag, kein gleiches Oberteil an Folgetagen | **Umgesetzt** | Test |
| Anziehen | Reise packen | ●● Reiseziel, Koffer | k. A. | k. A. | k. A. | k. A. | Tage und Anlässe, Packliste aus eigenen Teilen, teilen | **Umgesetzt** | Test |
| Anziehen | Kauf-Check: lohnt sich das Teil? | k. A. | k. A. | k. A. | k. A. | ●●● Bericht gegen den Schrank | Foto des Teils, passt zu wie vielen eigenen Teilen | **Umgesetzt** | Test |
| Anziehen | Nachfragen zum Ergebnis | k. A. | k. A. | k. A. | k. A. | k. A. | „Was würdest du tauschen?“, drei je Foto, kostet keinen Check | **Umgesetzt** |  |
| Anziehen | Ergebnis korrigieren und neu auswerten | k. A. | k. A. | k. A. | k. A. | k. A. | Teil berichtigen, KI wertet neu aus | **Umgesetzt** | Test |
| Anziehen | Anprobe an der eigenen Figur | ● „sieht mir nicht ähnlich“ | k. A. | k. A. | k. A. | k. A. | Bewusst nicht: wirkt fremd | **Bewusst nicht** |  |
| Anziehen | Körpertyp, Farbtyp aus dem Selfie | k. A. | k. A. | k. A. | k. A. | k. A. | Bewusst nicht: verletzend; Farbtyp kommt aus Farbsaison | **Bewusst nicht** |  |
| Anziehen | Wunschliste (Teile, die man haben möchte) | ●● | ●● | k. A. | k. A. | k. A. | Gewünschte Teile merken, Kauf-Check daraus starten | **Neu aufgenommen** | Bisher nicht geplant, neu aufgenommen |
| Zahlen | Kosten pro Tragen | k. A. | ●●● | k. A. | ●●● | k. A. | Kaufpreis je Teil, Kosten pro Tragen, Ziel 30-mal | **Umgesetzt** | Test |
| Zahlen | Meistgetragen und lange nicht getragen | ●●● | ●●● „75 % gebraucht gekauft“ | k. A. | ●● | k. A. | Lieblinge, „seit 90 Tagen nicht getragen“, Filter dazu | **Umgesetzt** | Bild „6-bilanz“ |
| Zahlen | Eine Zahl zum Erzählen | k. A. | ●●● | k. A. | k. A. | k. A. | „Du trägst 18 von 60 Teilen regelmäßig“, teilbar | **Umgesetzt** |  |
| Zahlen | Trage-Kalender mit Serie | ●●● Monats-Raster, Serie | ●● | ●●● „Fitcheck Kalender“ | ●● | k. A. | Monatsansicht in der Bilanz, Kombi unter dem Tag, Serie | **Umgesetzt** | Test |

## Drumherum

| Unterkategorie | Merkmal | Alta Daily | Whering | Fits | Indyx | Acloset | Soll unsere App | Stand | Bemerkung |
|---|---|---|---|---|---|---|---|---|---|
| Erinnern und Weitergeben | Morgen-Erinnerung | k. A. | k. A. | k. A. | k. A. | k. A. | Erinnerung um 7:15, im Profil abschaltbar | **Gebaut, Test offen** | Mitteilungen nur am iPhone prüfbar |
| Erinnern und Weitergeben | Kleines Fenster auf dem Startbildschirm (Widget) | ●● Outfit des Tages | k. A. | k. A. | k. A. | k. A. | Kleines Fenster mit der Kombi für heute | **Neu aufgenommen** | Bisher nicht geplant, neu aufgenommen |
| Erinnern und Weitergeben | Kombi als Bild teilen | k. A. | k. A. | ●●● Collage | ●● | k. A. | Collage auf dem iPhone, Teilen | **Gebaut, Test offen** | Teilen an andere Apps nur am iPhone prüfbar |
| Erinnern und Weitergeben | Freunde um Rat fragen (Kombi oder Schrank zeigen) | k. A. | ●● | k. A. | ●● | k. A. | Kombi als Bild mit einer Frage teilen, ohne Gemeinschaft in der App | **Neu aufgenommen** | Bisher nicht geplant, neu aufgenommen; niedrige Priorität |
| Erinnern und Weitergeben | Schrank als Tabelle exportieren | k. A. | k. A. | k. A. | k. A. | k. A. | Tabelle mit Spalte „Erkennung“ | **Umgesetzt** | Test |
| Erinnern und Weitergeben | Gemeinschaft, Läden, Kauf-Tipps | ●● Kauf-Empfehlungen | ●● | ●● | ● bezahlte Beratung | ●● | Bewusst nicht: lenkt vom eigenen Schrank ab | **Bewusst nicht** |  |
| Erinnern und Weitergeben | Palette aus Farbsaison übernehmen | k. A. | k. A. | k. A. | k. A. | k. A. | Farbtyp und Palette fließen in die Vorschläge | **Geplant** | Kommt mit dem Familien-Baustein (Champion Stilfaden) |

## Preis und Bezahlmodell

| Unterkategorie | Merkmal | Alta Daily | Whering | Fits | Indyx | Acloset | Soll unsere App | Stand | Bemerkung |
|---|---|---|---|---|---|---|---|---|---|
| Preis | Preis im Monat | nicht auslesbar | gratis, Guthaben | Pro ab 9,99 € | 13,99 € | 3,99–29,99 € | 5,49 € (Vorschlag) | **Geplant** | Fehlt in PREISE.md; Steckbrief nennt 5,99 €; bei Apple noch nicht angelegt |
| Preis | Preis im Jahr | nicht auslesbar | gratis, Guthaben | bis 44,99 € | 84,99 € | 29,99–179,99 € | 29,99 € (Vorschlag) | **Geplant** |  |
| Fairness | Kostenlos testen | k. A. | k. A. | k. A. | k. A. | k. A. | 7 Tage kostenlos, Abbuchungstag als Datum | **Umgesetzt** |  |
| Fairness | Kein Guthaben, kein Wochenabo; Schrank ohne Abo lesbar | k. A. | ●● Guthaben | ● Guthaben | ●● | ● Guthaben und Abo | Nur Monat und Jahr, Schrank, Sicherung und Export immer frei | **Umgesetzt** |  |

## Nischen-Zusatznutzen (das rechtfertigt die Spezialisierung)

| Unterkategorie | Merkmal | Alta Daily | Whering | Fits | Indyx | Acloset | Soll unsere App | Stand | Bemerkung |
|---|---|---|---|---|---|---|---|---|---|
| Erst der Nutzen, dann der Schrank | Schrank füllt sich nebenbei aus Outfit-Fotos | ●● | – | – | ● | – | Nach einer Woche sind die meistgetragenen Teile drin | **Teilweise** | Wiedererkennen nicht gemessen |
| Erst der Nutzen, dann der Schrank | Lücken statt Kauf-Tipps | ● Kauf-Empfehlungen | – | – | – | ● | „Dir fehlt eine helle Jacke“, ohne Laden-Link | **Umgesetzt** |  |
| Erst der Nutzen, dann der Schrank | Kein Konto, keine Obergrenze, Sicherung frei | – | ● | – | ● | – | Alles drei zusammen | **Umgesetzt** |  |
| Erst der Nutzen, dann der Schrank | Schneller als ein neuer Chat mit ChatGPT | – | – | – | – | – | Schrank, Kalender und frühere Kombis sind gemerkt | **Umgesetzt** | Direktvergleich mit ChatGPT ruht bis vor dem Einreichen |

## Widersprüche und Auswahl

- Schrank aus Kauf-Mails (Indyx, Alta) gegen Datenschutz: Zugriff aufs Postfach lassen wir weg. Dafür füllt sich der Schrank aus Outfit-Fotos und einer Serien-Aufnahme.
- Gemeinschaft und Kauf-Empfehlungen (Whering, Alta) gegen Ruhe: Wir zeigen Lücken ohne Laden-Link und teilen nur über das System-Menü.
- Gratis mit Guthaben (Whering, Fits) gegen ehrlichen Preis: Kein Guthaben. Schrank, Sicherung und Export bleiben frei, nur neue KI-Rückmeldungen brauchen nach drei Checks das Abo.
- Wetter automatisch abrufen (Alta) gegen Datenschutz: Das Wetter wird gewählt, nicht über den Standort geholt.
