# Auftrag: Eigene Entwürfe für das Haushaltsbuch „Monatsrest“ (Astra, unabhängig; SOLL.md Nachtrag 18:35)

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
1. Einen eigenen Grundstil: Name, Inspiration (1 Satz), Schriftpaar (Google Fonts), und genau diese CSS-Variablen mit Werten:
   --bg --card --ink --sub --line --hair --ac --onac --ac2 --warn --ok --tint --radius --rule --font --font-head --font-num
2. Für JEDEN der 7 Bildschirme 2 Varianten (also 14) als statisches HTML: je ein Codeblock ```html … ``` mit davor einer Zeile
   „### <Bildschirm-Nr>-<a|b> <Name>: <ein Satz Unterschied zum Marktführer>“. Jeder Block ist EIN Element
   <div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">…</div>
   mit Inline-Styles; Farben, Schriften, Ecken, Linien NUR über die Variablen (var(--…)); kein Script, keine Bilder von außen, keine Logos; je Block höchstens ca. 6 KB.
3. Deine Empfehlung je Bildschirm (a oder b) mit Begründung nach A–F (A 25 %, B 20 %, C 15 %, D 10 %, E 20 %, F 10 %).
