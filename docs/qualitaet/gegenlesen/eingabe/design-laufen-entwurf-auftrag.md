# Auftrag: Eigene Entwürfe für Hausrunde (Laufen & Rad) (Astra, unabhängig; SOLL.md Nachtrag 18:35)

Du entwirfst selbst, ohne unsere Entwürfe zu kennen. App: Hausrunde fürs iPhone – privates Lauf- und Rad-Tagebuch ohne Konto und ohne Social-Feed;
zeichnet Läufe/Radfahrten per GPS auf, erkennt wiederholte Strecken („Hausrunden“) automatisch und vergleicht nur mit der eigenen Bestzeit
(live „+12 s gegenüber deiner Bestzeit“); Wochenband = Woche als ein Band, Dicke = km je Tag, Ziel als Markierung. Alle Daten bleiben auf dem Handy
(Soll-Konzept: design-laufen-soll.md). Nutzer: Freizeitläufer und Alltagsradler 25–60, draußen, Sonne, Schweiß, Handy am Arm/Lenker.
Menüleiste unten: Heute · Runden · [Start, Mittelknopf] · Verlauf · Ich. Marktführer Strava: Bilder 1–6 (Graustufen-Nachzeichnung, nur Vergleich)
in dieser Reihenfolge: 1 Heute/Start, 2 Aufzeichnen (läuft), 3 Auswertung nach der Einheit, 4 Runden, 5 Verlauf, 6 Ich (Profil).
Beispielinhalte: Freiburg im Breisgau, Seerunde 7,4 km Bestzeit 38:12 (heute 39:01), Rad Arbeitsweg 11,2 km 26:40, Kirchberg-Schleife 5,1 km,
diese Woche 23,6 von 30 km, Tempo 5:16 /km, 142 Einheiten seit März 2026.

Regeln (bindend): Je Bildschirm ≥ 3 von 6 Aufbau-Punkten anders als der Marktführer (Hauptelement, Anordnung, Diagrammart, Lage/Form der Hauptknöpfe,
Gruppierung, Bildschirm-Aufteilung); ≥ 2 eigene Markenzeichen auf dem Start (Hausrunden + Wochenband). Kein KI-Look: keine gleich runden Schattenkarten,
keine 2×2-Kacheln mit Zahl und grauem Untertitel, kein Symbol im farbigen Kreis vor jeder Zeile, keine Begrüßung, kein Fortschrittsring, keine
Verläufe/Glas, keine Emoji, keine Funkel-Symbole, keine zentrierten Leer-Zustände, kein Creme mit Grün/Rost, nicht jede Seite nach derselben Schablone;
stattdessen bewusste Ungleichheit, ≥ 3 Schriftstufen, Diagramme passend zur Sache, echte Beispielinhalte (deutsch), Details mit Absicht. Gut lesbar
draußen; 8 Sprachen (lange Wörter). Kein Orange-auf-Weiß und kein runder orangefarbener Startknopf wie Strava, kein Feed, keine Kudos/Daumen.
Einheit starten muss vom Start mit 1 Tipp gehen.

Liefere:
1. Einen eigenen Grundstil: Name, Inspiration (1 Satz), Schriftpaar (Google Fonts), und genau diese CSS-Variablen mit Werten:
   --bg --card --ink --sub --line --hair --ac --onac --ac2 --warn --ok --tint --radius --rule --font --font-head --font-num
2. Für JEDEN der 6 Bildschirme 2 Varianten (also 12) als statisches HTML: je ein Codeblock ```html … ``` mit davor einer Zeile
   „### <Bildschirm-Nr>-<a|b> <Name>: <ein Satz Unterschied zum Marktführer>“. Jeder Block ist EIN Element
   <div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">…</div>
   mit Inline-Styles; Farben, Schriften, Ecken, Linien NUR über die Variablen (var(--…)); kein Script, keine Bilder von außen, keine Logos; je Block höchstens ca. 6 KB.
3. Deine Empfehlung je Bildschirm (a oder b) mit Begründung nach A–F (A 25 %, B 20 %, C 15 %, D 10 %, E 20 %, F 10 %).
