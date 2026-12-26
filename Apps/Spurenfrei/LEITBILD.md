# Spurenfrei: Leitbild

Stand 25.12.2026 (Meisterentwurf)

## Leitidee
**Fest = enthält. Krümel = Spuren. Weiß = nichts davon gefunden.** Eine geschlossene Beeren-Fläche trägt groß und weiß die Wörter, um die es
geht. Nach unten zerbricht sie zu Krümeln, dort stehen die Spuren. Wer einmal hinsieht, versteht den Unterschied ohne Symbol und ohne Ampel.
**Schraffur = nicht gelesen.** Fehlt ein Teil der Liste, steht das Lesbare da und darunter schraffierte Zeilen. „Nichts gefunden“ beginnt dagegen
mit „Das ist keine Garantie.“ und den gesuchten Wörtern. Die beiden Seiten dürfen sich nie ähneln.
Dieselbe Fläche trägt auf der Karte, was das Personal wissen muss, im Schutzplan einmal das eigene Profil und auf „Prüfen“ den leeren Stand.
**Leicht auf Weiß = danach wird gesucht.** Das eigene Profil (Prüfen, Ich) steht kompakt in leichter Schrift, nie auf der Fläche:
Es darf auf den ersten Blick nicht wie eine Warnung aussehen.
**Drei Zeichen auf den weißen Seiten, Umrisse von Bruchstücken, nie in Beere:** ganzes leeres Stück = gesucht (nichts gefunden), Stück mit
abgebrochener Ecke = beim Personal fragen (Gericht), durchgebrochenes Stück mit Schraffur = nicht gelesen. Klein stehen dieselben Zeichen vor „Zuletzt geprüft“ (`Sources/Views/Signs.swift`).
**Fragebogen:** Die 14 Allergene sind Stücke einer gebrochenen Fläche, gewählt = schwarz. Bei der Stärke zeigen Krümel in Beere „zählt mit“,
graue „nur Hinweis“.

## Farbe
- Beere `#99168D`, dunkel `#A8249B`; als Schrift im Dunkeln `#F08BE4`. Sie steht nur für Treffer, die Allergiekarte, den Schutzplan und den leeren Start.
- Schwarz `#14121A` (dunkel `#F5F4F8`) für Schrift und den einen Hauptknopf, Grau `#676472` für Nebentexte, Grund Weiß (dunkel `#0B0B0F`).
- Alle Werte in `Sources/Palette.swift`, die Krümel in `Sources/Views/CrumblePlane.swift`.

## Schrift und Aufbau
- Systemschrift. Allergene 38 bis 46 Punkt halbfett (Schutzplan 34, dicht gesetzte Karte 32), Spuren 34 normal, Gesuchtes und eigenes Profil 22 bis 34 leicht. Titel 34, Text 17, Nebentext 15.
- Keine Karten, nur feine Linien. Ein schwarzer Knopf je Seite, 56 hoch. Bei größter Schrift rollt er mit.
- Größte Schrift im Ergebnis: Urteil und alle Treffer mit Spuren zuerst, Produktname und Datum danach.
- Bewegung: Nur im Ergebnis bricht die Kante einmal auf (halbe Sekunde), bei „Bewegung reduzieren“ steht sie sofort.

## Verbote
- Kein Grün, kein Haken, kein Schild; nie „sicher“ oder „frei von“ als Zusage.
- Die weiße Seite „Nichts davon gefunden“ nur bei ganz gelesener Packung und ausgewählten Zutaten, nie bei Gericht oder Speisekarte.
- Der KI-Hinweis im Ergebnis steht fest über den Knöpfen, nie erst nach dem Rollen. Ohne Auswahl ist „Zutaten auswählen“ der Hauptknopf.
- Schraffur nie als Schmuck, nur für nicht gelesenen Text.
- Beere nie für Knöpfe, Werbung oder Schmuck; Krümel nie über Text.
- Die englische Zeile auf der Karte bleibt. Notruf 112, „keine Garantie“ und „Es gilt immer die Packung“ bleiben. Bei Gericht
  und Speisekarte dieselbe Warnung mit „was das Personal sagt“.
- Text der gedrehten Karte nie außerhalb der Sicherheitsränder (`CardRoom`), nie gekürzt.
- Keine Preise, die nicht von Apple kommen. Karte, Personen und Verlauf bleiben gratis.
