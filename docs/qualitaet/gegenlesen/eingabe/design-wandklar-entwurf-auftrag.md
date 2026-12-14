# Auftrag: Eigene Entwürfe für Wandklar (Astra, unabhängig; SOLL.md Nachtrag 18:35)

Du entwirfst selbst, ohne unsere Entwürfe zu kennen. Soll-Konzept: Datei design-wandklar-soll.md unten. Marktführer Mold Finder AI: Bilder m-1 … m-7
(Graustufen-Nachzeichnung, nur Vergleich) in dieser Reihenfolge: 1 Start, 2 Prüfen/Warten, 3 Menüleiste, 4 Verlauf, 5 Befund, 6 Einstellungen, 7 Aktionsplan (bei uns Lüften).

Regeln (bindend): Je Bildschirm ≥ 3 von 6 Aufbau-Punkten anders als der Marktführer (Hauptelement, Anordnung, Diagrammart, Lage/Form der Hauptknöpfe,
Gruppierung, Bildschirm-Aufteilung); ≥ 2 eigene Markenzeichen auf dem Start. Kein KI-Look: keine gleich runden Schattenkarten, keine 2×2-Kacheln mit Zahl
und grauem Untertitel, kein Symbol im farbigen Kreis vor jeder Zeile, keine Begrüßung, kein Fortschrittsring, keine Verläufe/Glas, keine Emoji, keine
Funkel-Symbole, keine zentrierten Leer-Zustände, kein Creme mit Grün/Rost, nicht jede Seite nach derselben Schablone; stattdessen bewusste Ungleichheit,
≥ 3 Schriftstufen, Diagramme passend zur Sache, echte Beispielinhalte (deutsch), Details mit Absicht. Ehrlich: Einschätzung, kein Messgerät, keine
Scheingenauigkeit. Gut lesbar für ältere Menschen; 8 Sprachen (lange Wörter). Kein Standard-Blau auf Weiß wie der Marktführer; Grün/Orange/Rot sind für die Stufen reserviert.

Liefere:
1. Einen eigenen Grundstil: Name, Inspiration (1 Satz), Schriftpaar (Google Fonts), und genau diese CSS-Variablen mit Werten:
   --bg --fg --mute --ac --onac --ac2 --card --line --radius --stroke --font --font-head --mono --ok --warn --bad --wall --mold
   (--wall/--mold = Wandfarbe und Fleckfarbe für Foto-Platzhalter aus CSS-Verläufen).
2. Für JEDEN der 7 Bildschirme 2 Varianten (also 14) als statisches HTML: je ein Codeblock ```html … ``` mit davor einer Zeile
   „### <Bildschirm-Nr>-<a|b> <Name>: <ein Satz Unterschied zum Marktführer>“. Jeder Block ist EIN Element
   <div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--fg);font-family:var(--font)">…</div>
   mit Inline-Styles; Farben, Schriften, Ecken, Linien NUR über die Variablen (var(--…)); kein Script, keine Bilder von außen, keine Logos; je Block höchstens ca. 6 KB.
3. Deine Empfehlung je Bildschirm (a oder b) mit Begründung nach A–F (A 25 %, B 20 %, C 15 %, D 10 %, E 20 %, F 10 %).
