# Entwurf C „Etikett-Kasten“ – Schweizer Klarheit
Idee: Die Liste erscheint so, wie sie auf der Packung steht: im schwarz gerahmten Zutaten-Kasten. Treffer sind mit dickem Rotstrich unterstrichen.
Farben: Grund #FFFFFF, Fläche #F2F4F7, Linie #DFE3E9, Text #0F1726 / #4F5A6A / #8D96A3, Akzent Tiefblau #1646A8 (Farbton 220°, kein Violett),
Treffer #D2172A, Kein Treffer #566980 auf #EDF1F5. Sucher #1A212B.
Schrift (SF Pro, im Bild Inter): Urteil 44/46 Heavy (−1,4); Satz Start 26/31 Heavy, Allergene in Tiefblau; Liste 18,5/32; Karte 42/46 Heavy;
Gründe 15; Navigation 17 Semibold.
Abstände: Rand 20; Kasten 2 pt #0F1726, Radius 6, innen 14/16; Knopf 56, Kapsel (Radius 28); Auslöser rund 76 mit 5 pt weißem Ring.
Markenzeichen: Treffer Bold + Unterstrich 5 pt #D2172A, Abstand 4, ohne Lücken an Unterlängen; Spur bei schwerer Allergie: Unterstrich 3 pt gestrichelt.
Gründe-Liste: kurzer Strich (5 pt voll / 3 pt gestrichelt) + Wort + Grund, 1 Zeile je Treffer. Kein Treffer: Kasten in #566980, ohne Striche,
Hinweis mit „i“ auf #EDF1F5, Radius 12.
Start: Sucher randlos (250 hoch) mit Kasten-Rahmen „Zutaten“; einziger Hauptknopf = runder Auslöser auf der Sucher-Kante, darunter
„Zutatenliste prüfen“ und „Noch 3 Prüfungen gratis“; Speisekarte | Gericht erfragen als geteilte Zeile in Tiefblau.
Allergie-Karte: Kopfsatz 22/28 Bold, darunter 4-pt-Linie; Allergene durch 2-pt-Linien getrennt wie eine Packungstabelle; Sprachen als Segment.
Fällt weg: Violett, rote Füllkästen, Unterzeile mit Trefferliste, Punkte-Liste, Stern, Chips „Ich/Mia“ (wird Segment), Abschnittstitel „Ganze Zutatenliste gelesen“.
Kern PhotoCore: Theme.accent Tiefblau, Theme.buttonShape Kapsel, headingWeight .heavy. Der runde Auslöser auf der Sucher-Kante betrifft
LayoutVariants.captureFrame/Einstieg im Kern (ScanFlowView): wenn keine passende Variante existiert, als Kern-Wunsch melden,
sonst nur in der eigenen Start-Ansicht der App bauen. Segment „Ich/Mia“ ist App-Ansicht.
