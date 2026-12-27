# Entwurf A „Lektorat“ – Rotstift auf weißem Papier
Idee: Die App liest wie eine Lektorin. Treffer werden mit Rotstift eingekreist und am Rand nummeriert; die Nummern erklären sich unten genau einmal.
Farben: Grund #FFFFFF, Fläche #F4F6F8, Linie #E2E6EB, Tinte (Akzent, Hauptknopf, Text) #121820, Text 2 #4A5563, Text 3 #8A94A1,
Treffer #D11A2A (nur Treffer), Kein Treffer blaugrau #556679 auf #EEF2F6. Kein Violett, kein Grün.
Schrift (SF Pro, im Bild Inter als Ersatz): Satz Start 29/34 Bold (−0,6), „Für mich ohne“ in #8A94A1 Semibold; Urteil 40/44 Heavy (−1);
Zutatenliste 20/34 Regular, „Zutaten:“ Bold; Randnotiz 15/20; Navigation 17 Semibold; Knopf 17 Semibold; Fußnote 13.
Abstände: Rand 20, Hauptknopf 56 hoch, Radius 16, 34 über Unterkante; Sucher 214 hoch, Radius 22; Zeilen 12 oben/unten, Haarlinie 1.
Markenzeichen: Wort in Kapsel mit 2,2 pt Rand #D11A2A, Ecken 50 %, Innenabstand 0/8, um −2° gedreht (Handstrich).
Spur bei schwerer Allergie: gleicher Ring gestrichelt. Nummer 17×17 weiß mit rotem Rand oben rechts am Ring (gestrichelt bei Spur).
Randnotizen: je Treffer 1 Zeile „Wort + Grund“ mit gleicher Nummer. Allergie-Karte: Ringe in Tinte (2,6 pt) statt rot.
Kein Treffer: Liste ohne Ringe, links 3-pt-Leiste #556679 (50 %) = „gelesen“, Hinweiskasten #EEF2F6, Radius 16.
Start: ein Hauptknopf „Zutatenliste prüfen“ (Tinte, volle Breite) direkt unter dem Sucher; Speisekarte/Gericht als zwei Umriss-Felder 44 hoch.
Fällt weg: Violett #5B2BB5, rote Füllkästen mit weißer Schrift, Unterzeile mit Trefferliste unter dem Urteil, Punkte-Liste
„Steht in der Zutat …/Kann Spuren …“ (Aussage stand 3×, jetzt 1× im Text + 1× Randnotiz mit neuem Inhalt), Stern oben rechts, roter Kartentext.
Kern PhotoCore (nicht ändern, nur melden): Theme.accent = Tinte reicht für Knöpfe/Menüleiste; Menüleiste (TabShell) mit Tinte statt Akzentbalken,
Hauptknopf-Form (Theme.buttonShape: Radius 16) und Fragebogen/Bezahlseite erben Tinte über Theme. Kein Kern-Eingriff nötig, falls
TabShell das Auswahl-Häkchen/den Balken über Theme färbt; sonst Kern-Wunsch „Menüleiste ohne Akzentbalken“.
