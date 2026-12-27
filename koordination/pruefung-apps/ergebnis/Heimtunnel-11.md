# Homevia (Heimtunnel): Lauf 11, L1–L4 und offene Design-Aufgaben (27.12.2026)
**Stand:** `claude/vpn-leitbild` = `c1f6b0986` (Programm `a8d21b790` und `0b173fc32`, danach nur ein Test geändert). Ausgang `7399e911a`. Kern, Proxy, Skripte unverändert. Pfade ab `Apps/Heimtunnel/`.

**Nicht abgeschlossen:** Beide Prüfläufe sind rot, jeweils mit 223 von 224 Tests ohne Fehler. Rot ist der neue Test zu L1. Es gibt **keine neuen Fotos**: Alles, was man nur sieht, ist gebaut, aber von niemandem angesehen. Der Endstand `c1f6b0986` selbst lief noch auf keinem Mac.

| Punkt | Stand | Beleg |
|---|---|---|
| L1 Titel bei offener Tastatur abgeschnitten | gebaut, **nicht belegt** | `RollWaechter` in `Grundformen.swift`: misst an der rollenden Ansicht, ob alles passt, und hält sie dann oben. `testSeiteDiePasstBleibtOben` rot, siehe „Läufe“. Bei 320 Breite dazu kleinere Punkte im verdeckten Feld und kein Zweitname, solange die Tastatur offen ist |
| L2 Pause geht verloren | umgesetzt | Ob eine Pause gilt, entscheidet sich erst, wenn der Schreibvorgang an der Reihe ist (`TunnelController.uebernehmenPauseBleibt`). `testSchalterGleichNachTrennenBeendetDiePauseNicht` |
| L3 Rat nennt falschen Knopf | umgesetzt | `WLANAnsicht.rat`: setzt das Wort des Knopfs ein, während des Aufbaus „Der Tunnel wird gerade aufgebaut.“ Auch Schritt 3 der Anmeldeseite. `testRatNenntNurDenKnopfDerDaIst`: alle Lagen in 8 Sprachen |
| L4 Sichtbares Kennwort verändert Zeichen | umgesetzt, am Gerät ungeprüft | `OhneErsetzung` schaltet die Ersetzungen am Feld ab. `testSichtbaresKennwortOhneErsetzung`: `a"b'c--d` kommt gleich an, die Schalter bleiben beim Schreiben aus. Echte Tasten tippt der Test nicht |
| L4, App verlassen und weiterschreiben | umgesetzt, Ablauf ungeprüft | Das Feld verdeckt sich und geht beim Weiterschreiben wieder auf. Nur die Regel dahinter ist getestet (`testKlartextNachDemZurueckkommen`), nicht der Ablauf auf dem Bildschirm |
| 1-D5 Tür offen und rot | gebaut, nicht angesehen | Kante, Knauf und Punkt im Spalt rot, nur wenn die Lage belegt ungeschützt ist (`schutz.istRot`), sonst bleibt die Tür zu. `testTuerOffenNurOhneSchutz` (Regel und Maße) |
| 1-D6 Tunnel unter „Zuhause“ | gebaut, nicht angesehen | `TunnelBlick`: vier Ovale, 160 pt hoch, klein und größte Schrift 112, bei 320 Breite 88. `testBlickDurchDenTunnel` (Maße, Reihenfolge) |
| 2-D2 / 3-D6 „Licht an“ | gebaut, nicht angesehen | `FertigSeite.swift`. `testErstesLichtNurWennEsStimmt`: „verbunden“ nur, wenn der Tunnel steht |
| 3-D1 „Zu Hause daran erinnern“ | gebaut, am Gerät ungeprüft | `Logik/HeimErinnerung.swift`: heute 19 Uhr, sonst morgen; zeigt danach den Termin und lässt sich löschen. Bei Verbot steht das da. `testErinnerungAmAbend` (nur die Uhrzeit) |
| 2-D3 Pause unter „Ich“ | gebaut, nicht angesehen | Kurzer Satz mit Punkt, „Pause beenden“ als Textknopf, Schalter grau und bedienbar, „Wann greift er nicht?“ entfällt solange |

Texte in 8 Sprachen, `check_strings.py` ohne Fehler.

## Entscheidungen
- **„Licht an“:** 2-D2 und 3-D6 widersprechen sich. Gewählt: „Dein Zuhause ist verbunden.“ statt „Bei dir brennt Licht.“, weil es ohne Kenntnis des Bilds verständlich ist. Scheitert die erste Verbindung, steht dort „Dein Zuhause ist eingerichtet.“ mit Verweis auf „Unterwegs“ statt des Fehlerbilds 1d.
- **Neues Verhalten:** Nach dem Einrichten verbindet Homevia einmal von selbst, sonst gäbe es kein echtes erstes Licht. Der Tunnel bleibt danach an. Zu Hause kann dieser Versuch je nach Router scheitern. Lief schon ein Tunnel, bleibt er unberührt.
- **Punkt bei der Pause gelb statt rot:** Die Pause ist selbst gewählt, Rot nur bei belegtem Problem.
- **Licht unter „Zuhause“** geht nach dem letzten Oval an (0,8 s), insgesamt 1,1 s.
- Röhre im Abschluss höchstens 180 pt, auf kleinen Geräten und bei größter Schrift niedriger.

## Läufe (Zweig `claude/pruef-heimtunnel12`)
1. `ad153ad4d`, CI 52115639805: rot, 224 Tests, ein Test mit 3 Fehlern (`testSeiteDiePasstBleibtOben`). Meine Vermutung war ein veralteter Zwischenstand; der Wächter misst seither selbst.
2. `7d2a4f2c1`, CI 52119392786: rot, derselbe Test. Die erweiterte Meldung zeigt: Der leere Fuß im Testaufbau nahm die ganze Höhe ein (unterer Rand 358 von 420 pt), für die Seite blieb kein Platz. Die Ursache lag damit im Testaufbau, nicht nachweislich in der App.
3. Danach Aufbau mit echtem Knopf, Erwartung unverändert, zusätzlich geprüft, dass Platz da ist (`c1f6b0986`). **Kein dritter Lauf**, zwei Runden waren die Grenze.

Fotoläufe 52115848501 und 52119603719 habe ich beendet (Regel: erst bei grünem Bau). Der CI-Ablauf stößt sie schon vor dem Bau an. Der erste lief bereits etwa 45 Minuten und ließ sich nur erzwungen beenden, seine Bilder sind weg.

Geänderte Erwartungen: keine. Kein Test entfernt.

## Für die nächste Runde
- `c1f6b0986` in `claude/pruef-heimtunnel12` übernehmen und mit `[fotos]` anstoßen. Der Zweig macht auf einem Mac erst 103 Bilder normal, dann 116 auf dem kleinen iPhone (`screenshots-klein.txt`, 13 davon 320 breit); dieser Ablauf ist noch nie durchgelaufen.
- Zuerst ansehen: 4d3, k4d3, x4d3 (L1), 1h, 1k, 8r, 3, 3b, 8n, 8o, 4a, 4i, 4i2, 4i3, 8p, 6d, 8q.
- Die 157 Bilder auf dem App-Zweig stammen aus Runde 9 und zeigen diesen Stand nicht. Nicht zur Benotung nehmen.

## Nicht geprüft
- Kein echtes iPhone: erste Verbindung, Mitteilung um 19 Uhr, Tastimpuls, Bewegungen, VoiceOver, Notbremse.
- L1 mit wirklich offener Tastatur: Auch der neue Test rollt nur von Hand weg und öffnet keine Tastatur. Das zeigen erst die Fotos.
