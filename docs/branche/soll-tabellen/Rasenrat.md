# Soll-Tabelle: Rasenrat

Stand 2026-11-30 · erzeugt aus `daten/Rasenrat.txt` mit `qa/soll_tabellen.py` (nicht von Hand ändern).

**Nische:** Rasen oder Unkraut fotografieren: was fehlt, welche Ursachen in Frage kommen, was jetzt zu tun ist und wie viel wovon

In Deutschland gibt es einen direkten Gegner: RasenCoach (seit März 2026, teuer, ein Update löschte Verläufe). Die großen US-Apps verkaufen Dünger, der Plan ist ihre Verkaufsliste. Deutsche Tagebuch-Apps haben treue Nutzer, aber kein Foto und kein Urteil. Verglichen wird deshalb mit dem direkten Gegner (RasenCoach), der bestbewerteten Planer-App (Lawn Dominator), der größten Plan-App mit Laden (Yard Mastery), dem deutschen Rasen-Tagebuch (RASN) und der größten deutschen Garten-App (Plantura).

**Unser Preis:** Vorschlag laut Datenblatt der App: Monat 4,99 €, Jahr 24,99 €, 7 Tage kostenlos (fehlt in PREISE.md; 10 % unter RasenCoach wären 11,99 € und 53,99 €, unter Lawn Dominator 5,99 € und 26,99 €) · **Geprüfte Punktzahl:** 56,0 von 100 (unabhängiger Prüfer, 28.11., Messlatte 2.0, ohne ein einziges Bildschirmfoto); seither nicht neu geprüft

Zeichen: ●●● vorbildlich · ●● vorhanden · ● schwach oder beklagt · – fehlt · k. A. nicht belegt.

## Vergleichs-Apps

| App | Markt | Bewertung | Preise | Warum |
|---|---|---|---|---|
| RasenCoach | Deutschland | 4,0 Sterne (14 DE), geschrieben 3,0 (nur 2) | Monat 12,99 €, Jahr 59,99 €, einmalig 129,99 € | Direkter deutscher Gegner, Hauptvorlage |
| Lawn Dominator | USA | 4,9 Sterne (159 USA), geschrieben 4,8 | Monat 6,99 €, Jahr 29,99 €, einmalig 44,99 € | Bester Planer, Wetter, Widgets |
| Yard Mastery | USA | 4,8 Sterne (8.813 USA), geschrieben 4,1 | nicht auslesbar, Laden dahinter | Plan in großer Zahl bewährt |
| RASN | Deutschland | 4,1 Sterne (29 DE), geschrieben 3,9 | Pro 29,99 € | Deutsches Rasen-Tagebuch |
| Plantura | Deutschland | 4,6 Sterne (16.525 DE), geschrieben 4,9 | gratis, verkauft eigene Produkte | Größte deutsche Garten-App |

## Design und Optik

| Unterkategorie | Merkmal | RasenCoach | Lawn Dominator | Yard Mastery | RASN | Plantura | Soll unsere App | Stand | Bemerkung |
|---|---|---|---|---|---|---|---|---|---|
| Erscheinungsbild | Ruhig, ein klarer nächster Schritt oben | ●●● „nächster sinnvoller Schritt“ | ● „zu voll“ | k. A. | k. A. | k. A. | Hauptschritt-Karte oben, Moosgrün und Stroh-Gold | **Gebaut, Test offen** | Kein Bildschirmfoto geprüft; Urteil von Niels steht aus |
| Erscheinungsbild | Befund in Worten statt Gesamtnote | ● Zustandszahl auf den Punkt | k. A. | k. A. | – | k. A. | Vier Merkmale in Stufen (Dichte, Farbe, Moos, Unkraut), je mit Grund | **Umgesetzt** | Mit Tests belegt |
| Tonfall | Einfache Sprache ohne Fachbegriffe | k. A. | ● Fachbegriffe für Kenner | k. A. | k. A. | k. A. | Alltagsdeutsch, „so prüfst du es“ | **Umgesetzt** |  |

## Usability

| Unterkategorie | Merkmal | RasenCoach | Lawn Dominator | Yard Mastery | RASN | Plantura | Soll unsere App | Stand | Bemerkung |
|---|---|---|---|---|---|---|---|---|---|
| Einstieg | Erster Befund ohne Bezahlen | k. A. | k. A. | ● Plan hinter Bezahlseite | k. A. | ●●● gratis | 3 Prüfungen gratis, Rechner und Kalender immer frei | **Umgesetzt** |  |
| Einstieg | Ohne Konto | k. A. | k. A. | ● | ● Anmeldung seit Wochen kaputt | k. A. | Kein Konto | **Umgesetzt** |  |
| Einstieg | Deutsch | ●●● | – | – | ●●● | ●●● | Deutsch und Englisch | **Umgesetzt** |  |
| Einstieg | Garten-Profil einmal anlegen | ●●● Fläche, Boden, Licht, Geräte | k. A. | k. A. | k. A. | k. A. | Nutzung, Sonne, Boden, Klima, Fläche im Fragebogen | **Umgesetzt** |  |
| Ablauf | Wenige Tipper bis zum Befund | ●● etwa 2–3 | k. A. | k. A. | – kein Foto | k. A. | Beim zweiten Mal 3 Tipper: Prüfen, Auslösen, Foto nehmen | **Teilweise** | Nach Code geschätzt, am Gerät nicht gezählt |
| Ablauf | Nachkontrolle derselben Stelle ohne Gratis-Verbrauch | k. A. | k. A. | k. A. | k. A. | k. A. | Neues Foto einer gespeicherten Stelle kostet keine Auswertung | **Umgesetzt** |  |

## Technik, Tempo, Verlässlichkeit

| Unterkategorie | Merkmal | RasenCoach | Lawn Dominator | Yard Mastery | RASN | Plantura | Soll unsere App | Stand | Bemerkung |
|---|---|---|---|---|---|---|---|---|---|
| Auswertung | Ergebnis in Sekunden | k. A. | k. A. | k. A. | k. A. | k. A. | Befund in wenigen Sekunden | **Gebaut, Test offen** | Am echten iPhone nicht gemessen |
| Auswertung | Rat mit Bezug zum eigenen Foto | k. A. | k. A. | k. A. | – | k. A. | Jeder Satz nennt ein Merkmal aus dem Bild | **Teilweise** | Nie mit echten Testfotos gemessen; Modellwahl vor dem Einreichen |
| Auswertung | Nicht-Rasen wird erkannt | k. A. | k. A. | k. A. | k. A. | k. A. | Kunstrasen, Teppich, Salat werden abgelehnt und zählen nicht | **Teilweise** | Ablehnung „kein Rasen“ gebaut und zählt nicht; die KI-Anweisung nennt Kunstrasen nicht, kein Testfoto dazu geprüft |
| Auswertung | Ehrliche Sicherheit statt „sicher erkannt“ | ● Zahl auf den Punkt | k. A. | k. A. | k. A. | k. A. | „Gut erkennbar“, „Wahrscheinlich“, „Unsicher“, „nicht zu sehen“ | **Umgesetzt** |  |
| Daten | Daten nur auf dem iPhone | k. A. | k. A. | k. A. | ● Konto | k. A. | Alles lokal | **Umgesetzt** |  |
| Daten | Verlauf geht nie verloren | ● Update löschte den Verlauf | k. A. | ● Einträge verschwinden | k. A. | k. A. | Sicherung als Datei, Wiederherstellen ohne Doppelte | **Umgesetzt** | Mit Test belegt |

## Funktionsumfang

| Unterkategorie | Merkmal | RasenCoach | Lawn Dominator | Yard Mastery | RASN | Plantura | Soll unsere App | Stand | Bemerkung |
|---|---|---|---|---|---|---|---|---|---|
| Befund | Foto ergibt Befund mit Ursache | ●● | k. A. | k. A. | – | k. A. | Zwei bis drei Ursachen, je „woran erkannt“ | **Umgesetzt** |  |
| Befund | Probe statt Urteil, wenn das Foto nicht reicht | – | – | – | – | – | „Sode anheben“, „Spatenprobe“, „Bodentest“ | **Umgesetzt** | Eigenes |
| Befund | Unkraut bestimmen, ohne Gift bekämpfen | k. A. | k. A. | k. A. | k. A. | k. A. | Name, was es über den Boden verrät, Lösung natürlich, von Hand, Pflege | **Umgesetzt** |  |
| Befund | Betroffener Anteil | ●● Teilwerte | k. A. | k. A. | – | k. A. | „etwa ein Viertel betroffen“ | **Umgesetzt** |  |
| Befund | Grasart bestimmen | k. A. | k. A. | ●● | – | k. A. | Bewusst nicht: bei deutschen Mischungen ohne Nutzen | **Bewusst nicht** |  |
| Befund | Gesamtnote (Rasen-Zahl) | ●● „RasenScore“ | – | – | – | – | Bewusst nicht: sagt nicht, was zu tun ist | **Bewusst nicht** |  |
| Befund | Fragen an eine KI (Coach) | ●● mit Foto und Plan | k. A. | k. A. | k. A. | k. A. | Bewusst nicht: freies Gespräch ist die Hauptquelle von 1-Stern-Bewertungen | **Bewusst nicht** |  |
| Plan und Mengen | Ein nächster Schritt mit Zeitfenster und Menge | ●●● | ●● | ●● | – | k. A. | Hauptschritt mit Aufgabe, Zeitfenster und Gramm für die eigene Fläche | **Umgesetzt** |  |
| Plan und Mengen | „Jetzt lieber nichts tun, weil …“ | ●●● bei Hitze, Frost, Regen | k. A. | k. A. | – | k. A. | Eigene Antwort, wenn nichts zu tun ist | **Umgesetzt** |  |
| Plan und Mengen | Jahresplan nach Region und Monat | ●● | ●●● | ●● | k. A. | k. A. | Pflegekalender nach Nutzung, Sonne, Klima, Problemen, auch Südhalbkugel | **Umgesetzt** | Tabelle ohne geprüfte Quelle, als „Richtwert“ gekennzeichnet |
| Plan und Mengen | Erinnerung an Pflegeschritte | ●● | ●●● | ●● | k. A. | k. A. | Mitteilung am Monatsanfang, nur auf dem iPhone | **Gebaut, Test offen** | Gebaut; Mitteilung am iPhone ungeprüft |
| Plan und Mengen | Mengenrechner für Dünger, Saat, Kalk, Wasser | ●● am Schritt | ●● | k. A. | k. A. | k. A. | Gratis, ohne Foto, Warnung bei zu viel | **Umgesetzt** | Mit Tests belegt |
| Plan und Mengen | Eigenes Produkt mit Packungswert | ● Produkte aus dem Laden | k. A. | ● eigene Ware | k. A. | ● eigene Ware | Wert je m² von der Packung, Plan und Rechner nehmen ihn | **Umgesetzt** |  |
| Plan und Mengen | Wetter und Bodentemperatur einbeziehen | ●● lokales Wetter | ●●● Bodentemperatur, Gradtage | k. A. | k. A. | k. A. | „Erst ab 10 °C Boden“ mit echtem Wetter, ohne Standort zu speichern | **Geplant** | Im Soll für später; heute nur Faustregel im Text |
| Plan und Mengen | Regen mitzählen, Gießen überspringen | k. A. | ●●● | k. A. | k. A. | k. A. | „Es hat geregnet, heute nicht gießen“ | **Geplant** | Hängt am Wetter; im Vorlagen-Blatt als fehlend vermerkt |
| Plan und Mengen | Nachsaat begleiten, bis das Gras steht | k. A. | ●●● Gießplan | k. A. | k. A. | k. A. | Nach dem Nachsäen täglicher Gieß-Hinweis für drei Wochen | **Neu aufgenommen** | Bisher nicht geplant, neu aufgenommen |
| Plan und Mengen | Mehrere Rasenflächen getrennt | k. A. | ●●● Abschnitte | k. A. | k. A. | k. A. | Vorgarten und Garten mit eigener Fläche und eigenem Plan | **Neu aufgenommen** | Bisher nicht geplant; heute gibt es nur Stellen innerhalb einer Fläche |
| Plan und Mengen | Jahreskosten im Blick | ●● Übersicht | k. A. | k. A. | k. A. | k. A. | Ausgaben für Dünger und Saat je Jahr | **Neu aufgenommen** | Bisher nicht geplant; niedrige Priorität |
| Plan und Mengen | Anbindung an die Bewässerungs-Steuerung | k. A. | ●● Sprenger-Steuerung | k. A. | k. A. | k. A. | Bewusst nicht: Technik für Kenner, braucht fremde Geräte und Konten | **Bewusst nicht** |  |

## Drumherum

| Unterkategorie | Merkmal | RasenCoach | Lawn Dominator | Yard Mastery | RASN | Plantura | Soll unsere App | Stand | Bemerkung |
|---|---|---|---|---|---|---|---|---|---|
| Verlauf und Verwalten | Tagebuch: was wurde wann gemacht | ●● erledigte Schritte | ●●● Protokoll je Dünger | ●● | ●●● | k. A. | Abhaken ergibt Eintrag; eigene Einträge (gemäht, gegossen, gedüngt, nachgesät) | **Umgesetzt** |  |
| Verlauf und Verwalten | Foto-Verlauf derselben Stelle | ●● | k. A. | k. A. | – | k. A. | Stellen benennen, Vorher und Jetzt nebeneinander, Merkmal-Verlauf | **Umgesetzt** |  |
| Verlauf und Verwalten | Plan verweist auf das Foto, aus dem er entstand | k. A. | k. A. | k. A. | – | k. A. | Jede Plan-Zeile nennt Befund und Datum | **Teilweise** | Hauptschritt nennt den Befund, die Plan-Zeile noch nicht |
| Verlauf und Verwalten | Unkraut-Funde sammeln | k. A. | k. A. | k. A. | k. A. | k. A. | „Deine Funde“ mit Anzahl und Datum | **Umgesetzt** |  |
| Verlauf und Verwalten | Kleines Fenster auf dem Startbildschirm | k. A. | ●●● Countdown zur nächsten Arbeit | k. A. | k. A. | k. A. | Fenster „nächste Arbeit in … Tagen“ | **Geplant** | Kern-Wunsch, nicht gebaut |
| Weitergeben | Befund teilen | k. A. | k. A. | k. A. | k. A. | k. A. | Befund als Text, ohne Mengen und Mittel | **Umgesetzt** |  |
| Weitergeben | Plan teilen | k. A. | k. A. | k. A. | k. A. | k. A. | Jahresplan als Text | **Umgesetzt** |  |
| Weitergeben | Plan als Kalender-Eintrag | k. A. | k. A. | k. A. | k. A. | k. A. | Pflegeschritte in den iPhone-Kalender übernehmen | **Geplant** | Im Soll vermerkt, nicht gebaut |

## Preis und Bezahlmodell

| Unterkategorie | Merkmal | RasenCoach | Lawn Dominator | Yard Mastery | RASN | Plantura | Soll unsere App | Stand | Bemerkung |
|---|---|---|---|---|---|---|---|---|---|
| Preis | Preis im Monat | 12,99 € | 6,99 € | ? | – | 0 € | Vorschlag 4,99 € | **Gebaut, Test offen** | Nicht in PREISE.md; Höhe entscheidet Niels, bei Apple prüfen |
| Preis | Preis im Jahr | 59,99 € oder einmalig 129,99 € | 29,99 € oder einmalig 44,99 € | ? | einmalig 29,99 € | 0 € | Vorschlag 24,99 € | **Gebaut, Test offen** | Rasen ist Saison-Sache; Jahr deutlich unter RasenCoach |
| Fairness | Kostenlos testen, Abbuchungstag sichtbar | k. A. | k. A. | k. A. | k. A. | k. A. | 7 Tage kostenlos, Datum der ersten Abbuchung | **Gebaut, Test offen** | Abbuchungstag im Code; die Testzeit muss bei Apple eingetragen sein, am iPhone ungeprüft |
| Fairness | Rechner und Kalender immer frei | k. A. | k. A. | ● Plan hinter Bezahlseite | k. A. | ●●● | Bezahlt wird nur für mehr Fotos und den Stellen-Verlauf | **Umgesetzt** |  |
| Fairness | Kein Wochenabo, keine Zusatzkäufe | ●● | ●●● | k. A. | ●●● einmalig | ●●● | Zwei Stufen: Monat und Jahr | **Umgesetzt** |  |

## Schutz

| Unterkategorie | Merkmal | RasenCoach | Lawn Dominator | Yard Mastery | RASN | Plantura | Soll unsere App | Stand | Bemerkung |
|---|---|---|---|---|---|---|---|---|---|
| Verantwortung | Keine verbotenen Mittel, kein Essig oder Salz | k. A. | ● Mittel für US-Recht | ● verkauft Mittel | k. A. | ● eigene Mittel | Nie Unkrautvernichter, Wirkstoffe, Hausmittel; Kalk nur nach Bodentest | **Umgesetzt** |  |
| Verantwortung | Mengen nie aus der KI, mit Obergrenze | k. A. | k. A. | k. A. | k. A. | k. A. | Mengen nur aus dem festen Rechner, Warnung bei zu viel | **Umgesetzt** |  |

## Nischen-Zusatznutzen (das rechtfertigt die Spezialisierung)

| Unterkategorie | Merkmal | RasenCoach | Lawn Dominator | Yard Mastery | RASN | Plantura | Soll unsere App | Stand | Bemerkung |
|---|---|---|---|---|---|---|---|---|---|
| Was eine allgemeine Garten-App oder ChatGPT nicht bietet | „Wir verkaufen nichts“ | ● Knopf zum Laden | ●● | – Plan als Verkaufsliste | ●● | – verkauft eigene Ware | Keine Marken, keine Provision, sichtbar auf dem Start | **Umgesetzt** |  |
| Was eine allgemeine Garten-App oder ChatGPT nicht bietet | Mehrere Ursachen mit Probe zum Unterscheiden | – | – | – | – | – | „wahrscheinlich / möglich / eher nicht“, je mit Probe | **Umgesetzt** |  |
| Was eine allgemeine Garten-App oder ChatGPT nicht bietet | Schonende Lösung zuerst | k. A. | – | – | k. A. | k. A. | Natürlich, dann von Hand, dann Pflege | **Umgesetzt** |  |
| Was eine allgemeine Garten-App oder ChatGPT nicht bietet | Foto, Plan, Rechner und Tagebuch in einer App, ohne Konto | ●● | ● kein Foto | ● | ● kein Foto | ● | Alles auf dem iPhone, deutsch | **Umgesetzt** |  |
| Was eine allgemeine Garten-App oder ChatGPT nicht bietet | Schneller als ein neuer Chat | – | – | – | – | – | Fläche, Klima, Packungswert und Stellen sind gemerkt | **Umgesetzt** |  |

## Widersprüche und Auswahl

- Gesamtnote (RasenCoach) gegen klaren Rat: Eine Zahl sagt nicht, was zu tun ist. Wir zeigen vier Merkmale in Worten und einen nächsten Schritt.
- Produktvorschlag mit Laden (RasenCoach, Yard Mastery, Plantura) gegen Vertrauen: Wir nennen Düngertyp und Menge, nie eine Marke; das eigene Produkt trägt man selbst ein.
- Tiefe für Kenner (Lawn Dominator: Gradtage, Wachstumsregler) gegen einfache Bedienung: Wir übernehmen Bodentemperatur und Regen als einfache Hinweise, keine Fachwerte.
- KI-Coach zum Fragen (RasenCoach) gegen Verlässlichkeit: Statt freiem Gespräch gibt es feste Proben zum Selbstprüfen.
