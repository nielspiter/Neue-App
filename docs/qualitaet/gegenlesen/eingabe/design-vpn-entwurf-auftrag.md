# Auftrag: Eigene Entwürfe für „Homevia“ (Astra, unabhängig; SOLL.md Nachträge 18:35, 22:55, 23:00) – Fassung 2, leicht und modern

NEU (Inhaber 14.12. 22:55/23:00, bindend und vorrangig): Der Grundstil muss **leicht und modern** wirken wie eine aktuelle Spitzen-App (Stil-Vorbild Cal AI, nicht kopieren): hell und luftig, viel Weißraum, reines Weiß oder kühles Hellgrau als Hintergrund, moderne Grotesk mit feinen bis mittleren Strichstärken, große leichte Zahlen, feine Linien (1–1,5 px) oder dezente Schatten statt dicker Rahmen, sanft gerundete Flächen (12–24 px), wenige gezielte Farbakzente, klare Hierarchie. VERBOTEN: schwer, dunkle oder dicke Balken/Bänder, harte Kanten und schwere Rahmen als Grundmotiv, Retro/Papier/Stempel/Etiketten, klobige Knöpfe, Folien-Optik mit großen einfarbigen Kästen, viele kräftige Farben; **kein Beige/Creme/Sand/Papyrus/warmes Off-White** und keine Buch-Serifen (auch nicht als Variante). Dunkel nur als echter Dunkelmodus. Diese Regel geht den Beispielen „Details mit Absicht (Stempel, Etiketten …)“ weiter unten vor.


Du entwirfst selbst, ohne unsere Entwürfe zu kennen. App: Homevia (früher Arbeitsname Heimtunnel) fürs iPhone – VPN zur **eigenen** FRITZ!Box bzw. zum eigenen Router
(kein Server-Abo, kein Konto). Hauptaufgabe: in einem fremden WLAN (Café, Hotel, Zug) mit einem Tipp „nach Hause tunneln“; Auto-Schutz startet den
Tunnel in nicht vertrauten WLANs von selbst; WLAN-Prüfung sagt in Worten, ob das WLAN verschlüsselt ist, ob eine Anmeldeseite wartet und ob
das Zuhause erreichbar ist. Soll-Konzept als Datei design-vpn-soll.md. Alles bleibt auf dem iPhone.

Marktführer ist NordVPN. Die Bilder m-1 … m-7 sind neutrale Nachzeichnungen seines Aufbaus (graue Systemoptik, keine echten Farben/Logos):
m-1 Start (Zustand oben, großer Knopf „Schnell verbinden“, hochziehbares Länder-Blatt), m-2 Bedrohungsschutz (nächster Verwandter der WLAN-Prüfung),
m-3 Länderliste, m-4 Konto anlegen + iOS-Abfrage, m-5 Verbindungsdetails (statt Tagebuch), m-6 Profil, m-7 Abo-Bezahlseite.
Echte Farbwelt des Marktführers: dunkles Marineblau/Weiß mit hellblauem Akzent, runde Pillen-Knöpfe, Weltkarte.

Bildschirme (je 2 Varianten, a und b; Deine Varianten im Favoriten-Stil):
1 Start (Verbinden), 2 WLAN-Prüfung, 3 Meine Zuhause (Liste der eigenen Router: z. B. „FRITZ!Box 7590 · Wien 7.“, „Ferienwohnung Grado“, „Büro (Raspberry Pi)“),
4 Einrichten (FRITZ!Box-Assistent mit QR-Code, Menüweg Internet › Freigaben › VPN (WireGuard); Ausweg IPSec-Daten eintippen), 5 Tagebuch (wann/wo
geschützt, Datenmenge, nur lokal), 6 Profil/Einstellungen (Auto-Schutz, vertraute WLANs, Sprache: wie das iPhone + DE EN FR ES IT PT NL PL),
7 Bezahlseite (Gratis: 1 Zuhause, Verbinden von Hand, WLAN-Prüfung; Homevia Plus **Einmalkauf 9,99 €**: Auto-Schutz, mehrere Zuhause, Tagebuch,
Widget; kein Abo, keine Probe-Falle).

Regeln (bindend): Je Bildschirm ≥ 3 von 6 Aufbau-Punkten anders als der Marktführer (a Hauptelement, b Anordnung, c Diagrammart, d Lage/Form der
Hauptknöpfe, e Gruppierung/Menge, f Bildschirm-Aufteilung); auf dem Start ≥ 2 eigene Markenzeichen (Pflicht aus dem Soll: Strecke Handy · WLAN · Zuhause
als Linie; WLAN-Zeugnis in Worten über dem Hauptknopf – Form frei). Kein KI-Look: keine gleich runden Schattenkarten, keine 2×2-Kacheln mit Zahl und
grauem Untertitel, kein Symbol im farbigen Kreis vor jeder Zeile, keine Begrüßung, kein Fortschrittsring/Glüh-Schild als Hauptelement, keine
Verläufe/Glas, keine Emoji, keine Funkel-Symbole, keine zentrierten Leer-Zustände, kein Creme mit Grün/Rost, nicht jede Seite nach derselben Schablone;
stattdessen bewusste Ungleichheit, ≥ 3 Schriftstufen, Diagramme passend zur Sache, echte Beispielinhalte (deutsch, „Café am Naschmarkt – offenes WLAN“,
„Hotel Kärntnerhof – Gäste“, „ÖBB Railjet“), Details mit Absicht (feine Linien, Leuchtpunkt als kleiner Statuspunkt immer mit Text, präzise Zahlen). Tonfall: ruhig, handwerklich, wie ein guter Hausmeister; keine Fachsprache.
Gut lesbar, 8 Sprachen (lange Wörter), große Schrift. Kein Dunkelblau-mit-Schild-VPN-Look, keine Weltkarte.
Bereits vergebene Stilwelten anderer Apps meiden (u. a. Signalgelb+Schwarz, Ultramarin mit Archivo, Pflaume mit Schibsted, Bonrot mit Golos,
Violett mit Archivo, Taschenkalender-Rot mit Schibsted); Schrift nicht Inter/Roboto/SF/Helvetica als Hauptschrift.

Liefere:
1. DREI eigene, klar verschiedene leichte Grundstile (je: Name, Inspiration (1 Satz), Schriftpaar (Google Fonts), und genau diese CSS-Variablen mit Werten:
   --bg --fg --mute --ac --ac2 --warn --on-ac --card --line --hair --radius --stroke --font --font-head --font-mono)
   --stroke höchstens 3px, --line darf nicht Schwarz sein (feine Linie), --bg Weiß/kühles Hellgrau (kein warmer Ton). Nenne Deinen Favoriten.
2. Für JEDEN der 7 Bildschirme 2 Varianten (also 14) als statisches HTML: je ein Codeblock ```html … ``` mit davor einer Zeile
   „### <Bildschirm-Nr>-<a|b> <Name>: <ein Satz Unterschied zum Marktführer>“. Jeder Block ist EIN Element
   <div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--fg);font-family:var(--font)">…</div>
   mit Inline-Styles; Farben, Schriften, Ecken, Linien NUR über die Variablen (var(--…)); kein Script, keine Bilder von außen, keine Logos; je Block höchstens ca. 6 KB.
3. Deine Empfehlung je Bildschirm (a oder b) mit Begründung nach A–F (A Hauptaufgabe schnell 25 %, B lesbar 20 %, C ehrlich 15 %, D vertrauter Ablauf 10 %,
   E eigenständig/kein KI-Look 20 %, F baubar, 8 Sprachen, große Schrift 10 %).
Antworte auf Deutsch.

NACHTRAG 15.12.2026 (Projektstandard Design des Inhabers, koordination/DESIGN_STANDARD.md, Vorrang): Grün, Braun, Rot, Ocker, Oliv, Terrakotta sind als Markenfarbe
verboten (nur als Status-Ampel erlaubt). Vorbild Cal AI: Weiß/kühles Hellgrau, feine Karten (Radius 16–24, Schatten sehr leicht), SF Pro oder moderne Grotesk,
große leichte Zahlen, ein Pillen-Hauptknopf. Homevia hat inzwischen vorläufig „Stillgrau“ eingebaut (Weiß, Grafit #17181B als Markenfarbe, Limette nur als kleiner
Punkt „geschützt“, SF Pro). Bitte prüfe blind: (a) leicht, modern, hochwertig wie eine aktuelle Spitzen-App? (b) menschliches Design-Studio oder KI-Standard?
(c) Ähnlich einer anderen App? Eigene Vorschläge nur mit freier Akzent-Familie (Schwarz/Monochrom, Kobalt, Himmelblau, Violett, Lila-Pink, Koralle, Orange,
Petrol-Türkis, Limette, Gelb) – kein Grün als Markenfarbe.
