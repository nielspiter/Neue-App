# Entwürfe v2 für NotaVolta (Instrument lernen) – leicht und modern (SOLL.md 22:55/23:00, auftraege.md 23:05)

App NotaVolta fürs iPhone: Übe-Begleiter für die EIGENEN Noten, jedes Instrument. Ablauf: Notenblatt fotografieren → Auswertung
(Titel, Tonart, Takt, Tempo, Takte; Abschnitte als Rahmen direkt auf dem eigenen Notenfoto, gestrichelter Rahmen = schwere Stelle;
Satz „Wir schlagen 5 Abschnitte vor“; „Angaben korrigieren“; „Übeplan übernehmen“) → Abschnitt üben mit Metronom (Countdown 4-3-2-1,
große Tempo-Ziffer, Foto-Ausschnitt genau dieses Abschnitts, große Knöpfe „Sauber“ / „Nochmal“ unten, Protokoll der Durchgänge;
Tempo-Treppe: nach 2 sauberen Durchgängen +4 Schläge pro Minute bis zum Zieltempo) → Übe-Tagebuch → Fahrplan bis zum Auftritt.
Stimmgerät und Metronom mit einem Tipp. Kein Konto, keine Kurse, keine Lieder-Bibliothek, keine Gemeinschaft. Alles bleibt auf dem iPhone.
Marktführer: Simply Piano (Kurse, Lernpfad mit Sternen, Lieder-Bibliothek, bunte Karten). Seine Nachzeichnung ist jeweils Variante 1 (nicht ändern).
Zwei Markenzeichen der App (Pflicht auf dem Start, sonst wo passend): **Takt-Streifen** (das Stück als Leiste aus Abschnitten: sauber / wackelig / offen)
und **Tempo-Treppe** (Stufen vom Start- zum Zieltempo, die aktuelle Stufe markiert). Form frei, aber leicht.

Beispielinhalte (echt, deutsch): Clementi Sonatine op. 36 Nr. 1, C-Dur, 4/4, Allegro ♩ = 120, 38 Takte, Abschnitte T. 1–8 / 9–16 / 17–24 / 25–32 / 33–38;
heute Takte 9–16 bei ♩ 76 (Ziel 120); Bach „Air“ (Cello, D-Dur); Chorsatz „Abendlied“; Vorspiel Musikschule am 24. Jänner (noch 41 Tage);
Lehrer-Notiz „Linke Hand in T. 12 leiser“; Übezeit diese Woche 2 h 15 min.

## Bildschirme (Nummer = Dateiname)
1 Pult (Startseite: heutiges Stück, nächster Abschnitt, Takt-Streifen, Tempo-Treppe, Metronom/Stimmgerät mit einem Tipp, Menüleiste)
2 Notenblatt-Auswertung (eigenes Notenfoto mit Abschnitts-Rahmen, erkannte Angaben, Übeplan übernehmen)
3 Üben (ein Abschnitt, Metronom läuft, Foto-Ausschnitt, große Tempo-Ziffer, Sauber/Nochmal, Protokoll)
4 Stücke mit Menüleiste (Pult · Stücke · Foto in der Mitte · Tagebuch · Profil)
5 Tagebuch (Übe-Einheiten, Minuten, Tempo, Lehrer-Notiz, Woche)
6 Fortschritt bis zum Auftritt (Fahrplan, Countdown, je Abschnitt Stand)
7 Profil (Instrument, Erinnerung, Sprache: Wie das iPhone + DE EN FR ES IT PT NL PL, NotaVolta Plus, Datenschutz)

## Grundton (bindend, Inhaber): LEICHT UND MODERN, Vorbild Cal AI – nicht kopieren
Hell und luftig, viel Weißraum, moderne Grotesk mit feinen bis mittleren Strichstärken, GROSSE LEICHTE ZAHLEN (font-weight 300–400 bei großen Ziffern),
feine Linien (1 px) oder dezente Schatten statt dicker Rahmen, sanft gerundete Flächen (var(--radius)), wenige gezielte Akzente, klare Hierarchie.
VERBOTEN: schwer, dunkle oder dicke Balken/Bänder, dicke Kopf-Kanten, harte Kanten und schwere Rahmen als Grundmotiv, Retro/Papier/Stempel/Etiketten,
klobige Knöpfe, Folien-Optik mit großen einfarbigen Kästen, viele kräftige Farben, Beige/Creme/Papyrus, Serifen-Titel.
Kein KI-Look: keine 2×2-Kacheln mit Zahl + grauem Untertitel, kein Symbol im farbigen Kreis vor jeder Zeile, keine „Guten Morgen“-Begrüßung,
kein Fortschrittsring als Hauptelement, keine Verläufe/Glas, keine Emoji, keine Funkel-Symbole, nicht jede Seite nach derselben Schablone.
Stattdessen: bewusste Ungleichheit (Wichtiges groß), ≥ 3 Schriftstufen, Diagramme passend zur Sache (Takt-Streifen, Tempo-Treppe), Details mit Absicht.
Eigenständig: je Bildschirm in ≥ 3 von 6 Aufbau-Punkten anders als Simply Piano (a Hauptelement, b Anordnung, c Diagrammart, d Lage/Form der
Hauptknöpfe, e Gruppierung/Menge, f Aufteilung). Lesbar: Text ≥ 15 px, Tippflächen ≥ 44 px, Kontrast ≥ 4,5:1, Platz für lange Wörter (8 Sprachen).

## Technik (bindend)
Je Variante eine Datei v2/html/<nr>-<v>.html mit GENAU EINEM Element:
<div class="<eindeutiges-präfix>" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--fg);font-family:var(--font)">…</div>
Ein <style> darf im div stehen; alle Klassennamen mit eigenem Präfix (z. B. v2s3b-…), damit sich Dateien nicht stören.
Farben, Schriften, Ecken, Linien, Schatten NUR über die Variablen: --bg --fg --mute --ac --ac2 --warn --on-ac --card --line --hair --radius --stroke --shadow
--font --font-head --font-mono (Mischungen mit color-mix(in srgb, var(--ac) 12%, transparent) sind erlaubt). Keine festen Hex-Farben außer
Weiß/Schwarz-Transparenz in Schatten. Kein Script, keine Bilder von außen; Symbole und das „Notenfoto“ als inline-SVG (Notenlinien, Notenköpfe
angedeutet, leicht grau). Statusleiste 9:41 oben. Höchstens ca. 8 KB je Datei.
Die Varianten müssen in ALLEN drei Grundstilen gut aussehen (v2/stile.json: Volta weiß+Tomatenrot, Kammerton hellgrau+Blau/Mint, Pianissimo weiß+Violett/Rosa).
Prüfen: `node Apps/Notenpult/entwuerfe/rendere.js alle "3-*"` erzeugt v2/bilder/<Stil>/3-*.jpg – Bilder ansehen (Read), nachbessern.

## Lieferung je Bildschirm
3 eigene Varianten v = 2, 3, 4 (Variante 1 = Marktführer, schon da). Dazu je Bildschirm eine JSON-Datei v2/teil-<nr>.json:
{"nr": 3, "titel": "Üben", "varianten": [{"v": 2, "name": "<kurzer Name>", "text": "<1–2 Sätze: Aufbau und worin anders als Simply Piano>",
 "abstand": {"aufbau_anders": ["a Hauptelement", ...]}, "eigene_empfehlung": true|false}, ...]}
Genau eine Variante je Bildschirm mit "eigene_empfehlung": true (die beste nach A Hauptaufgabe schnell 25 %, B lesbar 20 %, C ehrlich 15 %,
D vertrauter Ablauf 10 %, E eigenständig + leicht/modern 20 %, F baubar in SwiftUI, 8 Sprachen, große Schrift 10 %).
