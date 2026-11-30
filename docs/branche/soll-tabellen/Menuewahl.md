# Soll-Tabelle: Menüwahl

Stand 2026-11-30 · erzeugt aus `daten/Menuewahl.txt` mit `qa/soll_tabellen.py` (nicht von Hand ändern).

**Nische:** Speisekarte fotografieren: drei passende Gerichte zum eigenen Ziel, „lieber nicht“, Bestell-Tipps und ein Satz für die Bedienung, auch bei Allergien und im Ausland

Die Nische ist jung und winzig: Kein Konkurrent hat in Deutschland mehr als 20 Bewertungen, Sterne beweisen hier wenig. Der direkte Gegner ist Menu Order AI (USA, Karte fotografieren, drei Empfehlungen, Bestell-Kniffe, nur Englisch). In Deutschland gibt es MenuWizard (Restaurants in der Nähe mit Passung) und eine Gruppe von Karten-Übersetzern, die erklären, aber nichts empfehlen. Verglichen wird mit dem direkten Gegner (Menu Order AI), der deutschen Restaurant-App (MenuWizard), der deutschen App mit den besten Allergie-Ideen (VikSchewa), dem bestbewerteten deutschen Karten-Übersetzer (Speisekarten Übersetzer App) und der App mit den meisten Einschränkungen (Nellie). Der eigentliche Gegner im Alltag ist ChatGPT mit einem Foto der Karte.

**Unser Preis:** Vorschlag Monat 5,99 €, Jahr 29,99 €, 7 Tage kostenlos (aus dem Steckbrief; fehlt in der Preisliste; etwa 15 % unter dem höheren Jahrespreis von Menu Order AI) · **Geprüfte Punktzahl:** 44,6 von 100 (unabhängiger Prüfer, 28.11., damals ohne Bildschirmfotos); seitdem viel gebaut, neue Prüfung steht aus, nicht zum Einreichen freigegeben

Zeichen: ●●● vorbildlich · ●● vorhanden · ● schwach oder beklagt · – fehlt · k. A. nicht belegt.

## Vergleichs-Apps

| App | Markt | Bewertung | Preise | Warum |
|---|---|---|---|---|
| Menu Order AI | international | 4,6 Sterne (80 USA), geschrieben 4,5 | Woche 2,99–7,99 €, Monat 4,99–9,99 €, Jahr 17,99–34,99 € | Direkter Gegner: drei Empfehlungen, Bestell-Kniffe |
| MenuWizard | Deutschland | 4,9 Sterne (9 DE), geschrieben 4,8 | keine Käufe gemeldet | Deutsch, Restaurants in der Nähe mit Passung |
| VikSchewa | Deutschland | 5,0 Sterne (2 DE) | Reise-Pass 2,99–6,99 €, Monat 7,99 €, Jahr 44,99 € | Versteckte Allergene, Allergie-Pass, Reise-Pass |
| Speisekarten Übersetzer App | Deutschland / international | 4,7 Sterne (20 DE) | 3,99 / 6,99 / 29,99 € | Bester Karten-Übersetzer, mehrere Seiten |
| Nellie | international | 5,0 Sterne (12 USA) | einmalig 9,99 €, Abo 22,99 € | 18 Einschränkungen, Rangliste |

## Design und Optik

| Unterkategorie | Merkmal | Menu Order AI | MenuWizard | VikSchewa | Speisekarten Übersetzer App | Nellie | Soll unsere App | Stand | Bemerkung |
|---|---|---|---|---|---|---|---|---|---|
| Erscheinungsbild | Klar, ein Versprechen je Bildschirm | ●●● hell, grün, sehr klar | k. A. | ●●● dunkel mit Gold, edel | k. A. | k. A. | Ein großer Knopf „Karte fotografieren“, Ergebnis als kurze Liste | **Gebaut, Test offen** | Bildschirmfotos vorhanden; Urteil von Niels am iPhone steht aus |
| Erscheinungsbild | Passung als Wort statt Zahl | ●● Stufe „Optimal“ | ● Prozent | k. A. | k. A. | ● Punkte | „Passt sehr gut“ mit kleinem Balken | **Umgesetzt** | Test vorhanden |
| Erscheinungsbild | Keine erfundenen Bilder der Gerichte | k. A. | k. A. | ● KI-Bild | k. A. | k. A. | Bewusst kein Bild, das anders auf den Tisch kommt | **Umgesetzt** |  |
| Tonfall | Nie „sicher“ bei Allergien | k. A. | k. A. | ●● | k. A. | ● „Safety Score“ | „Ich sortiere vor. Bei Allergien immer das Personal fragen“ | **Umgesetzt** |  |

## Usability

| Unterkategorie | Merkmal | Menu Order AI | MenuWizard | VikSchewa | Speisekarten Übersetzer App | Nellie | Soll unsere App | Stand | Bemerkung |
|---|---|---|---|---|---|---|---|---|---|
| Einstieg | Erste Karte gratis, vor jeder Bezahlseite | ●● gratis ohne Konto | k. A. | k. A. | k. A. | k. A. | Drei ganze Karten gratis | **Umgesetzt** |  |
| Einstieg | Ohne Konto | ●● | k. A. | k. A. | k. A. | k. A. | Kein Konto | **Umgesetzt** |  |
| Einstieg | Kurzer Fragebogen | ●●● eine Frage | ●● Ziel einmal sagen | k. A. | k. A. | k. A. | Begrüßung und zwei Fragen | **Umgesetzt** |  |
| Einstieg | Deutsch | – | ●●● | ●●● | ●●● | – | Deutsch und Englisch | **Umgesetzt** |  |
| Am Tisch | Wenige Tipper bis zur Empfehlung | ●●● etwa 2–3 | k. A. | k. A. | k. A. | k. A. | Kamera-Knopf, Foto, Ergebnis | **Teilweise** | Tipper und Zeit noch nicht gemessen |
| Am Tisch | Mehrere Seiten auf einmal | ●● | k. A. | k. A. | ●●● | k. A. | Bis drei Seiten | **Umgesetzt** |  |
| Am Tisch | Karte aus anderer App oder Webseite teilen | ●● Bildschirmfoto der Liefer-App | k. A. | k. A. | ●●● aus anderen Apps teilen | k. A. | Bildschirmfoto oder Link der Karte an Menüwahl teilen | **Geplant** | Auswahl aus Fotos geht; Teilen aus anderer App fehlt |

## Technik, Tempo, Verlässlichkeit

| Unterkategorie | Merkmal | Menu Order AI | MenuWizard | VikSchewa | Speisekarten Übersetzer App | Nellie | Soll unsere App | Stand | Bemerkung |
|---|---|---|---|---|---|---|---|---|---|
| Auswertung | Karte richtig lesen, auch fremde Sprachen | ●● | k. A. | ●● | ●● | ●● | In 9 von 10 Testkarten alle Top-3-Gerichte wirklich auf der Karte | **Teilweise** | Keine Testkarten ausgewertet; Modellwahl vor dem Einreichen |
| Auswertung | Ergebnis in Sekunden | ●●● „etwa zehn Sekunden“ | k. A. | k. A. | k. A. | k. A. | Unter 15 Sekunden nach dem Foto | **Teilweise** | Nie gemessen |
| Auswertung | Zeigen, wie viele Gerichte gelesen wurden | k. A. | k. A. | k. A. | k. A. | k. A. | „27 Gerichte gelesen, alle ansehen“ | **Umgesetzt** | Vorbild MenuGuide |
| Auswertung | Keine Speisekarte erkannt statt erfinden | k. A. | k. A. | k. A. | k. A. | k. A. | Fahrplan, Kassenbon, Getränkekarte werden erkannt und kosten nichts | **Umgesetzt** | Test vorhanden |
| Daten | Daten nur auf dem iPhone | k. A. | k. A. | k. A. | k. A. | k. A. | Profil, Verlauf, Orte lokal; nur das Foto und die Angaben im Datenblatt gehen zur Auswertung | **Umgesetzt** |  |

## Funktionsumfang

| Unterkategorie | Merkmal | Menu Order AI | MenuWizard | VikSchewa | Speisekarten Übersetzer App | Nellie | Soll unsere App | Stand | Bemerkung |
|---|---|---|---|---|---|---|---|---|---|
| Empfehlen | Drei Empfehlungen mit Grund | ●●● | ●● | k. A. | – übersetzt nur | ●● Rangliste | Top 3 mit je einem Satz „weil …“ | **Umgesetzt** |  |
| Empfehlen | „Lieber nicht“ mit Grund | – | – | – | – | – | Bis drei Gerichte zum Meiden, mit Grund | **Umgesetzt** | Hat sonst niemand |
| Empfehlen | Bestell-Kniffe je Gericht | ●●● „Smart Tweaks“ | ●● | k. A. | – | ●● | Ein bis drei Tipps: „Dressing extra“, „Gemüse statt Pommes“ | **Umgesetzt** |  |
| Empfehlen | Ganze Karte nach Passung sortiert | ●● | ●● | k. A. | ●● | ●● | Alle Gerichte in Gruppen, Unpassendes durchgestrichen | **Umgesetzt** |  |
| Empfehlen | Unpassende Gerichte nie oben | k. A. | k. A. | k. A. | k. A. | ●● | Auf dem iPhone gegen die Angaben nachgeprüft | **Umgesetzt** | Test vorhanden |
| Empfehlen | Schwere des Gerichts | ●● kcal und Makros | ●● Makros | ●● „ca.“ | k. A. | k. A. | Leicht, mittel, schwer; Spanne zum Antippen | **Umgesetzt** |  |
| Empfehlen | Ziel aus GainPlate, Ketoblick oder Grünteller übernehmen | – | – | – | – | – | Ziel aus einer Schwester-App übernehmen | **Geplant** | Im Soll als Vorsprung, nicht gebaut; braucht gemeinsamen Weg im Kern |
| Profil und Allergien | Ziel, Allergien, Abneigungen einmal einstellen | ●● Ziele | ●● vegetarisch, vegan, pescetarisch | ●●● 29 Zutaten | k. A. | ●●● 18 Einschränkungen | Drei Ziele, 15 Einschränkungen mit allen 14 EU-Allergenen, freie „mag ich nicht“-Wörter | **Umgesetzt** |  |
| Profil und Allergien | Versteckte Zutat aus dem üblichen Rezept | – | – | ●●● eigener Satz | – | k. A. | „Steht nicht auf der Karte, ist aber oft drin: …“ | **Umgesetzt** |  |
| Profil und Allergien | Satz für die Bedienung in der Landessprache, mit Vorlesen | – | – | ●●● Allergie-Pass | k. A. | k. A. | Bestell-Karte mit Übersetzung, Vorlesen, Allergie immer drin | **Umgesetzt** |  |
| Profil und Allergien | Bestell-Karte auch ohne Netz | k. A. | k. A. | ●●● ohne Netz | k. A. | k. A. | Gespeicherte Karte zeigt sich ohne Netz | **Teilweise** | Gespeichert im Verlauf; ohne Netz nicht geprüft |
| Profil und Allergien | Gericht erklären und übersetzen | k. A. | k. A. | ●●● | ●● 80 Sprachen | k. A. | Originalname und Übersetzung | **Umgesetzt** |  |
| Vor dem Hingehen | Restaurants in der Nähe vorab prüfen | ●● | ●●● mit Passung | k. A. | k. A. | k. A. | Später; heute reicht ein Foto oder Bildschirmfoto der Karte | **Geplant** | Im Vergleich als „später“; braucht Standort und fremde Daten |
| Vor dem Hingehen | Online-Karte vorab auswerten (Link) | ●● | ●● | k. A. | ●● | k. A. | Link oder Bildschirmfoto der Webseite auswerten | **Geplant** | Im Soll als Pflicht neu, nicht gebaut |
| Vor dem Hingehen | Restaurant-Angaben im Ergebnis (Sterne, Entfernung) | ●● | ●● | k. A. | k. A. | k. A. | Name des Lokals mit Entfernung und Öffnungszeit | **Neu aufgenommen** | Bisher nicht geplant, neu aufgenommen; niedrige Priorität |
| Weggelassen | Kalorien-Tagebuch, Schritte | ●● „Track it“ | ●● Tagebuch | k. A. | k. A. | k. A. | Bewusst nicht: das ist GainPlate | **Bewusst nicht** |  |
| Weggelassen | Punkte für Abnehm-Spritzen | ●● | k. A. | k. A. | k. A. | k. A. | Bewusst nicht: medizinische Nähe | **Bewusst nicht** |  |
| Weggelassen | Sammelkarten, Spiel-Elemente | k. A. | k. A. | ●● | k. A. | k. A. | Bewusst nicht: lenkt am Tisch ab | **Bewusst nicht** |  |

## Drumherum

| Unterkategorie | Merkmal | Menu Order AI | MenuWizard | VikSchewa | Speisekarten Übersetzer App | Nellie | Soll unsere App | Stand | Bemerkung |
|---|---|---|---|---|---|---|---|---|---|
| Verlauf und Merken | Verlauf aller Karten | ●●● eigener Menüpunkt | ●● | k. A. | k. A. | k. A. | Verlauf der Besuche mit gewähltem Gericht | **Umgesetzt** |  |
| Verlauf und Merken | Lieblings-Orte | ●● | ●● | k. A. | k. A. | k. A. | Orte mit Besuchen und mittlerer Passung | **Umgesetzt** |  |
| Verlauf und Merken | „Hat es geschmeckt?“ fließt in die nächste Empfehlung | ●● Gerichte merken | ●● Favoriten | ●● Sammelkarten | k. A. | k. A. | Frage nach dem Essen, gemerkt für die nächste Karte | **Umgesetzt** |  |
| Verlauf und Merken | Abzeichen | k. A. | k. A. | ●● | k. A. | k. A. | Erste Karte, zehn gute Wahlen, im Ausland | **Umgesetzt** |  |
| Verlauf und Merken | Export | k. A. | k. A. | k. A. | k. A. | k. A. | Verlauf als Tabelle für Excel oder Numbers | **Geplant** | Messlatte A17 „Export frei“ offen; kein Export gebaut |

## Preis und Bezahlmodell

| Unterkategorie | Merkmal | Menu Order AI | MenuWizard | VikSchewa | Speisekarten Übersetzer App | Nellie | Soll unsere App | Stand | Bemerkung |
|---|---|---|---|---|---|---|---|---|---|
| Preis | Preis im Monat | 4,99–9,99 € | keine Käufe | 7,99 € | Abo 3,99 oder 6,99 €, Laufzeit unklar | Abo 22,99 €, Laufzeit unklar | 5,99 € (Vorschlag) | **Geplant** | Nur im Steckbrief; fehlt in der Preisliste, Niels legt ihn fest |
| Preis | Preis im Jahr | 17,99–34,99 € | keine Käufe | 44,99 € | Abo 29,99 €, Laufzeit unklar | einmalig 9,99 € | 29,99 € (Vorschlag) | **Geplant** |  |
| Fairness | Bezahlen passend zu seltener Nutzung (Urlaubs-Pass) | ● neun Preise | k. A. | ●●● Reise-Pass 3, 7, 14 Tage | k. A. | ●●● einmalig | Urlaubs-Pass 14 Tage zusätzlich zum Jahr | **Geplant** | Entscheidung von Niels offen; Empfehlung ja |
| Fairness | Kein Wochenabo, wenige Stufen | ● Wochenabo, „Geburtstags-Angebot“ | ●● | ●● | ●● | ●● | Monat und Jahr, 7 Tage kostenlos | **Umgesetzt** |  |

## Schutz

| Unterkategorie | Merkmal | Menu Order AI | MenuWizard | VikSchewa | Speisekarten Übersetzer App | Nellie | Soll unsere App | Stand | Bemerkung |
|---|---|---|---|---|---|---|---|---|---|
| Verantwortung | Hinweis: bei Allergie immer das Personal fragen | k. A. | k. A. | ●● | k. A. | ●● | Am Ergebnis, je Gericht, im Fragebogen | **Umgesetzt** |  |
| Verantwortung | Keine Abnehm-Versprechen, Hilfe bei Essstörungen | k. A. | k. A. | k. A. | k. A. | k. A. | Hilfe-Adressen im Profil, „keine Ernährungsberatung“ | **Umgesetzt** |  |

## Nischen-Zusatznutzen (das rechtfertigt die Spezialisierung)

| Unterkategorie | Merkmal | Menu Order AI | MenuWizard | VikSchewa | Speisekarten Übersetzer App | Nellie | Soll unsere App | Stand | Bemerkung |
|---|---|---|---|---|---|---|---|---|---|
| Besser als ChatGPT am Tisch | Empfehlen und Übersetzen in einer App | ● nur Englisch | ● | ●● | ● übersetzt nur | ● | Top 3 mit Grund und übersetzte Bestell-Karte | **Umgesetzt** |  |
| Besser als ChatGPT am Tisch | Profil gemerkt, keine Eingabe am Tisch | ●● | ●● | ●● | – | ●● | Ziel, Allergien, Abneigungen und Geschmack bleiben | **Umgesetzt** |  |
| Besser als ChatGPT am Tisch | Allergie-Nachfrage fest in der Bestell-Karte | – | – | ●● | – | – | Bei eingestellter Allergie immer drin, als App-Regel | **Umgesetzt** | Test vorhanden |

## Widersprüche und Auswahl

- Passung als Prozent oder Schulnote (MenuWizard, GradePlate, Nellie) gegen Ehrlichkeit: Aus einer Zeile auf der Karte lässt sich keine genaue Zahl ableiten. Wir zeigen ein Wort mit kleinem Balken.
- Bilder der Gerichte (VikSchewa, SeEat) gegen Vertrauen: Ein erfundenes Bild verspricht etwas, das anders auf den Tisch kommt. Wir lassen es weg.
- Kalorien-Tagebuch und Schritte (Menu Order AI, MenuWizard) gegen eine klare Frage: Menüwahl beantwortet nur „was bestelle ich?“. Das Tagebuch gehört in GainPlate.
- Abo (Menu Order AI) gegen Reise-Pass (VikSchewa): Wir brauchen das Abo wegen der KI-Kosten, schlagen aber zusätzlich einen Urlaubs-Pass vor. Entscheidung bei Niels.
