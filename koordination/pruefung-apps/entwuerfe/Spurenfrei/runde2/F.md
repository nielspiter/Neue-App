# Entwurf F „Klartext“ – Schwarz-Weiß, Urteil als Farbfeld, Strichzeichnungen
Idee: So reduziert wie die besten Foto-KI-Apps: weiß, schwarz, eine riesige Aussage. Das Urteil füllt die obere Bildschirmhälfte als Farbfeld,
darunter schiebt sich ein weißes Blatt mit Treffern und Liste hoch. Menschlich durch Gesichter im Umschalter, „Puh!“-Sprechblase bei Mia und Handzeichnung am Start.

Farben hell: Grund #FFFFFF, Fläche #F4F3EF, Linie #E8E7E2, Text #111111, Text 2 #5B5B58, Hauptknopf #111111 (Schrift #FFFFFF), Zeichnungsfleck #F2E8DA.
Urteilsfeld Meiden #B8162B, Schrift #FFFFFF, Unterzeilen #FFE3E3. Urteilsfeld Kein Treffer #55657A, Schrift #FFFFFF, Unterzeilen #E9EEF4.
Meiden in der Liste: Linie #B8162B, Schrift #A3121F, Fläche #FDE6E4. Vorsicht: Linie #C7850B, Schrift #7A4800, Fläche #FFF1D6. Garantie-Kasten #ECEFF3, Symbol #4E5D70.
Farben dunkel: Grund #0C0C0D, Fläche #1C1C1E, Linie #2C2C2E, Text #F4F4F2, Text 2 #ABABA6, Hauptknopf #F4F4F2 (Schrift #0C0C0D).
Urteilsfeld Meiden dunkel #3E1117, Urteil #FFB0B0, Unterzeilen #F2DCDC; Kein Treffer dunkel #252D37 / #F4F4F2 / #C9D3DE.
Meiden dunkel #FF7D7D, Schrift #FFA4A4, Fläche #3D1A1C; Vorsicht dunkel #F2B54C / #F6C670. Knöpfe auf dem Farbfeld: rgba(0,0,0,.18). Alle Textpaare ≥ 4,5:1.

Schrift (SF Pro; im Bild Inter): Urteil 46/48 Black (−1,6) bzw. 42/45 bei Kein Treffer (Umbruch nach „Kein Treffer“); Start-Titel 40/43 Black (−1,4);
Produktzeile 15 Semibold; Begründung 16/22; „4 Treffer“ 17 Heavy; Trefferkachel Wort 16 Bold + Art 13 Semibold in Stärkefarbe;
Liste 17/28 (Kein Treffer 16/25), „Zutaten:“ Bold; Legende 12,5 Medium; Knopf 17–18 Bold; Karte 22/27 Bold.
Abstände/Radien: Rand 20; Farbfeld 344 hoch (Kein Treffer 380), Blatt beginnt 28 pt darüber, Radius oben 32; Hauptknopf 56–60 hoch, Kapsel; Kacheln 52 hoch, Radius 14, Raster 2×2 mit 8.
Standard-Menüleiste (4 Einträge), aktiv Schwarz statt Akzentfarbe.

Markierung (Form = wie drin, Farbe = wie gefährlich):
- enthalten: Fläche #FDE6E4, Schrift #A3121F Heavy, Unterkante 3 pt #B8162B, Radius 6.
- Spur schwer: 2,5 pt gestrichelt #B8162B, Semibold; Spur sonst: 2,5 pt gestrichelt #C7850B. Spur nie mit Fläche.
Trefferzeile: „4 Treffer“ + 2×2 Kacheln oben im Blatt (Symbol links: gefülltes Kästchen = enthalten, Strichellinie = Spur, jeweils in Stärkefarbe). Legende eine Zeile.

Bildschirme:
1 Start: Wortmarke + „3 gratis“, Personen-Kapseln 44 (gewählt schwarz), Zeile „Achtet auf …“, Strichzeichnung Hand mit Packung (300×236) auf Sandfleck,
  „Was steckt drin?“, Satz, unten Hauptknopf „Zutatenliste scannen“, darunter zwei Text-Aktionen „Aus Fotos wählen“ · „Zuletzt geprüft“.
2 Ergebnis: rotes Feld mit Schließen/Umschalter/Teilen, Produkt, Urteil, Begründung; Blatt: Treffer-Kacheln, Liste, Legende; Knopf „Fertig“.
3 Kein Treffer: blaugraues Feld, Mia-Gesicht 76 mit Sprechblase „Puh!“, Urteil, „Keine Milch gefunden – weder als Zutat noch als Spur.“;
  Blatt beginnt mit Garantie-Kasten (Radius 18), dann ungefärbte Liste, Zeile „Für dich: nicht für dich · 4 Treffer“.
4 Allergiekarte: Sprach-Kapseln, Karte schwarz #111111 Radius 30 (auch im Hellmodus, maximaler Kontrast fürs Personal), Allergene weiß 22 Bold,
  schwer = Etikett #FF9C9C mit Schrift #1A0A0B; „Vollbild“ + „Teilen“ als helle Kapseln.
5 Dunkel: wie 2, Feld #3E1117, Urteil rosa statt Weiß, damit das Feld nicht grell wirkt.

Vektor-Bilder: Strichzeichnung Hand + Packung (eine Linienstärke 3 pt, runde Enden, eine rote Zeile), Gesichter Ich/Mia (ruhig/besorgt/froh),
Sprechblasen-Form (Radius 17, Ecke unten links 4). Keine Verläufe, keine Fotos.
