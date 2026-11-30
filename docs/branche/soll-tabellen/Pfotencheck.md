# Soll-Tabelle: Pfotencheck

Stand 2026-11-30 · erzeugt aus `daten/Pfotencheck.txt` mit `qa/soll_tabellen.py` (nicht von Hand ändern).

**Nische:** Tier fotografieren: Muss das zum Tierarzt, und wie schnell? Dazu eine kleine Akte je Tier

Für genau unsere Frage („wie dringend?“) gibt es im deutschen Store keine eingeführte App. Die direkten Gegner sind jung und klein: VetGPT (USA, bester Aufbau der Antwort) und Voyage (USA, Tierprofil, das mitdenkt). In Deutschland gibt es nur Akten-Apps mit KI-Gespräch; die gründlichste ist FellAkte, die ruhigste Pawrate. Dazu Pawp als einzige große App (echte Tierärzte per Chat, nur USA), weil viele Halter statt einer App lieber einen Menschen fragen würden. Alle Zahlen sind klein, die Noten deshalb nur Hinweise.

**Unser Preis:** Monat 4,49 €, Jahr 35,99 €, 7 Tage kostenlos (etwa 10 % unter Pet Manager und FellAkte) · **Geprüfte Punktzahl:** 58,8 von 100 (unabhängiger Prüfer, 28.11.), seitdem viel gebaut, noch nicht neu geprüft

Zeichen: ●●● vorbildlich · ●● vorhanden · ● schwach oder beklagt · – fehlt · k. A. nicht belegt.

## Vergleichs-Apps

| App | Markt | Bewertung | Preise | Warum |
|---|---|---|---|---|
| VetGPT | international (USA) | 4,8 Sterne (30 USA) | Monat 2,99 und 5,99 €, Jahr 22,99 und 44,99 € | Bester Aufbau der Antwort, 64 Tierarten |
| Voyage | international (USA) | 4,9 Sterne (27 USA) | Monat 7,99 € (Familie 17,99 €), Jahr 59,99 / 99,99 € | Tierprofil, das mitdenkt; zeigt seine Gründe |
| FellAkte | Deutschland | 4,6 Sterne (25 DE) | Pro 3,99 € / 39,99 €, Premium 8,99 € / 89,99 € | Gründlichste deutsche Akte mit Symptom-Check |
| Pawrate | Deutschland | 4,8 Sterne (22 DE) | „Paw AI+“ 11,99 € | Ruhigster Auftritt, Begleiter mit Wissen über das Tier |
| Pawp | international (nur USA) | 4,9 Sterne (15.292 USA), geschrieben 3,1 | Mitgliedschaft außerhalb des Stores | Echte Tierärzte per Chat, größte App |

## Design und Optik

| Unterkategorie | Merkmal | VetGPT | Voyage | FellAkte | Pawrate | Pawp | Soll unsere App | Stand | Bemerkung |
|---|---|---|---|---|---|---|---|---|---|
| Erscheinungsbild | Ruhiges, sofort lesbares Ergebnis | ● dunkel, bunt, sehr dicht | k. A. | ●●● warm, klare Karten | ●●● ruhigster Auftritt | k. A. | Leiste mit vier Stufen, ein fetter Satz, drei Beobachtungen | **Umgesetzt** | Mit Bildschirmfoto belegt |
| Erscheinungsbild | Eigenes Gesicht (Farbe, Aufbau) | ●● | k. A. | ●●● | k. A. | k. A. | Blau mit Ampel-Farben für die Dringlichkeit, eigener Aufbau | **Gebaut, Test offen** | Urteil von Niels am iPhone steht aus |
| Erscheinungsbild | Start mit Tier-Kachel und nächstem Schritt | ●● viele Kacheln | k. A. | ●●● Tiere als Kacheln, „Diese Woche“ | k. A. | k. A. | Tier oben, darunter „Das steht als Nächstes an“ und Vorsorge-Zeile | **Umgesetzt** | Bildschirmfoto Start |
| Tonfall | Vorsichtig, ohne Angst zu machen | k. A. | ● nennt Krankheiten beim Namen | ●● | k. A. | ● drängt mit Nachfragen | „Auf dem Foto kein Warnzeichen erkennbar“, nie „alles in Ordnung“ | **Teilweise** | Unterste Stufe noch mit Text des Prüfers abgleichen |

## Usability

| Unterkategorie | Merkmal | VetGPT | Voyage | FellAkte | Pawrate | Pawp | Soll unsere App | Stand | Bemerkung |
|---|---|---|---|---|---|---|---|---|---|
| Einstieg | Erste Einschätzung ohne Bezahlen | k. A. | k. A. | k. A. | k. A. | – nur Mitglieder | Drei Gratis-Checks, Bezahlseite erst danach | **Umgesetzt** | Laut Code |
| Einstieg | Ohne Konto nutzbar | k. A. | k. A. | – Konto, Daten auf EU-Rechnern | k. A. | k. A. | Kein Konto, sofort los | **Umgesetzt** |  |
| Einstieg | Deutsch | – nur Englisch | – | ●●● | ●●● | – | Deutsch und Englisch | **Umgesetzt** |  |
| Ablauf | Zwei Rückfragen vor dem Foto (seit wann, wie wirkt das Tier) | k. A. | ●● | ●● fragt Dauer und Stärke | k. A. | k. A. | Kurz-Abfrage: Tier, Bereich, Warnzeichen, Zustand, seit wann | **Umgesetzt** | Bildschirmfotos Fragebogen |
| Ablauf | Wenige Tipper bis zum Urteil | k. A. | k. A. | ●● etwa 3–4 | k. A. | ● Chat mit Wartezeit | Kurz-Abfrage, Foto, Urteil in unter einer Minute | **Teilweise** | Tipper und Zeit noch nicht gemessen |
| Ablauf | Kleintiere, Vögel, Exoten | ●●● 64 Arten | k. A. | k. A. | k. A. | – nur Hund und Katze | Hund, Katze, Kaninchen, Kleintier, Vogel, eigene Warnzeichen je Art | **Umgesetzt** | Test für Warnzeichen je Tierart |

## Technik, Tempo, Verlässlichkeit

| Unterkategorie | Merkmal | VetGPT | Voyage | FellAkte | Pawrate | Pawp | Soll unsere App | Stand | Bemerkung |
|---|---|---|---|---|---|---|---|---|---|
| Auswertung | Ergebnis in Sekunden | k. A. | k. A. | k. A. | k. A. | k. A. | Einschätzung in wenigen Sekunden | **Gebaut, Test offen** | Am echten iPhone noch nicht gemessen |
| Auswertung | Urteil stimmt (nie falsche Entwarnung) | k. A. | ●● gelobt bei Haut | k. A. | k. A. | ●●● echte Tierärzte | Stufe gleich oder dringender als die einer Tierärztin, in 9 von 10 Testfotos | **Teilweise** | Nie mit Fallen-Fotos geprüft; günstiges Testmodell, Modellwahl vor dem Einreichen |
| Auswertung | Schlechtes Foto: um ein neues bitten, ohne zu zählen | k. A. | k. A. | k. A. | k. A. | k. A. | Hinweis „Foto zu unscharf“, neues Foto, Check zählt nicht | **Umgesetzt** | Test „schlechte Fotos zählen nicht“ |
| Auswertung | Sicherheit der Einschätzung in Worten | k. A. | ●● zeigt seine Gründe | k. A. | k. A. | k. A. | Marke „sicher / eher sicher / unsicher“ mit Grund | **Umgesetzt** | Im Code; Prüfer hatte das als größten Mangel |
| Daten | Daten nur auf dem iPhone | k. A. | k. A. | ● auf Rechnern in der EU | k. A. | – | Akte nur auf dem iPhone; Name des Tiers geht nicht an die KI | **Umgesetzt** | Datenblatt in APP.md |
| Daten | Alle Daten löschen mit einem Knopf | k. A. | k. A. | k. A. | k. A. | k. A. | Löscht Tiere, Checks, Fotos und Erinnerungen | **Umgesetzt** |  |

## Funktionsumfang

| Unterkategorie | Merkmal | VetGPT | Voyage | FellAkte | Pawrate | Pawp | Soll unsere App | Stand | Bemerkung |
|---|---|---|---|---|---|---|---|---|---|
| Einschätzung | Foto und kurze Angaben ergeben eine Einschätzung | ●● | ●● | ●● | k. A. | ●● per Chat | Bis drei Fotos (Nah, Vergleich), Angaben aus der Kurz-Abfrage | **Umgesetzt** |  |
| Einschätzung | Zuerst das Urteil: wie dringend, mit Grund | ●●● Urteil zuerst | ●● „Notfall oder warten?“ | k. A. | k. A. | k. A. | Vier Stufen „Beobachten, Bald, Heute, Sofort“ mit einem Satz warum | **Umgesetzt** | Bildschirmfoto Ergebnis |
| Einschätzung | Darunter „Achte auf …“ und „Das tust du jetzt“ | ●●● | k. A. | k. A. | k. A. | k. A. | Zwei feste Zeilen direkt unter dem Urteil | **Umgesetzt** | Im Code; Bildschirmfoto vom Prüfer noch nicht gesehen |
| Einschätzung | Zeigen, worauf sich das Urteil stützt | k. A. | ●● „shows its work“ | k. A. | k. A. | k. A. | Drei Beobachtungen am Foto, mögliche Ursachen als Möglichkeiten | **Umgesetzt** |  |
| Einschätzung | Feste Notfall-Liste, die ohne KI sofort warnt | k. A. | k. A. | k. A. | k. A. | k. A. | Warnzeichen ankreuzen führt sofort zur Notfall-Seite | **Umgesetzt** | Eigenes; Liste hat noch keine Tierärztin gesehen |
| Einschätzung | „Im Zweifel eine Stufe dringender“, offen erklärt | – | – | – | – | k. A. | Hinweis „wegen deiner Angaben dringender eingestuft“ | **Umgesetzt** | Eigenes, mit Tests |
| Einschätzung | Tierprofil mit Gewicht und Vorerkrankungen | ●● | ●●● kennt die Allergie | k. A. | ●● | k. A. | Art, Alter, Gewicht, Vorerkrankungen gehen in die Einschätzung | **Umgesetzt** | Im Code; vom Prüfer noch nicht gesehen |
| Einschätzung | Frühere Checks fließen ein | k. A. | ●●● „der dritte Husten“ | ●● | ●● | k. A. | Letzter Check derselben Stelle wird mitgeschickt | **Umgesetzt** | Im Code |
| Einschätzung | Figur-Wert 1 bis 9 mit Verlauf | k. A. | k. A. | k. A. | k. A. | k. A. | Figur von der Seite ergibt Wert 1 bis 9, Verlauf in der Akte | **Umgesetzt** |  |
| Einschätzung | Gesundheits- oder Schmerz-Zahl | ●● „Health Score 88“ | k. A. | ●● Wert im Ring | k. A. | k. A. | Bewusst nicht: eine Zahl beruhigt falsch | **Bewusst nicht** |  |
| Einschätzung | Krankheitsnamen als Befund, Medikamente, Mengen | k. A. | ● | k. A. | k. A. | ●● echte Tierärzte | Bewusst nicht: Diagnose gehört in die Praxis | **Bewusst nicht** |  |
| Einschätzung | Echte Tierärztin per Chat oder Video | k. A. | k. A. | k. A. | k. A. | ●● nicht im Notfall, drängt | Bewusst nicht: teuer, langsam, rechtlich heikel; statt dessen Notdienst-Knopf | **Bewusst nicht** |  |
| Einschätzung | Freies Gespräch mit der KI zu allem | k. A. | k. A. | ●● Feli | ●● | k. A. | Bewusst nicht: verwässert die eine klare Frage | **Bewusst nicht** |  |
| Notfall und Futter | Notfall-Bereich immer frei | k. A. | k. A. | ●● Notfall-Knopf, Notfallpass | k. A. | ● kein Notfall-Dienst | Eigene Praxis anrufen, Notdienst in der Nähe, Warnzeichen je Art, auch ohne Abo | **Umgesetzt** | Bildschirmfoto Notfall |
| Notfall und Futter | Futter und Lebensmittel prüfen („Darf mein Tier das?“) | k. A. | ●● | ●● Etikett, Allergie-Warnung | k. A. | k. A. | Eintippen oder Etikett fotografieren, feste Gift-Liste schlägt an, „schon gefressen“ zeigt Anrufen | **Umgesetzt** | Tests für die Gift-Liste |
| Notfall und Futter | Portionsrechner fürs Futter | k. A. | k. A. | ●● | k. A. | k. A. | Futtermenge je Tag nach Gewicht und Figur | **Neu aufgenommen** | Bisher nicht geplant, neu aufgenommen; niedrige Priorität |
| Notfall und Futter | Kurze Anleitungen für Alltagslagen | k. A. | k. A. | k. A. | ●● kurze Pläne | k. A. | Bis zum Termin: sichere Schritte, nie Medikamente | **Teilweise** | Nur im Ergebnis; eigene Anleitungen ohne Foto fehlen, neu aufgenommen |

## Drumherum

| Unterkategorie | Merkmal | VetGPT | Voyage | FellAkte | Pawrate | Pawp | Soll unsere App | Stand | Bemerkung |
|---|---|---|---|---|---|---|---|---|---|
| Akte und Wiederkommen | Akte je Tier mit früheren Checks und Fotos | ●● | ●●● | ●●● | ●● | k. A. | Verlauf aller Checks mit Foto, Stufe und Notiz „Was hat die Praxis gesagt?“ | **Umgesetzt** | Bildschirmfoto Akte |
| Akte und Wiederkommen | Mehrere Tiere ohne Aufpreis | k. A. | ● Familie kostet doppelt | ●● | k. A. | k. A. | Alle Tiere im Abo, auf der Bezahlseite genannt | **Umgesetzt** |  |
| Akte und Wiederkommen | Kontrollfoto mit Vergleich vorher und nachher | k. A. | k. A. | k. A. | k. A. | k. A. | „Ist es besser geworden?“, Kontrollfoto kostet keinen Check | **Umgesetzt** | Eigenes, mit Test |
| Akte und Wiederkommen | Erinnerung ans Kontrollfoto | – | – | – | – | – | „In drei Tagen noch einmal fotografieren“ | **Gebaut, Test offen** | Mitteilungen nur am iPhone prüfbar |
| Akte und Wiederkommen | Veränderungen früh bemerken (Monatsblick) | k. A. | k. A. | ●●● | ●● | k. A. | Einmal im Monat Appetit, Trinken, Energie, Gewicht gegen die eigenen Werte | **Umgesetzt** | Test und Bildschirmfoto |
| Akte und Wiederkommen | Erinnerung an den Monatsblick | k. A. | k. A. | ●● | ●● | k. A. | Einmal im Monat „Wie geht es Bello?“ | **Teilweise** | Es gibt nur die wöchentliche Sonntags-Erinnerung zum Rundum-Check; eine eigene Erinnerung zum Monatsblick fehlt |
| Akte und Wiederkommen | Impfung und Vorsorge mit Fälligkeit | ●● | k. A. | ●●● Impfpass, fällig-Warnung | ●● | k. A. | Vorsorge-Zeile auf dem Start, nächster Termin nach Alter | **Teilweise** | Nur eine Zeile, kein Impfpass; mehr ist bewusst nicht geplant |
| Akte und Wiederkommen | Medikamente vom Tierarzt mit Erinnerung | ●● | k. A. | ●●● mehrere Uhrzeiten | ●● | k. A. | Mittel und Uhrzeit wie von der Praxis verordnet, nur Erinnerung, nie ein Vorschlag | **Neu aufgenommen** | Bisher nicht geplant, neu aufgenommen |
| Akte und Wiederkommen | Termine im eigenen Kalender | k. A. | k. A. | ●● | k. A. | k. A. | Tierarzt-Termin und Kontrolle in den Kalender | **Neu aufgenommen** | Bisher nicht geplant, neu aufgenommen; niedrige Priorität |
| Akte und Wiederkommen | Einsprechen statt tippen | k. A. | k. A. | ●● „Feli macht Einträge“ | k. A. | k. A. | Beschreibung zum Foto diktieren | **Neu aufgenommen** | Bisher nicht geplant, neu aufgenommen; niedrige Priorität |
| Akte und Wiederkommen | Dokumente und Rechnungen einlesen, Kosten | ●● Rezept-Etikett | k. A. | ●●● | k. A. | k. A. | Bewusst nicht: volle Akte ist ein anderes Produkt | **Bewusst nicht** |  |
| Weitergeben | Blatt für die Praxis mit Foto und Antworten | k. A. | k. A. | ●●● Akte per Code zeigen | k. A. | k. A. | Blatt als Datei mit Foto, Datum, Stufe, Beobachtungen, Antworten der Kurz-Abfrage | **Gebaut, Test offen** | Gebaut; Teilen an andere Apps nur am iPhone prüfbar |
| Weitergeben | Monatsblick und Gift-Funde im Praxis-Blatt | k. A. | k. A. | ●● | k. A. | k. A. | Praxis-Blatt zeigt auch Monatsblick und „Darf es das?“-Funde | **Geplant** | Geplant (Lücke 1 im Vorlagen-Blatt), noch nicht gebaut |
| Weitergeben | Ergebnis teilen | k. A. | k. A. | ●● | ●● | k. A. | Teilen-Knopf am Ergebnis | **Gebaut, Test offen** | Teilen-Knopf gebaut; Übergabe an andere Apps nur am iPhone prüfbar |
| Weitergeben | Mit Partner oder Tiersitter gemeinsam eintragen | k. A. | k. A. | ●● | ●● Familie | k. A. | Akte mit der Familie teilen | **Geplant** | „Später“ im Funktionsvergleich; bis dahin Bericht als Text |

## Preis und Bezahlmodell

| Unterkategorie | Merkmal | VetGPT | Voyage | FellAkte | Pawrate | Pawp | Soll unsere App | Stand | Bemerkung |
|---|---|---|---|---|---|---|---|---|---|
| Preis | Preis im Monat | 2,99 und 5,99 € | 7,99 € (Familie 17,99 €) | 3,99 und 8,99 € | 11,99 € | außerhalb des Stores | 4,49 € | **Gebaut, Test offen** | Preise bei Apple noch anlegen und nachsehen |
| Preis | Preis im Jahr | 22,99 und 44,99 € | 59,99 / 99,99 € | 39,99 und 89,99 € | ? | außerhalb des Stores | 35,99 € | **Gebaut, Test offen** |  |
| Fairness | Kostenlos testen | k. A. | k. A. | k. A. | k. A. | k. A. | 7 Tage kostenlos, Abbuchungstag sichtbar | **Umgesetzt** |  |
| Fairness | Wenige, klare Stufen, kein Wochenabo | ●● | ● Aufpreis je Familie | ● zwei Stufen plus Einmalkauf | k. A. | k. A. | Genau zwei: Monat und Jahr; Notfall, Akte und Kontrollfoto immer frei | **Umgesetzt** | Wochenabo entfernt |

## Schutz

| Unterkategorie | Merkmal | VetGPT | Voyage | FellAkte | Pawrate | Pawp | Soll unsere App | Stand | Bemerkung |
|---|---|---|---|---|---|---|---|---|---|
| Verantwortung | „Ersetzt keinen Tierarzt“ an jedem Ergebnis | k. A. | ● | ●● | k. A. | k. A. | Satz am Ergebnis, im Plan und im Praxis-Blatt | **Umgesetzt** |  |
| Verantwortung | Notfall- und Gift-Liste tierärztlich geprüft | k. A. | k. A. | k. A. | k. A. | k. A. | Eine Tierärztin sieht beide Listen durch, Quelle und Stand in der App | **Geplant** | Kostet Geld; Frage an Niels offen |

## Nischen-Zusatznutzen (das rechtfertigt die Spezialisierung)

| Unterkategorie | Merkmal | VetGPT | Voyage | FellAkte | Pawrate | Pawp | Soll unsere App | Stand | Bemerkung |
|---|---|---|---|---|---|---|---|---|---|
| Die eine Frage: muss das zum Tierarzt? | Feste Notfall-Regeln auf dem iPhone, unabhängig von der KI | – | – | – | – | – | App-Regeln können die KI nur dringender machen, nie milder | **Umgesetzt** | Eigenes |
| Die eine Frage: muss das zum Tierarzt? | Kontrollfoto-Ablauf „Ist es besser geworden?“ | – | – | – | – | – | Vergleich vorher und nachher mit Erinnerung, immer frei | **Umgesetzt** |  |
| Die eine Frage: muss das zum Tierarzt? | Auf Deutsch, auch für Kaninchen, Kleintier, Vogel, ohne Konto | – | – | ● Konto nötig | ● | – | Alles auf Deutsch, alle kleinen Tiere, kein Konto | **Umgesetzt** |  |
| Die eine Frage: muss das zum Tierarzt? | Schneller als ein neuer Chat mit ChatGPT | – | ● | ● | ● | – | Tier, Gewicht, frühere Checks sind gemerkt; Urteil zuerst | **Umgesetzt** |  |

## Widersprüche und Auswahl

- Volle Akte mit Impfpass, Dokumenten und Kosten (FellAkte) gegen eine klare Frage: Wir nehmen nur, was die Entscheidung „zum Tierarzt?“ stützt (Verlauf, Kontrollfoto, Monatsblick, Vorsorge-Zeile) und eine kleine Medikamenten-Erinnerung. Dokumente und Kosten lassen wir weg.
- Gesundheits-Zahl als Blickfang (VetGPT, FellAkte) gegen ehrliche Einschätzung: Eine Zahl beruhigt falsch. Wir zeigen Stufe, Grund und Sicherheit in Worten.
- Echte Tierärzte per Chat (Pawp) gegen sofortige Antwort: Der Chat ist langsam, teuer und gilt nicht im Notfall. Wir geben in Sekunden eine vorsichtige Stufe und führen im Notfall direkt zum Telefon und zum Notdienst.
- Freies KI-Gespräch (Pawrate, FellAkte) gegen eine klare Antwort: Rückfragen nur zum Ergebnis, kein Plauder-Fenster.
