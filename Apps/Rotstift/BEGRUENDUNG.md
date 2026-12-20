# Margino (Ordner Rotstift): Begründung je Bildschirm, mit Alternativen

Stand 18.12.2026 · Konto 1 · Zweig `claude/hausaufgaben-leitbild` · nach `koordination/ENTSCHEIDUNGSWEG.md` Punkt 8–11 (Zweig `claude/project-thread-cznay1`).
Bilder der gewählten Fassung: `docs/screenshots/Rotstift-*.jpg` (gleicher Zweig, im Simulator aufgenommen). Alternativen: `entwuerfe/auswahl.html`
(umschaltbare Vorschau, oben Grundstil wählen), Einzelbilder `entwuerfe/bilder/s<Bildschirm>-v<Variante>.jpg` (v1 = Nachzeichnung Gauth, v2 = gewählt, v3–v5 = eigene Alternativen),
ältere Stilwelt (Heftrand, Rot, Serifen) in `entwuerfe/alt/`. Bewertung: `entwuerfe/bewertung.md`, Abstimmung mit Astra: `entwuerfe/abstimmung.md`.
Entscheidungsweg: `koordination/entscheidungen/hausaufgaben.md` (cznay1).

## Ganze App

| Punkt | Gewählt | Warum (Belege) | Alternativen (wann besser) | Vorbereitet |
|---|---|---|---|---|
| Zweck | **Prüfen statt lösen:** fertige Hausaufgabe, Test oder Klassenarbeit fotografieren → je Aufgabe richtig / halb / falsch, Punkte, Notenvorschlag mit Schlüssel, Erklärung je Fehler, Kinderansicht ohne Note | Marktführer Gauth (US 4,8 bei ca. 1,4 Mio. Bewertungen) und Photomath **lösen** Aufgaben für Schüler; Hauptklagen dort: falsche Lösungen, „Abschreib-Hilfe“, Abo-Abbuchung in der Probezeit (`LEITBILD.md` 3). Eltern wollen kontrollieren, nicht abschreiben lassen → eigener Nutzen gegen Apple 4.3 | Löse-App wie Gauth (größerer Markt, aber Abschreib-Vorwurf, Jugendschutz-Risiko, Nutzer < 16) | – |
| Zielgruppe | **Erwachsene** (Eltern, Nachhilfe, Lehrkräfte); Inhalte sind Arbeiten von Kindern | Einwilligung zur KI-Auswertung muss ein Erwachsener geben (DSGVO Art. 8, in DE 16 Jahre); Apple-Kinder-Kategorie damit nicht nötig | Schüler selbst (wie Gauth; bräuchte Alterskontrolle und Elternzustimmung) | Rolle im Fragebogen (Eltern / Nachhilfe / Lehrkraft) steuert Ton und Strenge |
| Name | **Margino** (von „Rand“: Korrekturzeichen am Heftrand) | Claude 18/20; Astra Runde 2 Platz 1; in 8 Sprachen aussprechbar; keine App/Marke gefunden. „Rotstift“ war nur deutsch, „Rivisto“ kollidiert mit US-Marke REVISTO (`marke/abstimmung.md`) | Markilo, Folivo (Astra-Reserven), Corrigo (Kollisionen) | Ordner/Bundle-ID intern „Rotstift“; Namenswechsel = nur Texte |
| Logo | weißes Blatt auf Graphit, Haken im Rand, eine Zeile textmarker-gelb unterlegt (`marke/symbole/margino-v2-graphit-marker.png`) | greift die zwei Markenzeichen der App auf (Randspalte, Textmarker); erfüllt Projektstandard Design | `claude-1-randhaken.svg`, `claude-2-m-haken.svg`, `claude-3-halber-haken.svg` (alte Farbwelt, wären umzufärben) | Motiv-Skript `icon_motif.py` erzeugt neue Farbvarianten in Sekunden |
| Grundstil | **Graphit + Marker:** Weiß, Hauptknopf und Zeichen Graphit `#14151A`, Textmarker-Gelb `#FFE45C` **nur** unter Fehlern, Systemschrift, Radius 20 | Projektstandard Design (14.12., Cal-AI-Richtung); Zweitprüfer blind: „am nächsten an Cal AI, wirkt wie Studio“; Astra 8,25 (vor eigenem Vorschlag) | „Lila Stift“ (freundlicher für Kinder, aber „typische KI-App-Farbe“), „Leuchtorange“ (lebendiger, lauter), beide in `entwuerfe/auswahl.html` | Farben zentral in `Sources/Recipe.swift` (`AppRecipe.theme`, `AppRecipe.marker`) – Wechsel = eine Datei |
| Bezahlmodell | 3 Korrekturen gratis (unlesbare zählen nicht), dann Abo: Jahr 29,99 € mit 7 Tagen gratis, Monat 5,99 €; kein Wochenabo | Ehrliche Bezahlseite (Projektregel, Messlatte A4); Klage über Abbuchung in der Probezeit beim Marktführer → Abbuchungstag sichtbar | Einmalkauf (besser bei seltenem Gebrauch), Korrektur-Pakete (besser für Nachhilfe mit Spitzen) | Preise in App Store Connect änderbar ohne Code |
| Datenweg | Nur die (auf dem iPhone geschwärzten) Fotos + Sprache, Region, Rolle, Schulstufe, zufällige Kennung über unseren Vermittler an den KI-Dienst; Note rechnet das iPhone; alles andere bleibt auf dem Gerät | Kinderfotos: so wenig wie möglich; Namen werden vor dem Senden automatisch überdeckt (Texterkennung auf dem Gerät), Nutzer sieht „So geht es hinaus“ (`APP.md` Datenblatt, `Tests/DataSheetTests.swift`) | Rechnen auf dem Server (schneller änderbar, aber mehr Daten); ganz ohne KI (nicht möglich) | – |
| Sprachen | 8 Sprachen (DE EN FR ES IT PT NL PL) + Sprachwahl im Profil | Inhaber 14.12.; zweites Modell hat am 18.12. gegengelesen, 30 Korrekturen eingebaut (`docs/uebersetzung-pruefung-2026-12-18.md`) | – | `Resources/*.lproj` |
| Aufbau-Variante | Menü klassisch (Heute, Mappe, Lernstand, Profil), Fragebogen mit Abschnitten, direkt zur Kamera, Bezahlseite „Vergleich“, Analyse als Liste zum Abhaken | eigene Zuteilung (`docs/VARIANTEN.md`), keine andere App hat diese Kombination | schwebende Leiste (`.floating`), ruhige Leiste (`.quiet`) | `LayoutVariants` in `Recipe.swift` – Wechsel = ein Wort |

## Begrüßung und Fragebogen – `docs/screenshots/Rotstift-1-begruessung.jpg`, `-1-fragebogen-rolle.jpg`
- **Ziel:** in 20 Sekunden verstehen, was Margino macht, und Rolle + Schulstufe + Notensystem angeben.
- **Warum so:** Begrüßung zeigt ein **echtes korrigiertes Beispiel** (go → went, „Warum went?“) statt Werbesätzen; darunter „3 Korrekturen gratis, kein Konto“.
  Fragebogen in Abschnitten mit Zeilen-Antworten, weil die Antworten (Deutschland 1–6, Österreich 1–5, Oberstufe 0–15 Punkte) ruhig untereinander gelesen werden müssen.
  Annahme: Eltern brauchen die Rolle nur einmal; Wechsel im Profil.
- **Alternativen:** Kacheln statt Zeilen (`onboardingOptions: .tiles`; besser bei nur 2–3 Antworten), Fortschritt als Balken (`.bar`) statt Abschnitte.
- **Vorbereitet:** beides als Schalter in `LayoutVariants`.

## Start „Heute“ – `docs/screenshots/Rotstift-3-heute.jpg`, dunkel `-9-heute-dunkel.jpg`, große Schrift `-10-heute-grosse-schrift.jpg`
- **Ziel:** ein Tipp zur Kamera; sehen, was heute offen ist (zu prüfende Stellen, fällige Wiederholung), letzte Arbeiten.
- **Warum so:** Variante A „Heute in einem Blick“ – Claude 8,6, Zweitprüfer blind 8,60, Astra 8,55 (einig). Großer schwarzer Pillenknopf „Arbeit prüfen“, darunter nur,
  was zu tun ist. Vor dem ersten Foto zeigt der Start eine **Beispielprüfung** (Astra 1-a), damit niemand vor einem leeren Bildschirm steht.
  Abstand zu Gauth: Aufbau 5/6 anders (Gauth: Kamera füllt den Start, Fragenverlauf darunter).
- **Alternativen:** `entwuerfe/bilder/s1-v3.jpg` B „Woche als Leiste“ (7,1; besser für Familien mit täglicher Routine),
  `s1-v4.jpg` C „Kamera im Rahmen“ (6,9; am schnellsten, aber zu nah an Gauth), `s1-v5.jpg` D „Was prüfen wir?“ (7,4; besser, wenn viele Fächer gemischt kommen),
  Marktführer zum Vergleich `s1-v1.jpg` (wird nie gebaut).
- **Vorbereitet:** Einstieg direkt in die Kamera ist im Kern als `entry: .straightToScan` gesetzt; ohne Beispielprüfung über leere Daten.

## Fotografieren, Schwärzen, Zustimmung – `-2-schwaerzen.jpg`, `-2b-so-geht-es-hinaus.jpg`, `-3-zustimmung.jpg`
- **Ziel:** bis zu 4 Seiten aufnehmen, Namen sicher abdecken, wissen, was das iPhone verlässt, einmal zustimmen.
- **Warum so:** Kinderarbeiten tragen fast immer Namen. Die App überdeckt Namens-, Klassen- und Datumszeilen **auf dem iPhone**, der Nutzer kann weitere Balken ziehen
  und sieht „So geht es hinaus“, bevor gesendet wird. Zustimmung nennt den KI-Dienst (OpenAI). Kamera und Zustimmung kommen aus dem Kern (`ScanFlowView`), geprüft.
- **Alternativen:** Schwärzen nur von Hand (weniger Technik, aber Namen rutschen durch); Zustimmung als Karten (`consent: .cards`).
- **Vorbereitet:** Zustimmungs-Aufbau im Kern umschaltbar.

## Ergebnis „Korrektur“ – `-4-ergebnis.jpg`, `-4b-aufgaben.jpg`, `-4c-text.jpg`, `-4e-korrekturbogen.jpg`, `-4h-entschieden-falsch.jpg`, `-4i-unlesbar.jpg`
- **Ziel:** in einer Minute wissen: was stimmt, was nicht, warum – und welche Stellen ich selbst am Blatt prüfen muss.
- **Warum so:** Mischung aus unserer Variante A „Randspalte“ (Claude 8,7, Zweitprüfer 8,55) und Astras 2-a „Prüfprotokoll“:
  Zeichen im Rand (Haken, **halber Haken als eigene Form**, Kreuz – alle Graphit, nur der entscheidende Fehler gelb unterlegt), **Fehler zuerst**, richtige Aufgaben als
  eine Zeile, Erklärung direkt unter der Aufgabe, **Notenvorschlag mit Notenschlüssel daneben** (keine Note ohne Begründung), Filter „Nur offene Stellen“ ab 5 Aufgaben.
  Unsicher gelesene Aufgaben werden **nicht gewertet**, bis der Erwachsene „stimmt / stimmt nicht / unlesbar / nicht werten“ wählt (keine erfundenen Punkte).
  Punkte sind änderbar; Korrekturbogen als PDF auf dem Gerät (frei, ohne Namen). Hinweis überall: Vorschlag der KI, es gilt die Bewertung der Lehrkraft.
  Belege: Gauth-Klage „falsche Antworten“ → Unsicherheit sichtbar machen statt verstecken (Vertrauens-Bausteine `Components/Trust.swift`).
- **Alternativen:** `s2-v3.jpg` B „Foto mit Zeichen“ (7,2; besser bei Arbeitsblättern mit viel Layout), `s2-v4.jpg` C „Erst die Fehler“ (8,2; schon zum Teil übernommen –
  ganz umgesetzt besser für Eltern mit wenig Zeit), `s2-v5.jpg` D „Zwei Spalten“ (6,8; besser auf dem iPad), Marktführer `s2-v1.jpg`.
- **Vorbereitet:** Filter „Nur offene Stellen“ und Fehler-zuerst-Reihenfolge im Code; „Frag nach“ (Rückfrage zu einer Aufgabe, `-4d-fragnach.jpg`).

## Ergebnis „Fürs Kind“ – `-4f-fuerskind.jpg`, `-4m-kind-denkfrage.jpg`, `-4g-entschieden-richtig.jpg`, `-4k-ohne-aufgabe-kind.jpg`
- **Ziel:** das Kind sieht ohne Note, was schon stimmt und wie es den Fehler selbst versteht.
- **Warum so:** Astra 2-b „Gemeinsam verstehen“ (18.12. eingebaut): oben „7 von 9 stimmen“, darunter **konkret, welche Aufgaben stimmen** (Haken je Aufgabe) statt Sterne –
  Astra: Sterne wären eine zweite, versteckte Note. Je Fehler zuerst eine **Denkfrage** („Überlege mal: Wie viel ist 8 · 8? Und was passiert, wenn du davon einmal 8 wegnimmst?“), passend zur Schulstufe und ohne die Lösung; dazwischen auf „Tipp zeigen“ ein Tipp mit dem ersten Schritt (ohne Lösung, die App blendet ihn aus, falls er die Lösung enthält; 20.12., Bild docs/screenshots/Rotstift-4n-kind-tipp.jpg); erst auf „Erklärung ansehen“ folgen Regel und richtige Lösung (Astra 2-b vollständig). Offene Stellen heißen „schauen wir
  gemeinsam an“, nicht „falsch“. Eltern sehen standardmäßig diese Ansicht, wenn sie „Eltern“ gewählt haben.
- **Alternativen:** Sterne je Aufgabe (frühere Fassung; motivierender für Grundschule 1./2. Klasse); Erklärung sofort ohne Denkfrage (schneller, wenn Eltern wenig Zeit haben – ältere Ergebnisse ohne Denkfrage zeigen automatisch so).
- **Vorbereitet:** Sterne als Schalter (Startargument `-childStars YES`, `CorrectionResultView.swift`).

## Mappe – `-5-mappe.jpg`, `-5d-mappe-ohne-aufgabe.jpg`
- **Ziel:** alle Arbeiten nach Fach wiederfinden, mehrere Kinder getrennt (Tier-Symbole statt Namen).
- **Warum so:** Liste nach Fächern mit Note/Punkten rechts – Eltern suchen nach Fach und Datum; keine Namen (Schutz). Gauth hat nur einen Fragenverlauf.
- **Alternativen:** Kalender-Ansicht (besser für Lehrkräfte mit Klassensätzen), Kacheln je Fach (schöner, aber weniger Arbeiten auf einen Blick).
- **Vorbereitet:** –

## Lernstand – `-6-lernstand.jpg`, `-6b-fehlersammlung.jpg`, `-6c-uebungsblatt.jpg`, große Schrift `-10b-lernstand-grosse-schrift.jpg`
- **Ziel:** sehen, welche Fehlerart sich wiederholt, und gezielt üben.
- **Warum so:** Variante A „Fehler-Strichliste“ (Claude 8,7, Zweitprüfer 8,55) mit Astras 3-a „Fehlerprofil“: Fehlerarten als Fünferstriche **mit Bezugsgröße**
  („7 von 12 Aufgaben“), Zeitraum, ein Beispiel, eine Übung. Fehlersammlung und Übungsblatt (3 ähnliche Aufgaben, PDF) folgen daraus. Zweites Markenzeichen der App.
- **Alternativen:** `s3-v3.jpg` B „Fächer mit feinen Balken“ (7,0; besser bei vielen Fächern), `s3-v4.jpg` C „Wochenlinie“ (7,3; besser, um Fortschritt zu zeigen),
  `s3-v5.jpg` D „Kalender-Punkte“ (6,2), Marktführer `s3-v1.jpg`.
- **Vorbereitet:** Notenverlauf mit Bestehensgrenze ist zusätzlich unten im Lernstand eingebaut.

## Profil – `-7-profil.jpg`
- **Ziel:** Rolle, Schulstufe, Notensystem, Bestehensgrenze (40–60 %), Kinder (Tier-Symbole), Sprache, Abo verwalten/kündigen, Daten löschen.
- **Warum so:** Kern-Profil (`CoreSettingsView`) + app-eigene Zeilen; „Abo verwalten oder kündigen“ mit Erklärung (Klage beim Marktführer).
- **Alternativen:** Profil als Karte oben (`profile: .card`), als Band (`.banner`).
- **Vorbereitet:** Schalter im Kern.

## Bezahlseite – `-8-bezahlseite.jpg`, größte Schrift `-bezahlseite-groesste-schrift.jpg`
- **Ziel:** ehrlich zeigen, was gratis ist und was das Abo bringt.
- **Warum so:** Aufbau „Vergleich“ (Spalte gratis / Premium): 3 Korrekturen gratis, Kinderansicht, mehrere Seiten, Übungen und Lernstand **auch gratis** sichtbar; 7 Tage gratis nur
  beim Jahresabo, Abbuchungstag genannt, kein Wochenabo (Messlatte Nr. 23).
- **Alternativen:** „Zeitleiste“ (`.timeline`; besser, um die Probezeit zu erklären), „Ruhig“ (`.calm`; weniger Verkauf), „Spotlight“ (`.spotlight`).
- **Vorbereitet:** alle vier im Kern, Wechsel = ein Wort in `Recipe.swift`.

## Offen (in `UEBERGABE.md` und `koordination/FUER_NIELS_AM_ENDE.md` geführt)
- Rechtsprüfung (Jugendschutz, Kinderfotos an KI-Dienst, Schulrecht): Empfehlung gebaut (Erwachsene als Nutzer, Schwärzen auf dem Gerät, Zustimmung, nichts gespeichert).
- Markenprüfung „Margino“, App-Eintrag in App Store Connect, Abo-Preise, Muttersprachler-Prüfung der Store-Texte, Einreichen bei Apple.
- Denkfrage kommt vom KI-Dienst (neues Feld `think_question_child` in `proxy/src/recipes/correction.ts`); wirksam, sobald der Vermittler aus dem Sammelzweig neu veröffentlicht ist. Bis dahin erscheint die Erklärung direkt (Rückfall eingebaut).
