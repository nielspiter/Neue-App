# Auftrag: Eigene Entwürfe für „Mitklage“ (Sammelklagen & Fahrgastrechte; Astra, unabhängig; SOLL.md Nachtrag 18:35)

Du entwirfst selbst, ohne unsere Entwürfe zu kennen. App: Verbraucher in Deutschland/Europa holen sich Geld zurück – ohne Anwalt, ohne Provision.
Zwei Wege: (1) laufende Verbandsklagen (Abhilfeklage/Musterfeststellung, Anmeldung kostenlos beim Bundesamt für Justiz; die App erklärt, prüft „betrifft mich?“,
gibt die Angaben kopierfertig, reicht NICHTS für den Nutzer ein); (2) Fahrgastrechte: Bordkarte oder Bahnticket fotografieren → Anspruch nach festen
Gesetzessätzen (Flug 250/400/600 € ab 3 h je Entfernung; Bahn 25 % ab 60 min, 50 % ab 120 min) → Anschreiben, das man selbst schickt → Fristen-Wache
(Frist 1 → Frist 2 → Schlichtung). Zielgruppe: Erwachsene 25–65, misstrauisch gegenüber „Geld zurück“-Werbung. Tonfall: nüchtern, bestimmt, auf Ihrer Seite (Sie-Form).
Jedes Ergebnis zeigt Spanne, Sicherheitsstufe, Quelle und „keine Rechtsberatung“. Menü unten: Fristen · Prüfen · Verfahren · Akten · Ich.
Marktführer (USA): Catch / Settlemate – Liste von Fallkarten mit Firmenlogo, „bis zu … $“, Frist, Knopf „Claim“; Bezahlseite mit Abo. Nur zum Abgrenzen.

Bildschirme (6): 1 Fristen (Start: was läuft wann ab, nächster Schritt), 2 Prüfen-Ergebnis (nach Foto einer Bordkarte), 3 Verfahren (Katalog laufender
Verbandsklagen), 4 Fall-Detail mit kopierfertiger Anmeldung bzw. Anschreiben, 5 Akten / Rückhol-Konto (zurückgeholt, offen, abgelehnt in Euro), 6 Bezahlseite (ehrlich).

Beispieldaten: Flug LH 1172 FRA→LIS 08.11., 3 h 40 min später, 1.880 km → 400 € „kommt in Frage“ (Sicherheit hoch, Quelle Art. 7 VO 261/2004),
Anschreiben am 14.11. geschickt, Frist 1 endet 14.12. (heute), danach Schlichtungsstelle söp; ICE 597 Köln→München 02.12., 74 min → 25 % von 89,90 € = 22,48 €;
Verfahren: „Datenleck Soziales Netzwerk 2021“ (vzbv, OLG Hamburg, Anmeldung bis 3 Wochen nach letzter Verhandlung, möglich 100–600 €),
„Preiserhöhung Fernwärme“ (Verbraucherzentrale, Musterfeststellung), „Kontogebühren ohne Zustimmung“ (Abhilfeklage).
Rückhol-Konto: zurückgeholt 422,48 €, offen 400 €, abgelehnt 0 €; „bei einem Inkasso-Portal hätten Sie ca. 126 € abgegeben“.
Bezahlseite: Prüfen und 1 Fall gratis; Plus 2,99 €/Monat oder 19,99 €/Jahr, 7 Tage gratis, kein Wochenabo, keine Provision.

Regeln (bindend): Je Bildschirm ≥ 3 von 6 Aufbau-Punkten anders als der Marktführer (Hauptelement, Anordnung, Diagrammart, Lage/Form der Hauptknöpfe,
Gruppierung, Bildschirm-Aufteilung) und ≥ 4 von 6 sichtbaren Punkten (Farbwelt, Schrift, Formen, Symbole, Startanordnung, Wortwahl); ≥ 2 eigene
Markenzeichen auf dem Start. Kein KI-Look: keine gleich runden Schattenkarten, keine 2×2-Kacheln mit Zahl und grauem Untertitel, kein Symbol im farbigen
Kreis vor jeder Zeile, keine Begrüßung, kein Fortschrittsring, keine Verläufe/Glas, keine Emoji, keine Funkel-Symbole, keine zentrierten Leer-Zustände,
kein Creme mit Grün/Rost, keine Geldschein-/Dollar-Symbolik, keine Fallkarten mit Firmenlogo; stattdessen bewusste Ungleichheit (nächste Frist groß),
≥ 3 Schriftstufen, Darstellungen passend zum Thema (Akte, Aktenzeichen, Eingangsstempel, Frist-Zettel, Fahrplan/Abflugtafel – frei wählbar), echte Beispielinhalte,
Details mit Absicht. Tipp-Ziele ≥ 44 pt; 8 Sprachen (lange Wörter). Keine Schrift, die im Stilregister schon vergeben ist (u. a. Bricolage Grotesque,
Atkinson Hyperlegible, Syne, Figtree, Lexend, Zilla Slab, Libre Franklin, Instrument Sans/Serif, JetBrains Mono, Epilogue, Saira, Anton, Barlow, Literata,
Fraunces, Onest, Archivo, Space Mono, DM Mono, IBM Plex, Manrope, Rubik, Hanken Grotesk, Work Sans, Public Sans, Karla, Chivo, Sora, Outfit, Unbounded,
Space Grotesk, Young Serif, Gloock, Bodoni Moda, Red Hat, Sofia Sans, Source Sans/Serif, Courier Prime, Encode Sans, Asap, Mona Sans, Martian Mono, Fira Sans,
Libre Caslon, Golos, Rammetto One, Chakra Petch, Share Tech Mono, Teko, Tomorrow, Rajdhani, Spline Sans Mono, Familjen Grotesk).

Liefere:
1. Einen eigenen Grundstil: Name, Inspiration (1 Satz), Schriftpaar (Google Fonts), und genau diese CSS-Variablen mit Werten:
   --bg --fg --mute --ac --ac2 --card --line --radius --font --font-head --ok --warn --bad
   (--ok/--warn/--bad = kommt in Frage / unsicher / eher nicht).
2. Für JEDEN der 6 Bildschirme 2 Varianten (also 12) als statisches HTML: je ein Codeblock ```html … ``` mit davor einer Zeile
   „### <Bildschirm-Nr>-<a|b> <Name>: <ein Satz Unterschied zum Marktführer>“. Jeder Block ist EIN Element
   <div class="vf" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--fg);font-family:var(--font)">…</div>
   mit Inline-Styles; Farben, Schriften, Ecken, Linien NUR über die Variablen (var(--…)); Symbole als kleines Inline-SVG (stroke="currentColor");
   kein Script, keine Bilder von außen, keine Logos; je Block höchstens ca. 5 KB. Menüleiste unten auf jedem Bildschirm außer der Bezahlseite.
3. Deine Empfehlung je Bildschirm (a oder b) mit Begründung nach A–F (A 25 %, B 20 %, C 15 %, D 10 %, E 20 %, F 10 %).
