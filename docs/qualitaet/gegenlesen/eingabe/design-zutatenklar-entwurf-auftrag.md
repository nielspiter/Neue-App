# Auftrag: Eigene Entwürfe für „Zutatenklar“ (Astra, unabhängig; SOLL.md Nachtrag 18:35)

Du entwirfst selbst, ohne unsere Entwürfe zu kennen. App: iPhone-App für Menschen, die halal, koscher, vegetarisch oder vegan einkaufen
(auch auf Reisen und bei Importware). Man fotografiert die ZUTATENLISTE einer Packung (kein Barcode); die App stuft je gewählter Ernährungsweise
ein: „nichts Fragliches gefunden“ / „fraglich“ / „passt nicht“ / „nicht vollständig gelesen“ – mit Grund je Zutat, Herkunft der Einstufung
(Tabelle, Packung, eigene Angabe, KI-Vermutung), Hinweis „wird unterschiedlich gesehen“ und fertiger Frage an den Hersteller. Soll-Konzept und
Aufbau des Marktführers Yuka als Datei design-zutatenklar-soll.md (vom Marktführer keine Bilder, nur Beschreibung).
Menüleiste unten: Prüfen · Verlauf · [Kamera] · Lexikon · Profil. Alles bleibt auf dem iPhone, kein Konto; das Profil (Ernährungsweise) wird nie verschickt.
Bildschirme: 1 Start (ein Tipp bis zur Kamera, Vorsprung „auch Importware, kein Barcode“, geprüft für …, offene Herstellerfragen, zuletzt geprüft,
E-Nummer-Suche), 2 Kamera (bis 3 Fotos: Liste, Rest der Liste, Siegel), 3 Ergebnis (Urteil, je Ernährungsweise, auffällige Zutaten mit Grund,
gelesener Text zum Vergleich mit der Packung, Hersteller fragen, „kein religiöses Urteil“), 4 Zutat im Detail (Grund, Herkunft der Einstufung,
unterschiedlich gesehen, „Ich weiß mehr“), 5 Verlauf (Warten auf Antwort, Gemerkt, Einkaufsliste), 6 Lexikon (E-Nummern offline und gratis),
7 Profil (Ernährungsweisen, Strenge, einzelne Themen wie Alkohol im Aroma, Sprache mit 8 Sprachen, Abo).

Regeln (bindend): Je Bildschirm ≥ 3 von 6 Aufbau-Punkten anders als der Marktführer (Hauptelement, Anordnung, Diagrammart, Lage/Form der Hauptknöpfe,
Gruppierung, Bildschirm-Aufteilung); ≥ 2 eigene Markenzeichen auf dem Start. Kein KI-Look: keine gleich runden Schattenkarten, keine 2×2-Kacheln mit Zahl
und grauem Untertitel, kein Symbol im farbigen Kreis vor jeder Zeile, keine Begrüßung, kein Fortschrittsring, keine Verläufe/Glas, keine Emoji, keine
Funkel-Symbole, keine zentrierten Leer-Zustände, kein Creme mit Grün/Rost, nicht jede Seite nach derselben Schablone; stattdessen bewusste Ungleichheit,
≥ 3 Schriftstufen, Darstellung passend zur Sache (Zutatenliste, Etikett, E-Nummer), echte Beispielinhalte (deutsch, erfundene Produkte, z. B.
„Waldbeer-Fruchtgummi“ mit Gelatine, E120 Karmin, E471). Gut lesbar im grellen Supermarktlicht; 8 Sprachen (lange Wörter).
Nie: Punktzahl 0–100, „ist halal/koscher“, pauschal „passt“, religiöse Symbole (Halbmond, Davidstern), Klischee-Farben je Religion, runde Ampel-Plakette,
Karotte, Grün-Weiß wie Yuka. Schrift nicht Inter/Roboto/SF/Helvetica als Hauptschrift.

Liefere:
1. Einen eigenen Grundstil: Name, Inspiration (1 Satz), Schriftpaar (Google Fonts), und genau diese CSS-Variablen mit Werten:
   --bg --card --ink --sub --line --hair --ac --onac --ac2 --warn --ok --bad --tint --radius --rule --font --font-head --font-num
2. Für JEDEN der 7 Bildschirme 2 Varianten (also 14) als statisches HTML: je ein Codeblock ```html … ``` mit davor einer Zeile
   „### <Bildschirm-Nr>-<a|b> <Name>: <ein Satz Unterschied zum Marktführer>“. Jeder Block ist EIN Element
   <div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">…</div>
   mit Inline-Styles; Farben, Schriften, Ecken, Linien NUR über die Variablen (var(--…)); kein Script, keine Bilder von außen, keine Logos; je Block höchstens ca. 6 KB.
3. Deine Empfehlung je Bildschirm (a oder b) mit Begründung nach A–F (A 25 %, B 20 %, C 15 %, D 10 %, E 20 %, F 10 %).
