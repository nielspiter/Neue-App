# Auftrag: Eigene Entwürfe für „Verabredet“ (Partnersuche; Astra, unabhängig; SOLL.md Nachtrag 18:35)

Du entwirfst selbst, ohne unsere Entwürfe zu kennen. App: Partnersuche fürs iPhone „erst der Plan, dann die Person“ (Soll-Konzept als Datei
design-verabredet-soll.md). Kein Wischen, kein Kartenstapel: Hauptobjekt ist der Treffen-Vorschlag (Was, Wann, Stadtteil), man bewirbt sich mit einem Satz,
Chat nur mit angenommenem Termin, Echtheits-Prüfung per Selfie. Menüleiste unten: Pläne · Meine Pläne · Vorschlagen · Treffen · Ich.
Marktführer Tinder: Bilder 1–7 (Graustufen-Nachzeichnung, nur Vergleich): 1 Start, 2 Plan/Profil ansehen, 3 Vorschlagen bzw. Profil anlegen,
4 Treffen/Chats, 5 Echtheits-Prüfung, 6 Ich, 7 Bezahlseite.

Regeln (bindend): Je Bildschirm ≥ 3 von 6 Aufbau-Punkten anders als der Marktführer (Hauptelement, Anordnung, Diagrammart, Lage/Form der Hauptknöpfe,
Gruppierung, Bildschirm-Aufteilung); ≥ 2 eigene Markenzeichen auf dem Start. Kein KI-Look: keine gleich runden Schattenkarten, keine 2×2-Kacheln mit Zahl
und grauem Untertitel, kein Symbol im farbigen Kreis vor jeder Zeile, keine Begrüßung, kein Fortschrittsring, keine Verläufe/Glas, keine Emoji, keine
Funkel-Symbole, keine zentrierten Leer-Zustände, kein Creme mit Grün/Rost, nicht jede Seite nach derselben Schablone; stattdessen bewusste Ungleichheit
(Termin groß, Person klein), ≥ 3 Schriftstufen, eigene Strich-Symbole, echte Beispielinhalte (deutsch, z. B. „Sa 15:00 · Flohmarkt Naschmarkt · danach Melange“),
Details mit Absicht. Keine Tinder-Farben (Rot/Pink-Orange-Verlauf), keine Herz-Flammen-Symbole. Ehrlich: Echtheits-Prüfung sagt nie „Fake“.
Bezahlseite: gratis 1 Plan + 2 Bewerbungen/Woche; Plus 9,99 €/Monat oder 59,99 €/Jahr; kein Boost, kein Wochenabo. 8 Sprachen (lange Wörter).

Liefere:
1. Einen eigenen Grundstil: Name, Inspiration (1 Satz), Schriftpaar (Google Fonts), und genau diese CSS-Variablen mit Werten:
   --bg --card --ink --sub --line --hair --ac --onac --ac2 --warn --ok --tint --radius --rule --font --font-head --font-num
2. Für JEDEN der 7 Bildschirme 2 Varianten (also 14) als statisches HTML: je ein Codeblock ```html … ``` mit davor einer Zeile
   „### <Bildschirm-Nr>-<a|b> <Name>: <ein Satz Unterschied zum Marktführer>“. Jeder Block ist EIN Element
   <div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">…</div>
   mit Inline-Styles; Farben, Schriften, Ecken, Linien NUR über die Variablen (var(--…)); kein Script, keine Bilder von außen, keine Logos; je Block höchstens ca. 6 KB.
3. Deine Empfehlung je Bildschirm (a oder b) mit Begründung nach A–F (A 25 %, B 20 %, C 15 %, D 10 %, E 20 %, F 10 %).
