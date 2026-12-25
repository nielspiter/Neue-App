# Hinweise zur zweiten Beurteilung von Wiederwert (29.11.2026)

Dies ist die zweite Beurteilung. Dein erstes Urteil (Stand 7750498) liegt bei (`app-wiederwert-1.md`). Bitte prüfe
zuerst, welche deiner zehn Punkte jetzt erfüllt sind, welche nur teilweise und welche nicht, und urteile dann neu.

## Was sich seit dem ersten Urteil geändert hat (Stand Sammelzweig 3e9f1ea7)

- Nur belegte oder vom Nutzer bestätigte Angaben gehen ins Inserat; fehlende Angaben werden benannt („Marke fehlt“).
- Der Preis kommt nicht mehr frei vom Modell. Das Modell liefert Warengruppe, Preisklasse (nach erkannter Marke),
  Zustand und Neupreis; die Spanne wird nach fester Tabelle gerechnet (`resale_table.ts` liegt bei). Die App nennt die
  Zahl „Geschätzter Verkaufspreis“ mit dem Satz „Preis nach fester Tabelle (Erfahrungswerte, noch nicht an echten
  Verkäufen geprüft)“ direkt über dem Link zu verkauften Artikeln bei eBay. Die Tabelle ist noch nicht an echten
  Verkaufspreisen geeicht; echte Vergleichsverkäufe in der App brauchen eine erlaubte Datenquelle (offene
  Entscheidung des Inhabers).
- Auswertung ohne Zufall (temperature 0). Messung: gleiches Foto dreimal, Preis-Streuung 0 % (vorher bis 75 %).
- Freigabelauf mit verstecktem Satz, 28 Fälle: 27 richtig, 0 Sperrfehler, keine falsche Entwarnung, 4,3 s je
  Auswertung. Gilt nur für das Testmodell.
- Umfang: Die App nimmt alles Verkaufbare an (nicht nur Kleidung); abgelehnt werden Menschen, Tiere, Dokumente,
  Lebensmittel, Waffen, Medikamente.
- Weg zur ersten Aufnahme (beschrifteter Mittelknopf „Erfassen“), „Dir bleibt“ in Euro, Bezahlseite mit beiden
  Tarifen, Verlauf als Werkzeug, Ergebnis als Entscheidung geordnet, „Angebot prüfen“ als zweiter Einstieg.
- Unabhängiger Prüfer: 77,4 Punkte (vorher 72,0), Vorlagen-Abdeckung 84 %.

## Entscheidung des Inhabers, die du beachten sollst

In der Testphase (bis zur Veröffentlichung) wertet die App mit einem günstigen Modell aus. Der Inhaber gibt kein Geld
für Modell- oder Chat-Vergleiche aus; dass ein stärkeres Modell besser auswertet, gilt als bekannt. Vor dem Einreichen
entscheidet er über das Modell, dann wird einmal neu gemessen. Bitte weise deshalb die reine Treffgenauigkeit der
Auswertung getrennt aus und beurteile Funktionen, Ablauf, Drumherum und Aussehen unabhängig davon. Beurteile bei der
Auswertung vor allem, ob die App mit der Antwort ehrlich und sicher umgeht.

## Bekannt offen

- Beispiel-Ergebnis vor der ersten eigenen Aufnahme zeigt noch ein Platzhalter-Bild (Fix im Kern unterwegs).
- Übergabe an Vinted am echten iPhone ist nicht gemessen (prüft der Inhaber über TestFlight).
- Tipper und Zeit gegen einen neuen KI-Chat: letzte Messung 4 Tipper, etwa 16 bis 18 s gegen 47 bis 70 s; Neumessung
  des neuen Stands läuft.
- Mehrere Teile auf einem Foto: zurückgestellt.
