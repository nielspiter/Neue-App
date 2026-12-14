# Auftrag: Eigene Entwürfe für „Lernvisite“ (Medizin-Wissen; Astra, unabhängig; SOLL.md Nachtrag 18:35)

Du entwirfst selbst, ohne unsere Entwürfe zu kennen. App: Lernhilfe fürs iPhone für Medizin- und Pflege-Studierende und Azubis in Gesundheitsberufen (Deutschland zuerst).
Eigenes Lernmaterial fotografieren (Skript, Folie, Lehrbuchseite, bis 4 Fotos) → KI macht daraus Karteikarten und Einzelauswahl-Fallfragen mit Erklärung; jede Karte zeigt
ihre Quelle (Ausschnitt des eigenen Fotos); was die KI ergänzt, ist als „Ergänzung, nicht aus Ihrer Vorlage“ markiert → Lernen mit Wiederholung im Abstand
(„nochmal / knapp / sicher“) → Prüfungs-Fahrplan bis zum Examen. KEINE Diagnose, keine Patientenfragen, keine Patientendaten fotografieren. Lernstand bleibt auf dem iPhone,
nur die Fotos gehen zur Auswertung an die KI. Soll-Konzept als Datei design-medizinwissen-soll.md.
Marktführer ist AMBOSS (Startseite: großes Suchfeld oben, darunter „zuletzt gelesen“ und Empfehlungen; Bibliothek mit Artikeln; getrennte Fragenbank: Sitzung erstellen
mit Filtern Fach/Schwierigkeit/Status, Lern- oder Prüfungsmodus, Fallfrage mit fünf Antworten A–E und Erklärung mit Links zu Artikeln; Analyse mit Prozent-Balken je Fach
und Perzentil im Vergleich mit anderen Nutzern; Menü Suche · Bibliothek · Fragen · Notizen · Konto; Farben Weiß mit Grün-/Türkis-Akzent, sachliche Sans-Schrift).
Davon gibt es keine Bilder, nur diese Beschreibung. Unsere Menüleiste unten: Heute · Stapel · [Skript fotografieren] · Analyse · Profil (beschrifteter Foto-Knopf, kein rundes Plus).
Bildschirme: 1 Start/Heute (fällige Karten, Prüfung in X Tagen, Knopf Lernen, Foto-Knopf), 2 Kernablauf Foto → Ergebnis (erzeugte Karten/Fragen mit Quelle, verwerfen/speichern),
3 Lernen (Fallfrage A–E, Erklärung, Quelle, Bewertung für Wiederholung), 4 Menüleiste, 5 Analyse (Stand je Fach, schwache Themen, „als Nächstes“; kein Vergleich mit anderen),
6 Profil (Prüfung + Datum, Tagesziel, Sprache, Erinnerung, Premium, Datenschutz, Hinweis „Lernhilfe, keine Diagnose“), 7 Gesamtbild (ein Bildschirm, der die App am besten zeigt).

Regeln (bindend): Je Bildschirm ≥ 3 von 6 Aufbau-Punkten anders als der Marktführer (Hauptelement, Anordnung, Diagrammart, Lage/Form der Hauptknöpfe,
Gruppierung, Bildschirm-Aufteilung); ≥ 2 eigene Markenzeichen auf dem Start. Kein KI-Look: keine gleich runden Schattenkarten, keine 2×2-Kacheln mit Zahl
und grauem Untertitel, kein Symbol im farbigen Kreis vor jeder Zeile, keine Begrüßung, kein Fortschrittsring als Hauptelement, keine Verläufe/Glas,
keine Emoji, keine Funkel-Symbole, keine zentrierten Leer-Zustände, kein Creme mit Grün/Rost, nicht jede Seite nach derselben Schablone; stattdessen
bewusste Ungleichheit, ≥ 3 Schriftstufen, Darstellungen passend zur Sache (Karteikarte, Lernkartei-Reiter, Textmarker, Skriptseite, Antwortbogen, Präparat-Etikett),
echte Beispielinhalte (deutsch, z. B. Nephrologie, Hyperkaliämie, Furosemid, „M2-Examen 15.04.2027“; keine echten Marken), Details mit Absicht.
Gut lesbar (Hörsaal, Bahn, abends), 8 Sprachen (lange Wörter). Kein Weiß-Grün/Türkis wie AMBOSS. Kein Klinik-Kitsch (Herz-EKG-Logos, Kreuze).
Schrift nicht Inter/Roboto/SF/Helvetica als Hauptschrift. Vergebene Stilwelten anderer Apps meiden (u. a. Signalgelb+Schwarz, Stempelblau, Autobahnblau,
Ultramarin mit Archivo, Pflaume mit Schibsted, Etiketten-Pink, Indigo mit Literata, Fuchsia-Trainingskarte).

Liefere:
1. Einen eigenen Grundstil: Name, Inspiration (1 Satz), Schriftpaar (Google Fonts), und genau diese CSS-Variablen mit Werten:
   --bg --card --ink --sub --line --hair --ac --onac --ac2 --warn --ok --tint --radius --rule --font --font-head --font-num
2. Für JEDEN der 7 Bildschirme 2 Varianten (also 14) als statisches HTML: je ein Codeblock ```html … ``` mit davor einer Zeile
   „### <Bildschirm-Nr>-<a|b> <Name>: <ein Satz Unterschied zum Marktführer>“. Jeder Block ist EIN Element
   <div class="ph" style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font-family:var(--font)">…</div>
   mit Inline-Styles; Farben, Schriften, Ecken, Linien NUR über die Variablen (var(--…)); kein Script, keine Bilder von außen, keine Logos; je Block höchstens ca. 6 KB.
3. Deine Empfehlung je Bildschirm (a oder b) mit Begründung nach A–F (A 25 %, B 20 %, C 15 %, D 10 %, E 20 %, F 10 %).
