# Soll-Tabelle: Ketoblick

Stand 2026-11-30 · erzeugt aus `daten/Ketoblick.txt` mit `qa/soll_tabellen.py` (nicht von Hand ändern).

**Nische:** Essen fotografieren: wie viele Netto-Kohlenhydrate, passt das noch in mein Tagesbudget? (Keto und wenig Kohlenhydrate, ab 18)

Ein Riese beherrscht den Markt: Carb Manager (737.382 Bewertungen in den USA), englisch und „alt und überladen“; in Deutschland liegen die geschriebenen Bewertungen aller größeren Keto-Apps nur bei 2,3 bis 2,8. Foto-Urteile vor dem Essen gibt es schon in kleinen Apps (My Keto Scanner), aber mit schwankendem Urteil und Werbung. Verglichen wird mit dem Marktführer (Carb Manager), der größten deutschen Keto-App (Keto.app), dem Vorbild für Einfachheit (Stupid Simple Keto), dem Vorbild für Einsteiger und geprüfte Werte (Senza) und dem bekanntesten Foto-Urteil (My Keto Scanner).

**Unser Preis:** Vorschlag Monat 6,99 €, Jahr 26,99 €, 7 Tage kostenlos (etwa 10 % unter Keto.app; fehlt in der Preisliste, der Steckbrief nennt 7,99 € und 39,99 €) · **Geprüfte Punktzahl:** 81,5 von 100 (unabhängiger Prüfer, Fassung 3.2, 29.11.), Genauigkeit 4 von 8, nicht zum Einreichen freigegeben

Zeichen: ●●● vorbildlich · ●● vorhanden · ● schwach oder beklagt · – fehlt · k. A. nicht belegt.

## Vergleichs-Apps

| App | Markt | Bewertung | Preise | Warum |
|---|---|---|---|---|
| Carb Manager | international | 4,8 Sterne (737.382 USA), geschrieben DE 2,5 | Monat 9,49–22,99 €, Jahr 31,99–69,99 € | Marktführer, ganzer Kreis |
| Keto.app | Deutschland / Europa | 4,5 Sterne (1.229 DE), geschrieben 2,4 | Monat 7,90 €, Quartal 14,99 €, Jahr 29,99 €, einmalig 39,99–59,99 € | Größte deutsche Keto-App |
| Stupid Simple Keto | international | 4,6 Sterne (8.957 USA), geschrieben 4,2 | nicht auslesbar | Vorbild für Einfachheit |
| Senza | international | 4,8 Sterne (10.817 USA), geschrieben 4,6 | nicht auslesbar | Vorbild Einsteiger, geprüfte Werte |
| My Keto Scanner | international, deutsch | 4,7 Sterne (316 USA), geschrieben 2,2 | 14,99 und 44,99 €; Werbung | Foto-Urteil vor dem Essen |

## Design und Optik

| Unterkategorie | Merkmal | Carb Manager | Keto.app | Stupid Simple Keto | Senza | My Keto Scanner | Soll unsere App | Stand | Bemerkung |
|---|---|---|---|---|---|---|---|---|---|
| Erscheinungsbild | Einfach, wenige Werte auf dem Hauptbildschirm | ● „alt und überladen“ | k. A. | ●●● | ● winzige Schrift | k. A. | Ein Hauptwert mit Rest, Kamera als größter Knopf | **Umgesetzt** |  |
| Erscheinungsbild | Kohlenhydrate des Tages als Bild | ●● Ringe | k. A. | ●●● als Bild statt Zahlen | k. A. | k. A. | Kästchen-Raster, je Kästchen 5 g, in Ampelfarbe | **Umgesetzt** |  |
| Erscheinungsbild | Ohne Werbung | k. A. | k. A. | k. A. | k. A. | – lässt sich nicht schließen | Nie Werbung | **Umgesetzt** |  |
| Erscheinungsbild | Große Schrift lesbar | k. A. | k. A. | k. A. | ● winzige Schrift | k. A. | Mit großer Schrift geprüft (zwei Bildschirmfotos) | **Gebaut, Test offen** | Urteil von Niels am iPhone steht aus |
| Tonfall | Ehrliche Spanne statt Scheinzahl | – eine Zahl | – | – | – | – eine Zahl | „49–73 g, geschätzt“; Etikett genau | **Umgesetzt** | Hat sonst niemand |
| Tonfall | Sachlich bei „zu viel“, keine Körper-Aussagen | k. A. | k. A. | k. A. | k. A. | ● „Ist das Keto?“ | „Sprengt dein Budget“, „Morgen ist ein neuer Tag“; nie „Ketose“ | **Umgesetzt** |  |

## Usability

| Unterkategorie | Merkmal | Carb Manager | Keto.app | Stupid Simple Keto | Senza | My Keto Scanner | Soll unsere App | Stand | Bemerkung |
|---|---|---|---|---|---|---|---|---|---|
| Einstieg | Erstes Ergebnis ohne Bezahlen | ● „fing gut an, wurde schlecht“ | ● | k. A. | k. A. | ● Werbung | Gratis-Auswertungen, Bezahlseite erst danach | **Umgesetzt** |  |
| Einstieg | Ohne Konto | k. A. | k. A. | k. A. | k. A. | k. A. | Kein Konto | **Umgesetzt** |  |
| Einstieg | Deutsch | – nur Englisch | ●●● | – | – | ●● | Deutsch und Englisch | **Umgesetzt** |  |
| Einstieg | Führung in den ersten Tagen | k. A. | k. A. | k. A. | ●●● | k. A. | Plan „Deine ersten Tage“ mit Etappen | **Umgesetzt** |  |
| Alltag | Wenige Tipper je Mahlzeit | ●● Strichcode 2–3 | k. A. | ●●● Kacheln | k. A. | k. A. | Mittelknopf, Auslöser, „Zum Tag“ = 3 Tipper | **Umgesetzt** |  |
| Alltag | Gleiche Mahlzeit mit einem Tipp noch einmal | ●●● Favoriten | k. A. | k. A. | k. A. | k. A. | Leiste „Schnell wieder eintragen“, häufigste zuerst | **Umgesetzt** |  |
| Alltag | Eintrag bearbeiten, vergessene Mahlzeit nachtragen | ●●● | k. A. | k. A. | k. A. | k. A. | Bearbeiten, Datum bis 14 Tage zurück | **Umgesetzt** |  |

## Technik, Tempo, Verlässlichkeit

| Unterkategorie | Merkmal | Carb Manager | Keto.app | Stupid Simple Keto | Senza | My Keto Scanner | Soll unsere App | Stand | Bemerkung |
|---|---|---|---|---|---|---|---|---|---|
| Auswertung | Foto-Erkennung trifft | ●● | k. A. | k. A. | k. A. | ●● | So verlässlich wie ChatGPT; im Zweifel breite Spanne | **Teilweise** | Genauigkeit 4 von 8; Testfotos und Modellwahl vor dem Einreichen |
| Auswertung | Gleiches Foto, gleiches Ergebnis | k. A. | k. A. | k. A. | k. A. | k. A. | Ergebnis beim Speichern festgehalten | **Teilweise** | Gleiches Foto zweimal nicht abgesichert |
| Auswertung | Schätzung bleibt überall Schätzung | – | – | – | – | – | „≈“ und Spanne in Tagebuch, Woche, Export | **Umgesetzt** | Test vorhanden |
| Daten | Einträge gehen nicht verloren | k. A. | k. A. | k. A. | k. A. | ● Einträge verschwinden | Alles lokal | **Umgesetzt** |  |
| Daten | Nur übertragen, was im Datenblatt steht | k. A. | k. A. | k. A. | k. A. | k. A. | Test prüft jede Anfrage gegen das Datenblatt | **Umgesetzt** |  |

## Funktionsumfang

| Unterkategorie | Merkmal | Carb Manager | Keto.app | Stupid Simple Keto | Senza | My Keto Scanner | Soll unsere App | Stand | Bemerkung |
|---|---|---|---|---|---|---|---|---|---|
| Eintragen | Netto-Kohlenhydrate als Hauptwert | ●●● | ●● | ●●● | ●● | ●● | Netto-Spanne groß, Fett und Eiweiß darunter, Rechnung erklärt | **Umgesetzt** |  |
| Eintragen | Mahlzeit per Foto | ●● nur mit Abo | k. A. | k. A. | k. A. | ●● | Foto, auch aus der Mediathek | **Umgesetzt** |  |
| Eintragen | Mahlzeit in einem Satz beschreiben | ●● sprechen | ●● KI-Suche | k. A. | k. A. | k. A. | „Beschreiben statt fotografieren“, Sicherheit höchstens mittel | **Umgesetzt** |  |
| Eintragen | Etikett oder Nährwerttabelle fotografieren | ●● | k. A. | k. A. | k. A. | ●● | Werte vom Etikett, gekennzeichnet „vom Etikett“ | **Teilweise** | Gelesene Werte je 100 g nicht als eigene Tabelle; ohne Testfoto |
| Eintragen | Strichcode scannen | ●●● | k. A. | k. A. | k. A. | k. A. | Bewusst nicht: Datenbank nicht einholbar, Etikett-Foto deckt Verpacktes | **Bewusst nicht** |  |
| Eintragen | Lebensmittel-Datenbank zum Suchen | ●●● | ●●● | ●● | ●●● geprüfte Einträge | k. A. | Bewusst nicht: Foto und Satz statt Suche | **Bewusst nicht** |  |
| Eintragen | Portion und Zutaten mit einem Tipp berichtigen | ●● | k. A. | ●●● Raster für Portionen | k. A. | k. A. | Bestandteil antippen = weglassen, Portion als drei Knöpfe | **Umgesetzt** |  |
| Eintragen | Nachfrage nach versteckten Kohlenhydraten (Soße, Panade) | – | – | – | – | – | Genau eine Frage, Antwort verschiebt die Spanne | **Umgesetzt** | Eigenes |
| Eintragen | Zuckeralkohole richtig rechnen | k. A. | k. A. | k. A. | ●●● je Eintrag geprüft | k. A. | Erythrit und Ähnliches zählen 0 g | **Umgesetzt** | In der KI-Anweisung; ohne Testfoto |
| Eintragen | Wasser trinken eintragen | ●● Knopf „Wasser“ | k. A. | k. A. | k. A. | k. A. | Ein Tipp „ein Glas Wasser“, wichtig in den ersten Tagen | **Neu aufgenommen** | Bisher nicht geplant, neu aufgenommen; niedrige Priorität |
| Eintragen | Restaurant-Gerichte mit geprüften Werten | k. A. | k. A. | k. A. | ●● Restaurant-Karten | k. A. | Bewusst nicht: das Foto vom Teller deckt Essen im Restaurant ab | **Bewusst nicht** |  |
| Budget und Urteil | Tagesbudget mit Rest | ●●● „5 g übrig“ | ●●● | ●●● | ●●● | ●● | Budget frei einstellbar, „noch X g übrig“ | **Umgesetzt** |  |
| Budget und Urteil | Rest schon am Ergebnis, vor dem Speichern | ●●● „17 g übrig“ | k. A. | k. A. | k. A. | ●● | „Danach noch … übrig“ auf der Ergebnis-Karte | **Umgesetzt** |  |
| Budget und Urteil | Urteil vor dem Essen: passt, knapp, sprengt | ● erst nach dem Eintragen | ● | ●● Warnung vor dem Limit | k. A. | ●●● | Budget-Ampel nach dieser Mahlzeit, vom iPhone gerechnet | **Umgesetzt** |  |
| Budget und Urteil | Tausch mit Zahl („Reis weglassen spart 36 bis 54 g“) | – | – | – | – | k. A. | Tausch je Zutat mit Spanne, antippen rechnet ein | **Umgesetzt** |  |
| Budget und Urteil | Warnung beim Näherkommen ans Limit | ●● | k. A. | ●●● „over-limit“ | k. A. | k. A. | Hinweis, wenn der Tag knapp wird | **Teilweise** | Ampel „knapp“ am Ergebnis; kein Hinweis außerhalb des Ergebnisses |
| Budget und Urteil | Besondere Tage ansparen („Food bank“) | k. A. | k. A. | ●●● | k. A. | k. A. | Etwas vom Budget für einen Festtag aufheben | **Neu aufgenommen** | Bisher nicht geplant, neu aufgenommen; niedrige Priorität |
| Budget und Urteil | Fett, Eiweiß, Kalorien als Richtwert | ●●● | ●●● | ●● | ●●● | k. A. | Gerundete Richtwerte mit Herkunft im Plan | **Umgesetzt** |  |
| Weggelassen | Rezepte, Essenspläne, Einkaufsliste | ●●● | k. A. | k. A. | ●●● 5.000 Rezepte | k. A. | Bewusst nicht: überlädt die App | **Bewusst nicht** |  |
| Weggelassen | Fasten-Uhr | ●● | k. A. | ●● | ●● | k. A. | Bewusst nicht: anderes Produkt | **Bewusst nicht** |  |
| Weggelassen | Gewicht, Körperfett, Ketone | ●● Kurve mit Foto | k. A. | ●● | ●● | k. A. | Bewusst nicht: Ampel sagt nichts über den Körper | **Bewusst nicht** |  |
| Weggelassen | Blutzucker, glykämischer Index | k. A. | k. A. | k. A. | k. A. | k. A. | Bewusst nicht: Diabetes ist Sache der Arztpraxis | **Bewusst nicht** |  |

## Drumherum

| Unterkategorie | Merkmal | Carb Manager | Keto.app | Stupid Simple Keto | Senza | My Keto Scanner | Soll unsere App | Stand | Bemerkung |
|---|---|---|---|---|---|---|---|---|---|
| Verlauf und Weitergeben | Wochenverlauf zum Budget | ●●● | k. A. | k. A. | k. A. | k. A. | Balken je Tag in Ampelfarbe, Budget-Linie, Tagebuch 14 Tage | **Umgesetzt** |  |
| Verlauf und Weitergeben | Monatsübersicht | ●● | k. A. | k. A. | k. A. | k. A. | Ampel-Kalender über fünf Wochen | **Umgesetzt** |  |
| Verlauf und Weitergeben | Größte Verursacher der Woche | ●●● „am meisten beigetragen“ | k. A. | k. A. | k. A. | k. A. | Liste: diese Mahlzeiten brachten die meisten Kohlenhydrate | **Geplant** | Im Vorlagen-Blatt übernommen, nicht gebaut |
| Verlauf und Weitergeben | Serie und Etappen | ●● | k. A. | k. A. | ●● | k. A. | Grüne Tage in Folge, Etappen 1 bis 30 Tage, ohne Strafe | **Umgesetzt** |  |
| Verlauf und Weitergeben | Erinnerungen (Mittag, Abend, Wochenrückblick) | ●● | k. A. | k. A. | k. A. | k. A. | Abschaltbar im Profil | **Gebaut, Test offen** | Am iPhone ungeprüft |
| Verlauf und Weitergeben | Export und Teilen | ●● | k. A. | k. A. | k. A. | k. A. | Tabelle für Excel oder Numbers, Schätzungen bleiben als Spanne | **Umgesetzt** |  |
| Verlauf und Weitergeben | Apple Health | k. A. | k. A. | k. A. | k. A. | k. A. | Kohlenhydrate des Tages an Health geben | **Neu aufgenommen** | Bisher nicht geplant; niedrige Priorität |

## Preis und Bezahlmodell

| Unterkategorie | Merkmal | Carb Manager | Keto.app | Stupid Simple Keto | Senza | My Keto Scanner | Soll unsere App | Stand | Bemerkung |
|---|---|---|---|---|---|---|---|---|---|
| Preis | Preis im Monat | 9,49–22,99 € | 7,90 € | ? | ? | 14,99 oder 44,99 €, Laufzeit unklar | 6,99 € (Vorschlag) | **Geplant** | Preis fehlt in der Preisliste; Niels legt ihn fest |
| Preis | Preis im Jahr | 31,99–69,99 € | 29,99 € | ? | ? | 14,99 oder 44,99 €, Laufzeit unklar | 26,99 € (Vorschlag) | **Geplant** |  |
| Fairness | Was gratis ist, bleibt gratis | ● nachträglich gesperrt | ● | k. A. | k. A. | k. A. | Gratis-Umfang im Steckbrief festgeschrieben | **Umgesetzt** |  |
| Fairness | Wenige, klare Stufen, kein Wochenabo | ● viele Stufen | ● vier Stufen | k. A. | k. A. | ●● | Monat und Jahr, 7 Tage kostenlos | **Umgesetzt** |  |

## Schutz

| Unterkategorie | Merkmal | Carb Manager | Keto.app | Stupid Simple Keto | Senza | My Keto Scanner | Soll unsere App | Stand | Bemerkung |
|---|---|---|---|---|---|---|---|---|---|
| Verantwortung | Ab 18, Essstörungs-Hilfe | – | – | – | – | – | Altersgrenze, bei Essstörung keine Kalorien, kein Defizit | **Umgesetzt** | Eigenes |
| Verantwortung | Kein Rat bei Diabetes-Mitteln, Epilepsie, Schwangerschaft | k. A. | k. A. | k. A. | k. A. | k. A. | Satz im Fragebogen und am Ergebnis: „das klärt die Arztpraxis“ | **Umgesetzt** |  |
| Verantwortung | Keine Ketose-Versprechen | ● | ● | k. A. | k. A. | ● | Wort „Ketose“ kommt nicht vor | **Umgesetzt** |  |

## Nischen-Zusatznutzen (das rechtfertigt die Spezialisierung)

| Unterkategorie | Merkmal | Carb Manager | Keto.app | Stupid Simple Keto | Senza | My Keto Scanner | Soll unsere App | Stand | Bemerkung |
|---|---|---|---|---|---|---|---|---|---|
| Vor dem Essen wissen | Ein Hauptschritt: „Tausche …, dann passt es“ | – | – | – | – | k. A. | Ein Satz mit dem einen Schritt, der die Mahlzeit ins Budget bringt | **Umgesetzt** |  |
| Vor dem Essen wissen | Ampel rechnet mit dem echten Tagesrest | ● | – | ●● | – | ● | Gleiche Mahlzeit, anderer Rest, andere Stufe | **Umgesetzt** |  |
| Vor dem Essen wissen | Ehrlich, wenn die Spanne über eine Grenze reicht | – | – | – | – | – | Hinweis „kann knapp oder passend sein“ | **Umgesetzt** |  |

## Widersprüche und Auswahl

- Großer Kreis mit Rezepten, Fasten und Gewicht (Carb Manager, Senza) gegen Einfachheit (Stupid Simple Keto): Wir bleiben bei einer Frage, „passt das ins Budget?“, und lassen Rezepte, Fasten und Gewicht weg.
- Lebensmittel-Datenbank und Strichcode (Carb Manager, Keto.app) gegen Foto und Satz: Die Datenbank ist nicht einholbar. Etikett-Foto und Beschreiben decken Verpacktes und Restaurant ab.
- „Ist das Keto?“ als Urteil (My Keto Scanner) gegen Ehrlichkeit: Unsere Ampel bezieht sich nur auf das eigene Budget und nie auf den Körper.
