# Leitbild-Verfahren für alle Apps (Inhaber, 13.12.2026)

Auftrag des Inhabers (13.12.2026, ~20:00 UTC, Chat „Apps · Koordination · Teil 1“, sinngemäß, Kernsätze wörtlich):
„Ich möchte, dass du das quasi im Hintergrund machst für alle Apps. Und dazu die gesamten Erfahrungen, die du jetzt gesammelt
hast, hier bei Wiederwert und bei GainPlate […] durch Erforschung, wie wirklich dann der Branchenführer aussieht, wie ist da die
Menüführung. Und ich möchte das eigentlich, dass du das so versuchst […] nachzubauen mit geringen Änderungen, was das Design
angeht. Und Funktionalität kannst du eigentlich so lassen im ersten Schritt und gar nichts verändern. Nur, dass du genauso wie du
eben zum Beispiel mir verschiedene Szenarien gezeigt hast, wie man das alles visualisieren kann, so möchte ich auch nach deiner
Auswahl Visualisierung haben und Umsetzung für die jeweiligen Apps.“ Beide Zugänge ohne Pause nutzen; Mac aus → über GitHub bauen;
der Inhaber richtet nichts ein.

## Ablauf je App (aus GainPlate und Wiederwert gelernt)

1. **Branchenführer bestimmen.** Aus `docs/branche/` (Marktberichte) und den App-Store-Ranglisten DE/US: die erfolgreichste App
   der Kategorie (Umsatz, Bewertungen, Downloads). Bei GainPlate war es Cal AI, bei Wiederwert die Marktplatz-Apps und Clasify.
2. **Leitbild erforschen, ohne zu kopieren.** Quellen: App-Store-Seite (Bildschirmfotos, Beschreibung, „Neu“-Texte), Hilfe-Seiten
   und Anleitungen des Anbieters, Bewertungen, Berichte, Foren; Videos nur über erreichbare Wege (Gemini-Auswertung nach
   `docs/Recherche_mit_Gemini.md` im Repo apotheken-gehirn, oder Abschriften). Festhalten: Menüleiste, Startseite, Kernabläufe
   Schritt für Schritt, Zahl der Tipps je Kernaufgabe, Bezahlseite. Ergebnis: `Apps/<App>/LEITBILD.md` (eigene Worte, Quellen mit Datum).
3. **Soll = Funktionen und Menüführung des Leitbilds in den Kernfunktionen, im ersten Schritt unverändert.** Eigenes Aussehen:
   eigene Farben, Formen, Schrift, Symbole, eigener Name und eigene Texte. Nie Bilder, Logos, Texte oder Namen des Leitbilds übernehmen
   (feste Regel des Inhabers, Apple-Regel 4.1 gegen Nachahmer). Die App behält ihren echten eigenen Nutzen (Apple 4.3) und ihre
   Aufbau-Variante (`docs/VARIANTEN.md`).
4. **Entwurfsseite wie bei GainPlate** (Design-Artifact): je Bildschirm (Startseite, Kernablauf, Menüleiste, Liste/Verlauf,
   Fortschritt/Ergebnis, Profil, Gesamtbild) zwei Sätze Entwürfe (eigener Satz und unabhängiger Satz eines zweiten Modells), daraus
   eine Rangliste Platz 1–4 mit je einem Satz Begründung. Der Inhaber wählt je Bildschirm (wie am 13.12. bei GainPlate).
5. **Bauen** nach Wahl des Inhabers auf dem App-Zweig, offline geprüft (kernimport, Quelltext-Wächter, check_strings, Zähl-Annahmen).
6. **Ein Prüflauf + Testversion** (Regel 10.12.: ein Lauf je Testversion; Ja des Inhabers – sein Auftrag vom 13.12. gilt als Ja
   für den einen Lauf je fertiger Testversion). Bau bei GitHub (Repo öffentlich → kostenlos); der Mac ist für diese Apps nicht nötig.
7. **Rückmeldung des Inhabers** (Video vom iPhone oder Auswahl) → nächste Runde. Fertig ist ein Punkt erst, wenn er ihn auf dem
   iPhone gesehen und abgenommen hat.

## Reihenfolge und Verteilung

- Je Familie zuerst der Champion (`docs/PORTFOLIO.md`, „Familien und Champions“), Geschwister-Apps derselben Familie erst danach
  und deutlich unterschieden (sonst Gefahr Apple 4.3, zu ähnliche Apps). Rotstift bleibt ausgenommen (Rechtsfrage), Fahrtenbuch
  braucht die Steuerberater-Prüfung.
- Gleichzeitig höchstens zwei Apps je Zugang in Arbeit (Verbrauch, Reserve Konto 1 ca. 20 %).
- Zugang 1 (Start 13.12.): **Fangbuch** (Familie 8) und **Wandklar** (Familie 4). Zugang 2: **Zutatenklar** (Familie 5, schon
  seins) und **Stilfaden** (Familie 7). Danach Haarbild (6), Fundwert/Habgut (1), dann die Geschwister.
- Ein Bau-Chat je App; Wechsel ab ~150.000 Tokens mit Übergabe im Repo. Koordination über `docs/abstimmung/` und den Koordinator.

## Grobe Dauer (Schätzung aus GainPlate und Wiederwert, keine Messung)

Je App bis zur ersten Testversion mit gewähltem Aussehen etwa 3 bis 6 Tage Chat-Arbeit (Leitbild 1 Tag, Entwürfe 1 Tag, Bau 2–4 Tage);
bis zur Abnahme durch den Inhaber 1 bis 3 Rückmelde-Runden. Mit vier Apps gleichzeitig (zwei je Zugang) etwa 5 Durchgänge für
rund 20 Apps, also grob 2 bis 3 Monate bis zu ersten Testversionen aller Apps; Engpässe sind die Rückmeldungen des Inhabers und
das Wochenkontingent, nicht die Bau-Rechner.
