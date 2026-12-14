# Soll-Konzept: Wortlaut (Gesprächs-Mitschrift auf dem Gerät)

Stand 14.12.2026 · Grundlage `LEITBILD.md` (Leitbild Otter, Abgleich Whisper Notes, Apple Sprachmemos).
Art **N** (Kernleistung ist nicht „Foto rein“), Rang 4 der Rangliste ohne Kapital. Status: **Entwürfe zur Auswahl,
noch nicht gebaut.**

## Versprechen (ein Satz)
Gespräch mit einem Tipp aufnehmen, sofort mitlesen, später durchsuchen und als Dokument teilen – und weder Ton noch
Text verlassen jemals das iPhone.

## Für wen
Menschen mit Gesprächen, die sie nicht mitschreiben wollen oder dürfen: Arzttermin, Elterngespräch, Behörde,
Kundentermin, Vorlesung, Interview. Gerade bei vertraulichen Gesprächen ist „nichts in der Cloud“ der Grund zu wechseln.

## Menüführung (wie Leitbild, sichtbarer)
**Gespräche · Ordner · [● Aufnehmen] · Suche · Ich**

| Bildschirm | Inhalt | Tipps |
| --- | --- | --- |
| Gespräche (Start) | großer Aufnahme-Knopf, „Weiter mitschreiben“ (letztes Gespräch), Liste nach Tagen: Titel, Dauer, Textanfang, Ordner-Farbe | Aufnahme 1 |
| Aufnahme | Zeit, Pegel, Live-Abschrift, Knöpfe Markieren · Pause · Stopp; Zeile „Nur auf diesem iPhone · alle Beteiligten einverstanden?“ | Stopp 1 |
| Abschrift | Reiter Abschrift · Zusammenfassung · Markiert; Abspielleiste mit Wort-Markierung; Tipp auf Wort = springen; Absatz → Sprecher; Text bearbeiten | 0 nach Stopp |
| Ordner | Ordner mit Farbe und Zahl, „Neuer Ordner“ gut sichtbar oben | 1 |
| Suche | Volltext über alle Abschriften, Treffer mit Satz und Zeitmarke, Sprung an die Stelle | 2 |
| Ich | Speicher auf dem iPhone, Sprache der Erkennung, Abo, Einwilligungs-Hinweis, Export-Voreinstellungen, Datenblatt | – |
| Teilen | PDF, TXT, SRT, Ton (M4A); Sprecher und Zeitmarken ein/aus | 3 |

## Technik (nur auf dem Gerät)
- Abschrift: Apple Spracherkennung mit `requiresOnDeviceRecognition = true` (iOS 17+); ab iOS 26 `SpeechAnalyzer`
  (lange Aufnahmen, besser). Ist die Sprache nicht auf dem Gerät verfügbar: ehrlicher Hinweis, keine Cloud-Ausweichlösung.
- Zusammenfassung: nur mit Apples Modell auf dem Gerät (Foundation Models, iOS 26, Apple Intelligence). Sonst Reiter
  „Wichtige Sätze“ aus eigenen Markierungen. Nie Proxy, nie fremde KI.
- Sprecher: von Hand zuweisen; Vorschlag „neuer Absatz“ nach Pause. Keine Behauptung automatischer Stimmen-Erkennung.
- Systemfunktionen: Live-Aktivität (Zeit, Pause, Stopp), Kurzbefehl „Aufnahme starten“ (Action-Button), Widget.
- Speicherung: nur lokal (Dateien im App-Container, Dateischutz „complete“). Kein Konto. Datenblatt: „Es wird nichts
  übertragen.“ Proxy-Rezept: keins.

## Schutz und Recht
- Vor der ersten Aufnahme Karte „Bitte alle Beteiligten fragen“ (vertraulich gesprochenes Wort, § 201 StGB);
  im Aufnahme-Bildschirm eine dauerhafte kurze Zeile. Kein Aufnehmen von Telefonaten (iOS lässt es ohnehin nicht zu).
- Keine Rechtsberatung; Hinweis sachlich, ohne Angst zu machen.

## Bezahlseite (ehrlich)
- Erste Aufnahme und Abschrift gratis und vollständig; Bezahlseite erst danach (Messlatte A1).
- Gratis dauerhaft: Aufnehmen und Abschrift (Vorschlag: bis 3 Gespräche je Woche, keine Längen-Grenze), Lesen, Suche.
- Abo (Jahr, Monat; kein Wochenabo): unbegrenzt Gespräche, Export PDF/SRT, Ordner, Zusammenfassung (wo verfügbar),
  Live-Aktivität. Preis nach Handbuch Teil E (offen). Erinnerung zwei Tage vor Ende der Probezeit.

## Aufbau-Variante (`docs/VARIANTEN.md`, Vorschlag, Eintrag durch den führenden Strang)
Menü `dock` (Mittelknopf Aufnehmen) · Fortschritt `counter` · Antworten `tiles` · Titel links · Einstieg
`straightToScan` (kurze Begrüßung → sofort erste Aufnahme) · Bezahlseite `calm` · Analyse `calm` · Rahmen `none` ·
Fahrplan `stepper` · Karten `outlined` · Knöpfe `capsule, solid` · Hintergrund `plain` · Schrift `serif, semibold`.
Abstand zu jeder Zeile vor dem Bau nachzählen (≥ 7 von 15). Endgültig nach der Wahl des Inhabers.

## Marke und Gestaltung (SOLL 19:50, Projektstandard Design 14.12. 23:25)
- Name: gemeinsamer Platz 1 Claude + Astra **Fonotinta** (Ersatz Silabro); Markenprüfung offen, bis dahin intern „Wortlaut“ (`marke/namen-runde1.md`).
- Markenidee: „Was gesagt wird, wird zu Tinte – Wort für Wort, nur auf Ihrem iPhone.“
- Grundstil „Hellzeile“: kühles Hellgrau #F6F7F9, weiße Karten (20 px, sehr leichter Schatten), Systemschrift SF Pro, Pillen-Knöpfe schwarz,
  eine Akzentfarbe Aufnahme-Orange #FF6B1A (Aufnahme, Live-Zeile, feine Zeitspalte). Markenzeichen: (1) feine orange Zeitspalte links neben jeder Abschrift,
  (2) der gerade gesprochene Satz groß und leicht. Logo: offen (nach Name).
- Bildschirme: Start v3, Abschrift v2, Ordner v4, Bezahl v5 (einig); Aufnahme/Suche/Ich nach Astra Runde 3 (`entwuerfe/abstimmung.md`).

## Eigenes Aussehen
Eigene Farben (Tinte/Papier statt Leitbild-Blau), eigene Symbole, eigener Name. Nie Logo, Farben, Texte oder Namen
von Otter. Entwürfe: `entwuerfe/`.

## Kein KI-Look (Anforderung, koordination/SOLL.md Nachträge 16:30–18:15, 14.12.2026)
- Höchstens 1 der verbotenen KI-Standardmuster (gleich runde Karten mit weichem Schatten, 2×2-Zahlenkacheln, Symbol im
  farbigen Kreis vor jeder Zeile, „Guten Morgen“-Kopf, Fortschrittsring als Hauptelement, Verläufe/Glas, Emoji, Funkel-/KI-Symbole,
  nur Systemschrift, überall Titel + grauer Untertitel, gleiche Abstände, zentrierte Leer-Zustände, Creme mit Grün/Rost,
  jede Seite nach derselben Schablone); welches und warum steht in `entwuerfe/varianten.json` (`ki_muster_genutzt`).
- Pflicht: eigenes Schriftpaar (in der App mitgeliefert, nicht Systemschrift), mind. 3 Schriftstufen, bewusste Ungleichheit
  (Aufnehmen und Gesprächstext groß, Nebensachen klein), eigene Symbole im App-Stil, Pegel/Zeitleiste passend zur Sache
  erfunden, echte Beispielinhalte, eigener Tonfall, Details mit Absicht (Linien, Etiketten, Stempel aus der Welt der Mitschrift).
- Abstand zu Otter je Bildschirm: ≥ 4 von 6 sichtbaren Punkten und ≥ 3 von 6 Aufbau-Punkten anders; 2 eigene Markenzeichen
  auf dem Start; Gegenprobe in Graustufen „klar andere App“.
- Prüfung blind durch Claude-Unter-Agent und Astra: „KI-Standard oder Agentur?“ und „ähnelt einer anderen App?“ – nur
  „Agentur“ und „nein“ bestehen. Ergebnis: `entwuerfe/bewertung.md`, `entwuerfe/abstimmung.md`.

## Messpunkte (Tipps, Soll)
Aufnahme starten 1 · beenden und Abschrift sehen 1 · wiederfinden 2 · PDF teilen 3 · Sprecher benennen 2.
