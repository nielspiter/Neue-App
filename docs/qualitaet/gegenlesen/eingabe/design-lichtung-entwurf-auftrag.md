# Auftrag: Eigene Entwürfe für „Lichtung“ – Handy-Speicher ehrlich aufräumen (Astra, unabhängig; SOLL.md Nachtrag 18:35)

Du entwirfst selbst, ohne unsere Entwürfe zu kennen. App: iPhone-App, die die Foto-Mediathek aufräumt – alles auf dem Gerät, kein Konto.
Kern: abgelaufene Screenshots erkennen (Bordkarten, Tickets, Paketcodes mit vergangenem Datum), bestes Bild je Serie MIT Grund, echte Megabyte,
Monats-Durchgang zum Wischen, ehrlicher Preis ohne Wochenabo. Soll-Konzept als Datei design-lichtung-soll.md.
Marktführer ist „Cleanup: Speicher-Reiniger“ (Codeway): Bezahlseite sofort nach dem Einstieg, Startseite mit Bereichen (Ähnliche, Duplikate,
Screenshots, Videos, Kontakte …) als Kacheln/Liste mit Zahl und Größe, Gruppen mit vorausgewählten Bildern und großem „Löschen“-Knopf;
typisch für die Branche: Speicher-Ring/Kreisanzeige, Blau-/Lila-Verläufe, runde Karten. Davon gibt es keine Bilder, nur diese Beschreibung.
Menüleiste unten: Lichtung · Abgelaufen · [Durchgang] · Serien · Ich.
Bildschirme: 1 Lichtung (Start: freizugebende MB groß, Bereiche nach Größe, Abgelaufenes zuerst), 2 Abgelaufen (Screenshots mit Art, Datum,
„abgelaufen seit“, Auswahl), 3 Serie (7 ähnliche Bilder, bestes mit Grund „scharf, Augen offen“, Rest vorausgewählt), 4 Durchgang (Monat wischen,
Zähler „noch 112 im November“), 5 Bilanz nach dem Löschen (MB, Hinweis „frei erst nach Leeren von ‚Zuletzt gelöscht‘, 30 Tage“), 6 Große Videos
(nach Größe, Länge, MB), 7 Ich + Bezahlseite (19,99 €/Jahr oder 34,99 € einmalig; Durchsicht gratis; Sprache; Datenschutz „nichts verlässt das iPhone“).

Regeln (bindend): Je Bildschirm ≥ 3 von 6 Aufbau-Punkten anders als der Marktführer (Hauptelement, Anordnung, Diagrammart, Lage/Form der Hauptknöpfe,
Gruppierung, Bildschirm-Aufteilung); ≥ 2 eigene Markenzeichen auf dem Start. Kein KI-Look: keine gleich runden Schattenkarten, keine 2×2-Kacheln mit Zahl
und grauem Untertitel, kein Symbol im farbigen Kreis vor jeder Zeile, keine Begrüßung, KEIN Speicher-Ring/Kreisdiagramm, keine Verläufe/Glas, keine Emoji,
keine Funkel-Symbole, keine zentrierten Leer-Zustände, kein Creme mit Grün/Rost, nicht jede Seite nach derselben Schablone; stattdessen bewusste
Ungleichheit, ≥ 3 Schriftstufen, Darstellung passend zur Sache (z. B. Megabyte als Maßstab/Streifen, Etiketten „ABGELAUFEN“), echte Beispielinhalte
(deutsch: „Bordkarte VIE→BER 3.11.“, „Abholcode Paketshop 418-22“, „Konzert Stadthalle 12.5.“; keine echten Marken). Keine Angst-Texte.
Gut lesbar, 8 Sprachen (lange Wörter). Kein Blau/Lila-Verlauf wie die Branche. Schrift nicht Inter/Roboto/SF/Helvetica als Hauptschrift.
Bereits vergebene Stilwelten anderer Apps meiden (koordination/STILREGISTER.md: u. a. Signalgelb+Schwarz, Signalorange+Anton, Indigo+Literata, Violett+Archivo).

Liefere:
1. Einen eigenen Grundstil: Name, Inspiration (1 Satz), Schriftpaar (Google Fonts), und genau diese CSS-Variablen mit Werten:
   --bg --card --ink --sub --line --hair --ac --onac --ac2 --warn --ok --tint --radius --rule --font --font-head --font-num
2. Für JEDEN der 7 Bildschirme 2 Varianten (also 14) als statisches HTML: je ein Codeblock ```html … ``` mit davor einer Zeile
   „### <Bildschirm-Nr>-<a|b> <Name>: <ein Satz Unterschied zum Marktführer>“. Jeder Block ist EIN Element
   <div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">…</div>
   mit Inline-Styles; Farben, Schriften, Ecken, Linien NUR über die Variablen (var(--…)); kein Script, keine Bilder von außen, keine Logos; je Block höchstens ca. 6 KB.
   Fotos als Flächen mit var(--tint)/var(--line) andeuten.
3. Deine Empfehlung je Bildschirm (a oder b) mit Begründung nach A–F (A 25 %, B 20 %, C 15 %, D 10 %, E 20 %, F 10 %).
