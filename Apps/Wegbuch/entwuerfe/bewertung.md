# Wegbuch – Bewertung der Entwürfe (Fassung 2, 14.12.2026)

Regeln: SOLL.md Nachträge 15:40–18:15. Gewichte A25 B20 C15 D10 E20 F10; Summe auf 100 (alle Kriterien 5 = 100).
Bewerter 1: App-Chat (Claude). Bewerter 2: unabhängiger Unter-Agent ohne Vorwissen (eigener `claude -p`-Lauf, sah nur Bilder mit
gemischter Reihenfolge V1–V5, die Marktführer-Nachzeichnung beschriftet, nicht unsere Wahl). Gezählt wird der Mittelwert.
Runde 1 des Prüfers: Stile „Zählwerk“, „Diagrammscheibe (Kapseln, Monospace)“ und „Prüfplakette“ als generisch/KI-typisch
eingestuft → ersetzt durch „Kassenbuch“, „Diagrammscheibe“ (neu, einfarbig) und „Leitplanke“; außerdem Schild-Kopf nicht mehr auf
jeder Seite (Schablonen-Gefahr), Fahrt-läuft-Band, Abgabe-Stand im Bericht, Grund des Vorschlags im Einordnen.
Runde 2 (frischer Prüfer, alle 35 Varianten + 5 Stile). Danach geändert und in Runde 3/4 von je einem frischen Prüfer neu bewertet:
Eingang 2 (größere Zeilenschrift), Plus 2 (eigener Bildschirm mit Kilometer-Rolle), Einordnen 5 (Pflichtangaben + Wischen ergänzt,
neuer Platz 1 nach Mittelwert), Gesamtbild 2, Mehr 2 (Regeln als Sätze, weil Gegenprobe Runde 2 nur „eher klar andere App“).
Offen gelegt: Die Claude-Punkte wurden nach Kenntnis der Prüfer-Runde 1 vergeben; einzelne Werte stimmen deshalb überein.
Rohdaten: pruefer_runde1_roh.txt, pruefer_runde2.json, pruefer_runde3.json, pruefer_runde4.json, pruefer_gesamt.json (Zuordnung V→Nr.: pruefer_zuordnung.json).

## Eingang (Start)

| # | Variante | Marke | Claude A B C D E F = Summe | Prüfer A B C D E F = Summe | Mittel |
|---|---|---|---|---|---|
| 1 | So macht es der Marktführer (Driversnote) | marktfuehrer | 3 4 3 5 1 4 = 62.0 | 3 4 3 5 1 4 = 62.0 | **62.0** (Nachzeichnung, wird nie gebaut) |
| 2 | Fristen-Tafel mit Leitpfosten | empfehlung | 5 4 5 4 5 4 = 92.0 | 4 3 3 4 4 2 = 69.0 | **80.5** |
| 3 | Wochenleiste | – | 3 4 4 3 4 3 = 71.0 | 3 4 3 3 4 2 = 66.0 | **68.5** (gesperrt: A im Mittel 3.0 (< 4)) |
| 4 | Eine Fahrt nach der anderen | – | 3 5 4 4 4 4 = 79.0 | 4 5 4 4 4 4 = 84.0 | **81.5** (gesperrt: A im Mittel 3,5 (< 4), und „Alle bestätigen“ fehlt (Pflichtfunktion)) |
| 5 | Offene Zeilen wie im Papierbuch | – | 3 3 4 3 3 4 = 65.0 | 3 3 4 3 4 3 = 67.0 | **66.0** (gesperrt: A im Mittel 3.0 (< 4)) |

Platz 1 (Empfehlung): Nr. 2. Höchstes Mittel ohne Marktführer und ohne gesperrte Varianten: Nr. 2 (80.5) – stimmt überein. Beste laut Prüfer: Nr. 2.
Abstand: sichtbar 5/6 anders, Aufbau 5/6 anders (a anders, b anders, c anders, d anders, e anders, f gleich).
Gegenprobe (Graustufen, ohne Namen, Runde 3): **klar andere App** (Prüfer zählt sichtbar 3/5 ohne Farbwelt, Aufbau 4/6 (a anders, b anders, c anders, d gleich, e anders, f gleich)). Schrift (schmale Großbuchstaben statt Systemschrift), Formen (eckige Zeilen statt runder Karten) und Anordnung (Kopfkarte, Diagramm, Liste mit Fristspalte) sind klar anders. Gleich bzw. sehr ähnlich bleiben die Symbole der Tab-Leiste (Ablage, Straße, Dokument) und die Wortwahl (Eingang/Posteingang, Fahrten, Bericht/Berichte). Die Tab-Leiste hat fünf Tabs in derselben Reihenfolge mit Plus in der Mitte. Wegen der Tab-Leiste bleibt die Verwandtschaft erkennbar, sonst ist es eine eigene App.
Vorschlag des Prüfers: Das Banner 'Eingang →' führt auf dem Eingang zu sich selbst; durch eine Fristzeile ersetzen. Das Diagramm einklappbar machen oder in die Fahrten verlegen, damit bei großer Schrift die Liste oben bleibt. Die Wisch-Legende über der Liste zeigen.

## Einordnen

| # | Variante | Marke | Claude A B C D E F = Summe | Prüfer A B C D E F = Summe | Mittel |
|---|---|---|---|---|---|
| 1 | So macht es der Marktführer (Driversnote) | marktfuehrer | 3 4 3 5 1 4 = 62.0 | 3 4 3 5 1 4 = 62.0 | **62.0** (Nachzeichnung, wird nie gebaut) |
| 2 | Wisch-Feld mit Pflichtangaben | – | 5 4 5 4 5 4 = 92.0 | 4 4 5 4 4 3 = 81.0 | **86.5** |
| 3 | Drei Spuren | – | 5 5 3 4 3 5 = 84.0 | 5 5 3 4 3 5 = 84.0 | **84.0** |
| 4 | Fahrtbeleg-Formular | – | 2 4 5 4 4 3 = 71.0 | 2 4 4 3 4 4 = 68.0 | **69.5** (gesperrt: A im Mittel 2.0 (< 4)) |
| 5 | Vorschlag mit Begründung | empfehlung | 5 5 5 4 4 4 = 92.0 | 5 4 5 4 4 3 = 86.0 | **89.0** |

Platz 1 (Empfehlung): Nr. 5. Höchstes Mittel ohne Marktführer und ohne gesperrte Varianten: Nr. 5 (89.0) – stimmt überein. Beste laut Prüfer: Nr. 2.
Abstand: sichtbar 5/6 anders, Aufbau 4/6 anders (a anders, b anders, c gleich, d anders, e anders, f gleich).
Gegenprobe (Graustufen, ohne Namen, Runde 3): **klar andere App** (Prüfer zählt sichtbar 4/5 ohne Farbwelt, Aufbau 4/6 (a anders, b anders, c anders, d anders, e gleich, f gleich)). Hauptelement ist in A das große Urteil DIENSTLICH mit Begründung, in B eine Karte mit Umschalter. A bietet Stimmt so plus zwei Alternativen und Wischen an, B einen Umschalter und Bestätigen. Gleich sind die Liste aus Bezeichnung und Wert (Zweck usw.) und dass es pro Fahrt einen eigenen Detailbildschirm gibt. Das Wort Zweck taucht in beiden auf.
Vorschlag des Prüfers: 'Arbeitsweg' gleichwertig neben Privat und Dienstlich stellen statt schraffiert darunter. Die Pflichtangaben bei großer Schrift einspaltig umbrechen. Die Begründung des Vorschlags fett mit dem Ergebnis beginnen.

## Plus-Menü

| # | Variante | Marke | Claude A B C D E F = Summe | Prüfer A B C D E F = Summe | Mittel |
|---|---|---|---|---|---|
| 1 | So macht es der Marktführer (Driversnote) | marktfuehrer | 4 4 3 5 1 5 = 69.0 | 4 4 3 5 1 5 = 69.0 | **69.0** (Nachzeichnung, wird nie gebaut) |
| 2 | Drei Tafeln mit Vorwissen | empfehlung | 5 4 5 4 4 4 = 88.0 | 4 4 4 4 4 3 = 78.0 | **83.0** |
| 3 | Fächer | – | 4 3 3 3 3 2 = 63.0 | 3 3 3 2 3 2 = 56.0 | **59.5** (gesperrt: A im Mittel 3.5 (< 4)) |
| 4 | Großer Startknopf | – | 4 5 3 3 3 3 = 73.0 | 4 4 3 3 3 4 = 71.0 | **72.0** |
| 5 | Häufige Ziele zuerst | – | 4 4 3 3 4 4 = 75.0 | 3 4 4 4 4 4 = 75.0 | **75.0** (gesperrt: A im Mittel 3.5 (< 4)) |

Platz 1 (Empfehlung): Nr. 2. Höchstes Mittel ohne Marktführer und ohne gesperrte Varianten: Nr. 2 (83.0) – stimmt überein. Beste laut Prüfer: Nr. 2.
Abstand: sichtbar 5/6 anders, Aufbau 6/6 anders (a anders, b anders, c anders, d anders, e anders, f anders).
Gegenprobe (Graustufen, ohne Namen, Runde 3): **klar andere App** (Prüfer zählt sichtbar 4/5 ohne Farbwelt, Aufbau 5/6 (a anders, b anders, c anders, d anders, e gleich, f anders)). A zeigt einen ganzen Bildschirm mit Tachoanzeige und drei großen Karten samt Symbolen und Kontext (zuletzt genutzt, nächste Ablesung). B zeigt ein schlichtes System-Aktionsblatt. Gleich sind nur die drei Optionen (Fahrt starten, Fahrt von Hand, Kilometerstand), und die Wortwahl ist teilweise ähnlich.
Vorschlag des Prüfers: Statt 'Fahrt starten' zuerst anzeigen, was zum Kontext passt: unterwegs 'Fahrt starten', sonst 'Fahrt von Hand'. Die Zusatzzeilen kürzen, damit das Blatt auf dem iPhone SE ohne Scrollen passt. Die Reihenfolge anders als beim Marktführer wählen.

## Fahrten

| # | Variante | Marke | Claude A B C D E F = Summe | Prüfer A B C D E F = Summe | Mittel |
|---|---|---|---|---|---|
| 1 | So macht es der Marktführer (Driversnote) | marktfuehrer | 3 4 2 5 1 4 = 59.0 | 3 4 2 5 1 4 = 59.0 | **59.0** (Nachzeichnung, wird nie gebaut) |
| 2 | Tacho-Kette mit Lücke | empfehlung | 4 4 5 4 5 4 = 87.0 | 4 3 5 3 5 2 = 77.0 | **82.0** |
| 3 | Zeitstrahl | – | 3 4 3 4 2 4 = 64.0 | 3 4 3 4 3 4 = 68.0 | **66.0** (gesperrt: A im Mittel 3.0 (< 4)) |
| 4 | Monatskalender | – | 2 2 3 3 4 2 = 53.0 | 2 3 3 3 3 2 = 53.0 | **53.0** (gesperrt: A im Mittel 2.0 (< 4)) |
| 5 | Buchtabelle | – | 4 3 4 3 3 3 = 68.0 | 4 2 4 3 4 1 = 64.0 | **66.0** |

Platz 1 (Empfehlung): Nr. 2. Höchstes Mittel ohne Marktführer und ohne gesperrte Varianten: Nr. 2 (82.0) – stimmt überein. Beste laut Prüfer: Nr. 2.
Abstand: sichtbar 5/6 anders, Aufbau 4/6 anders (a anders, b anders, c anders, d gleich, e anders, f gleich).
Gegenprobe (Graustufen, ohne Namen, Runde 2): **klar andere App** (Prüfer zählt sichtbar 4/6, Aufbau 5/6). Tacho-geführtes Buch mit Kilometerständen links, Farbstreifen je Art, Lückenzeile und Änderungshinweis statt nach Tag gruppierter runder Karten mit Filter-Segment. Monatsreiter statt Filter. Nur die Tab-Leiste ist gleich aufgebaut.
Vorschlag des Prüfers: Tachostand und Datum größer setzen und den Zielspalten mehr Breite geben (Text wird sonst abgeschnitten). Das Zählwerk im Kopf bei großer Schrift unter den Titel stellen. Die Lücke direkt antippbar machen mit 'nachtragen' und 'privat'.

## Bericht

| # | Variante | Marke | Claude A B C D E F = Summe | Prüfer A B C D E F = Summe | Mittel |
|---|---|---|---|---|---|
| 1 | So macht es der Marktführer (Driversnote) | marktfuehrer | 2 4 3 5 1 4 = 57.0 | 3 4 3 5 1 4 = 62.0 | **59.5** (Nachzeichnung, wird nie gebaut) |
| 2 | Monatsbogen mit Siegel | empfehlung | 5 4 5 4 5 4 = 92.0 | 5 3 5 4 4 3 = 82.0 | **87.0** |
| 3 | Große PDF-Vorschau | – | 4 3 5 4 3 4 = 75.0 | 4 2 4 4 3 4 = 68.0 | **71.5** |
| 4 | Jahr und 1-%-Regel | – | 2 4 3 3 4 3 = 63.0 | 2 4 3 3 3 4 = 61.0 | **62.0** (gesperrt: A im Mittel 2.0 (< 4)) |
| 5 | Abgabe-Checkliste | – | 3 5 5 3 4 5 = 82.0 | 3 4 5 3 4 4 = 76.0 | **79.0** (gesperrt: A im Mittel 3.0 (< 4)) |

Platz 1 (Empfehlung): Nr. 2. Höchstes Mittel ohne Marktführer und ohne gesperrte Varianten: Nr. 2 (87.0) – stimmt überein. Beste laut Prüfer: Nr. 2.
Abstand: sichtbar 5/6 anders, Aufbau 6/6 anders (a anders, b anders, c anders, d anders, e anders, f anders).
Gegenprobe (Graustufen, ohne Namen, Runde 2): **klar andere App** (Prüfer zählt sichtbar 4/6, Aufbau 5/6). Monatsübersicht mit Anteilsbalken, Prüfsummen-Kasten, Checkliste und großem Teilen-Knopf unten statt Archivliste vergangener Berichte mit Plus oben rechts. Dieses Bild unterscheidet sich am stärksten.
Vorschlag des Prüfers: Die Checkliste (offene Fahrten, Lücken) vor den Teilen-Knopf stellen und den Knopf erst nach dem Hinweis 'trotzdem teilen' freigeben. Den Text zur Steuerschätzung lesbarer machen oder in eine Info auslagern. Die Monatsreiter bei langen Übersetzungen scrollbar machen.

## Mehr

| # | Variante | Marke | Claude A B C D E F = Summe | Prüfer A B C D E F = Summe | Mittel |
|---|---|---|---|---|---|
| 1 | So macht es der Marktführer (Driversnote) | marktfuehrer | 4 4 3 5 1 4 = 67.0 | 3 4 3 5 1 5 = 64.0 | **65.5** (Nachzeichnung, wird nie gebaut) |
| 2 | Fahrzeugschein oben | empfehlung | 4 4 5 3 5 3 = 83.0 | 4 3 4 2 4 2 = 68.0 | **75.5** |
| 3 | Schalterbrett | – | 3 4 3 3 3 4 = 66.0 | 3 4 3 3 3 4 = 66.0 | **66.0** (gesperrt: A im Mittel 3.0 (< 4)) |
| 4 | Zwei Spalten | – | 4 3 3 2 2 3 = 59.0 | 3 4 3 2 2 2 = 56.0 | **57.5** (gesperrt: 2×2-Kachelraster mit Zahl und grauem Untertitel (verbotenes KI-Muster)) |
| 5 | Mit Suche | – | 4 4 4 4 3 5 = 78.0 | 4 4 4 5 2 5 = 76.0 | **77.0** (gesperrt: Aufbau nur 2/6 anders (Liste mit Pfeilen wie beim Marktführer, nur Suchfeld neu)) |

Platz 1 (Empfehlung): Nr. 2. Höchstes Mittel ohne Marktführer und ohne gesperrte Varianten: Nr. 2 (75.5) – stimmt überein. Beste laut Prüfer: Nr. 2.
Abstand: sichtbar 5/6 anders, Aufbau 4/6 anders (a anders, b anders, c gleich, d anders, e anders, f gleich).
Gegenprobe (Graustufen, ohne Namen, Runde 4): **klar andere App** (Prüfer zählt sichtbar 4/5 ohne Farbwelt, Aufbau 3/6 (a anders, b anders, c gleich, d gleich, e anders, f gleich)). Schrift (schmale Großbuchstaben statt iOS-Systemschrift), Formen (eckige Rahmen statt runder Gruppenlisten), Anordnung und Wortwahl (ganze Sätze wie 'Fahrten werktags zwischen 7 und 18 Uhr' statt Begriffen wie 'Arbeitszeiten') sind deutlich anders. Die Symbole in der Tab-Leiste (Posteingang, Straße, Dokument) sind dagegen fast gleich, und die Tab-Struktur ist praktisch identisch. Ein normaler Nutzer sieht deshalb eine andere App, die nur im Grundgerüst ähnlich ist. Schwächen von x1 bei D und F: Die eckigen Schalter zeigen nicht eindeutig, ob sie an oder aus sind. Jede Zeile hat zwei Tippziele (unterstrichener Link im Satz und Schalter). Die Buttonreihe bricht schon auf Deutsch um. Lange Übersetzungen und große Schrift sprengen die Satz-Zeilen und die Kilometerzähler-Anzeige.
Vorschlag des Prüfers: Die Zeilen in 2–3 benannte Gruppen teilen (Fahrzeug & Orte, Automatik, Abo & Daten), damit es weniger wie eine iOS-Standardliste aussieht. 'Datensicherung' mit Datum als eigene Zeile ergänzen. Zeilensymbole nur dort verwenden, wo sie helfen.

## Gesamtbild

| # | Variante | Marke | Claude A B C D E F = Summe | Prüfer A B C D E F = Summe | Mittel |
|---|---|---|---|---|---|
| 1 | So macht es der Marktführer (Driversnote) | marktfuehrer | 3 4 3 5 1 4 = 62.0 | 3 4 3 5 1 4 = 62.0 | **62.0** (Nachzeichnung, wird nie gebaut) |
| 2 | Schilderwald – ruhig | empfehlung | 5 4 5 4 5 4 = 92.0 | 4 3 3 4 4 2 = 69.0 | **80.5** |
| 3 | Dunkler Zählerkopf | – | 4 5 3 4 3 4 = 77.0 | 3 4 3 4 3 4 = 68.0 | **72.5** (gesperrt: A im Mittel 3.5 (< 4)) |
| 4 | Buchreiter seitlich | – | 3 3 3 1 4 2 = 58.0 | 3 3 3 1 5 1 = 60.0 | **59.0** (gesperrt: A im Mittel 3.0 (< 4)) |
| 5 | Kompakt | – | 3 2 3 3 3 4 = 58.0 | 2 3 2 3 4 3 = 56.0 | **57.0** (gesperrt: A im Mittel 2.5 (< 4)) |

Platz 1 (Empfehlung): Nr. 2. Höchstes Mittel ohne Marktführer und ohne gesperrte Varianten: Nr. 2 (80.5) – stimmt überein. Beste laut Prüfer: Nr. 2.
Abstand: sichtbar 5/6 anders, Aufbau 5/6 anders (a anders, b anders, c anders, d anders, e anders, f gleich).
Gegenprobe (Graustufen, ohne Namen, Runde 3): **klar andere App** (Prüfer zählt sichtbar 3/5 ohne Farbwelt, Aufbau 4/6 (a anders, b anders, c anders, d gleich, e anders, f gleich)). Laufende Fahrt als Leiste, Fristspalte, Monatsdiagramm und Bestätigen-Knopf unten weichen klar ab. Gleich sind die Tab-Leiste mit Plus in der Mitte und derselben Reihenfolge, gleiche Tab-Symbole sowie ähnliche Begriffe (Eingang, Alle …). Das ist der stärkste Wiedererkennungspunkt und sollte in Form oder Reihenfolge eigenständiger werden.
Vorschlag des Prüfers: Weniger Ebenen über der Liste (Leiste für laufende Fahrt + Banner + Diagramm ist zu viel). Die Tab-Symbole neu gestalten, weil Posteingang, Straße und Dokument fast identisch zum Marktführer sind. Unterzeilen mindestens 13 pt groß setzen.

## Kein KI-Look

Prüfer: **Agentur (Runde 2 und 3)**. Gesehene Muster: überall Titel + grauer Untertitel (Listenzeilen, Plus-Kästen, Mehr-Zeilen) – teilweise; jede Seite ähnliche Schablone: umrahmter Kasten mit Pfeil rechts + gestrichelter Info-Kasten wiederholt sich; Fließtext wirkt wie Systemschrift (nur die Überschriften haben eigene Condensed-Schrift); Symbol vor jeder Zeile in Mehr (ohne farbigen Kreis, daher nur leicht).
Eigene Bildsprache aus dem Papier-Fahrtenbuch und der Behördenwelt: Zählwerk-Ziffern, Kennzeichen, Fristspalte, Pfostendiagramm, schraffierte Lücken, eckige 2-px-Rahmen, Condensed-Versalien. Es gibt keine Verläufe, kein Glas, keine Emoji, keine Ringe, kein 2x2-Raster in A und keine weichen Schatten. Schwächen: viele graue Untertitel, kleine Schriftgrade und eine dichte Infografik. Die Versalien-Condensed-Schrift könnte bei vielen Nutzern eher hart als hochwertig wirken. Runde 3: Ein eigenständiges Konzept, kein KI-Standard: industrielle, schmale Großbuchstaben-Schrift, Rollzähler als Tacho, eckige Kästen mit Linien statt weicher Schattenkarten, Fristspalte als Gestaltungsmittel und begründete Vorschläge. Abzüge gibt es für zu viele Großbuchstaben (schlecht bei langen Übersetzungen und großer Schrift), die wiederholte Kachel mit blauem Rahmen und Pfeil, das schwer lesbare Mini-Diagramm mit Schraffur, das Fachwort 1 Pfosten = 1 Fahrt, das missverständliche MORGEN neben einem vergangenen Datum und den heiklen Sammelknopf Alle 4 wie vorgeschlagen bestätigen, der beim Fahrtenbuch fürs Finanzamt zum Blindbestätigen verleitet.

## Grundstile (Prüfer: generisch/KI-typisch?)

Runde 2: Stile nach erstem Austausch; Runde 5: S3 = Fahrzeugschein mit Violett (generisch → Violett ersetzt); Runde 6: endgültige 5 Stile. S3 zählt nur Runde 6.

- **Wegweiser** (Empfehlung): 2 von 3 unabhängigen Prüfungen: eigenständig. R2: eigenständig – Blau mit Signalgelb und Condensed-Versalien wirkt wie ein Amts- oder Verkehrsformular, eigenständig und vertrauenswürdig, auch wenn Blau nahe am Marktführer liegt. R5: eigenständig – Kräftiges Blau mit gelben Akzenten und schmaler Versalschrift wirkt wie ein Amtsformular oder Verkehrsschild und passt damit gut zu einem Fahrtenbuch, das als Nachweis fürs Finanzamt dient. R6: generisch – Das kräftige Corporate-Blau als Hauptfarbe ist die typische Standardwahl für Business- und Finanz-Apps. Gelb als Akzent und die schmale Schrift helfen etwas, aber auf den ersten Blick wirkt S1 wie eine Vorlage.
- **Kassenbuch**: 3 von 3 unabhängigen Prüfungen: eigenständig. R2: eigenständig – Rot mit Satzschrift wirkt redaktionell, aber Rot als Hauptfarbe liest sich in einer Finanzamt-App wie Fehler oder Warnung. R5: eigenständig – Signalrot mit Schwarz und einer kräftigen Groteskschrift in gemischter Schreibweise wirkt redaktionell und selbstbewusst. Rot als Leitfarbe ist allerdings nahe an Warnung und Fehler und daher heikel für eine reine Akzentfarbe. R6: eigenständig – Signalrot und Schwarz auf Papierweiß mit einer markanten Antiqua-Groteske wirken wie ein Stempel oder ein Formular. Das hat Haltung und passt gut zum Thema Nachweis und Frist.
- **Fahrzeugschein**: 1 von 1 unabhängigen Prüfungen: eigenständig. R6: eigenständig – Schwarz und Salbeigrün mit rostrotem Warnakzent wirken zurückhaltend und analog, fast wie ein gedrucktes Fahrtenbuch. Das ist der eigenständigste und erwachsenste Stil.
- **Leitplanke**: 3 von 3 unabhängigen Prüfungen: eigenständig. R2: eigenständig – Orange auf grauem Grund mit gestauchter Schrift ist eigen (Baustelle/Signal), hat aber den schwächsten Kontrast und wirkt am wenigsten wertig. R5: eigenständig – Orange auf Betongrau mit schmaler Versalschrift erinnert an Warnweste und Baustelle und hat damit einen eigenen, handfesten Werkstatt-Charakter. Das kalte Grau drückt aber etwas auf die Lesbarkeit und die Stimmung. R6: eigenständig – Warnorange auf Betongrau mit schmaler Versalschrift erinnert an Werkstatt oder Baustellenbeschilderung. Das hat Charakter, wirkt aber etwas grob und ermüdet auf Dauer leicht.
- **Straßenatlas**: 3 von 3 unabhängigen Prüfungen: eigenständig. R2: eigenständig – Gelb-Schwarz-Rot ist sehr markant und gut sichtbar, erinnert aber stark an bekannte Logistik- und Automobilclub-Marken. R5: eigenständig – Gelb, Schwarz und Rot auf Weiß wirkt wie Warnschild und Kennzeichen, eigenständig und mit Wiedererkennungswert. Gelb als Hauptknopf, dazu das Rot bei MORGEN und LÜCKE, ergibt aber viel Alarm auf einmal. R6: eigenständig – Verkehrsschild-Gelb, Schwarz und Signalrot spielen klar auf Straße und Beschilderung an. Das ist eigenständig und gut wiedererkennbar, nur das Rot neben Gelb wirkt stellenweise sehr laut.

## Markenzeichen auf dem Start

1. Fristen-Tafel: Der Eingang beginnt mit einem Wegweiser-Schild; offene Fahrten stehen darunter wie Ausfahrten, die verbleibende Frist groß links („morgen“, „3 Tage“), die dringendste gelb.
2. Leitpfosten-Streifen: Jede Fahrt des Monats ist ein Leitpfosten (Höhe = km; voll = dienstlich, hell = privat, schraffiert = Arbeitsweg, Signalfarbe = noch offen) – das Monatsbild auf einen Blick.
