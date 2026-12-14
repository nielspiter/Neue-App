# Auftrag: Eigene Entwürfe für die Pflanzen-App „Sepalio“ – Fassung 2, leicht und modern
(Astra, unabhängig; Projektstandard Design 14.12. 23:25, SOLL.md 22:55/23:00 – bindend und vorrangig vor allen älteren Beispielen, auch vor Deinem Herbar-/Etiketten-Vorschlag aus frage-name-pflanzen-1)

STANDARD: Hintergrund Weiß #FFFFFF oder kühles Hellgrau #F6F7F9…#FAFAFB; Karten fein (Radius 16–24, Schatten höchstens 0 4 16 rgba(0,0,0,.05) oder Linie #ECEDF0);
Schrift SF Pro (gern SF Pro Rounded für Zahlen) oder moderne Grotesk (Manrope, Plus Jakarta Sans, Inter u. ä.), keine Serifen-Titel; große Zahlen leicht (40–56 pt),
Titel semibold, Nebentext #6B7280; viel Weißraum, 8er-Raster, wenige Elemente, EIN Hauptknopf (Pillenform, schwarz oder Akzent); feine Linien-Symbole.
Akzentfarbe: für diese App ist **Veilchen-Violett** reserviert (Ton frei wählbar um #6A4BE0, Tönung um #F0ECFD). Gift-Warnungen sachlich in Orange/Rot nur als Status.
VERBOTEN: Beige/Creme/Papier, Braun/Ocker/Oliv/Waldgrün als Markenfarbe, Herbarbögen, Etiketten, Klebestreifen, Stempel, Kapitälchen-Überschriften,
dicke dunkle Rahmen oder Bänder, Retro, klobige Knöpfe, Folien-Optik. Grün nur in Pflanzenfotos/Illustration, nie als Oberflächenfarbe.

App: Pflanze fotografieren (bis 4 Fotos) → KI nennt Art (deutsch + botanisch), ehrliche Sicherheit (drei Stufen) und 2 Alternativen,
„erkannt an“: nummerierte Merkmale (Blattrand, Adern, Kelchblatt …), Gift-Zeile Kind/Hund/Katze ganz oben mit Quelle, Pflege-Steckbrief;
Pflanzen-Doktor (3–4 Fotos → Ursache, Wahrscheinlichkeit, Schritte); Mein Garten mit Gieß-/Düngeplan und Erinnerungen; Lichtmesser. Alles nur auf dem iPhone.
Marktführer PictureThis (grün, volle Fotokarten, große Kamera-Taste, viele Banner, Abo-Druck). Markenidee: „das übersehene Detail“.
Menüleiste unten: Entdecken · Diagnose · [Bestimmen, Mittelknopf] · Mein Garten · Profil.
Bildschirme: 1 Start/Entdecken (letzte Bestimmung, heute gießen, Saison-Tipp, Knopf Bestimmen), 2 Ergebnis (Foto mit nummerierten Merkmal-Punkten, Name,
Sicherheit, Gift-Zeile, Alternativen, Steckbrief, Speichern), 3 Diagnose-Ergebnis (Ursache, Wahrscheinlichkeit, 3 Schritte), 4 Mein Garten (Liste + Wochen-Gießleiste),
5 Pflanzen-Detail (Pflegeplan, Verlauf, Erinnerung), 6 Lichtmesser (große leichte Zahl Lux, Einordnung), 7 Profil (Haushalt Kind/Hund/Katze, Sprache, Abo, Datenschutz).

Regeln: Je Bildschirm ≥ 3 von 6 Aufbau-Punkten anders als PictureThis; ≥ 2 eigene Markenzeichen auf dem Start (z. B. drei Sicherheits-Balken, nummerierte Merkmale, Gießleiste).
Kein KI-Look: keine 2×2-Kacheln mit Zahl und grauem Untertitel, kein Symbol im farbigen Kreis vor jeder Zeile, keine Begrüßung, keine Verläufe/Glas, keine Emoji,
keine Funkel-Symbole; echte Beispielinhalte (Monstera deliciosa „Fensterblatt“, Rotbuche, Efeu giftig für Katze; deutsch, Sie-Form). 8 Sprachen (lange Wörter).

Liefere:
1. DREI eigene, klar verschiedene leichte Grundstile (Name, Inspiration 1 Satz, Schriftpaar, CSS-Variablen
   --bg --card --ink --sub --line --hair --ac --onac --ac2 --warn --ok --tint --radius --rule --font --font-head --font-num). Nenne Deinen Favoriten.
2. Für JEDEN der 7 Bildschirme 2 Varianten im Favoriten-Stil (14) als statisches HTML: je ```html … ``` mit Zeile davor
   „### <Nr>-<a|b> <Name>: <ein Satz Unterschied zu PictureThis>“. Jeder Block EIN Element
   <div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">…</div>,
   Inline-Styles, Farben/Schriften/Ecken nur über var(--…), kein Script, keine Bilder von außen, je Block ≤ 6 KB.
3. Empfehlung je Bildschirm (a/b) mit Begründung.
