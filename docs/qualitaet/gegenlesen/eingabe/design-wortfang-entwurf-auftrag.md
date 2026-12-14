# Auftrag: Eigene Entwürfe für Wortfang (Astra, unabhängig; SOLL.md Nachtrag 18:35)

Du entwirfst selbst, ohne unsere Entwürfe zu kennen. App: Wortfang fürs iPhone – Sprachen lernen aus dem eigenen Alltag. Man fotografiert Dinge, Schilder und
Speisekarten; die App macht daraus eine „Szene“ mit 3–8 Wörtern (Artikel, Mehrzahl, Beispielsatz, Aussprache, Sicherheit je Wort, unsichere als „bitte prüfen“).
Eine tägliche Runde (3–5 Minuten, 10–15 Aufgaben) wiederholt fällige Wörter nach Plan (1–3–7–14–30 Tage). Keine Energie, keine Herzen, keine Werbung, keine
Ranglisten mit Fremden; Serie mit einem freien Tag pro Woche. Dazu ein Startpaket mit 12 Alltagsszenen (Café, Bahnhof, Arzt …). Soll-Konzept: design-wortfang-soll.md.
Nutzer: Erwachsene 25–55 in Europa mit konkretem Anlass (Reise, Umzug, Partner, Beruf), lernen nebenbei, oft unterwegs.
Menüleiste unten: Heute · Szenen · [Fangen, Kamera-Mittelknopf] · Wörter · Ich. Marktführer Duolingo: Bilder 1–7 (Nachzeichnung, nur Vergleich) in dieser
Reihenfolge: 1 Heute/Start, 2 Tagesrunde (eine Aufgabe), 3 Fangen (Ergebnis nach dem Foto), 4 Szenen, 5 Wörter, 6 Ich, 7 Bezahlseite.
Beispielinhalte: Muttersprache Deutsch, Lernsprache Italienisch, Szene „Meine Küche“ (la tazza, il cucchiaio, la padella, il bicchiere, la moka), „Bar Centrale,
Bologna“ (il cornetto, lo scontrino), Reise nach Bologna am 12.04.2027, 214 Wörter, 31 fällig heute, Serie 18 Tage. Preise: 49,99 €/Jahr, 8,99 €/Monat, 7 Tage Test.

Regeln (bindend): Je Bildschirm ≥ 3 von 6 Aufbau-Punkten anders als der Marktführer (Hauptelement, Anordnung, Diagrammart, Lage/Form der Hauptknöpfe,
Gruppierung, Bildschirm-Aufteilung); ≥ 2 eigene Markenzeichen auf dem Start. Kein Pfad aus runden Stationen, kein Maskottchen, kein Edelstein/Energie-Kopf,
kein Grün wie Duolingo. Kein KI-Look: keine gleich runden Schattenkarten, keine 2×2-Kacheln mit Zahl und grauem Untertitel, kein Symbol im farbigen Kreis vor
jeder Zeile, keine Begrüßung, kein Fortschrittsring, keine Verläufe/Glas, keine Emoji, keine Funkel-Symbole, keine zentrierten Leer-Zustände, kein Creme mit
Grün/Rost, nicht jede Seite nach derselben Schablone; stattdessen bewusste Ungleichheit, ≥ 3 Schriftstufen, Diagramme passend zur Sache (z. B. Lernkartei-
Fächer statt Ring), echte Beispielinhalte, Details mit Absicht. 8 Oberflächensprachen (lange Wörter). Tagesrunde vom Start mit 1 Tipp, Fangen mit 1 Tipp.

Liefere:
1. Einen eigenen Grundstil: Name, Inspiration (1 Satz), Schriftpaar (Google Fonts), und genau diese CSS-Variablen mit Werten:
   --bg --card --ink --sub --line --hair --ac --onac --ac2 --warn --ok --tint --radius --rule --font --font-head --font-num
2. Für JEDEN der 7 Bildschirme 2 Varianten (also 14) als statisches HTML: je ein Codeblock ```html … ``` mit davor einer Zeile
   „### <Bildschirm-Nr>-<a|b> <Name>: <ein Satz Unterschied zum Marktführer>“. Jeder Block ist EIN Element
   <div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">…</div>
   mit Inline-Styles; Farben, Schriften, Ecken, Linien NUR über die Variablen (var(--…)); kein Script, keine Bilder von außen, keine Logos; je Block höchstens ca. 6 KB.
3. Deine Empfehlung je Bildschirm (a oder b) mit Begründung nach A–F (A 25 %, B 20 %, C 15 %, D 10 %, E 20 %, F 10 %).
