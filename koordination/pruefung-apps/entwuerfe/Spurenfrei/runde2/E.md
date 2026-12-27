# Entwurf E „Familientisch“ – gezeichnete Familie, warme Flächen, große weiche Karten
Idee: Die App kennt die Menschen am Tisch. Jede Person hat ein gezeichnetes Gesicht, das mitfühlt (besorgt bei „Nicht für dich“, froh bei „Kein Treffer“).
Erleichterung bei „Kein Treffer“: großes Bild „Mia mit Müslischale“ auf blaugrauem Kreis mit lila Funken + Zeile „Puh, durchatmen.“ – ohne Grün, mit Garantie-Hinweis.

Farben hell: Grund #FFF4E8 (Aprikose hell), Karte #FFFFFF, Linie #F1E3D3, Text #2A2238, Text 2 #5F566E, Hauptknopf #2A2238 (Schrift #FFFFFF).
Personenfarben: Ich #FFD9BF, Mia #D6E5F7; Funken #B8A7E6 (nur Schmuck).
Meiden: Linie #C0263A, Schrift #9E1528, Urteilsfläche #FFE7E3, Markierfläche #FFD3CC. Vorsicht: Linie #C9870C, Schrift #7C4A00. Kein Treffer: #4E5D70 auf #E9EEF4.
Farben dunkel: Grund #17131D, Karte #231D2B, Linie #352D40, Text #F6F1FA, Text 2 #BDB3CB, Hauptknopf #F6F1FA (Schrift #17131D).
Meiden dunkel: #FF8C8C, Schrift #FFB0AE, Urteilsfläche #3B1D25, Markierfläche #5A2630. Vorsicht dunkel: #F2B64E / #F7CB7D. Kein Treffer dunkel: #B2C0D0 auf #252C36.
Personen dunkel: Ich #5B4436, Mia #33445A. Schatten nur hell: 0 1 2 rgba(60,40,20,.06) + 0 8 24 rgba(60,40,20,.07). Alle Textpaare ≥ 4,5:1.

Schrift (SF Pro Rounded für Titel/Knöpfe, SF Pro für Lauftext; im Bild Inter): Start 34/39 Heavy (−1), zweite Zeile Text 2;
Urteil 34/38 Black (−1) in Meiden-Schrift bzw. 36/40 Black in Text-Farbe bei Kein Treffer; Produktname 14 Semibold über dem Urteil;
Begründung 16/22; Liste 17/29, „Zutaten:“ Bold; Chips 14 Bold + Zusatz Regular; Legende 12,5 Medium; Knopf 17 Bold; Karten-Allergene 21/27 Heavy.
Abstände/Radien: Rand 16–20; Karten Radius 26–30, Innenabstand 18–20; Hauptknopf 58–64 hoch, ganz rund; Chips 34 hoch, Kapsel; runde Knöpfe 40.
Menüleiste schwebend: Kapsel 62 hoch, 26 über Unterkante, 3 Einträge, aktiver Eintrag dunkel gefüllt mit Beschriftung, Profil oben rechts.

Markierung (Form = wie drin, Farbe = wie gefährlich):
- enthalten: Fläche #FFD3CC, Radius 7, Innenabstand 2/6, Unterkante 2,5 pt #C0263A innen, Heavy.
- Spur schwer: 2,5 pt gestrichelt #C0263A, Semibold; Spur sonst: 2,5 pt gestrichelt #C9870C. Spur nie mit Fläche.
Trefferzeile: in der roten Urteilskarte, 4 weiße Kapseln (enthalten = 2 pt voller Rand, Spur = 2 pt gestrichelt). Legende eine Zeile, Formmuster neutral, Farbpunkte.

Bildschirme:
1 Start: „Hallo Jana. / Wer isst heute mit?“, zwei große Personenkarten (Gesicht 64, Name 19 Heavy, Allergene 14), Auswahl = 2,5 pt Rand + Haken;
  Hinweis-Karte gestrichelt mit Packungszeichnung („Dreh die Packung um.“), Hauptknopf „Packung fotografieren“ daumennah unten, darunter „Aus Fotos“ · „Zuletzt“.
2 Ergebnis: runde Knöpfe Schließen/Teilen, Umschalter mit Gesichtern 36; Urteilskarte #FFE7E3 mit besorgtem Gesicht 58, Urteil, Begründung, Chips; Listenkarte.
3 Kein Treffer: Erleichterungsbild 262×216, „Puh, durchatmen.“ 15 Bold #4E5D70, Urteil zentriert, Satz 17/23, Garantie-Kasten #E9EEF4 Radius 20,
  Karte mit zwei Zeilen „Zutatenliste (8 gelesen, keine markiert)“ und „Für dich: Nicht für dich · 4 Treffer“.
4 Allergiekarte: Sprachwahl als Menü-Kapsel „Sprache Español ▾“; Karte mit Aprikosen-Kopf (Gesicht 62, Name), Satz 25/30, Allergene mit ×-Kreis, schwer rot; „Vorzeigen“ + „Teilen“.
5 Dunkel: wie 2 auf #17131D.

Vektor-Bilder: Gesichter Ich/Mia je ruhig/besorgt/froh (64er Raster, Kreis-Ausschnitt), Erleichterungsbild (Mia + Schale + Löffel + 4 Funken),
Packung mit Sucherecken (72), Funken-Stern. Alles flach, 2,5–3 pt Kontur #2A2238, keine Verläufe.
