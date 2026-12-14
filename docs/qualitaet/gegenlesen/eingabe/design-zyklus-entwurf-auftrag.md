# Auftrag: Eigene Entwürfe für „Zyklusbuch“ (Astra, unabhängig; SOLL.md Nachtrag 18:35)

Du entwirfst selbst, ohne unsere Entwürfe zu kennen. App: Zyklus-Tagebuch + Kinderwunsch fürs iPhone (Deutschland zuerst, 8 Sprachen). Alle Gesundheitsdaten
bleiben auf dem iPhone, kein Konto, keine KI, keine Diagnose, nicht zur Verhütung; fruchtbare Tage und Eisprung nur „geschätzt“. Soll-Konzept: Datei design-zyklus-soll.md.
Marktführer Flo (die Bilder Heute-1, Eintragen-1, Kalender-1, Verlauf-1, Ich-1 sind Nachzeichnungen von Flo, nur zum Vergleich): rosa Kreis „Periode in X Tagen“ mit
Wochenleiste darüber und Knopf im Kreis, Geschichten-Kacheln darunter; Eintragen als Raster runder Symbol-Knöpfe; Monatskalender mit Punkten/Kreisen;
Verlauf als Karten mit Durchschnittswerten und Punktreihen; Profil als Liste mit Symbolen in Farbkreisen.
Menüleiste unten: Heute · Kalender · ＋ Eintragen · Verlauf · Ich.
Bildschirme: 1 Heute (Vorausschau nächste Periode mit Spanne, Zyklustag, Phase, letzte Einträge, „Periode hat begonnen“), 2 Eintragen (Blutung, Schmerz, Stimmung,
Körper, Ausfluss, Temperatur, LH-Test, Sex, Notiz; Tag wählbar), 3 Kalender (Monat, Periode/fruchtbar geschätzt/Eisprung, Vergangenes bearbeiten, was kommt),
4 Verlauf (Zykluslängen, Regelmäßigkeit, Beschwerden vor der Periode, Bericht für die Frauenärztin als PDF), 5 Ich (Ziel: Zyklus verfolgen / schwanger werden,
übliche Längen, Schalter „Fruchtbare Tage (geschätzt)“, Erinnerungen, Sprache, Daten sichern/löschen).

Regeln (bindend): Je Bildschirm ≥ 3 von 6 Aufbau-Punkten anders als Flo (Hauptelement, Anordnung, Diagrammart, Lage/Form der Hauptknöpfe, Gruppierung,
Bildschirm-Aufteilung); ≥ 2 eigene Markenzeichen auf Heute. Kein KI-Look: keine gleich runden Schattenkarten, keine 2×2-Kacheln mit Zahl und grauem
Untertitel, kein Symbol im farbigen Kreis vor jeder Zeile, keine Begrüßung, kein Fortschrittsring/Kreis als Hauptelement, keine Verläufe/Glas, keine Emoji,
keine Funkel-Symbole, keine zentrierten Leer-Zustände, kein Creme mit Grün/Rost, nicht jede Seite nach derselben Schablone; stattdessen bewusste Ungleichheit,
≥ 3 Schriftstufen, Diagramme passend zur Sache, echte deutsche Beispielinhalte (Dezember 2026), Details mit Absicht. Kein Rosa/Magenta/Lavendel als
Hauptfarbe (Flo und Geschwister-App). Schrift nicht Inter/Roboto/SF/Helvetica als Hauptschrift. Bedienfelder ≥ 44 pt; lange Wörter (Polnisch, Deutsch) müssen passen.

Liefere:
1. Einen eigenen Grundstil: Name, Inspiration (1 Satz), Schriftpaar (Google Fonts), und genau diese CSS-Variablen mit Werten:
   --bg --fg --mute --ac --ac2 --ac3 --card --line --radius --font --font-head --on-ac
2. Für JEDEN der 5 Bildschirme 2 Varianten (also 10) als statisches HTML: je ein Codeblock ```html … ``` mit davor einer Zeile
   „### <Bildschirm-Nr>-<a|b> <Name>: <ein Satz Unterschied zu Flo>“. Jeder Block ist EIN Element
   <div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--fg);font-family:var(--font)">…</div>
   mit Inline-Styles; Farben, Schriften, Ecken, Linien NUR über die Variablen (var(--…)); kein Script, keine Bilder von außen, keine Logos; je Block höchstens ca. 6 KB.
3. Deine Empfehlung je Bildschirm (a oder b) mit Begründung nach A–F (A 25 %, B 20 %, C 15 %, D 10 %, E 20 %, F 10 %).
