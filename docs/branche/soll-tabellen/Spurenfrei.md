# Soll-Tabelle: Spurenfrei

Stand 2026-11-30 · erzeugt aus `daten/Spurenfrei.txt` mit `qa/soll_tabellen.py` (nicht von Hand ändern).

**Nische:** Allergie oder Unverträglichkeit: Foto der Zutatenliste, Abgleich mit dem eigenen Profil, auch für die ganze Familie

In Deutschland führen Strichcode-Scanner (Gluten Free Scanner, ALLiCANEAT, Ampelo). Ihre Schwäche ist das ganze Feld: „Produkt nicht gefunden“ und ungeprüfte Daten aus einer offenen Sammlung. Das Foto der echten Zutatenliste umgeht das; das macht in Deutschland bisher vor allem SafeBite, mit dem gefährlichen Wort „sicher“. Verglichen wird mit dem größten Scanner im deutschen Store (Gluten Free Scanner), der deutschen Nachschlage-App (ALLiCANEAT), der Hauptvorlage für die Ergebnis-Seite (Ampelo), dem direkten Foto-Konkurrenten (SafeBite) und dem Vorbild für „du entscheidest selbst“ (Is It GF).

**Unser Preis:** Vorschlag laut Datenblatt der App: Monat 4,99 €, Jahr 24,99 €, 7 Tage kostenlos (fehlt in PREISE.md; 10 % unter Gluten Free Scanner wären 2,69 € und 22,49 €) · **Geprüfte Punktzahl:** 72,2 von 100 (unabhängiger Prüfer, 28.11., Fassung 3.0), gesperrt bis zum verdeckten Freigabe-Lauf

Zeichen: ●●● vorbildlich · ●● vorhanden · ● schwach oder beklagt · – fehlt · k. A. nicht belegt.

## Vergleichs-Apps

| App | Markt | Bewertung | Preise | Warum |
|---|---|---|---|---|
| Gluten Free Scanner | international / Deutschland | 4,7 Sterne (1.813 DE), geschrieben DE 1,1 | Monat 2,99 €, Jahr 24,99 €, Werbung | Größte Nutzerzahl in Deutschland, sagt den Grund |
| ALLiCANEAT | Deutschland | 4,3 Sterne (433 DE), geschrieben 4,4 | Monat 1,99 €, Jahr 14,99 €, einmalig 39,99 € | Deutsch, Unverträglichkeiten, ohne Konto |
| Ampelo | Deutschland | 4,7 Sterne (42 DE), geschrieben 4,9 | nicht auslesbar | Beste Ergebnis-Seite, Hauptvorlage |
| SafeBite | Deutschland | 5,0 Sterne (2 DE) | Woche 5,99 €, Jahr 44,99 € | Zutatenliste per Foto, Decknamen |
| Is It GF | international / Deutschland | 4,7 Sterne (17 DE) | 3,99 €, Jahr 22,99–29,99 € | „Als glutenfrei gekennzeichnet, du entscheidest“ |

## Design und Optik

| Unterkategorie | Merkmal | Gluten Free Scanner | ALLiCANEAT | Ampelo | SafeBite | Is It GF | Soll unsere App | Stand | Bemerkung |
|---|---|---|---|---|---|---|---|---|---|
| Erscheinungsbild | Ruhig, je Stoff eine klare Karte | ● lange Werbung | k. A. | ●●● Karte je Stoff | k. A. | k. A. | Treffer farbig, Pflaume und Pfirsich, kein Ampel-Grün | **Gebaut, Test offen** | Urteil von Niels am iPhone steht aus |
| Erscheinungsbild | Ohne Werbung | ● | ●●● Werbung entfernt | k. A. | k. A. | k. A. | Nie Werbung | **Umgesetzt** |  |
| Tonfall | Nie das Wort „sicher“ | ●● „sagt dir, warum“ | k. A. | ● „wahrscheinlich sicher“ | ● „Sicher“ groß in Grün | ●●● „du entscheidest selbst“ | „Nichts gefunden“, „Spuren“, „enthält“, „unklar“ mit Grund | **Umgesetzt** | Mit Test belegt |

## Usability

| Unterkategorie | Merkmal | Gluten Free Scanner | ALLiCANEAT | Ampelo | SafeBite | Is It GF | Soll unsere App | Stand | Bemerkung |
|---|---|---|---|---|---|---|---|---|---|
| Einstieg | Erste Prüfung ohne Bezahlen | k. A. | k. A. | k. A. | k. A. | k. A. | 3 Prüfungen gratis, Karte und Produktliste immer frei | **Umgesetzt** |  |
| Einstieg | Ohne Konto | k. A. | ●●● ohne Konto und Tracking | k. A. | ● Konto mit E-Mail | k. A. | Kein Konto | **Umgesetzt** |  |
| Einstieg | Deutsch | ●● | ●●● | ●●● | ●●● | ●● | Deutsch und Englisch | **Umgesetzt** |  |
| Einstieg | Profil als Kacheln, 14 EU-Allergene | ●● nur Gluten | ●● | ●● | ●●● Kacheln mit Bild | ● nur Gluten | 14 Allergene mit Buchstaben und Beispielen, eigene Stoffe frei | **Umgesetzt** |  |
| Ablauf | Kamera sofort, wenige Tipper | k. A. | k. A. | ●●● Kamera ist der Start | k. A. | k. A. | Start „Prüfen“ mit drei Wegen, dann Auslöser | **Teilweise** | Kamera öffnet nicht sofort; Tipper nicht am Gerät gezählt |
| Ablauf | „Weiteres Produkt prüfen“ mit einem Tipper | k. A. | k. A. | ●●● | k. A. | k. A. | Knopf am Ergebnis | **Umgesetzt** |  |

## Technik, Tempo, Verlässlichkeit

| Unterkategorie | Merkmal | Gluten Free Scanner | ALLiCANEAT | Ampelo | SafeBite | Is It GF | Soll unsere App | Stand | Bemerkung |
|---|---|---|---|---|---|---|---|---|---|
| Auswertung | Ergebnis in Sekunden | k. A. | k. A. | ●●● | ●● | k. A. | Ergebnis in wenigen Sekunden | **Gebaut, Test offen** | Am echten iPhone nicht gemessen |
| Auswertung | Produkt wird immer gefunden | ● „nicht gefunden“ | k. A. | k. A. | ●● | ● „nicht gefunden“ | Foto der Zutatenliste geht bei jeder Packung | **Umgesetzt** |  |
| Auswertung | Unvollständig gelesen heißt nie „gut“ | k. A. | k. A. | k. A. | ●● Datenqualität | k. A. | „Nichts gefunden“ nur bei ganzer, lesbarer Liste, sonst „unklar“ | **Teilweise** | Entwicklungs-Läufe ohne Sperrfehler; verdeckter Freigabe-Lauf fehlt |
| Auswertung | Falsche Packungsseite erkennen | k. A. | k. A. | k. A. | ●●● | k. A. | „Bitte die Zutatenliste fotografieren“, Fehlversuch zählt nicht | **Umgesetzt** | Mit Test belegt |
| Auswertung | Gleiches Foto, gleiches Ergebnis | k. A. | k. A. | k. A. | k. A. | k. A. | Abgleich auf dem iPhone aus fester Tabelle | **Umgesetzt** | Wiederholung 3 von 3 gleich gemessen |
| Daten | Profil bleibt auf dem iPhone | k. A. | ●●● | k. A. | ● Konto | k. A. | Profil wird nie verschickt, Abgleich auf dem iPhone | **Umgesetzt** | Mit Bild belegt |

## Funktionsumfang

| Unterkategorie | Merkmal | Gluten Free Scanner | ALLiCANEAT | Ampelo | SafeBite | Is It GF | Soll unsere App | Stand | Bemerkung |
|---|---|---|---|---|---|---|---|---|---|
| Prüfen | Zutatenliste fotografieren und lesen | – Strichcode | – | – Strichcode | ●●● | – | Gelesener Text sichtbar, Treffer farbig markiert | **Umgesetzt** |  |
| Prüfen | Gelesenen Text berichtigen, ohne Netz neu prüfen | – | – | – | k. A. | – | Text ändern, Abgleich läuft sofort auf dem iPhone | **Umgesetzt** | Eigenes, mit Test belegt |
| Prüfen | Grund zu jedem Treffer | ●●● „sagt dir, warum“ | k. A. | ●●● auslösende Zutat | ●● | k. A. | Auslösende Zutat und Erklärung je Treffer | **Umgesetzt** |  |
| Prüfen | Decknamen erkennen | k. A. | k. A. | k. A. | ●●● „131 Namen für Milch“ | k. A. | Feste Tabelle mit Stand, Erklärung je Deckname | **Umgesetzt** |  |
| Prüfen | „Enthält“ getrennt von „Spuren“ | k. A. | k. A. | ●●● eigene Zeilen | ●● | ●●● | Fester Satz zu Spuren: „Entscheide nach deiner Verträglichkeit“ | **Umgesetzt** |  |
| Prüfen | Strenge einstellbar (Spuren zählen oder nicht) | k. A. | k. A. | k. A. | ●●● je Allergen | k. A. | Im Profil einstellbar, strengste Stärke im Haushalt zählt | **Umgesetzt** |  |
| Prüfen | Nüsse einzeln wählbar | k. A. | k. A. | k. A. | ●●● | k. A. | Haselnuss, Walnuss, Cashew einzeln statt nur „Schalenfrüchte“ | **Teilweise** | Einzelne Nuss nur als eigener Stoff eintragbar; fertige Auswahl je Nuss fehlt |
| Prüfen | Unverträglichkeiten als Gruppen | k. A. | ●●● | ●● Laktose, Fruktose, Polyole | k. A. | k. A. | Laktose, Fruktose, Sorbit, Glutamat, Histamin (nur Hinweis) | **Umgesetzt** |  |
| Prüfen | „Frei von“-Angabe auf der Packung | k. A. | k. A. | k. A. | ●● | ●●● eigenes Ergebnis | „Angabe auf der Packung: glutenfrei … du entscheidest selbst“ | **Umgesetzt** |  |
| Prüfen | Fremdsprachige Zutatenliste | k. A. | k. A. | k. A. | k. A. | k. A. | Liste in anderer Sprache lesen und abgleichen | **Umgesetzt** | Mit Test belegt |
| Prüfen | Speisekarte prüfen | k. A. | k. A. | k. A. | ●● | k. A. | Allergen-Buchstaben je Gericht, sonst „nachfragen“ | **Umgesetzt** |  |
| Prüfen | Gericht auf dem Teller | – | – | – | k. A. | – | Kein Urteil, nur „Beim Personal nach … fragen“ | **Umgesetzt** |  |
| Prüfen | Strichcode scannen | ●● | k. A. | ●●● schnell, aktuelle Daten | k. A. | ● nicht gefunden | Bewusst nicht: Datenbank lückenhaft, Rezeptur kann sich ändern | **Bewusst nicht** |  |
| Prüfen | Zusatzstoffe (E-Nummern) erklärt | k. A. | k. A. | ●●● je E-Nummer | k. A. | k. A. | E-Nummern im Text mit einem Satz erklärt | **Teilweise** | Nur E-Nummern, die ein Allergen verraten (etwa E220 Sulfit, E420 Sorbit), werden erkannt; Erklärung zu allen anderen fehlt |
| Prüfen | Nährwerte | k. A. | k. A. | ●● vier Ringe | k. A. | k. A. | Bewusst nicht: lenkt vom Schutz ab | **Bewusst nicht** |  |
| Nachschlagen und Familie | Nachschlagen ohne Foto | k. A. | ●●● von Ernährungsberatung empfohlen | k. A. | k. A. | k. A. | „Decknamen nachschlagen“ mit Suche, gratis | **Umgesetzt** |  |
| Nachschlagen und Familie | Mehrere Personen, Familie | ● Abo nicht teilbar | k. A. | k. A. | k. A. | k. A. | Personen anlegen, ein Foto für alle geprüft | **Umgesetzt** |  |
| Nachschlagen und Familie | Familienfreigabe für das Abo | ● „fünf Betroffene, Abo nicht teilbar“ | k. A. | k. A. | k. A. | k. A. | Ein Abo für die ganze Familie | **Geplant** | In App Store Connect einschalten (Niels) |
| Nachschlagen und Familie | Allergie-Karte zum Vorzeigen | – | – | – | – | – | Karte in neun Sprachen, gratis, ohne Netz | **Umgesetzt** |  |

## Drumherum

| Unterkategorie | Merkmal | Gluten Free Scanner | ALLiCANEAT | Ampelo | SafeBite | Is It GF | Soll unsere App | Stand | Bemerkung |
|---|---|---|---|---|---|---|---|---|---|
| Verlauf und Verwalten | Verlauf der Prüfungen | k. A. | k. A. | ●●● Verlauf und Favoriten | ●● | k. A. | Produkte mit Suche und Filter | **Umgesetzt** |  |
| Verlauf und Verwalten | Merkliste „passt für mich“ | k. A. | ●● Favoriten | ●● | k. A. | k. A. | Je Person getrennt, mit „Rezeptur kann sich ändern“ | **Umgesetzt** |  |
| Verlauf und Verwalten | Erneut prüfen nach Rezepturwechsel | – | – | – | – | – | Liste „Erneut prüfen“ nach 90 Tagen, Vergleich beim neuen Foto | **Umgesetzt** | Mitteilung am iPhone ungeprüft |
| Verlauf und Verwalten | Erinnerung | k. A. | k. A. | k. A. | k. A. | k. A. | Sammel-Mitteilung für fällige Produkte | **Gebaut, Test offen** | Gebaut, am iPhone ungeprüft |
| Weitergeben | Prüfungen teilen | k. A. | k. A. | k. A. | k. A. | k. A. | Als Text, gratis | **Gebaut, Test offen** | Teilen-Knopf gebaut; Übergabe an andere Apps nur am iPhone prüfbar |

## Preis und Bezahlmodell

| Unterkategorie | Merkmal | Gluten Free Scanner | ALLiCANEAT | Ampelo | SafeBite | Is It GF | Soll unsere App | Stand | Bemerkung |
|---|---|---|---|---|---|---|---|---|---|
| Preis | Preis im Monat | 2,99 € | 1,99 € | ? | – (Woche 5,99 €) | 3,99 € (Laufzeit nicht belegt) | Vorschlag 4,99 € | **Gebaut, Test offen** | Nicht in PREISE.md; bei Apple prüfen |
| Preis | Preis im Jahr | 24,99 € | 14,99 € oder einmalig 39,99 € | ? | 44,99 € | 22,99–29,99 € | Vorschlag 24,99 € | **Gebaut, Test offen** | Preislatte im Feld niedrig (Soosee einmalig rund 14 $); Niels entscheidet |
| Fairness | Kostenlos testen, Abbuchungstag sichtbar | k. A. | k. A. | k. A. | k. A. | k. A. | 7 Tage kostenlos, Datum der ersten Abbuchung | **Teilweise** | Prüfer sah die Bezahlseite ohne Preis |
| Fairness | Kein Wochenabo, keine Werbung | ● Werbung | ●●● | k. A. | – Wochenabo | ●● | Zwei Stufen, keine Werbung | **Umgesetzt** |  |
| Fairness | Gratis-Teil ehrlich benannt | k. A. | k. A. | k. A. | k. A. | k. A. | Karte, Personen, Vergleich als „gratis“ markiert | **Umgesetzt** |  |
| Fairness | Einmalkauf | – | ●●● einmalig 39,99 € | k. A. | – | k. A. | Einmal zahlen statt Abo | **Neu aufgenommen** | Bisher nicht geplant; Feld verkauft oft einmalig, Niels entscheidet |

## Schutz

| Unterkategorie | Merkmal | Gluten Free Scanner | ALLiCANEAT | Ampelo | SafeBite | Is It GF | Soll unsere App | Stand | Bemerkung |
|---|---|---|---|---|---|---|---|---|---|
| Verantwortung | Hinweis bei schwerer Allergie | k. A. | k. A. | k. A. | k. A. | ●● | „Bei schwerer Allergie immer Packung und Hersteller prüfen“, Notfall-Hinweis | **Umgesetzt** |  |
| Verantwortung | Stand der Tabelle sichtbar | k. A. | k. A. | k. A. | ●● Datenqualität | k. A. | Datum der Decknamen-Tabelle im Ergebnis | **Umgesetzt** |  |
| Verantwortung | Fachliche Prüfung der Decknamen-Tabelle | k. A. | ●●● Ernährungsberatung | k. A. | k. A. | k. A. | Allergologin oder Ernährungsberatung liest die Tabelle gegen | **Neu aufgenommen** | Bisher nicht geplant; kostet Geld, Niels entscheidet |

## Nischen-Zusatznutzen (das rechtfertigt die Spezialisierung)

| Unterkategorie | Merkmal | Gluten Free Scanner | ALLiCANEAT | Ampelo | SafeBite | Is It GF | Soll unsere App | Stand | Bemerkung |
|---|---|---|---|---|---|---|---|---|---|
| Was ChatGPT oder ein Strichcode-Scanner nicht bietet | Sagt, wie vollständig gelesen wurde | – | – | – | ●● | – | „Ganze Zutatenliste gelesen (10 Zutaten)“ oder „Liste abgeschnitten“ | **Umgesetzt** |  |
| Was ChatGPT oder ein Strichcode-Scanner nicht bietet | Ein Foto, mehrere Personen | – | – | – | – | – | Jede Person mit eigenem Ergebnis | **Umgesetzt** |  |
| Was ChatGPT oder ein Strichcode-Scanner nicht bietet | Schutzplan nach dem Fragebogen | – | – | – | – | – | Was im Alltag zu beachten ist, passend zum Profil | **Umgesetzt** |  |
| Was ChatGPT oder ein Strichcode-Scanner nicht bietet | Schneller als ein neuer Chat | – | – | – | – | – | Profil aller Personen gemerkt, Abgleich ohne neue Frage | **Umgesetzt** |  |

## Widersprüche und Auswahl

- Strichcode (Gluten Free Scanner, Ampelo) gegen Verlässlichkeit: Das Foto der echten Zutatenliste geht bei jeder Packung und zeigt die aktuelle Rezeptur. Strichcode lassen wir weg.
- Klares „Sicher“ (SafeBite, Ampelo) gegen Ehrlichkeit: Nie „sicher“; wir sagen, was gelesen wurde und wie vollständig.
- Nährwerte und Zusatzstoffe (Ampelo) gegen schmale App: Nährwerte lassen wir weg; E-Nummern werden nur dort erklärt, wo sie ein Allergen verraten können.
