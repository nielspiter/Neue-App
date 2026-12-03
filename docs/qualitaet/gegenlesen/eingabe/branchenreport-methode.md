# Branchenreport 3.12.2026 – Methode zur Gegenprüfung

Bitte kritisch prüfen: Ist die Methode tragfähig, wo liegen systematische Fehler, welche Quellen fehlen, und wie würdest du Umsätze je App und Land ohne bezahlten Datendienst besser schätzen? Lohnt ein bezahlter Dienst (AppTweak Scale 549 $/Monat mit Umsatzschätzungen, Appfigures 150–600 $/Monat, Sensor Tower ca. 30.000–70.000 $/Jahr) für die Wahl der nächsten 3–5 Apps eines Ein-Personen-Studios? Antwort bitte mit konkreten Verbesserungen, in Deutsch.

## Daten
- Apple-RSS-Ranglisten vom 3.12.2026: „Top Grossing“ gesamt (100) und je Kategorie (100, 23 App-Kategorien + Spiele-Unterkategorien) für USA und 28 europäische Länder; „Top Free“ und „Top Paid“ je Kategorie für 10 Länder. Zusammen 22.666 verschiedene Apps, 18.142 mit Umsatz-Rang.
- Ein Stichtag, nur iPhone/iPad, kein Android, keine Werbeerlöse, keine Web-Abos.

## Umsatzmodell
- Umsatz(Land, Gesamtplatz o) = Anteil(Land)/60 × 365 × 4 Mio. $ × o^-0,9. Annahme: US-Platz 1 ≈ 4 Mio. $/Tag (ChatGPT, abgeglichen mit Sensor Tower: ChatGPT 3,4 Mrd. $ IAP 2025).
- Länder-Anteile (US = 60): GB 5, DE 4,5, FR 3, IT 1,9, ES 1,7, NL 1,2, CH 1, SE 0,8, PL 0,7, … (eigene Schätzung aus öffentlichen Berichten). Europa gesamt ≈ 41 % der USA.
- Kategorieplatz → vergleichbarer Gesamtplatz: je Land und Kategorie Median von (Gesamtplatz/Kategorieplatz) über Apps, die in beiden Listen stehen; ohne Überschneidung Median der Kategorie über alle Länder; mindestens Gesamtplatz 101.
- Markt-Ist = Summe der Apps einer Markt-Gruppe (Regex über Namen, Ausschlüsse von Hand); Potenzial „realistisch“ = US-Markt × Länderanteil/60; Lücke = Potenzial − Ist (je Land gedeckelt).
- Punkte: 0,20 Größe + 0,25 Lücke + 0,15 Nachfrage + 0,15 Machbarkeit + 0,15 schwacher Wettbewerb + 0,10 geringes Risiko (letzte vier von Hand 0–10).

## Abgleich mit offiziellen Zahlen
- Sensor Tower (Jan. 2026): weltweit 167 Mrd. $ In-App 2025 (+10,6 %), USA knapp 60 Mrd. $ (iOS + Android), Apps erstmals vor Spielen, KI-Apps > 5 Mrd. $.
- Apple/Analysis Group (Juni 2026): App-Store-Ökosystem 1,4 Bio. $ 2025, davon digitale Güter 149 Mrd. $.
- Bitkom/research2guidance (Juni 2025): App-Umsatz Deutschland 2025 ≈ 2,2 Mrd. € (beide Plattformen).
- Modell: erfasste Apps USA ≈ 25 Mrd. $/Jahr (nur iOS, nur Listen-Apps), Deutschland ≈ 1,9 Mrd. $. Deutschland wirkt damit eher zu hoch geschätzt (iOS-Anteil in DE geschätzt 55–65 % von 2,2 Mrd. €).

## Ergebnisse (Auszug)
- Größte Lücken US→Europa: Getrennte Eltern, Jagd-Karten (onX Hunt ≈ 53 Mio. $ US, fehlt in Europa; WeHunt in SE), Fahrtenbuch (MileIQ), Krafttraining-Pläne (LADDER ≈ 47 Mio. $ US, Europa kaum), Lkw-Navigation (Trucker Path, Hammer fehlen in Europa).
- Europäische Champions, die nur in wenigen Ländern laufen: Splash Party-Spiele (DE, 14 Länder), MCI Personal Training (DACH), „Rezepte – Was kann ich essen?“, Ornikar (FR) / Driving Test Routes (GB) Führerschein, Meet5.
- Prognose Neueinsteiger Jahr 3 je App meist 0,1–1 Mio. € Kundenzahlungen im mittleren Fall.

Fragen an dich: (1) Ist o^-0,9 und 4 Mio. $/Tag für Platz 1 plausibel? (2) Sind die Länder-Anteile realistisch, besonders DE 7,5 % der USA? (3) Wie Spiele vs. Apps trennen? (4) Welche kostenlosen Quellen fehlen (z. B. Apple-Suchanzeigen-Popularität, Google-Trends, Unternehmens-Berichte)? (5) Kauf eines Datendienstes: ja/nein, welcher, wie lange?
