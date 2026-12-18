# Avinota – kurz vorgestellt

Stand 18.12.2026 · Ordner `Apps/Startbahn` · Leitbild: Flighty (Umsatzführer bei Flug-Trackern)

## Was die App macht
Für alle, die fliegen – Urlauber, Vielflieger, und wer jemanden am Flughafen abholt.
Der Hauptweg:
1. **Flug hinzufügen:** Flugnummer + Tag eintippen oder die **Bordkarte scannen** (Kamera oder Bildschirmfoto, alles auf dem iPhone).
2. **Start-Bildschirm:** die nächste Abflugzeit groß, Gate, Sitz, Terminal, und bei Umstiegen eine **Zeitachse**, ob der Puffer reicht.
3. **Detail:** geplant und erwartet, Gate, Band, Flugzeug und woher das Flugzeug kommt (Zubringer).
4. **Rechte:** Nach Verspätung oder Ausfall rechnet die App aus, ob **Entschädigung nach EU 261** zusteht (250/400/600 €), bis wann, und kopiert ein fertiges Schreiben an die Airline.

Dazu: **Logbuch** (Kilometer, Stunden, Flughäfen, Länder, „einmal um die Erde“), Erinnerungen 24 h und 3 h vor Abflug, CSV-Export, 8 Sprachen mit Sprachwahl, hell/dunkel.

## Was sie anders macht als Flighty
- **Fluggastrechte-Prüfer kostenlos:** Portale nehmen 20–35 % der Entschädigung; Avinota rechnet auf dem iPhone und gibt nichts weiter. Flighty hat das nicht.
- **Ohne Konto, ohne Postfach-Zugriff:** alles bleibt auf dem iPhone.
- **Deutsch und 7 weitere Sprachen** (Flighty nur Englisch), **günstiger** (19,99 €/Jahr statt 59,99 $).
- **Zeit statt Karte:** große ruhige Zeiten und eine maßstäbliche Umsteige-Achse statt einer Weltkarte.

## Die wichtigsten Entscheidungen (je eine Zeile)
- **Name Avinota** („Aviation“ + „Nota“): gemeinsam mit Astra Platz 1 (35 Punkte), Ersatz JetFolio.
- **Logo:** Fallblatt-„A“ wie auf der Abflugtafel, zwei grüne Striche.
- **Grundstil „Taktlinie“:** kühles Hellgrau, feine Linien, Onest/Outfit, Zweistrich-Doppelpunkt in allen Zeiten (Astra 89 / Claude 88).
- **Farbe Rollfeld-Grün:** nach drei Blindprüfungen die einzige freie Farbe, die sich von unseren anderen Apps abhebt; nur als Akzent.
- **Start = große Zeit + Bordkarte** (Alternative „Abflugtafel zuerst“ liegt als Schalter im Code).
- **Preis (Vorschlag):** gratis 3 kommende Flüge + Rechte-Prüfer + Logbuch; Plus 19,99 €/Jahr oder 2,99 €/Monat, 7 Tage gratis, kein Wochenabo.
- **Daten:** Fassung 1 verlässt nichts das iPhone; Flugzeiten sind bis zu Ihrem Ja zu einem Datenanbieter **Beispiele** (überall so markiert).

Ausführliche Begründung mit Bildern und Alternativen je Bildschirm: [BEGRUENDUNG.md](BEGRUENDUNG.md).
Entscheidungsweg: [koordination/entscheidungen/flugtracker.md](https://github.com/nielspiter/Neue-App/blob/claude/project-thread-cznay1/koordination/entscheidungen/flugtracker.md).

## Wo die App steht
Alle Bildschirme gebaut, 8 Sprachen, Bezahlseite, Datenblatt, Store-Texte (gegengelesen), Hilfe- und Datenschutzseite, Tests für Rechner, Bordkarte, Logbuch und Erinnerungen.
Die drei Baufehler aus dem letzten Prüflauf sind behoben; der neue Prüflauf wartet auf einen freien Mac in GitHub.
**TestFlight:** Die App-Kennung bei Apple ist angelegt (18.12.); der Upload klappt, sobald der App-Eintrag in App Store Connect existiert (Punkt 1 unten).

## Was Sie tun müssten (gebündelt, `koordination/FUER_NIELS_AM_ENDE.md`)
1. **App-Eintrag in App Store Connect anlegen** (ca. 3 Min.): Name „Avinota – Flug-Tracker“, Bundle-ID `com.nielspiter.avinota`, SKU `avinota`. Ohne ihn nimmt Apple die Testversion nicht an.
2. **Flugdaten-Anbieter** (Geld): Empfehlung AeroDataBox (ab ca. 0–30 $/Monat). Erst damit zeigt die App echte Zeiten.
3. **Rechtstexte** des Rechte-Prüfers prüfen lassen, **Markenprüfung** „Avinota“, Anbieter-Angaben auf der Datenschutzseite.
4. Ihr **Ja zum Einreichen** im App Store.
