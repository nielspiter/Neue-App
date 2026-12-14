# Auftrag: Eigene Entwürfe für das Haushaltsbuch „Monatsrest“ (Astra, unabhängig; SOLL.md Nachträge 18:35, 22:55, 23:00) – Fassung 2, leicht und modern

NEU (Inhaber 14.12. 22:55/23:00, bindend und vorrangig): Der Grundstil muss **leicht und modern** wirken wie eine aktuelle Spitzen-App (Stil-Vorbild Cal AI, nicht kopieren): hell und luftig, viel Weißraum, reines Weiß oder kühles Hellgrau als Hintergrund, moderne Grotesk mit feinen bis mittleren Strichstärken, große leichte Zahlen, feine Linien (1–1,5 px) oder dezente Schatten statt dicker Rahmen, sanft gerundete Flächen (12–24 px), wenige gezielte Farbakzente, klare Hierarchie. VERBOTEN: schwer, dunkle oder dicke Balken/Bänder, harte Kanten und schwere Rahmen als Grundmotiv, Retro/Papier/Stempel/Etiketten/Formular-Kästchen, klobige Knöpfe, Folien-Optik mit großen einfarbigen Kästen, viele kräftige Farben; **kein Beige/Creme/Sand/Papyrus/warmes Off-White** und keine Buch-Serifen (auch nicht als Variante). Dunkel nur als echter Dunkelmodus. Diese Regel geht allen Beispielen weiter unten vor.

Du entwirfst selbst, ohne unsere Entwürfe zu kennen. App: Haushaltsbuch fürs iPhone ohne Bankzugang (Deutschland zuerst). Kassenbon fotografieren
oder Betrag tippen; die Kernzahl ist der „Monatsrest“ (was vom Monat nach Fixkosten und Ausgaben noch übrig ist) und „pro Tag noch“.
Soll-Konzept als Datei design-monatsrest-soll.md. Marktführer ist Finanzguru (Dashboard mit Kontostand und Kontostandsprognose, Kacheln,
Kreis-/Ringdiagramm der Kategorien, Vertragsliste, Budgets mit Fortschrittsbalken; Farben Weiß/Dunkelblau-Petrol mit Türkis-/Grün-Akzent,
abgerundete Karten). Davon gibt es keine Bilder, nur diese Beschreibung. Menüleiste unten: Monat · Buchungen · ＋ · Töpfe · Fix (Profil oben rechts).
Alles bleibt auf dem iPhone, kein Konto.
Bildschirme: 1 Monat (Start: Monatsrest groß, pro Tag noch, Monatsverlauf, nächste Fixkosten, letzte Buchungen), 2 Ausgabe tippen (Betrag, Kategorie,
Notiz, Datum – Ziel 3 Tipps), 3 Bon gelesen (Foto-Ergebnis der KI: Summe, Geschäft, Datum, Kategorie, Posten; „bitte prüfen“, Bestätigen/Ändern),
4 Buchungen (Liste nach Tag, Suche, Filter), 5 Töpfe (Budgets je Kategorie, Stand im Monat, Vergleich Vormonat), 6 Fix (Fixkosten und Verträge
mit Rhythmus, nächstem Termin, Kündigungsfrist, Summe im Monat/Jahr), 7 Profil (Monatsbeginn/Gehaltstag, Währung, Sprache, Export CSV, Abo, Datenschutz).

Regeln (bindend): Je Bildschirm ≥ 3 von 6 Aufbau-Punkten anders als der Marktführer (Hauptelement, Anordnung, Diagrammart, Lage/Form der Hauptknöpfe,
Gruppierung, Bildschirm-Aufteilung); ≥ 2 eigene Markenzeichen auf dem Start. Kein KI-Look: keine gleich runden Schattenkarten, keine 2×2-Kacheln mit Zahl
und grauem Untertitel, kein Symbol im farbigen Kreis vor jeder Zeile, keine Begrüßung, kein Fortschrittsring/Kreisdiagramm als Hauptelement, keine
Verläufe/Glas, keine Emoji, keine Funkel-Symbole, keine zentrierten Leer-Zustände, kein Creme mit Grün/Rost, nicht jede Seite nach derselben Schablone;
stattdessen bewusste Ungleichheit, ≥ 3 Schriftstufen, Diagramme passend zur Sache (Kassenbon, Tagesstreifen, Topf-Füllstand, Fixkosten-Kalender),
echte Beispielinhalte (deutsch, Euro, erfundene Geschäfte wie „Markt am Eck“, „Bäckerei Kranz“; keine echten Marken), Details mit Absicht.
Gut lesbar, 8 Sprachen (lange Wörter). Kein Petrol/Türkis-Weiß wie Finanzguru. Schrift nicht Inter/Roboto/SF/Helvetica als Hauptschrift.
Bereits vergebene Stilwelten anderer Apps meiden (u. a. Signalgelb+Schwarz, Bonrot #D2241A mit Golos, Ultramarin mit Archivo, Pflaume mit Schibsted).

Liefere:
1. DREI eigene, klar verschiedene leichte Grundstile (je: Name, Inspiration (1 Satz), Schriftpaar (Google Fonts), und genau diese CSS-Variablen mit Werten:
   --bg --card --ink --sub --line --hair --ac --onac --ac2 --warn --ok --tint --radius --rule --font --font-head --font-num)
   --rule höchstens 2px, --line nicht Schwarz (feine Linie), --bg Weiß/kühles Hellgrau (kein warmer Ton). Nenne Deinen Favoriten.
2. Für JEDEN der 7 Bildschirme 2 Varianten im Favoriten-Stil (also 14) als statisches HTML: je ein Codeblock ```html … ``` mit davor einer Zeile
   „### <Bildschirm-Nr>-<a|b> <Name>: <ein Satz Unterschied zum Marktführer>“. Jeder Block ist EIN Element
   <div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">…</div>
   mit Inline-Styles; Farben, Schriften, Ecken, Linien NUR über die Variablen (var(--…)); kein Script, keine Bilder von außen, keine Logos; je Block höchstens ca. 6 KB.
3. Deine Empfehlung je Bildschirm (a oder b) mit Begründung nach A–F (A 25 %, B 20 %, C 15 %, D 10 %, E 20 %, F 10 %).
