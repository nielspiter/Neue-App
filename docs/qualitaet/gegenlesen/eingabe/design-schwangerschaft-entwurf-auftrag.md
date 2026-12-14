# Auftrag: Eigene Entwürfe für die Schwangerschafts-App (Astra, unabhängig; SOLL.md Nachtrag 18:35)

Du entwirfst selbst, ohne unsere Entwürfe zu kennen. App: Schwangerschafts-Begleiter fürs iPhone (Soll-Konzept als Datei design-schwangerschaft-soll.md).
Menüleiste unten: Heute · Woche · [Essen prüfen] · Werkzeuge · Ich. Marktführer Pregnancy+: Bilder m-1 … m-6 (Graustufen-Nachzeichnung, nur Vergleich)
in dieser Reihenfolge: 1 Heute, 2 Wehen-Timer, 3 Woche, 4 Werkzeuge, 5 Ich, 6 Ergebnis der Essens-Prüfung.

Regeln (bindend): Je Bildschirm ≥ 3 von 6 Aufbau-Punkten anders als der Marktführer (Hauptelement, Anordnung, Diagrammart, Lage/Form der Hauptknöpfe,
Gruppierung, Bildschirm-Aufteilung); ≥ 2 eigene Markenzeichen auf „Heute“. Kein KI-Look: keine gleich runden Schattenkarten, keine 2×2-Kacheln mit Zahl
und grauem Untertitel, kein Symbol im farbigen Kreis vor jeder Zeile, keine Begrüßung, kein Fortschrittsring, keine Verläufe/Glas, keine Emoji, keine
Funkel-Symbole, keine zentrierten Leer-Zustände, kein Creme mit Grün/Rost, nicht jede Seite nach derselben Schablone; stattdessen bewusste Ungleichheit,
≥ 3 Schriftstufen, Diagramme passend zur Sache, echte Beispielinhalte (deutsch), Details mit Absicht. Gut lesbar nachts und für Müde; 8 Sprachen (lange Wörter).
Kein Rosa/Lila mit Babybild im Kreis wie der Marktführer; keine Schrift, die schon vergeben ist: Bricolage Grotesque, Epilogue, Saira, Anton, Barlow, Literata,
Fraunces, Onest, Instrument Sans, Archivo.

Liefere:
1. Einen eigenen Grundstil: Name, Inspiration (1 Satz), Schriftpaar (Google Fonts), und genau diese CSS-Variablen mit Werten:
   --bg --card --ink --sub --line --hair --ac --onac --ac2 --warn --ok --tint --radius --rule --font --font-head --font-num
2. Für JEDEN der 6 Bildschirme 2 Varianten (also 12) als statisches HTML: je ein Codeblock ```html … ``` mit davor einer Zeile
   „### <Bildschirm-Nr>-<a|b> <Name>: <ein Satz Unterschied zum Marktführer>“. Jeder Block ist EIN Element
   <div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">…</div>
   mit Inline-Styles; Farben, Schriften, Ecken, Linien NUR über die Variablen (var(--…)); kein Script, keine Bilder von außen, keine Logos; je Block höchstens ca. 6 KB.
3. Deine Empfehlung je Bildschirm (a oder b) mit Begründung nach A–F (A 25 %, B 20 %, C 15 %, D 10 %, E 20 %, F 10 %).
