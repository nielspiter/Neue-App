# Auftrag: Eigene Entwürfe für Wiederwert (Astra, unabhängig; SOLL.md Nachtrag 18:35)

Du entwirfst selbst, ohne unsere Entwürfe zu kennen. App: „Wiederwert“, iPhone-App für Privatverkäufer in Deutschland, Österreich und der Schweiz,
alle Altersgruppen (auch über 60). Ablauf: gebrauchtes Teil fotografieren (bis 4 Fotos) → Börsen ankreuzen (Kleinanzeigen, eBay, Vinted, willhaben,
Ricardo …) → die App füllt je Teil und Börse ein Inserat mit genau den Feldern dieser Börse aus (Titel, Beschreibung, Kategorie, Zustand, Preis mit
Spanne und Begründung, Versand) → Nutzer prüft, ergänzt Fehlendes → veröffentlichen (eBay direkt über eine Verbindung, sonst Übergabe an App oder
Webseite der Börse; nie ein Passwort in Wiederwert, abgeschickt wird bei der Börse) → Teil als verkauft markieren, Einnahmen sehen.
Menge: Viele Nutzer haben 5–40 Teile gleichzeitig („Stapel“), jedes Teil hat 1–4 Inserate (Teil × Börse).

Die 6 Bildschirme (Marktführer = die Marktplatz-Apps selbst und die Crosslisting-App Clasify; Nachzeichnungen in Graustufen, nur zum Vergleich, nie bauen):
1 Start/Übersicht (Bild start-0-marktfuehrer.jpg) · 2 Fotos und Börsen wählen (fotos-0-marktfuehrer.jpg) · 3 Inserate (alle Teil × Börse eines Angebots,
was fehlt noch, was ist fertig; inserate-0-marktfuehrer.jpg) · 4 Ein Inserat (Felder der Börse, Preis; inserat-0-marktfuehrer.jpg) ·
5 Veröffentlichen (der Reihe nach je Börse; veroeffentlichen-0-marktfuehrer.jpg) · 6 Profil (Börsen verbunden, Voreinstellungen, Sprache; profil-0-marktfuehrer.jpg).

Regeln (bindend): Je Bildschirm ≥ 3 von 6 Aufbau-Punkten anders als der Marktführer (Hauptelement, Anordnung, Diagrammart, Lage/Form der Hauptknöpfe,
Gruppierung, Bildschirm-Aufteilung) und ≥ 4 von 6 sichtbaren Punkten (Farbwelt, Schrift, Formen, Symbole, Startanordnung, Wortwahl); ≥ 2 eigene
Markenzeichen auf dem Start. Kein KI-Look: keine gleich runden Schattenkarten, keine 2×2-Kacheln mit Zahl und grauem Untertitel, kein Symbol im
farbigen Kreis/Quadrat vor jeder Zeile, keine Begrüßung, kein Fortschrittsring als Hauptelement, keine Verläufe/Glas, keine Emoji, keine Funkel-Symbole,
keine zentrierten Leer-Zustände, kein Creme mit Grün/Rost, nicht jede Seite nach derselben Schablone; stattdessen bewusste Ungleichheit, ≥ 3 Schriftstufen,
Darstellung passend zur Sache, echte Beispielinhalte (deutsch: Kinderfahrrad 16 Zoll 60 €, Lego Feuerwehr 25 €, Winterjacke Gr. 40 18 €), Details mit Absicht.
Gut lesbar für Ältere und draußen; 8 Sprachen (lange Wörter), große Schrift muss gehen. Kein Kleinanzeigen-Grün, kein Vinted-Türkis, kein eBay-Vierfarb,
kein willhaben-Blau als Hauptfarbe. Ehrlich: Preise sind Schätzungen mit Spanne, nichts wird ohne den Nutzer abgeschickt.

Liefere:
1. Einen eigenen Grundstil: Name, Inspiration (1 Satz), Schriftpaar (Google Fonts), und genau diese CSS-Variablen mit Werten:
   --bg --card --ink --sub --line --hair --ac --onac --ac2 --warn --ok --tint --radius --rule --font --font-head --font-num
2. Für JEDEN der 6 Bildschirme 2 Varianten (also 12) als statisches HTML: je ein Codeblock ```html … ``` mit davor einer Zeile
   „### <Bildschirm-Nr>-<a|b> <Name>: <ein Satz Unterschied zum Marktführer>“. Jeder Block ist EIN Element
   <div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">…</div>
   mit Inline-Styles; Farben, Schriften, Ecken, Linien NUR über die Variablen (var(--…)); kein Script, keine Bilder von außen, keine Logos; je Block höchstens ca. 6 KB.
3. Deine Empfehlung je Bildschirm (a oder b) mit Begründung nach A–F (A Hauptaufgabe schnell 25 %, B lesbar 20 %, C ehrlich 15 %, D vertrauter Ablauf 10 %,
   E eigenständig/kein KI-Look 20 %, F baubar und robust 10 %).
