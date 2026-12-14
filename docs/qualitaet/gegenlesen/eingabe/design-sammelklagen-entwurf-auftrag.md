# Auftrag: Eigene Entwürfe für „Restitu“ (früher Arbeitsname Mitklage) (Sammelklagen & Fahrgastrechte; Astra, unabhängig; SOLL.md Nachtrag 18:35)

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

Regeln (bindend, Projektstandard Design koordination/DESIGN_STANDARD.md vom 14.12.2026 23:25, Vorrang vor allem anderen): leicht und modern wie Cal AI –
Hintergrund Weiß #FFFFFF oder kühles Hellgrau (#F6F7F9–#FAFAFB), feine Karten (Radius 16–24, Schatten höchstens 0 4 16 rgba(0,0,0,.05) oder Linie #ECEDF0),
Schrift SF Pro (-apple-system) oder Inter, große Zahlen leicht/regular 40–56 px, Titel semibold, Nebentext #6B7280; viel Weißraum, 8er-Raster, wenige Elemente,
ein Hauptknopf (schwarz oder Akzent, Pillenform); feine Linien-Symbole wie SF Symbols. EINE eigene Akzentfarbe aus: Kobaltblau, Himmelblau, Violett, Lila-Pink,
Koralle, Orange, Petrol-Türkis, Limette, Gelb, Schwarz – NICHT Grün, Braun, Rot/Weinrot, Ocker, Oliv, Terrakotta. Verboten: Beige/Creme/Papier, Serifen-Titel,
Großbuchstaben-Etiketten über Kästen, dicke dunkle Rahmen, Stempel, Etiketten, Retro, klobige Knöpfe, Emoji, Verläufe, Funkel-Symbole. Je Bildschirm ≥ 3 von 6
Aufbau-Punkten anders als der Marktführer; 1–2 Markenzeichen (eigenes Diagramm, z. B. Rückhol-Verlauf; eigene Eingabe). Name „Restitu“, Markenidee:
„gibt Verbrauchern die Kontrolle darüber zurück, was ihnen zusteht – ruhig, präzise, nachvollziehbar; ein Beleg findet seinen Weg zurück“. Tipp-Ziele ≥ 44 pt,
8 Sprachen (lange Wörter). Zusätzlich auf „Prüfen“: Weg ohne Foto (Flug-/Zugnummer + Datum); auf „Verfahren“: Kennzeichen „kein Beleg nötig/Beleg nötig“, Frist,
„dauert oft 2–5 Jahre“; auf „Ich“: wer die App macht, keine Kanzlei, kein Inkasso, keine Provision.

Liefere:
1. Einen eigenen Grundstil: Name, Inspiration (1 Satz), Schriftpaar (Google Fonts), und genau diese CSS-Variablen mit Werten:
   --bg --fg --mute --ac --ac2 --card --line --radius --font --font-head --ok --warn --bad
   (--ok/--warn/--bad = kommt in Frage / unsicher / eher nicht; nur hier dürfen Ampelfarben vorkommen).
2. Für JEDEN der 6 Bildschirme 2 Varianten (also 12) als statisches HTML: je ein Codeblock ```html … ``` mit davor einer Zeile
   „### <Bildschirm-Nr>-<a|b> <Name>: <ein Satz Unterschied zum Marktführer>“. Jeder Block ist EIN Element
   <div class="vf" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--fg);font-family:var(--font)">…</div>
   mit Inline-Styles; Farben, Schriften, Ecken, Linien NUR über die Variablen (var(--…)); Symbole als kleines Inline-SVG (stroke="currentColor");
   kein Script, keine Bilder von außen, keine Logos; je Block höchstens ca. 5 KB. Menüleiste unten auf jedem Bildschirm außer der Bezahlseite.
3. Deine Empfehlung je Bildschirm (a oder b) mit Begründung nach A–F (A 25 %, B 20 %, C 15 %, D 10 %, E 20 %, F 10 %).
