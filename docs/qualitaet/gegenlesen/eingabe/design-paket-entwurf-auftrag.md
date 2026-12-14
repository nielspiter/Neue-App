# Auftrag: Eigene Entwürfe für die Paket-Verfolgung (Astra, unabhängig; SOLL.md Nachtrag 18:35)

Du entwirfst selbst, ohne unsere Entwürfe zu kennen. App: Paketverfolgung fürs iPhone (Soll-Konzept unten als Datei design-paket-soll.md).
Menüleiste unten: Sendungen · Abholen · ＋ · Rücksendungen · Ich. Marktführer pkge: Bilder 1–8 (Graustufen-Nachzeichnung, nur Vergleich) in dieser
Reihenfolge: 1 Start, 2 Hinzufügen, 3 Sendung (Detail), 4 Abholen, 5 Rücksendungen, 6 Ich, 7 Einstieg, 8 Menüleiste/Plus.

Regeln (bindend): Je Bildschirm ≥ 3 von 6 Aufbau-Punkten anders als der Marktführer (Hauptelement, Anordnung, Diagrammart, Lage/Form der Hauptknöpfe,
Gruppierung, Bildschirm-Aufteilung); ≥ 2 eigene Markenzeichen auf dem Start. Kein KI-Look: keine gleich runden Schattenkarten, keine 2×2-Kacheln mit Zahl
und grauem Untertitel, kein Symbol im farbigen Kreis vor jeder Zeile, keine Begrüßung, kein Fortschrittsring, keine Verläufe/Glas, keine Emoji, keine
Funkel-Symbole, keine zentrierten Leer-Zustände, kein Creme mit Grün/Rost, nicht jede Seite nach derselben Schablone; stattdessen bewusste Ungleichheit,
≥ 3 Schriftstufen, Diagramme passend zur Sache, echte Beispielinhalte (deutsch), Details mit Absicht. Gut lesbar draußen; 8 Sprachen (lange Wörter).
Kein Blau-Weiß wie vermutlich pkge, keine Farben der Paketdienste als Hauptfarbe (DHL Gelb/Rot, Hermes Blau, DPD Rot, Amazon Orange, UPS Braun).

Liefere:
1. Einen eigenen Grundstil: Name, Inspiration (1 Satz), Schriftpaar (Google Fonts), und genau diese CSS-Variablen mit Werten:
   --bg --card --ink --sub --line --hair --ac --onac --ac2 --warn --ok --tint --radius --rule --font --font-head --font-num
2. Für JEDEN der 8 Bildschirme 2 Varianten (also 16) als statisches HTML: je ein Codeblock ```html … ``` mit davor einer Zeile
   „### <Bildschirm-Nr>-<a|b> <Name>: <ein Satz Unterschied zum Marktführer>“. Jeder Block ist EIN Element
   <div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">…</div>
   mit Inline-Styles; Farben, Schriften, Ecken, Linien NUR über die Variablen (var(--…)); kein Script, keine Bilder von außen, keine Logos; je Block höchstens ca. 6 KB.
3. Deine Empfehlung je Bildschirm (a oder b) mit Begründung nach A–F (A 25 %, B 20 %, C 15 %, D 10 %, E 20 %, F 10 %).
