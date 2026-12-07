# App bauen – Regeln für alle Apps (Projekt Neue-App)

Gilt zusätzlich zu `../ALLGEMEIN.md`. Grundlage: `CLAUDE.md` im Projekt (gemeinsam mit Zugang 1), `koordination/SOLL.md` (Soll-Konzept von Niels für beide Zugänge).

## Feste Regeln
- Familie von Foto-KI-Apps: gemeinsamer Kern `Packages/PhotoCore`, je App `Apps/<Name>`. Foto rein, KI-Auswertung raus.
- Nutzerdaten nur lokal. Texte DE + EN (`scripts/check_strings.py` grün). Ehrliche Bezahlseite. Jede App braucht echten eigenen Nutzen (Apple-Regel 4.3).
- Kein Mac in der Arbeitsumgebung: Swift baut und testet nur die CI (GitHub, macOS). Nach jedem Push die CI prüfen; „Executed N tests“ aus dem Protokoll belegen.
- Pausierte Apps (nicht in `scripts/aktive_apps.txt`) werden über einen Wegwerf-Zweig gebaut: PR-Kopf + nur `aktive_apps.txt` geändert; nie zusammenführen.
- Neue Oberfläche nur hinter dem Schalter der App; alte Oberfläche bleibt unverändert, bis Niels freigibt.
- Datenschutz-Texte: nie „nur auf dem iPhone gespeichert“ als Gesamtaussage (Backup), Übertragung der Fotos immer nennen. Rechtsfragen an Niels.
- Leistungstests mit großem Abstand zur CI-Schwankung (Lehre 6.12.: 50-ms-Grenze scheiterte mit 51–65 ms).

## Zusammenarbeit
- Zugang 1 legt Aufträge an (`koordination/aufgaben/`), Zugang 2 arbeitet sie ab.
- Jede App hat einen eigenen Strang (eigener Sammelzweig). PRs gehen dorthin; zusammenführen tut der Strang. Ausnahme: Zutatenklar-Sammelzweig `claude/zugang2-zutatenklar-nah` führt Zugang 2 selbst zusammen.
- Nie zusammenführen in: `claude/project-thread-rszyxa`, `-e4wcma`, `-hebc7k`, `-cznay1`. PR 7 nie zusammenführen oder schließen.
- Reihenfolge: Wiederwert/Zutatenklar vor GainPlate; Habgut nur, wenn nichts anderes frei ist; „VORRANG“ sofort.

## Apps
Je App eine Datei in diesem Ordner (`<App>.md`) mit eigenen Regeln, Zweig und Stand. Kommt eine neue App dazu, wird ihre Datei beim ersten Auftrag angelegt.

## Video-Recherche mit Gemini (gemeldet vom Chat „Apotheke · Gehirn · Teil 1“ am 6.12.2026 23:29 UTC, Wunsch von Niels; **von Niels für die Apps bestätigt 6.12.2026 23:31 UTC**)
- Niels wörtlich (6.12.2026): „Ich möchte sämtliche YouTube-Videos, die es gibt, zu gewissen Themen, wie zum Beispiel Apps aussehen, arbeiten, wie man sich da anmeldet und so weiter, für einen besseren Nachbau der Inspiration über Funktion, Design, Arbeitsweise, Usability und so weiter will ich das auch verwenden.“
- Umsetzung: Zu jedem Recherche-Thema (Aussehen, Ablauf, Anmeldung, Bedienung, Design) möglichst alle passenden öffentlichen Videos auswerten; Ergebnis als Erkenntnisse in eigenen Worten (Marktbericht/Soll-Konzept), kein Nachbau fremder Bilder, Texte oder Markenauftritte (Apple-Regel 4.3: eigener Nutzen, eigene Aufbau-Variante).
- Wunsch: Für Intensivrecherchen, besonders Vorführ- und Schulungsvideos von Branchenführern, Gemini nutzen und daraus Aufbau, Design und Arbeitsweise lernen.
- Technik: OpenAI-kompatibler Endpunkt `https://generativelanguage.googleapis.com/v1beta/openai/chat/completions`, Bearer-Schlüssel, Modell `gemini-3.5-flash`, YouTube-Link als `image_url`. Vorlage `werkzeuge/video_gemini.py` und `docs/Recherche_mit_Gemini.md` im Repo nielspiter/apotheken-gehirn.
- Schlüssel: seit 6.12.2026 23:37 UTC in der Umgebung „Neue-App“ hinterlegt (Proxy setzt ihn ein; im Code Platzhalter `proxy-injected`). Nie ins Repo oder in den Chat.
- Erkenntnis 6.12.2026 23:38 UTC: Erster Aufruf ergab 429 „free tier … limit: 20“ Anfragen je Tag für gemini-3.5-flash; Tageskontingent war schon aufgebraucht (vermutlich gemeinsam mit der Apotheke). Videos sparsam bündeln; mehr geht nur mit bezahlter Stufe (Entscheidung Niels).
- Grenzen: nur öffentliche Videos; keine Personen- oder Nutzerdaten an Gemini; Ergebnisse in eigenen Worten; keine fremden Bilder oder Texte übernehmen.
- Bündeln (6.12.2026 23:58 UTC, mit Niels besprochen): mehrere YouTube-Videos in einer Anfrage (nach Wissensstand bis ca. 10, beim ersten Versuch prüfen). Grenzen Gratis-Stufe: ca. 8 Std. YouTube-Video je Tag, je Anfrage ca. 1 Std. Video (gröbere Auflösung ca. 3 Std.). Ablauf: Videos je Thema suchen, nach Nutzen ordnen (kurze Vorführungen der Marktführer zuerst), gebündelt auswerten.
- Kontingent gilt je Google-Projekt, nicht je Schlüssel. Vorschlag an Niels: eigenes AI-Studio-Projekt „Apps“ (getrennt von der Apotheke); nicht viele Projekte nur zum Umgehen der Grenze. Bezahlte Stufe = Entscheidung Niels (offen).
- 7.12.2026 00:58 UTC: Niels hat 20 € Vorauszahlung (Cloud Prepay, automatisches Aufladen AUS, verfällt nach 1 Jahr) im Google-Projekt „Apps“ gemacht; Schlüssel …7FhQ in der Umgebung „Neue-App“ hinterlegt, Aufruf geht (keine 20/Tag-Grenze mehr). Niels: „so viel wie möglich an YouTube-Videos“, ohne Unterbrechung. Rahmen besprochen: ca. 20–45 €/Monat für Apps + Apotheke; Verbrauch nach ca. 3 Wochen im AI-Studio-Dashboard prüfen und Niels melden. Kalender-Erinnerungen (Abrechnung noch nötig?) am 8.3., 7.4., 7.5., 7.6.2027.
- Werkzeug `werkzeuge/video_gemini.py <fragedatei> <url…>`: mehrere Videos je Anfrage geht (Test: 2 Videos, ca. 60 000 Eingabe-Tokens für ~10 Min Video, 9 s).
- Messung 7.12.2026 ca. 01:10 UTC: Über den Proxy (OpenAI-Endpunkt) lässt sich die Bildauflösung nicht wählen (alle Felder 400 oder ignoriert); native Schnittstelle gibt 401, weil der Proxy den Schlüssel nur als Bearer einsetzt. Standard ≈ 90 Tokens je Sekunde Video (≈ 5 400 je Minute), laut Google-Doku entspricht der Gemini-3-Standard etwa der niedrigen Stufe. Preis unbestätigt: Vertex nennt 1,50 USD je 1 Mio. Eingabe-Tokens → ca. 0,08 USD je 10-Min-Video, 20 € ≈ 250 Videos à 10 Min. Regel: kurze Videos bevorzugen, je Lauf Obergrenze setzen, Tokens summieren. Kleine Schrift/Zahlen stichprobenartig gegenprüfen (Gemini soll Unlesbares melden).

## Konkurrenz-Vergleich und endgültiges Soll-Konzept (Niels 7.12.2026 ca. 01:15 UTC, für Wiederwert und GainPlate)
- Auftrag (sinngemäß, Kern wörtlich): Je App Branchenführer + 2–3 Konkurrenten vergleichen (Videos über Gemini **und** andere Quellen: Vergleichstests, Bewertungen, Webseiten). Unseren jetzigen Stand daneben stellen. Schwächen des Branchenführers, die oft bestätigt werden („je öfter bestätigt, desto relevanter“), durch Stärken der Konkurrenten ausgleichen. Stärken, die mehrere haben, leicht anders umsetzen (vor allem Design, Abläufe, Bedienung) – „da muss man vorsichtig sein, weil sonst wirkt das nicht mehr aus einem Konzept“. Ergebnis tabellarisch und grafisch je App; daraus: was noch zu vervollständigen ist und ein endgültiges Soll-Konzept (Zusatzfunktionen, Weglassen, anders machen).
- Umsetzung: je App `Apps/<App>/docs/konkurrenz-vergleich.md` (Tabellen, Belege mit Quelle/Minute, Häufigkeit je Schwäche) + Soll-Konzept-Entwurf als Vorschlag (SOLL.md erst nach Ja von Niels ändern) + grafische Seite für Niels. Video-Budget je App ca. 60 Videos (Kosten siehe oben).
- Erfahrung Video-Lauf Wiederwert 7.12.2026 ca. 01:40 UTC (PR 286): 78 Videos ausgewertet, 4,28 Mio. Eingabe-Tokens (≈ 6,40 USD bei 1,50 USD/Mio., unbestätigt) → ≈ 8 Cent je Video. Lehren: (1) **ein Video je Aufruf** – bei mehreren zählt Gemini die Minuten über die Videos weiter, Zuordnung unsicher; (2) Länge vorher prüfen, lange Videos (>20 Min) meiden, ein Aufruf hatte 190 000 Tokens; (3) Häufigkeiten nur grob (Stichworte); (4) Zahlen zu Gebühren/Porto aus Videos sind oft alt → nie ungeprüft in die App.
- Ergänzung Niels 7.12.2026 ca. 01:30 UTC: Stärken/Schwächen genau charakterisieren und je **Bestandteil der App** (Scan/Foto, Einstieg, persönliche Einstellungen, einzelne Menüpunkte usw.) zuordnen. Merkmale: Klarheit im Ablauf, Orientierung, Einfachheit der Bedienung, Tempo, Genauigkeit/Zuverlässigkeit, Umfang/Anpassbarkeit, Design/Optik, Spaß in der Interaktion. Tabelle „Bestandteil × Anbieter“ mit Belegen und Folgerungen je Bestandteil.
