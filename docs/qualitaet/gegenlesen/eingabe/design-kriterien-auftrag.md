Aufgabe: Nur Bilder beurteilen. Sei ein strenger, fairer Art Director für iPhone-Apps. Jedes Bild zeigt EINE App mit sechs Bildschirmen nebeneinander; die Nummer steht als „APP n“ oben links und im Dateinamen. Beurteile alle beigelegten Apps.
Bewerte jede App mit fünf Noten von 0 bis 10 (halbe Punkte erlaubt, 10 = am besten, 5 = Durchschnitt im App Store, 9 bis 10 = könnte einen Designpreis gewinnen):
- `wert` Hochwertig statt billig: Sorgfalt bei Schrift, Abständen, Farben, Bildern. Unter 5 heißt: wirkt billig.
- `ki` Frei von KI-Look: 10 = nichts erinnert an eine KI-Vorlage, unter 5 = wirkt typisch von einer KI erzeugt (grundlose Farbverläufe, Symbol mit Schein, Symbolkacheln, Häkchen-Einstieg, Karten in Karten, Etiketten überall, Platzhalter statt Fotos, Kleindruck).
- `eigen` Menschlich und originell: erkennbare Idee, die ein guter Gestalter bewusst für genau diesen Zweck entschieden hätte.
- `klar` Verständlich: Hauptsache sofort erkennbar, gut lesbar, nächster Schritt eindeutig.
- `guss` Aus einem Guss: Einstieg und Bezahlseite sind so gut wie der Rest.
Wichtig: Ähnlichkeit ist KEIN Abzug. Wenn eine App an eine andere App der Reihe oder an eine bekannte hochwertige App wie Cal AI erinnert, aber hochwertig und menschlich wirkt, bekommt sie volle Noten. Abgewertet wird, was billig ist oder typisch nach KI aussieht. Schlichtheit ist weder Vorteil noch Nachteil.
Nenne getrennt davon in `paare` nur Apps, die ein Laie wegen Aussehen UND Zweck für fast dieselbe App halten könnte (Risiko, dass Apple sie als Wiederholung ablehnt), mit `risiko` "mittel" oder "hoch". Gleicher Stil bei klar anderem Zweck gehört nicht hinein.
Nutze die ganze Skala, vergleiche die Apps untereinander, gleiche frühe Noten am Ende an. Einzelne gestörte Aufnahmen (weiße Fläche, Streifen) nicht werten.
Antworte ausschließlich mit JSON (Deutsch, einfach, ohne Fachwörter):
{"apps":[{"n":1,"wert":7,"ki":6.5,"eigen":8,"klar":7,"guss":5,"grund":"was die Note am stärksten bestimmt, max 14 Wörter","schritt":"die eine wirksamste Verbesserung, max 16 Wörter"}],"paare":[{"apps":[1,2],"risiko":"mittel","warum":"max 12 Wörter"}]}
