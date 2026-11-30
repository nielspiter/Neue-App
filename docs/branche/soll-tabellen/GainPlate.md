# Soll-Tabelle: GainPlate

Stand 2026-11-30 · erzeugt aus `daten/GainPlate.txt` mit `qa/soll_tabellen.py` (nicht von Hand ändern).

**Nische:** Essen fotografieren, Kalorien und Eiweiß zählen, um zuzunehmen (ab 18)

Foto-Kalorien kann inzwischen jede große App, fast alle sind aber fürs Abnehmen gebaut. Fürs Zunehmen gibt es zwei direkte Gegner: die deutsche BULKR (Wochenplan, wöchentliche Anpassung) und BulkMate (Modus für Tage ohne Appetit, Ideen für die Restmenge). Dazu kommen der Maßstab für „Ziel passt sich an“ (MacroFactor), die meistbewertete App in Deutschland (Yazio) und die meistbewertete Foto-App weltweit (Cal AI). Nebenbei verglichen: Fddb (Vorbild für deutsche Lebensmittel und einen guten Gratis-Teil), Foodvisor (am nächsten am wahren Wert im Test des Bayerischen Rundfunks), ProTrack AI (Auswertung ganz auf dem iPhone, ohne Netz), SnapCalorie (Portion mit dem Tiefensensor messen), Klyo (kleine Essensvorschläge nach Aufwand, ebenfalls fürs Zunehmen) und MyFitnessPal (größte Lebensmittel-Liste, breitestes Drumherum).

**Unser Preis:** Monat 5,99 €, Jahr 30,99 €, 7 Tage kostenlos (laut docs/PREISE.md) · **Geprüfte Punktzahl:** 91,5 von 100 (unabhängiger Prüfer, 30.11.), noch nicht zum Einreichen freigegeben

Zeichen: ●●● vorbildlich · ●● vorhanden · ● schwach oder beklagt · – fehlt · k. A. nicht belegt.

## Vergleichs-Apps

| App | Markt | Bewertung | Preise | Warum |
|---|---|---|---|---|
| BULKR | Deutschland | 4,7 Sterne (223 DE) | Monat 6,99 €, Jahr 29,99–39,99 € | Direkter Gegner, deutsch, Wochenplan |
| BulkMate | Großbritannien, auf Deutsch | DE noch keine Wertung, USA 4,1 Sterne (10) | Monat 13,99 €, Jahr 43,99–65,99 €, Angebot 30,99 €, auch Wochenabos | Engster direkter Gegner: Modus ohne Appetit, Ideen für die Restmenge |
| MacroFactor | international | 4,8 Sterne (24.336 USA), 4,7 (722 DE) | Monat 9,99–12,49 €, Jahr 73,99 €, kein Gratis-Teil | Bestes „Ziel passt sich an“ |
| Yazio | Deutschland / Europa | 4,6 Sterne (451.465 DE) | 14,99–83,90 € je Laufzeit, Gratis-Teil mit Werbung | Meistbewertete App in Deutschland |
| Cal AI | international | 4,8 Sterne (377.390 USA), 4,7 (10.391 DE) | 2,99–59,99 € in neun Stufen, „Serie retten“ 0,99 €, Foto nur mit Abo | Meistbewertete Foto-App weltweit |

## Design und Optik

| Unterkategorie | Merkmal | BULKR | BulkMate | MacroFactor | Yazio | Cal AI | Soll unsere App | Stand | Bemerkung |
|---|---|---|---|---|---|---|---|---|---|
| Erscheinungsbild | Ruhiger, aufgeräumter Tagesbildschirm | ●● Ring, Balken, Karten | ●●● kcal und Eiweiß zuerst | ●●● „macht Spaß einzutragen“ | ●● | ●●● „schön und klar“ | Ein Ring, oben eine Zeile „so viel fehlt noch“, sonst Ruhe | **Umgesetzt** | Mit Bild belegt |
| Erscheinungsbild | Hochwertig, ohne Werbung | ●● | ●●● keine Anzeigen laut Anbieter | ●●● | ● Werbung | ●● | Nie Werbung | **Umgesetzt** |  |
| Erscheinungsbild | Eigenes Gesicht (Farbe, Aufbau) | ●● | k. A. | ●● | ●●● | ●●● | Schlicht und sauber im Apple-Stil: Schwarz, Weiß, Grau tragen die Oberfläche; Farbe sparsam und nur mit fester Aufgabe; Apples eigene Schrift; eigene Handschrift im Aufbau, keine Kopie | **Geplant** | Niels 30.11.: MacroFactor wirkt durch die schlichte, saubere Oberfläche hochwertiger. Heute noch warm-orange und verspielter; Umbau geplant |
| Tonfall | Sprache des Zunehmens, keine roten Zahlen | ●● zeigt „kcal übrig“ | ●● Überschuss positiv dargestellt | ●●● urteilt ohne Rot | ● Abnehm-Sprache | ● | „Noch offen“ statt „übrig“, nie Warnfarben | **Umgesetzt** |  |
| Tonfall | Ehrliche Zahlen (Spanne statt Scheingenauigkeit) | – | k. A. | – | – | – eine Zahl, oft falsch | „650 bis 800 kcal“, dazu „gezählt werden …“ | **Umgesetzt** | Bei keinem belegt |
| Tonfall | Herkunft jeder Zahl sichtbar | k. A. | k. A. | k. A. | k. A. | k. A. | An jedem Eintrag steht, woher die Zahl kommt: Packung, feste Liste, eigener Wert oder Foto-Schätzung | **Umgesetzt** | G-A7. Herkunft je Eintrag mit Tests belegt; Etikett läuft als „Packungswert“ |

## Usability

| Unterkategorie | Merkmal | BULKR | BulkMate | MacroFactor | Yazio | Cal AI | Soll unsere App | Stand | Bemerkung |
|---|---|---|---|---|---|---|---|---|---|
| Einstieg | Erstes Ergebnis ohne Bezahlen | ●● | k. A. Gratis-Teil unklar | – kein Gratis-Teil | ●● | ● Foto nur mit Abo | Gratis-Auswertungen, Bezahlseite erst nach dem ersten Ergebnis | **Umgesetzt** |  |
| Einstieg | Ohne Konto nutzbar | k. A. | ● KI nur mit Konto | – | – | – | Kein Konto, sofort los | **Umgesetzt** |  |
| Einstieg | Persönlicher Plan nach kurzem Fragebogen | ●● | ●●● Gewicht, Tempo, Überschuss | ●●● | ●● | ●● langer Fragebogen | Wenige Fragen, dann Plan mit „Das ist eine Rechnung, keine Zusage“ | **Umgesetzt** |  |
| Einstieg | Zwei Wege: Muskeln aufbauen oder wenig Appetit | k. A. | ●● eigener Modus ohne Appetit | k. A. | k. A. | k. A. | Gleich am Anfang wählen: „Muskeln aufbauen“ oder „wenig Appetit, Gewicht zurückgewinnen“; beim zweiten Weg und bei Warnzeichen steigt das Ziel nie von selbst | **Teilweise** | G-A5. Fragen nach Ziel und Appetit gebaut; eigener Weg „Gewicht zurückgewinnen“ fehlt |
| Roter Faden (Niels 30.11.: nichts kürzen, aber jeder Menüpunkt muss sofort Sinn ergeben) | Wegweiser durch die App | k. A. | k. A. | ● viele Untermenüs, Sinn nicht sofort klar | k. A. | ●●● | Eine Seite „So hängt alles zusammen“: Eintragen, Auswerten, Planen, Einstellen; von dort ein Tipp zu jedem Bereich | **Neu aufgenommen** | Neu. Schwäche von MacroFactor laut Niels; bei uns noch nicht gebaut |
| Roter Faden (Niels 30.11.: nichts kürzen, aber jeder Menüpunkt muss sofort Sinn ergeben) | Jeder Menüpunkt sagt in einer Zeile, wofür er da ist | k. A. | k. A. | ● | k. A. | k. A. | Unter jedem Menüpunkt und jeder Kachel eine Zeile „Wofür?“ in einfachen Worten | **Neu aufgenommen** | Neu |
| Roter Faden (Niels 30.11.: nichts kürzen, aber jeder Menüpunkt muss sofort Sinn ergeben) | Menü nach dem Ziel des Nutzers geordnet | k. A. | k. A. | ● nach Funktionen sortiert | k. A. | k. A. | Gruppen „Was esse ich heute?“, „Wie läuft es?“, „Mein Plan“, „Meine Einstellungen“ statt Funktionsnamen | **Neu aufgenommen** | Neu |
| Roter Faden (Niels 30.11.: nichts kürzen, aber jeder Menüpunkt muss sofort Sinn ergeben) | Nächster Schritt ist immer verlinkt | k. A. | ●● | ● | k. A. | ●● | Jede Seite endet mit dem sinnvollen nächsten Schritt (Ergebnis: eintragen; Tagebuch: Lücke füllen; Einblick: Programm anpassen) | **Teilweise** | Auf „Heute“ und am Ergebnis gebaut; auf Einblicken, Programm und Profil fehlt es |
| Roter Faden (Niels 30.11.: nichts kürzen, aber jeder Menüpunkt muss sofort Sinn ergeben) | Volle Tiefe, aber in Schichten | k. A. | k. A. | ●● alles auf einer Ebene | k. A. | ●●● nur einfach | Vorne Foto, Ergebnis, fertig; alle weiteren Funktionen eine Ebene dahinter, nichts gestrichen | **Teilweise** | Schichten sind angelegt (Zeitleiste und „Übersicht anpassen“ als Einstellung); Wegweiser fehlt |
| Alltag | Wenige Tipper je Mahlzeit | ●● etwa 3–4 | ●●● Fenster öffnet Kamera | ●●● schnellstes Eintragen | ●● | ●●● Foto, fertig | Foto, Ergebnis, ein Knopf | **Umgesetzt** | Im Simulator gemessen |
| Alltag | Gleiche Mahlzeit mit einem Tipp noch einmal | ●● Vorlagen (Stern) | ●●● übliche Mahlzeit, ein Tipp | ●●● Favorit samt Portion | ●● Favoriten | k. A. | „Oft gegessen“ auf dem Start, „Noch einmal eintragen“ | **Umgesetzt** |  |
| Alltag | Tage vor und zurück, Mahlzeiten getrennt | ●●● | ●● Mahlzeiten und Kalender | ●●● | ●●● | ●● | Tagebuch je Tag, Frühstück bis Abend getrennt | **Umgesetzt** |  |
| Alltag | Eintrag auf anderen Tag legen, mehrere verschieben | k. A. | k. A. | ●●● auch ganze Tage kopieren | k. A. | k. A. | Datum und Uhrzeit am Eintrag ändern; nach Mitternacht fragt die App „zu gestern?“; mehrere Einträge kopieren oder verschieben, mit Rückgängig | **Teilweise** | G-A10. Datum und Uhrzeit je Eintrag änderbar; „zu gestern?“, mehrere auf einmal und Rückgängig fehlen |
| Alltag | Deutsch, Gramm, deutsche Lebensmittel | ●●● | ●● Deutsch | ● schwache Liste für DE | ●●● | ● US-Einheiten | Deutsch, Gramm, Packungswerte aus offener Lebensmittel-Liste | **Umgesetzt** |  |
| Alltag | Vorlese-Hilfe und große Schrift | k. A. | k. A. | k. A. | k. A. | k. A. | Foto, Ergebnis und Eintragen mit Vorlese-Hilfe (VoiceOver) und größter Schrift geprüft, nichts abgeschnitten | **Teilweise** | G-A16. Große Schrift mit Bildern belegt; Vorlese-Hilfe nur beschriftet, nie am iPhone durchgespielt |

## Technik, Tempo, Verlässlichkeit

| Unterkategorie | Merkmal | BULKR | BulkMate | MacroFactor | Yazio | Cal AI | Soll unsere App | Stand | Bemerkung |
|---|---|---|---|---|---|---|---|---|---|
| Auswertung | Foto-Ergebnis in Sekunden | k. A. | k. A. | k. A. | k. A. | k. A. | Ergebnis in wenigen Sekunden, gemessen am ältesten unterstützten iPhone | **Gebaut, Test offen** | G-A15. Im Simulator 20 bis 29 Sekunden bis ins Tagebuch; Messung am ältesten iPhone fehlt |
| Auswertung | Foto-Erkennung trifft | ●● | k. A. | ●● | ●● gelobt | ● „öfter falsch als richtig“ | An gewogenen Mahlzeiten gemessen, Fehler für Kalorien und Eiweiß getrennt; die Spanne ist daran geeicht | **Teilweise** | G-A14. Vorbild Foodvisor. Gemessen: 20 fremde gewogene Teller, nur Kalorien, Testmodell; eigener Prüfsatz, Eiweiß und endgültiges Modell fehlen |
| Auswertung | Gleiche Mahlzeit, gleiches Ergebnis | k. A. | k. A. | k. A. | k. A. | k. A. | Feste Rechenregel, Wiederholung gemessen | **Teilweise** | Mit dem Testmodell gemessen (575 bis 580 kcal); mit dem endgültigen Modell offen |
| Auswertung | Foto-Auswertung ganz auf dem iPhone, ohne Netz | k. A. | – Netz nötig | – KI beim Anbieter | k. A. | k. A. | Bewusst nicht zum Start: Eine Erkennung auf dem iPhone ist heute deutlich ungenauer, braucht neueste iPhones und einen großen Download | **Bewusst nicht** | Vorbild ProTrack AI. Später erneut prüfen |
| Daten | Gespeichert wird nur auf dem iPhone | k. A. | – KI mit Konto, Nutzungsanalyse | – mit Konto | – mit Konto | – mit Konto | Gespeichert wird nur auf dem iPhone. Das Foto geht zur Auswertung an die KI und wird dort nicht gespeichert; das steht vor dem ersten Foto. Ein Test prüft jede Übertragung gegen das Datenblatt | **Umgesetzt** |  |
| Daten | Alle Daten löschen mit einem Knopf | k. A. | ●●● zurücksetzen, Konto löschen | ●● Einträge und Konto | k. A. | k. A. | Löscht auch Maße, Fotos, eigene Gerichte und Widget | **Umgesetzt** |  |
| Daten | Sicherung für ein neues iPhone, ohne Konto | k. A. | ●● freiwilliges Konto | ●● mit Konto | k. A. | k. A. | Verschlüsselte Sicherungsdatei; Einträge, Gerichte, Gewichte und Einstellungen kommen auf dem neuen iPhone wieder an | **Neu aufgenommen** | G-A12. Bisher nur Tabelle (CSV), kein Wiedereinlesen |

## Funktionsumfang

| Unterkategorie | Merkmal | BULKR | BulkMate | MacroFactor | Yazio | Cal AI | Soll unsere App | Stand | Bemerkung |
|---|---|---|---|---|---|---|---|---|---|
| Eintragen | Mahlzeit per Foto: Kalorien und Eiweiß | ●● | ●● Tellerfoto, Eiweiß zuerst | ●●● Foto plus Beschreibung | ●● | ●● | Foto ergibt Kalorien, Eiweiß, Kohlenhydrate, Fett | **Umgesetzt** |  |
| Eintragen | Gegessen statt serviert | k. A. | k. A. | k. A. | k. A. | k. A. | Nach dem Foto: „alles“, „etwa die Hälfte“ oder „Rest fotografieren“; nur das Gegessene zählt | **Teilweise** | G-A1. Portions-Regler („mehr oder weniger gegessen?“) deckt einen Teil; Frage und Rest-Foto fehlen |
| Eintragen | Ergebnis berichtigen (Posten, Menge) | ●● Menge plus/minus | ●● vor dem Speichern | ●●● einzelne Zutaten | ●● | ●● „mit Details ausbessern“ | Posten abwählen, Portions-Regler, „Was fehlt?“ in einem Satz | **Umgesetzt** |  |
| Eintragen | Frage nach verstecktem Fett (Öl, Butter) | – | k. A. | – | – | – | Ein Tipp: „War Öl oder Butter dabei?“ | **Umgesetzt** | Bei keinem belegt |
| Eintragen | In Worten oder gesprochen eintragen | ●● ein Satz genügt | ●● Beschreibung | ●●● | ●● | k. A. | Satz tippen oder diktieren | **Umgesetzt** |  |
| Eintragen | Nur eine Zahl eintragen (Schnell-Eintrag) | k. A. | ●● von Hand | ●●● kcal und Nährwerte direkt | ●● | k. A. | Kalorien und Eiweiß von Hand eintippen, ohne Suche | **Umgesetzt** | Blatt „Ohne Foto eintragen“ |
| Eintragen | Strichcode scannen | ●● | ●● | ●● | ●●● | ●● | Strichcode mit Packungswerten | **Gebaut, Test offen** | Kamera-Scanner nur am iPhone prüfbar |
| Eintragen | Lebensmittel suchen | ● nur 10.000 Einträge | ●● über 300.000 laut Anbieter | ● schwach für Deutschland | ●●● | ●● | Suche in offener Lebensmittel-Liste, kostet keine Auswertung | **Umgesetzt** | Vorbild Fddb. Keine eigene Riesen-Datenbank, siehe Widersprüche |
| Eintragen | Amtliche deutsche Nährwert-Liste in der App | k. A. | k. A. | k. A. | k. A. | k. A. | Deutsche Grundwerte mit Herkunft auf dem iPhone, damit Suche und Werte auch ohne Netz gehen | **Neu aufgenommen** | Vorbild Fddb. Braucht Prüfung von Nutzungsrecht und Größe; bis dahin offene Liste übers Netz |
| Eintragen | Nährwert-Etikett fotografieren | k. A. | ●●● Etikett lesen, änderbar | ●●● eigener Etikett-Leser | k. A. | k. A. | Etikett fotografieren, Werte je 100 g übernehmen, Menge wählen | **Gebaut, Test offen** | Gebaut, Texterkennung ohne KI, mit Tests; Kamera nur am iPhone prüfbar |
| Eintragen | Eigenes Produkt bei unbekanntem Strichcode | k. A. | ●● eigene Lebensmittel | ●●● auch aus Etikett | k. A. | k. A. | Etikett fotografieren oder Werte tippen, privat speichern; beim nächsten Scan kommt genau dieses Produkt | **Teilweise** | G-A8. Etikett lesen gebaut, gilt aber nur für den einen Eintrag; Speichern zum Strichcode fehlt |
| Eintragen | Eigene Rezepte aus Zutaten anlegen | k. A. | ●● auch mehrere Portionen | ●●● Zutaten und Unterrezepte | ●●● | k. A. | Eigenes Gericht aus Zutaten speichern und als Portion eintragen | **Umgesetzt** | Mit Test, Bau-Lauf grün (30.11.) |
| Eintragen | Gekochtes Gericht nach Gewicht aufteilen | k. A. | k. A. | k. A. | k. A. | k. A. | Topf wiegen, Portion wiegen: „280 g gegessen“ statt „0,37 Portionen“ | **Neu aufgenommen** | G-A9. Eigene Gerichte teilen heute nur nach Portionen |
| Eintragen | Portion mit dem Tiefensensor messen | k. A. | k. A. | k. A. | k. A. | k. A. | Später prüfen. Enger wird die Spanne zuerst über Rückfragen („Milch oder Wasser?“) und „gegessen statt serviert“ | **Geplant** | Vorbild SnapCalorie. Keine Pflicht, ganz hinten in der Reihenfolge |
| Ziel und Plan | Tagesziel als Überschuss | ●●● | ●●● Hauptzweck | ●● | ● fürs Abnehmen | ● | Ziel mit Überschuss, nach Appetit und Tempo | **Umgesetzt** |  |
| Ziel und Plan | Ziel passt sich jede Woche ans echte Gewicht an | ●●● | ●●● wöchentlich | ●●● bester | – | – | Wochen-Abgleich: ein Satz, zwei Gewichte, „übernehmen“ oder „beibehalten“ | **Umgesetzt** | Nie „weniger essen“ bei Essstörungs-Hinweis |
| Ziel und Plan | Echten Tagesbedarf aus Essen und Gewicht errechnen | k. A. | ●●● aus Gewicht und Essen | ●●● eigene Kurve | – | – | Aus Eingetragenem und Gewichtsverlauf den Bedarf schätzen, als ruhige Kurve zeigen und im Abgleich nutzen; bei dünner Datenlage: geschätzter Bedarf und keine Änderung | **Gebaut, Test offen** | Vorbild MacroFactor. „Dein Bedarf“ als Spanne, erst ab genug Tagen. Gebaut mit Tests; Bau-Lauf vom 30.11. nachmittags läuft noch, am iPhone ungeprüft |
| Ziel und Plan | Fehlender Tag ist nie null | k. A. | k. A. | ●●● Teiltage markieren, ausschließen | k. A. | k. A. | Vor dem Abgleich: „War der Tag vollständig eingetragen?“; nicht Eingetragenes zählt nie als „nichts gegessen“; zu wenige brauchbare Tage: Ziel bleibt | **Umgesetzt** | G-A3. Frage „War gestern vollständig?“, unvollständige Tage zählen nicht, Ziel bleibt; mit Tests, Bau-Lauf grün (30.11.) |
| Ziel und Plan | Ziel sperren (mit Arzt oder Beratung vereinbart) | k. A. | k. A. | ●●● manuell statt automatisch | k. A. | k. A. | Ein vereinbartes Ziel lässt sich sperren; der Abgleich überschreibt es nie | **Gebaut, Test offen** | G-A4. Gelöst über Programm „Von Hand“: die App schlägt dann nie etwas vor, einzelne Tage sperrbar. Gebaut mit Tests; Bau-Lauf vom 30.11. nachmittags läuft noch, am iPhone ungeprüft |
| Ziel und Plan | Ziel jederzeit selbst ändern | k. A. | k. A. | ●●● eigener Bereich | ●● | ●● | Kalorien und Eiweiß im Profil verstellen, Fragebogen neu starten | **Umgesetzt** | Zielgewicht und Tempo nur über neuen Fragebogen |
| Ziel und Plan | Nach dem Zunehmen: Halten oder Pause | k. A. | ●● Aufbau und Abbau | ●●● Aufbau, Halten, Abbau | ●● Halten als Ziel | ●● Halten als Ziel | „Gewicht halten“ oder „Ziel pausieren“ ohne neuen Fragebogen; die App drängt dann nicht weiter zum Auffüllen | **Neu aufgenommen** | G-A6. Bisher nicht gebaut |
| Ziel und Plan | Gewichtskurve mit Trend | ●● | ●●● geglättete Wochenlinie | ●●● | k. A. | k. A. | Trendlinie, Tageswerte als Punkte, Ziel-Linie | **Umgesetzt** |  |
| Ziel und Plan | Kalorien und Eiweiß zuerst, Fett und Kohlenhydrate dahinter | ●●● | ●●● weitere Balken zuschaltbar | ●● | ●● | ●● | Ring mit Kalorien und Eiweiß vorn, Fett und Kohlenhydrate in den Details | **Teilweise** | Kalorien und Eiweiß stehen zuerst; Fett und Kohlenhydrate noch auf derselben Karte statt in den Details |
| Ziel und Plan | Wochenplan mit Einkaufsliste | ●●● | k. A. | – | ●● | – | 7 Tage, Gericht tauschen, Einkaufsliste zum Abhaken und Teilen | **Umgesetzt** |  |
| Ziel und Plan | Ausschlüsse gelten überall (ohne Fleisch, Milch, Nüsse) | ● nur Allergen-Marken | k. A. | – | k. A. | – | Einmal wählen, gilt im Wochenplan, bei Auffüll-Ideen und Teller-Zugaben; Abneigungen werden nie vorgeschlagen | **Umgesetzt** | G-A19. Auswahl im Profil, gilt für Wochenplan, Auffüll-Ideen und Zugaben; mit Test, Bau-Lauf grün (30.11.). War bis heute nicht geplant |
| Ziel und Plan | Rezepte „viel Energie, kleine Portion“ | ●●● 500 Rezepte | ●● fertige Tellerideen | – | ●●● 3.000, fürs Abnehmen | – | Gerichte und Auffüll-Ideen mit vielen Kalorien | **Teilweise** | Bisher 12 feste Gerichte und 10 Auffüll-Ideen |
| Ziel und Plan | Wochentage mit eigenen Zielwerten | k. A. | k. A. | ●●● | k. A. | k. A. | Trainingstage antippen, dort Zuschlag in kcal; Ruhetage nie unter dem Grundziel | **Umgesetzt** | Mit Tests, Bau-Lauf grün (30.11.) |
| Ziel und Plan | Auswertung über Woche und Monat (Durchschnitt, erreichte Tage) | k. A. | ●●● Wochenrückblick | ●●● | ●●● | k. A. | Wochen- und Monatsblick: Durchschnitt, Tage im Ziel | **Umgesetzt** | Mit Test, Bau-Lauf grün (30.11.) |
| Ziel und Plan | Vitamine und 100 Nährstoffe | ●● | k. A. | ●●● | ●● | k. A. | Weitere Nährwerte nur aus Packung und Liste, nie aus dem Foto geschätzt; eine Ebene tiefer, nicht auf dem Start | **Gebaut, Test offen** | Vorbild MacroFactor. Gebaut mit Tests; Bau-Lauf vom 30.11. nachmittags läuft noch, am iPhone ungeprüft |
| Ziel und Plan | Wasser, Nahrungsergänzung abhaken | ●● | k. A. | ●● | ●● | k. A. | Wasser und Ergänzungen eintragen, ohne Trinkzwang; liegt im Tagebuch, nicht auf dem Start | **Neu aufgenommen** | Niels 30.11.: alle Funktionen von MacroFactor, nichts bewusst kürzen. War bewusst weggelassen |
| Ziel und Plan | Tag kennzeichnen (unvollständig, Fastentag) | k. A. | – kein Fastentimer | ●● Fastentage | ●● | k. A. | Tag als „unvollständig“ oder „nichts gegessen“ kennzeichnen, damit die Rechnung stimmt; kein Fasten-Programm, im Schutzfall ausgeblendet | **Teilweise** | Niels 30.11.: alle Funktionen von MacroFactor, nichts bewusst kürzen. „Unvollständig“ ist gebaut; „Fastentag“ fehlt. Abnehm-Programme und Trainingsplan gehören nicht zu MacroFactors Kern und bleiben weg |
| Ziel und Plan | Sport und Schritte eintragen, verbrannte Kalorien gutschreiben | k. A. | k. A. | – Trend statt Sport-Zuschlag | ●● | ●● | Bewusst nicht: keine Sportkalorien automatisch gutschreiben; Trainingstage bekommen einen selbst gewählten Zuschlag, den Rest korrigiert der Wochen-Abgleich am Gewicht | **Bewusst nicht** |  |
| Auswertung und Programm (Vorbild MacroFactor, aus Niels' Bildschirmvideo) | Kopfkarte zum Wischen: Woche, Bilanz, Tag | k. A. | k. A. | ●●● | k. A. | k. A. | Drei Ansichten oben auf „Heute“; Woche als sieben Balken | **Gebaut, Test offen** | Gebaut mit Tests; Bau-Lauf vom 30.11. nachmittags läuft noch, am iPhone ungeprüft |
| Auswertung und Programm (Vorbild MacroFactor, aus Niels' Bildschirmvideo) | Umschalten „gegessen“ oder „noch offen“ | ●● nur „übrig“ | k. A. | ●●● | k. A. | k. A. | Ein Tipp wechselt die Sicht; im Schutzfall keine Restzahl | **Gebaut, Test offen** | Gebaut mit Tests; Bau-Lauf vom 30.11. nachmittags läuft noch, am iPhone ungeprüft |
| Auswertung und Programm (Vorbild MacroFactor, aus Niels' Bildschirmvideo) | Übersicht selbst zusammenstellen | k. A. | k. A. | ●●● | k. A. | k. A. | Kacheln an, aus und umsortieren; liegt eine Ebene tiefer, vorne bleibt es einfach | **Gebaut, Test offen** | Gebaut mit Tests; Bau-Lauf vom 30.11. nachmittags läuft noch, am iPhone ungeprüft |
| Auswertung und Programm (Vorbild MacroFactor, aus Niels' Bildschirmvideo) | Einblicke mit Zeitraum (Woche bis alles), Ziellinie und Erklärung | k. A. | k. A. | ●●● | ●● | k. A. | Kacheln Bedarf, Gewichtstrend, Bilanz, Zielfortschritt; jede öffnet eine Seite mit Zeitraum und Erklärung | **Gebaut, Test offen** | Gebaut mit Tests; Bau-Lauf vom 30.11. nachmittags läuft noch, am iPhone ungeprüft |
| Auswertung und Programm (Vorbild MacroFactor, aus Niels' Bildschirmvideo) | Gewohnheiten als Monatsraster (Wiegen, Eintragen) | k. A. | ●● Eintragsserie | ●●● | k. A. | k. A. | Raster ohne Druck, abschaltbar; im Schutzfall ohne Wiegen | **Gebaut, Test offen** | Gebaut mit Tests; Bau-Lauf vom 30.11. nachmittags läuft noch, am iPhone ungeprüft |
| Auswertung und Programm (Vorbild MacroFactor, aus Niels' Bildschirmvideo) | Programm: geführt, gemeinsam oder von Hand | k. A. | k. A. | ●●● | k. A. | k. A. | Geführt (App schlägt vor), gemeinsam (eigene Makros, App passt Kalorien an), von Hand; Eiweiß in Gramm je Kilo | **Gebaut, Test offen** | Gebaut mit Tests; Bau-Lauf vom 30.11. nachmittags läuft noch, am iPhone ungeprüft |
| Auswertung und Programm (Vorbild MacroFactor, aus Niels' Bildschirmvideo) | Tagebuch als Zeitleiste nach Stunden | k. A. | k. A. | ●●● | k. A. | k. A. | Als Einstellung; die einfache Liste bleibt Standard | **Gebaut, Test offen** | Gebaut mit Tests; Bau-Lauf vom 30.11. nachmittags läuft noch, am iPhone ungeprüft |
| Auswertung und Programm (Vorbild MacroFactor, aus Niels' Bildschirmvideo) | Ein Eintragen-Blatt mit Reitern (Scannen, Suchen, KI, Schnell, Eigenes) | ●● | k. A. | ●●● | ●● | ●● | Alle Wege auf einem Blatt, Suchverlauf zuerst | **Gebaut, Test offen** | Gebaut mit Tests; Bau-Lauf vom 30.11. nachmittags läuft noch, am iPhone ungeprüft |
| Auswertung und Programm (Vorbild MacroFactor, aus Niels' Bildschirmvideo) | Export mit Zeitraum, kurz oder ausführlich | k. A. | k. A. | ●●● | k. A. | k. A. | Zeitraum wählen; kurz (ein Tag je Zeile) oder ausführlich (jede Mahlzeit), auch ohne Abo | **Gebaut, Test offen** | Gebaut mit Tests; Bau-Lauf vom 30.11. nachmittags läuft noch, am iPhone ungeprüft |
| Auswertung und Programm (Vorbild MacroFactor, aus Niels' Bildschirmvideo) | Einheiten umstellen (Pfund, Kilojoule) | k. A. | k. A. | ●●● | ●● | ●● | Für andere Länder wählbar | **Geplant** | Vorbild MacroFactor. Für den Start in Deutschland nicht nötig |
| Auswertung und Programm (Vorbild MacroFactor, aus Niels' Bildschirmvideo) | Neues, ruhigeres Aussehen (Etappe 2) | ●● | k. A. | ●●● jede Farbe eine Aufgabe | ●●● | ●●● | Farbe nur für die Hauptaktion und für Nährwerte, vier Schriftgrößen in Apples Schrift, Mahlzeiten als Liste, Foto ist die erste Aktion auf „Heute“ | **Geplant** | Zehn Änderungen von OpenAI im Wortlaut liegen vor, passen zu Niels' Vorgabe; noch nicht gebaut |
| Auswertung und Programm (Vorbild MacroFactor, aus Niels' Bildschirmvideo) | App-Symbol wählen, Einführung neu starten | k. A. | k. A. | ●● | k. A. | k. A. | Kleine Extras im Profil | **Geplant** | Vorbild MacroFactor, niedrige Priorität |
| Auswertung und Programm (Vorbild MacroFactor, aus Niels' Bildschirmvideo) | Schritte zählen | ●● mit Schrittziel | k. A. | ●● | ●● | ●● | Schritte aus Apple Health nur lesen und als Kachel zeigen; keine Kalorien gutschreiben | **Neu aufgenommen** | Niels 30.11.: alle Funktionen von MacroFactor, nichts bewusst kürzen. War bewusst weggelassen |
| Auswertung und Programm (Vorbild MacroFactor, aus Niels' Bildschirmvideo) | Hilfe, Wissensseiten, Wunsch und Fehler melden | ●● Community | k. A. | ●●● | k. A. | k. A. | Hilfe-Seiten mit Suche in der App, „Wunsch senden“ und „Fehler melden“ per Mail; ohne Konto und ohne Server | **Teilweise** | Niels 30.11.: alle Funktionen von MacroFactor, nichts bewusst kürzen. Hilfe-Seiten und „Quellen und Methoden“ gibt es; Suche in der Hilfe, Wunsch- und Fehler-Knopf fehlen. Bot, Abstimmung und öffentliche Liste bräuchten Konto und Server: Entscheidung Niels |
| Auswertung und Programm (Vorbild MacroFactor, aus Niels' Bildschirmvideo) | Alles, was MacroFactor sonst noch kann (Store- und Hilfe-Seiten) | k. A. | k. A. | ●●● | k. A. | k. A. | Jede Funktion von MacroFactor bekommt hier eine eigene Zeile, auch was im Video nicht zu sehen war | **Geplant** | Die vollständige Liste stellt der GainPlate-Strang aus Store- und Hilfe-Seiten zusammen; Zeilen folgen |
| Plan und Dranbleiben (Vorbild BULKR, aus Niels' Bildschirmvideo) | Plan-Fragen: Kochzeit, Geldbeutel, Abwechslung | ●●● | k. A. | – | k. A. | – | Drei Fragen steuern den Wochenplan | **Umgesetzt** | Im grünen Bau-Lauf vom 30.11. |
| Plan und Dranbleiben (Vorbild BULKR, aus Niels' Bildschirmvideo) | Anderen Plan würfeln | ●●● | k. A. | – | k. A. | – | Ein Knopf erstellt einen neuen Wochenplan | **Gebaut, Test offen** | Im Code vorhanden, eigener Test nicht gefunden |
| Plan und Dranbleiben (Vorbild BULKR, aus Niels' Bildschirmvideo) | Zähler bis zum nächsten Wochen-Abgleich („Tag 5 von 14, Wiegungen 1 von 3“) | ●●● | ●● | ●● | k. A. | k. A. | Karte zeigt, was bis zum Abgleich noch fehlt | **Umgesetzt** | Im grünen Bau-Lauf vom 30.11. |
| Plan und Dranbleiben (Vorbild BULKR, aus Niels' Bildschirmvideo) | Sprachbefehle (Siri): „Mahlzeit fotografieren“, „Heute ansehen“ | ●● | k. A. | ●● | k. A. | k. A. | Zwei Kurzbefehle | **Gebaut, Test offen** | Im grünen Bau-Lauf; nur am iPhone prüfbar |
| Plan und Dranbleiben (Vorbild BULKR, aus Niels' Bildschirmvideo) | Seite „Quellen und Methoden“ | ●● | k. A. | ●●● Wissensseiten | k. A. | k. A. | Eine Seite im Profil: woher Formeln und Werte kommen | **Umgesetzt** | Im grünen Bau-Lauf vom 30.11. |
| Plan und Dranbleiben (Vorbild BULKR, aus Niels' Bildschirmvideo) | Vergangenes Gewicht nachtragen | ●● | k. A. | ●● | k. A. | k. A. | Gewicht für einen früheren Tag eintragen | **Geplant** | Im Code nicht gefunden |
| Plan und Dranbleiben (Vorbild BULKR, aus Niels' Bildschirmvideo) | Restaurant-Ketten und Speisekarte fotografieren | ●● | k. A. | k. A. | k. A. | k. A. | Bewusst nicht zum Start: braucht Daten der Ketten | **Bewusst nicht** |  |
| Plan und Dranbleiben (Vorbild BULKR, aus Niels' Bildschirmvideo) | Schummel-Mahlzeiten, Diät-Modus | ●● | k. A. | k. A. | ●● | ●● | Bewusst nicht: Diät-Sprache passt nicht zum Zunehmen mit Schutz | **Bewusst nicht** |  |
| Dranbleiben | Serie und Abzeichen | ●● | ●● Eintragsserie | k. A. | ● Truhen, fehlerhaft | ● verkauft „Serie retten“ | Serie abschaltbar, zeigt nie einen Verlust, wird nie verkauft | **Teilweise** | Serie ohne Strafe gebaut; Ausschalten fehlt |
| Dranbleiben | Erinnerung zur Essenszeit und zum Wiegen | k. A. | ●● nach Planbeginn | k. A. | ●● | k. A. | Uhrzeit frei wählbar, leise, pausierbar, nie mehrere Mahnungen; der Text nennt die fehlende Menge („15 Uhr: 400 kcal fehlen noch“); Wiegen wöchentlich | **Teilweise** | G-A20. Gebaut: aus, bis man sie einschaltet; dann feste Zeiten 13 und 19:30 Uhr mit festem Text, Wiegen montags. Fehlt: eigene Uhrzeit, Pause, fehlende Menge |
| Dranbleiben | Persönliche Appetit-Zeiten | k. A. | k. A. | k. A. | k. A. | k. A. | Nach einer Mahlzeit freiwillig „ging leicht“ oder „ging schwer“; nach einigen Tagen schlägt die App eine eigene Erinnerungszeit vor | **Neu aufgenommen** | G-A21. Später, nach G-A20 |
| Dranbleiben | Kleines Fenster auf dem Startbildschirm (Widget) | ●● | ●●● Werte plus Kamera | ●●● Tageswerte | ●● | k. A. | Widget „Noch x kcal“ | **Gebaut, Test offen** | Gebaut, am iPhone ungeprüft |
| Dranbleiben | Apple Health | ●● | ●●● Gewicht lesen, Ernährung schreiben | ●●● | ●● | ●● | Gewicht aus Health lesen | **Gebaut, Test offen** | Gebaut, am iPhone ungeprüft |
| Dranbleiben | Apple Watch | k. A. | – nur iPhone | ●●● am Handgelenk eintragen | ●● | k. A. | Tagesstand sehen und schnell eintragen am Handgelenk | **Neu aufgenommen** | Niels 30.11.: alle Funktionen von MacroFactor, nichts bewusst kürzen. War zurückgestellt |
| Dranbleiben | Körpermaße und Fortschrittsfotos | ●● | ●● Maße und Fotoreihe | ●●● | ●● | k. A. | Freiwillig und nicht im Einstieg: Maße und Foto-Vergleich, Fotos verlassen das iPhone nie | **Umgesetzt** |  |
| Dranbleiben | Körperfett als eigener Eintrag | ●● im Wochen-Abgleich | k. A. | ●● | k. A. | k. A. | Körperfett selbst eintragen oder aus Bildbeispielen wählen, als Verlauf; im Schutzfall ausgeblendet | **Neu aufgenommen** | Niels 30.11.: alle Funktionen von MacroFactor, nichts bewusst kürzen. Die App schätzt weiterhin nichts aus Fotos (keine Scheinzahlen) |
| Dranbleiben | Freunde und Gemeinschaft | k. A. | k. A. | k. A. | k. A. | k. A. | Bewusst nicht: Vergleich mit anderen setzt unter Druck und braucht ein Konto | **Bewusst nicht** |  |

## Drumherum

| Unterkategorie | Merkmal | BULKR | BulkMate | MacroFactor | Yazio | Cal AI | Soll unsere App | Stand | Bemerkung |
|---|---|---|---|---|---|---|---|---|---|
| Verlauf und Weitergeben | Tagebuch und Verlauf | ●●● | ●● Mahlzeiten und Kalender | ●●● | ●●● | ●● | Alle Tage, alle Mahlzeiten, Summe gegen Ziel | **Umgesetzt** |  |
| Verlauf und Weitergeben | Export | k. A. | ●●● Tabelle in der App | ●●● Zeitraum wählbar | k. A. | k. A. | Tagebuch und Gewicht als Tabelle (CSV), auch ohne Abo | **Umgesetzt** |  |
| Verlauf und Weitergeben | Bericht fürs Arztgespräch | k. A. | k. A. | k. A. | k. A. | k. A. | Eine Seite für den gewählten Zeitraum: Gewichtstrend, „wenig gegessen“ getrennt von „nicht notiert“; Fotos nur nach Auswahl | **Neu aufgenommen** | G-A11. Bisher nur Tabelle (CSV) |
| Verlauf und Weitergeben | Ergebnis teilen | k. A. | k. A. | ●●● Fortschrittskarte | ●● | ●● | Kleiner Teilen-Knopf am Ergebnis, nur nach bewusster Auswahl | **Umgesetzt** |  |

## Preis und Bezahlmodell

| Unterkategorie | Merkmal | BULKR | BulkMate | MacroFactor | Yazio | Cal AI | Soll unsere App | Stand | Bemerkung |
|---|---|---|---|---|---|---|---|---|---|
| Preis | Preis im Monat | 6,99 € | 13,99 €, Angebote wechseln | 9,99–12,49 € | 14,99–83,90 € je Laufzeit, Monat nicht getrennt belegt | ab 2,99 € (Stufen) | 5,99 € | **Gebaut, Test offen** | Preis laut docs/PREISE.md; wird bei Apple eingestellt, dort noch nachsehen |
| Preis | Preis im Jahr | 29,99–39,99 € | 43,99–65,99 €, Angebot 30,99 € | 73,99 € | bis 83,90 € | bis 59,99 € | 30,99 € | **Gebaut, Test offen** | Wie im Monat |
| Fairness | Kostenlos testen | k. A. | ● je nach Angebot | ●●● sieben Tage | k. A. | k. A. | 7 Tage kostenlos, Datum der ersten Abbuchung sichtbar | **Umgesetzt** |  |
| Fairness | Wenige, klare Stufen, keine Zusatzkäufe | ●●● | ● auch Wochenabos | ●●● | ● viele Stufen | – neun Stufen, Zusatzkauf | Genau zwei: Monat und Jahr. Kein Wochenabo, kein Rabatt-Trick | **Umgesetzt** |  |
| Fairness | Abo auf neuem iPhone wiederherstellen, ohne Konto | k. A. | k. A. | k. A. | ● Abo nicht gefunden | ● Abo-Ärger | Knopf „Wiederherstellen“ auf der Bezahlseite und im Profil | **Umgesetzt** |  |
| Fairness | Nach Testende ohne Abo bleibt alles lesbar | k. A. | k. A. | k. A. | k. A. | k. A. | Ohne Abo bleiben Tagebuch, Export und Löschen offen; das Abo schaltet nur neue Auswertungen frei | **Gebaut, Test offen** | G-A17. Im Code sperrt nur die Auswertung; Test für die Zeit nach dem Testende fehlt, Kauf nur am iPhone prüfbar |

## Schutz

| Unterkategorie | Merkmal | BULKR | BulkMate | MacroFactor | Yazio | Cal AI | Soll unsere App | Stand | Bemerkung |
|---|---|---|---|---|---|---|---|---|---|
| Verantwortung | Ab 18, Hinweis bei niedrigem Gewicht oder Essstörung | – | – auch Minderjährige | k. A. | – | – | Altersgrenze, Hilfe-Hinweis, nie „weniger essen“ | **Umgesetzt** | Bei keinem belegt |
| Verantwortung | Schutz greift überall | k. A. | k. A. | k. A. | k. A. | k. A. | Bei Hinweis auf Essstörung pausieren Erinnerungen, Auffüll-Vorschläge und jede Zielsteigerung | **Umgesetzt** | G-A18. Im Schutzfall keine Erinnerungen, kein Zielvorschlag, neutrale Anzeige; mit Tests, Bau-Lauf grün (30.11.) |
| Verantwortung | Zahlenarme Ansicht | k. A. | k. A. | k. A. | k. A. | k. A. | Wahlweise „Mahlzeit notiert“ statt Zahlen, für alle, die das Zählen belastet | **Neu aufgenommen** | G-A13. Bisher nicht gebaut |

## Nischen-Zusatznutzen (das rechtfertigt die Spezialisierung)

| Unterkategorie | Merkmal | BULKR | BulkMate | MacroFactor | Yazio | Cal AI | Soll unsere App | Stand | Bemerkung |
|---|---|---|---|---|---|---|---|---|---|
| Hilfe für Wenig-Esser | „So füllst du heute die Lücke“ mit drei Vorschlägen | – | ●●● Ideen für die Restmenge | – | – | – | Drei Ideen passend zur Lücke, bei kleinem Appetit zuerst Trinkbares | **Umgesetzt** | Auch BulkMate und Klyo haben Vorschläge; mit Spanne und Schutz bei keinem belegt |
| Hilfe für Wenig-Esser | „Heute geht nur wenig“ | k. A. | ●●● eigener Modus ohne Appetit | k. A. | k. A. | k. A. | Höchstens zwei kleine Vorschläge nach klein, kalt, weich, trinkbar oder ohne Kochen, aus eigenen gut vertragenen Speisen; „heute nichts vorschlagen“ gleichwertig | **Teilweise** | G-A2. Vorbild BulkMate, Klyo. Bei kleinem Appetit kommt Trinkbares zuerst (feste Liste); eigene Speisen und „heute nichts vorschlagen“ fehlen |
| Hilfe für Wenig-Esser | „Mach aus diesem Teller 200 kcal mehr“ | – | k. A. | – | – | – | Unter jedem Ergebnis Zugaben mit Zahl (Öl, Käse, Nüsse), passend zum Gericht, mit einem Tipp dazu eingetragen | **Umgesetzt** | Mit Test, Bau-Lauf grün (30.11.). In dieser Verbindung bei keinem belegt |
| Hilfe für Wenig-Esser | Wochen-Abgleich in einem Satz, ohne Fachwörter | ●● | ●● wöchentliche Anpassung | ●● | – | – | „Diese Woche +0,1 kg, Ziel war +0,3: ab morgen 150 kcal mehr“ | **Umgesetzt** |  |

## Widersprüche und Auswahl

- Riesige Lebensmittel-Datenbank (MyFitnessPal, Yazio, Fddb) gegen Ruhe und Klarheit (Cal AI, MacroFactor): Wir nehmen Foto, Satz, Strichcode, Etikett und eine offene Lebensmittel-Liste, später eine amtliche deutsche Liste, aber keine eigene Datenbank zum Durchstöbern.
- Auswertung ganz auf dem iPhone (ProTrack AI) gegen verlässliche Erkennung: Wir wählen die verlässliche Erkennung. Gespeichert wird nur auf dem iPhone, das Foto geht nur zur Auswertung hinaus und das steht vor dem ersten Foto. Später erneut prüfen.
- Voller Umfang (MacroFactor) gegen einfache Bedienung (Cal AI): Niels will beides. Nichts wird gestrichen; vorne bleibt es bei Foto, Ergebnis, fertig, die Tiefe liegt eine Ebene dahinter und ein Wegweiser zeigt den roten Faden. Weitere Nährwerte kommen nur aus Packung und Liste, nie geschätzt aus dem Foto.
- Serie als Druckmittel (Cal AI verkauft „Serie retten“) gegen Freude: Serie ja, aber abschaltbar, nie bestrafen und nie verkaufen.
- Wochenplan mit 500 Rezepten (BULKR) gegen schmale App: Wochenplan ja, aber aus einer kleinen, festen Gericht-Liste ohne KI. Die Liste wächst nach.
- Alle Funktionen von MacroFactor gegen „kein Konto, nichts auf Servern“: Hilfe-Bot, Abstimmung über Wünsche, öffentliche Lebensmittel-Liste und Abgleich zwischen Geräten brauchen ein Konto und Server. Wir bauen dafür Ersatz ohne Konto (Hilfe in der App, Wunsch per Mail, Sicherung als Datei). Ob Niels hier eine Ausnahme will, entscheidet er.
