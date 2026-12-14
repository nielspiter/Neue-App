# Auftrag: Eigene Entwürfe für „Nachgefragt“ (KI-Helfer ab 60; Astra, unabhängig; SOLL.md Nachtrag 18:35)

Du entwirfst selbst, ohne unsere Entwürfe zu kennen. App: KI-Helfer fürs iPhone für Menschen ab 60 (Deutschland zuerst, 8 Sprachen).
Frage sprechen (großer Knopf), tippen oder ein Foto zeigen (Gerät, Schild, Packung, Fahrplan) und eine kurze, große, automatisch vorgelesene
Antwort als „Zettel“ bekommen (eigene Überschrift, ≤ 5 Sätze, nummerierte Schritte, Knöpfe „Nochmal einfacher“ und „Ausführlicher“).
Betrugs-Check: Bildschirmfoto einer SMS/Mail oder ein erzählter Anruf → Stempel „Vorsicht / Unklar / Wohl harmlos“ mit genau 3 Gründen und
„Was Sie jetzt tun“. Antwort an eine Vertrauensperson teilen (z. B. Tochter). Kein Konto, Verlauf nur auf dem Gerät, „Alles löschen“.
Ehrliche Grenzen sichtbar („kann sich irren“, 3 Gratis-Fragen am Tag; bei Gesundheit, Geld, Recht an Ärztin/Bank/Beratung verweisen).
Soll-Konzept als Datei design-nachgefragt-soll.md.
Menü-Vorschlag (darfst du begründet ändern): unten 3 Wörter Fragen · Betrugs-Check · Meine Zettel, Profil oben rechts.

Marktführer ChatGPT: Bilder m-1 bis m-5 (Graustufen-Nachzeichnung des Aufbaus, nur Vergleich) in dieser Reihenfolge: 1 Start (leerer Chat,
Frage in der Mitte, Vorschläge, Eingabezeile mit +, Mikrofon, rundem Sprachknopf; Seitenleisten-Knopf oben links, kein Menü unten),
2 Antwort (Frage-Blase rechts, langer Fließtext mit Aufzählung, kleine Symbole ohne Wort), 3 Betrugsfrage im Chat (Bildschirmfoto in der Blase,
langer Text), 4 Verlauf als Seitenleiste mit Chatliste nach Datum, 5 Einstellungen (Konto, Abo, App-Sprache, Stimme, Datenkontrollen, Abmelden).

Bildschirme (je 2 Varianten): 1 Fragen (Start), 2 Antwort-Zettel, 3 Betrugs-Check (Ergebnis), 4 Meine Zettel (Verlauf), 5 Profil (Sprache,
Vorlese-Tempo, Schriftgröße, automatisch vorlesen, Vertrauensperson, Alles löschen).
Beispielinhalte (deutsch, Sie-Form): Frage „Wie stelle ich mein Handy lauter?“ (3 Schritte: obere Taste links drücken, mehrmals bis Balken voll,
Schalter „Ton aus“ prüfen); SMS von +44 7700 912345 „Ihr Paket konnte nicht zugestellt werden … paket-zustellung-de.info/k8z“ → Vorsicht;
Vertrauensperson Anna Berger (Tochter); weitere Zettel: „Was heißt ‚Update verfügbar‘?“, „Bus 23: Fahrplan lesen“ (Foto), „Tablette teilen?“
(→ Apotheke fragen), Anruf „Enkel in Not“ (Vorsicht). Keine echten Marken.

Regeln (bindend): Je Bildschirm ≥ 3 von 6 Aufbau-Punkten anders als der Marktführer (Hauptelement, Anordnung, Diagrammart, Lage/Form der
Hauptknöpfe, Gruppierung, Bildschirm-Aufteilung); ≥ 2 eigene Markenzeichen auf dem Start (Pflicht: sichtbarer Betrugs-Check-Zugang und Zettel).
Zielgruppe Ältere: Grundschrift ≥ 18 px, Titel deutlich größer, sehr hoher Kontrast, jeder Knopf mit Wort (keine Symbole ohne Wort), große
Tippflächen, keine Fachwörter („Chat“, „Prompt“, „Modell“). Kein KI-Look: keine gleich runden Schattenkarten, keine 2×2-Kacheln mit Zahl und
grauem Untertitel, kein Symbol im farbigen Kreis vor jeder Zeile, keine Begrüßung („Guten Morgen“), kein Ring als Hauptelement, keine
Verläufe/Glas, keine Emoji, keine Funkel-/KI-Symbole (obwohl es eine KI-App ist), keine zentrierten Leer-Zustände, kein Creme mit Serifen und
Grün/Rost/Petrol, nicht jede Seite nach derselben Schablone; stattdessen bewusste Ungleichheit (Sprechknopf riesig, Nebensachen klein),
≥ 3 Schriftstufen, Diagrammart passend zur Sache (Ampel-Stempel statt Ring), echte Beispielinhalte, Details mit Absicht.
Keine Begleiter-/„Freund“-Rolle, keine Vermenschlichung. Schrift nicht Inter/Roboto/SF/Helvetica als Hauptschrift.
Kein Weiß-Grau-Minimal wie ChatGPT. Bereits vergebene Stilwelten anderer Apps meiden (siehe koordination/STILREGISTER.md, u. a. Signalgelb+Schwarz
mit Saira, Ultramarin mit Archivo, Bonrot mit Golos, Pflaume mit Schibsted, Markierblau mit Bricolage Grotesque).

Liefere:
1. Einen eigenen Grundstil: Name, Inspiration (1 Satz), Schriftpaar (Google Fonts), und genau diese CSS-Variablen mit Werten:
   --bg --fg --mute --ac --ac2 --on-ac --on-ac2 --card --line --warn --wait --ok --radius --font --font-head
2. Für JEDEN der 5 Bildschirme 2 Varianten (also 10) als statisches HTML: je ein Codeblock ```html … ``` mit davor einer Zeile
   „### <Bildschirm-Nr>-<a|b> <Name>: <ein Satz Unterschied zum Marktführer>“. Jeder Block ist EIN Element
   <div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--fg);font-family:var(--font)">…</div>
   mit Inline-Styles; Farben, Schriften, Ecken, Linien NUR über die Variablen (var(--…)); kein Script, keine Bilder von außen, keine Logos; je Block höchstens ca. 8 KB.
3. Deine Empfehlung je Bildschirm (a oder b) mit Begründung nach A–F (A 25 %, B 20 %, C 15 %, D 10 %, E 20 %, F 10 %) und ob dein Grundstil
   „wie KI-Standard“ oder „wie von einer Agentur“ wirkt.
