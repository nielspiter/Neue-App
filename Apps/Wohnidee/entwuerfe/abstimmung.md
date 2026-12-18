# Wohnidee · Design-Abstimmung (SOLL.md 17:45)

| Runde | Wer | Ergebnis |
|---|---|---|
| 0 | Claude (App-Chat, Konto 2) | Platz 1 je Bildschirm = P1, Grundstil Grundriss (`bewertung.md`) |
| 0b | Claude-Unter-Agent, blind | gleiche beste Variante auf 7/7 Bildschirmen; Kopie-Probe 7× „klar andere App“; „eher Agentur“; Stil-Rangfolge Delfter Fliese > Grundriss > Pinnwand > Terrazzo > Nachtsamt |
| 1 | Astra (blind) | eingereiht 14.12. (`frage-design-wohnidee-1`, cznay1); Ergebnis folgt in `docs/qualitaet/gegenlesen/frage-design-wohnidee-1.md` |
| 1 | Astra (blind, 0,32 $) | Grundstil Grundriss Platz 1 (wie wir). Einig: Stil und Budget, Ergebnis, Menüleiste, Meine Räume, Profil. Abweichend: Start (Astra V3 Verzeichnis 4,15 vs. P1 3,90), Fahrplan (Astra V2 Abhakliste 4,15 vs. P1 3,60). Kopie-Probe 7× „klar andere App“; KI-Look „Agentur, noch nicht produktionsreif“ (zu kleine technische Beschriftungen) |
| 2 | Claude | Zusammenführungen M: Start = Verzeichnis + aktiver Raum oben; Fahrplan = Als Nächstes + Abhakliste. Astra-Punkte „hoch“ übernommen (Fahrplan-Knopf im Ergebnis, Nummern korrigiert, „Foto“ mit Kamerasymbol, „Was wird übertragen?“, „x / y erledigt“, „über Budget“). Eingereicht als `frage-design-wohnidee-2` |

## Gemeinsame Blindbewertung aller Entwürfe inkl. Astra-Entwürfe (SOLL.md 18:35 Nr. 2), Konto 1, 14.12.2026 ca. 20:00 UTC

42 Kandidaten (je Bildschirm 4 eigene aus Fassung 4 + 2 von Astra, alle im Grundstil „Grundriss“, Herkunft verdeckt; Schlüssel `astra/blind_schluessel.json`).
Claude-Unter-Agent ohne Vorwissen (`astra/blind_claude.md`), Platz 1 je Bildschirm:

| Bildschirm | Platz 1 (Claude blind) | Summe | Herkunft |
|---|---|---|---|
| Startseite | A | 4,15 | Astra A1 „Das offene Musterbuch“ |
| Stil und Budget | E | 4,60 | Astra A1 „Das Stoffregister“ |
| Ergebnis | F | 4,25 | Astra A1 „Der Einrichtungszettel“ |
| Menüleiste | E | 4,15 | eigene P1 |
| Meine Räume | F | 3,95 | eigene P1 |
| Fahrplan | E | 4,50 | Astra A2 „Ein Handgriff nach dem anderen“ |
| Profil | D | 4,25 | eigene V2 |

Astras Bewertung derselben Kandidaten: eingereiht als `frage-design-wohnidee-alle-1…4`. Gebaut wird erst nach beiden Urteilen (Mittelwert, SOLL.md 18:35 Nr. 3); bis dahin gilt der Stand von Runde 1/2.

## Nachprüfung mit 15 Videos (SOLL.md 23:40 Nr. 2, 14.12. abends, Quelle `docs/leitbild/videos/Wohnidee/ZUSAMMENFASSUNG.md` auf cznay1)
| Punkt aus den Videos | Urteil für Wohnidee |
|---|---|
| Geführter 4-Schritte-Assistent (Empfehlung 1) | **bestätigt anders mit 15 Videos**: wir bleiben bei einem Bildschirm für Stil + Budget (Kriterium A, von Claude, Zweitbewerter und Astra auf Platz 1) |
| Architektur verzerrt, Möbel nicht kaufbar (Beschwerden) | **bestätigt** unseren Kern: kein Fantasiebild, sondern Plan am echten Raum („was bleibt“) mit Preisspannen |
| Stilkopie aus Inspirationsfoto (Empfehlung 3) | **neu aufnehmen**: zweites Foto als Stil-Vorlage (Kern erlaubt bis 4 Fotos); Proxy-Rezept `interior` erweitern; Aufgabe angelegt |
| Farbpalette mit Farbcodes exportieren (Empfehlung 8) | **neu aufnehmen**: Farbkarte im Ergebnis teilen/kopieren mit Farbcodes |
| Bewertungs-Abfrage direkt beim ersten Ergebnis stört (Video 8) | **prüfen**: Zeitpunkt der Bewertungsbitte (Kern `reviewPrompt`) erst nach erledigtem Schritt, nicht beim ersten Vorschlag |
| 24-Stunden-Pass (Empfehlung 9) | nur Vorschlag (Geld → Inhaber); Preise bleiben wie APP.md |
| Datenschutz zeigt kein Video (Lücke) | **bestätigt** Datenblatt „Was wird übertragen?“ als Unterschied |
| Pinsel-Korrektur, Tag/Nacht-Licht, Warte-Spiel | entfällt in Fassung 1 (kein Bild-Ausgang); für Fassung 2 vormerken |
Menüleiste, Start und Fahrplan: Ergebnis der gemeinsamen Astra-Wahl abwarten (frage-design-wohnidee-alle-1…4).

## Runde 2 Astra (frage-design-wohnidee-2, 14.12.)
EINIG: Startseite (M, 4,35 > beide Ausgangsentwürfe), Fahrplan (M, 4,45), Menüleiste, Meine Räume. Bei Stil und Budget, Ergebnis und Profil hat Astra nicht wegen der Variante „nein“ gesagt, sondern wegen offener Einzelheiten. Diese sind jetzt umgesetzt: Nummer 5 und 3 im Bild sichtbar, „über 2.000 €“, Start-Überschrift „Weiterarbeiten“, „Als Nächstes“, Fahrplan „geschätzt für Erledigtes“ statt „ausgegeben“, Erststart mit Beispielplan (Bau).
Ergebnis nach höchstens 3 Runden (SOLL.md 18:35 Nr. 3): Platz 1 = P1 (Stil und Budget, Ergebnis, Menüleiste, Meine Räume, Profil) und M (Startseite, Fahrplan), Grundstil Grundriss; vorab freigegeben, wird gebaut. Offener Hinweis für den Bau: Ergebnis zeigt 5, Fahrplan 7 Schritte – im Bau zeigt beides dieselbe Liste.

## Gemeinsame Wahl aller Entwürfe – Astra (frage-design-wohnidee-alle-2/-3) + Claude blind, Mittelwert (15.12.2026, Konto 2 Teil 2)
| Bildschirm | Claude blind | Astra | Mittelwert Platz 1 | gebaut |
|---|---|---|---|---|
| Ergebnis | F (Astra A1) 4,25 / D (P1) 4,20 | D (P1) 4,60 / F 4,55 | Gleichstand 4,40 | **P1 bleibt**; Astra-Verbesserung eingebaut: Budget-Vergleich unter der Summe („Ihr Budget 500 € · bis zu 80 € darüber“) |
| Menüleiste | E (P1) 4,15 | E (P1) 4,30 | P1 einig | P1 bleibt (Vorschlag „Start + Räume zusammenlegen“ nicht übernommen: Startseite M ist eigene Abstimmung) |
| Meine Räume | F (P1) 3,95 / E (Astra A1) 3,85 | E (Astra A1) 4,35 / F 3,75 | **E 4,10** > P1 3,85 | **umgebaut auf E**, ohne dunkle Hauptkarte (Astra-Verbesserung + DESIGN_STANDARD hell): helle Hauptkarte mit Foto, Etappen-Segmente, „x von y“, Budget, geschätzte Spanne, „+ Neuen Raum aufnehmen“ |
| Fahrplan | E (Astra A2) 4,50 | F (Astra A1) 4,80 | – | **M bleibt** (Runde 2 hat M über beide gestellt, 4,45, EINIG); Astra-Verbesserung übernommen: Knopf „Als erledigt abhaken“ |
frage-design-wohnidee-alle-1 (Start, Stil und Budget) und -4 (Profil) liegen noch nicht vor.

## Gemeinsame Wahl – Astra alle-1/-4 + Claude blind (15.12.2026, Teil 2)
| Bildschirm | Claude blind | Astra | Ergebnis |
|---|---|---|---|
| Startseite | A (Astra A1) 4,15 | C (Astra A2) 4,60 / A 4,50 | **M bleibt** (Zusammenführung, in Runde 2 von Astra mit 4,35 über beide gestellt, EINIG); Hinweis „Nächster Schritt: …“ ist in M schon umgesetzt („Als Nächstes“) |
| Stil und Budget | E (Astra A1) 4,60 | E (Astra A1) 4,70 | **einig E „Stoffregister“ → umgebaut**: Titel „Stil & Budget“, 3 Stile + „Alle 16 Stile ansehen →“, Budget als große Zahl mit −/+ (9 Stufen 100 € … 2.000 €, frei), Hinweis „Für alle neuen Teile zusammen“, „Dafür nutzen Sie 1 von 3 Gratisvorschlägen“ über dem Knopf. Astra-Verbesserung übernommen: Material- und Farbzeilen statt abstrakter Stilgrafiken (aus P1). Inspirationsfoto-Zeile bleibt. |
| Profil | D (V2) 4,25 | D (V2) | **einig D → Umbau offen** (nächster Schritt; Astra-Verbesserung: Kontingent-Block als klar bedienbarer Tarifzugang mit ehrlicher Folge) |
Profil umgebaut auf D (V2) am 15.12.: Gratis-Block oben als bedienbarer Abo-Zugang (Akzentrahmen, „2 von 3 Gratis-Vorschlägen übrig“, Kästchen, ehrliche Folge „danach Abo, Jahr oder Monat, kein Wochenabo, jederzeit kündbar; Räume bleiben“, „Abos und Preise ansehen →“), dann Sprache, Datenblatt, Wohnsituation, Daten, Abzeichen. Keine Euro-Preise im Text (erst nach Bestätigung in App Store Connect).

## Design-Standard (DESIGN_STANDARD.md, 16./17.12.2026, Konto 1)

Grundstil „Etapio leicht“ (Weiß, Systemschrift, Radius 20, feine Linien, Ultramarin #2B3BE8, Pillen-Knöpfe) zentral in `Sources/Views/Grundriss.swift`; Aufbau der Bildschirme unverändert (Platz 1 aus der Abstimmung Claude + Astra).

| Blindtest (Claude-Unter-Agent) | Grundlage | (a) leicht/modern | (b) menschlich | (c) eigenständig | Datei |
|---|---|---|---|---|---|
| 1 | HTML-Vorschau v5 | nein | KI | ja (nicht ähnlich) | v5/blindtest_claude.md |
| 2 | echte Fotos (5) | nein | KI | ähnlich | v5/blindtest_claude_app.md |
| 3 | echte Fotos (6) | ja (knapp) | KI | ähnlich | v5/blindtest_claude_app2.md |
| 4 | echte Fotos (6) | nein | KI | ähnlich | v5/blindtest_claude_app3.md |

Umgesetzt nach jeder Runde: weißer Grund, keine Versalien/Schreibmaschine, runde Haken, Fortschritt mit Prozent, großes Raumbild (Start, Räume, Ergebnis 260 pt), Stil-Auswahl als randlose Bildkacheln, Farbpalette als Kreise, feine Hauptkarte statt Lavendel, ein Kamera-Weg statt zwei Knöpfen.
Bleibender Haupteinwand (c): gleiches Grundgerüst wie andere Apps der Familie (schwebende Leiste mit rundem Kamera-Knopf aus dem Kern, `TabShell`). Liegt außerhalb der App (Kern-Regel), an die Steuerung gemeldet 16.12. 17:05 UTC. Astra-Prüfung `frage-design-wohnidee-leicht-1` steht aus.
| 5 | 18.12. | Claude, echte Fotos | nein | KI | ja (Start ~ Briefklar) | v5/blindtest_claude_app4.md |
| 6 | 19.12. | Claude, echte Fotos | nein | KI | ja (Briefklar) | v5/blindtest_claude_app5.md |
