# Auftrag: Eigene Entwürfe für das Fangbuch (Astra, unabhängig; SOLL.md Nachtrag 18:35)

Du entwirfst selbst, ohne unsere Entwürfe zu kennen. App: Fangbuch fürs iPhone – Angler fotografieren den Fisch, die App erkennt die Art und
schätzt die Länge als Spanne, urteilt nach Schonmaß und Schonzeit des Bundeslands (maßig / knapp, bitte nachmessen / zurücksetzen; immer als
Wort, nie nur Farbe) und trägt den Fang ins eigene Fangbuch ein; alle Daten bleiben auf dem Handy (Soll-Konzept unten als design-fangbuch-soll.md).
Nutzer: Vereins- und Gelegenheitsangler, oft über 50, draußen bei Sonne, Kälte, nassen Händen.
Menüleiste unten: Heute · Gewässer · [Fang, Mittelknopf] · Beißzeit · Ich. Marktführer Fishbrain: Bilder 1–7 (Graustufen-Nachzeichnung, nur Vergleich)
in dieser Reihenfolge: 1 Start/Heute, 2 Fang (Ergebnis nach dem Foto), 3 Menüleiste, 4 Fangbuch-Liste, 5 Statistik, 6 Beißzeit (mit Schonzeit-Kalender),
7 Ich (Profil). Beispielinhalte: Bayern, Ammersee, Hecht 64 cm (Schonmaß 50 cm, Schonzeit 15.2.–30.4.), Zander, Barsch, Köder Spinner/Wobbler/Gummifisch,
41 Fänge, 9 Arten, seit Mai 2026.

Regeln (bindend): Je Bildschirm ≥ 3 von 6 Aufbau-Punkten anders als der Marktführer (Hauptelement, Anordnung, Diagrammart, Lage/Form der Hauptknöpfe,
Gruppierung, Bildschirm-Aufteilung); ≥ 2 eigene Markenzeichen auf dem Start. Kein KI-Look: keine gleich runden Schattenkarten, keine 2×2-Kacheln mit Zahl
und grauem Untertitel, kein Symbol im farbigen Kreis vor jeder Zeile, keine Begrüßung, kein Fortschrittsring, keine Verläufe/Glas, keine Emoji, keine
Funkel-Symbole, keine zentrierten Leer-Zustände, kein Creme mit Grün/Rost, nicht jede Seite nach derselben Schablone; stattdessen bewusste Ungleichheit,
≥ 3 Schriftstufen, Diagramme passend zur Sache, echte Beispielinhalte (deutsch), Details mit Absicht. Gut lesbar draußen; 8 Sprachen (lange Wörter).
Kein Blau-Weiß und kein Türkis wie Fishbrain; Grün, Gelb und Rot sind für das Urteil reserviert. Fang eintragen muss vom Start mit 1 Tipp gehen.

Liefere:
1. Einen eigenen Grundstil: Name, Inspiration (1 Satz), Schriftpaar (Google Fonts), und genau diese CSS-Variablen mit Werten:
   --bg --card --ink --sub --line --hair --ac --onac --ac2 --warn --ok --tint --radius --rule --font --font-head --font-num
2. Für JEDEN der 7 Bildschirme 2 Varianten (also 14) als statisches HTML: je ein Codeblock ```html … ``` mit davor einer Zeile
   „### <Bildschirm-Nr>-<a|b> <Name>: <ein Satz Unterschied zum Marktführer>“. Jeder Block ist EIN Element
   <div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">…</div>
   mit Inline-Styles; Farben, Schriften, Ecken, Linien NUR über die Variablen (var(--…)); kein Script, keine Bilder von außen, keine Logos; je Block höchstens ca. 6 KB.
3. Deine Empfehlung je Bildschirm (a oder b) mit Begründung nach A–F (A 25 %, B 20 %, C 15 %, D 10 %, E 20 %, F 10 %).
