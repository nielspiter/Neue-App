# Heimtunnel (Homevia) – Nachprüfung
Lauf 2, 23.12.

**Stand:** `claude/vpn-leitbild` cc4de90fa. Mac-Lauf 51191783500 grün (82 Tests, 0 Fehler), Prüf-Commit cf9c47d21; App-Quelltext gleich dem Zweig. Texte in allen 8 Sprachen gleich vollständig. Pfade ab `Apps/Heimtunnel/`. Kein Router, kein Gerät.

| ID | Ergebnis | Beleg |
|---|---|---|
| P2 / N3 Tagebuch-Zeiten | bestanden | `Tagebuch.istDieselbe`; Test: 20 s + 1 Std. → zwei Einträge, 3620 s; echte Doppelmeldung wird weiter ergänzt |
| P3 / N4 WLAN-Wechsel während der Prüfung | bestanden | `nochEinmal` in `wlanPruefen`; Test: zweites Netz gewinnt, das erste erscheint nie. Doppelmeldung am Gerät offen |
| P4 / N1 Ziel des Verkehrs | bestanden | `laufendesZiel` in Titel, Satz, Röhre; Test A (nur Heimnetz)/B |
| N2 „Auto-Schutz an“ | bestanden (Gerät offen) | „an“ nur mit `regelnAktiv` aus den iOS-Einstellungen, nach jedem Laden und Speichern neu gelesen; Löschen richtet das nächste Zuhause ein. Umgekehrter Fall „aus“ stimmt nicht immer: M1 |
| N5 Notbremse bei „nur Heimnetz“ | bestanden (Gerät offen) | `TunnelVerkehr.aus(_, nurHeimnetz:)` an beiden Schreibstellen; Test. Eine schon früher so gespeicherte iOS-Einstellung wird erst beim nächsten Einrichten oder Ändern ersetzt |
| P1 echter Router, P6 andere VPN-App | offen (Inhaber, Gerät) | – |

**Zählung:** durchgefallene IDs P2, P3, P4: 3 bestanden · N1–N5: 5 bestanden · durchgefallen 0 · offen 2

## Neue Aufgaben
**Heimtunnel-M1 Auto-Schutz lässt sich nicht ausschalten, App sagt „aus“ (schwerster Befund, stand schon vor Lauf 2 so)** · Weg: verbunden mit A (Auto-Schutz läuft), unter „Zuhause“ B wählen (`zielWaehlen` stellt bei stehendem Tunnel absichtlich nicht um), unter „Ich“ Auto-Schutz ausschalten. `autoSchutzUebernehmen` (RootView.swift:131-135) bricht ab, weil B gewählt, aber A eingerichtet ist. iOS behält die Regeln und verbindet weiter in jedem fremden WLAN zu A; Start und Profil zeigen „aus“. Ebenso wirkungslos: neue vertraute WLANs, Mobilfunk, Notbremse. Es hilft nur „Trennen“ oder ein neues Verbinden. · Änderung: immer das eingerichtete Zuhause (`eingerichteteID`) neu schreiben; „aus“ nur zeigen, wenn `regelnAktiv` falsch ist. · Abnahme: Test der Zielwahl (eingerichtet A, gewählt B, Schalter aus → A ohne Regeln geschrieben); Gerät: iOS-Schalter „Bei Bedarf verbinden“ geht aus.

**Urteil:** Alle Aufgaben aus Lauf 1 erledigt. Funktion wegen M1 noch **nicht bestanden** (bezahlte Funktion, falsche Aussage).


---
# Design neu benotet (blind), Lauf 2

# Heimtunnel (Homevia) – Design-Blindprüfung
| Kriterium | Note | Beleg im Bild |
|---|---|---|
| leicht/modern | 8 | 1-start: viel Weiß, dünner Titel; der vollgrüne Block (1b-verbunden, ca. 256 × 72 pt) ist dagegen schwer |
| menschlich statt KI | 8 | Undichte gestrichelte Röhre, aus der rote Punkte entweichen – erklärt den Nutzen; Text- und Formularseiten sind üblich |
| eigenständig | 9 | Handy – Röhre – Haus hat keine andere App des Hauses |
| Klarheit | 7 | „Café Hawelka ist offen“ liest sich wie eine Öffnungszeit; oben steht zugleich „Auto-Schutz an“ |
| Handwerk | 7 | 1b-verbunden: grüne Linien stehen an allen vier Ecken der Röhre über; Beschriftung ca. 80 pt unter dem Bild |

Dunkel gut. Polnisch: „FRITZ!Box Wiedeń“ (11-pl-start) ist kleiner gesetzt als die Nachbarwörter.

## Aufgaben nach Wirkung
**Heimtunnel-D1 – 1-start, 1d, 8, 9-en, 11-pl.** Missverständlicher Titel und Widerspruch zum Auto-Schutz.
Lösung: Titel „Ungeschütztes WLAN“ 34 pt, darunter „Café Hawelka · kein Kennwort“ 17 pt #5B6470. Oben rechts den Grund nennen: „Auto-Schutz pausiert ›“ oder „startet gleich ›“, nie „an“, solange kein Tunnel steht.
Abnahme: das Wort „offen“ steht nicht mehr im Titel; Status oben widerspricht dem Bild nicht.

**Heimtunnel-D2 (Markenzeichen) – 1b-verbunden, 1c, 8b, 7-bezahlseite.** Die gefüllte Röhre ist ein Farbklotz mit einem Punkt; der stärkste Moment der App ist der gröbste.
Lösung: Röhre als Raum: zwei durchgehende Wände 3 pt #58A513, Innenfläche #EEF7E4 (dunkel #1D2A10), Enden als schmale Ellipsen 14 × 72 pt. Vier grüne Punkte (8 pt) wandern hindurch, beim Verbinden schließt sich Strich für Strich die rote Lücke. Die Röhre setzt direkt an Handy und Haus an.
Abnahme: keine Vollfläche mehr, keine überstehenden Linien, sichtbare runde Öffnungen.

**Heimtunnel-D3 – 1-start bis 1e, 10-start-groesste-schrift.** Beschriftung hängt weit unter dem Bild; bei größter Schrift ist das Bild gar nicht zu sehen.
Lösung: Wörter 12 pt unter ihr Symbol, 13 pt; frei gewordener Raum unter die Trennlinie. Bei größter Schrift: Titel, Röhre (72 pt hoch, ohne Wörter), dann höchstens zwei Zeilen Erklärung.
Abnahme: Abstand Bild–Wort höchstens 12 pt; Röhre auch auf Bild 10 sichtbar.

**Heimtunnel-D4 – 1b-verbunden, 8b.** Roter Punkt bei „Prüfung ansehen“ trotz geschützter Verbindung.
Lösung: verbunden: grüner Punkt #58A513 und Text „WLAN offen, du bist geschützt“; rot nur ohne Tunnel.
Abnahme: auf 1b ist nichts mehr rot.

**Heimtunnel-D5 – 4c-adresse, 4d, 4e.** Zwei Zählungen: oben „Schritt 3 von 4“, links Kreis „2“; der Text oben sitzt fast randlos in seiner Kapsel; 4d zeigt vier Felder samt Erklärtexten.
Lösung: Kapsel oben streichen, Kreise 1–4 (Vorbereiten, Adresse, Zugang, Name). „Gruppenname“ hinter „Mehr“, weil er leer bleiben darf.
Abnahme: eine Zählung, drei Felder, „Weiter“ verdeckt keine Zeile.

**Heimtunnel-D6 – 5-tagebuch.** 1 Std. 30 und 2 Std. 30 haben beide einen vollen Balken; das Bild lügt.
Lösung: ein gemeinsamer Tagesstrahl 0–24 Uhr je Tag, Balken 6 pt an der echten Uhrzeit, ohne Tunnel rot gestrichelt.
Abnahme: gleiche Dauer = gleiche Länge über alle Tage.


---

# Lauf 3, nachgeprüft 23.12.2026: Funktion BESTANDEN (am iPhone offen), Noten 8/8/8/8/6, noch nicht fertig

## Funktion
# Heimtunnel (Homevia) – Funktionsprüfung Runde 3, 23.12.
**Urteil: bestanden** (Quelltext, Tests, Fotos). Der schwere Fehler M1 ist im Quelltext behoben; der Beweis am iPhone steht aus. Vor dem Hochladen einmal bauen.

**Stand:** 0c4f4fe79. Mac-Lauf 51236233119 selbst nachgesehen: grün, 88 Tests, 0 Fehler, App-Quelltext wie f40c784c0. Die zwei Commits danach sind nicht gebaut. Pfade ab `Apps/Heimtunnel/Sources/`. Kein Router, kein Gerät.

| Punkt aus Runde 2 | Ergebnis | Beleg |
|---|---|---|
| M1 Auto-Schutz lässt sich nicht ausschalten | behoben (Gerät offen) | Unten |
| P1 echter Router, P6 andere VPN-App | offen | Inhaber |

**M1, versucht zu widerlegen**
- Eingerichtet A, gewählt B, Schalter aus: `RootView.swift:131-135` ruft `regelnSchreiben` (`Bedienung.swift:51`), das nimmt immer das eingerichtete A und schreibt leere Regeln. Gilt genauso für vertraute WLANs, Mobilfunk und Notbremse.
- „Aus“ erscheint nur, wenn iOS keine aktiven Regeln mehr hat (`Bedienung.swift:91`), sonst „in iOS noch an – tippen“. Der Tipp löscht noch einmal; auch ohne Plus.
- Pause: Eine Änderung schaltet den Auto-Schutz nicht mehr ein (`TunnelController.swift`, `uebernehmen(… pausiert:)`, auch bei WireGuard).
- Plus ist beim Start gemerkt (`PlusStore`), zahlende Nutzer sehen also keinen falschen Alarm.

## Geänderter Test `testAutoSchutzSagtNurAnWennIOSIhnHat`
**Berechtigt.** Der alte Test verlangte „aus“, obwohl iOS die Regeln noch hatte (`regelnAktiv: true`): genau die falsche Aussage aus M1. Jetzt: „aus“ nur bei `regelnAktiv: false`, für den alten Fall wird „noch an“ geprüft. Nichts wurde abgeschwächt. Kleine Lücke: der Fall ohne Plus mit noch aktiven Regeln fehlt.

## Offene Punkte
**T1 Niedrig: Mitteilung trotz ausgeschaltetem Auto-Schutz (nicht neu)** · „Trennen“, „1 Std.“ wählen, dann Auto-Schutz ausschalten und die App verlassen: Nach einer Stunde kommt „Tippe hier, damit der Auto-Schutz … wieder greift“. `uebernehmen` beendet die Pause, löscht Ende und Mitteilung aber nicht. · Lösung: nach dem Setzen von `autoPausiert` in `uebernehmen`: `if !autoPausiert { pauseSetzen(nil) }` (wie in `laden`). · Abnahme: Ausschalten in der Pause → keine geplante Mitteilung.

**T2 Niedrig: VoiceOver widerspricht dem grünen Punkt** · `StartAnsicht.swift`, `pruefZeile`: Verbunden in einem WLAN mit Kennwort ist der Punkt immer grün, vorgelesen wird aber die Ampel des WLANs selbst, etwa gelb. · Lösung: Vorlesewert aus `stand.farbe` ableiten.

**T3 Niedrig: Test zu M1 prüft nur Teile** · `testAusschaltenTrifftDasEingerichteteZuhause` prüft die Zielwahl und die leeren Regeln, nicht das Schreiben selbst. · Lösung: Schreibstelle austauschbar machen und prüfen, dass A mit 0 Regeln geschrieben wird. Bis dahin zählt der Gerätetest.

## Tests
Die übrigen neuen Tests rufen echte App-Regeln auf (Auto-Stand, Ortszeile, Prüfzeile, Tagesstrahl, Gruppenname), keine Nachbauten.

## Nie übersetzte Commits 5416bf102 und 0c4f4fe79 (5 Dateien und Texte)
Kein Fehler gefunden: Zeichnung der Uhrzeiten (`Text`, `UnitPoint`, `anchor`), `AnyLayout`, `lineLimit(gross ? nil : 2)` und der Beispielzustand in `init` passen in Typ und Klammern. `setup.name.ios` wird vom WireGuard-Import gebraucht (`WireGuardImport.swift:42`) und ist wieder in allen 8 Sprachen da. Neue Lage der Uhrzeiten und Zielzeile bei größter Schrift sind nicht fotografiert; Foto 10 zeigt noch „FRITZ! Box…“.

**Texte:** 395 Schlüssel, in 8 Sprachen gleich vollständig, Platzhalter gleich, keiner fehlt.
**Nur am Gerät:** iOS-Schalter „Bei Bedarf verbinden“ geht bei M1 aus und bleibt aus; Pause bleibt nach Regeländerung; ob eine Änderung einen stehenden Tunnel kurz unterbricht; Bewegung der Röhre.
**Inhaber:** P1 echter Router (FRITZ!Box), P6 andere VPN-App, M1 am iPhone; Ja zum Einreichen.

## Design (blind)
# Heimtunnel (Homevia): Design-Blindprüfung
Maße in pt bei 402 pt Bildschirmbreite, aus den Bildern abgelesen; Farben „ist“ sind geschätzt.

| leicht/modern | menschlich statt KI | eigenständig | Klarheit | Handwerk |
|---|---|---|---|---|
| 8 | 8 | 8 | 8 | 6 |

**Eindruck:** Der löchrige und der geschlossene Tunnel erklären ein schwieriges Thema ohne Worte. Aber das Bild ist zu klein, wandert von Zustand zu Zustand, und der Fehlerfall sieht aus wie der Start.
**Muss bleiben:** rot gestrichelter Tunnel mit Loch und entweichendem Punkt, grün geschlossen (1, 1b, 1c) · ein einziger Knopf mit klarem Wort · dünne Überschrift und große Zeit „42 Min.“ (1b) · Linien statt Karten · ehrliche Zeile „Ob jemand mitliest: nicht prüfbar“ (2) · nachgebauter FRITZ!Box-Menüpfad (4b) · Tagesleiste im Tagebuch (5) · Einmalkauf mit „Bleibt gratis“ (7).
## Aufgaben nach Wirkung
**Heimtunnel-D1: Markenzeichen „Der Tunnel schließt sich“** (Heimtunnel-1, 1b, 1c, 1e, 8, 8b) Stört: Die Röhre ist nur rund 75 pt hoch und steht je Zustand woanders (Mitte etwa bei 330, 435, 350, 375 pt). Darunter liegen rund 170 pt leere Fläche. Handy (grau gefüllt) und Haus (schwarz) stammen aus zwei Zeichenstilen.
- Lösung: Tunnel fest mit Mitte bei 400 pt in allen Zuständen, 150 pt hoch, von Rand zu Rand (0 bis 402 pt). Handy steht links in der Öffnung, Haus rechts, beide 44 pt, gleiche 2-pt-Linie #14171A, ohne Füllung. Loch 48 pt breit. Beim Tippen wächst das Grün #57A215 (Füllung #EEF6E4) vom Handy zum Haus, zuletzt klappen die zwei Lochkanten zu, mit kurzem Vibrieren. Bei „Bewegung reduzieren“ nur Farbwechsel. Text darüber höchstens drei Zeilen, bei 1b: „Verbunden“, „42 Min.“, eine Zeile.
- Abnahme: 1, 1b, 1c übereinandergelegt: Röhre deckungsgleich; Leere unter der letzten Zeile höchstens 80 pt.
**Heimtunnel-D2: Fehlerfall ist kein Start** (Heimtunnel-1d-gescheitert) Stört: Überschrift, Tunnel und Knopf sind gleich wie auf 1. Die einzige Nachricht steht rot in etwa 12 pt ganz unten.
- Lösung: Überschrift „Zuhause antwortet nicht“, darunter 16 pt #14171A: „Ist dein Router an und VPN für deinen Benutzer erlaubt?“ Tunnel grün bis kurz vor dem Haus, dort Lücke, Haus gestrichelt. Knopf „Nochmal versuchen“, darunter Textknopf „Zugang prüfen“. Rote Fußzeile entfällt.
- Abnahme: 1 und 1d sind in Daumennagelgröße unterscheidbar; Ursache steht im oberen Drittel.
**Heimtunnel-D3: Größte Schrift** (Heimtunnel-10, 10e, 10c, 10b) Stört: Ziel endet als „FRITZ! Box…“, der Pfeil bricht allein in die nächste Zeile (10); „geschützt“ ist hinter dem Knopf angeschnitten (10e); Preisbereich und Gratisumfang fehlen im ersten Blick (10c).
- Lösung: Ab Bedienungshilfe-Größe „Dein Ziel“, voller Name und „Ändern“ untereinander, ohne Pfeilzeichen. Inhalt bekommt unten Abstand = Knopfhöhe + 24 pt. Zeile 10e kürzen: „Du bist geschützt“. 10c: „9,99 € einmalig, kein Abo“ direkt unter die Überschrift, Erklärtext danach.
- Abnahme: Keine drei Punkte, kein einzelnes „›“, keine halbe Zeile am Knopf nach dem Rollen.
**Heimtunnel-D4: Angeschnittenes in Einrichten und Kauf** (Heimtunnel-4b, 9b, 4e, 11c) Stört: „3 Daten bereitlegen“ halb durchgeschnitten (4b, 9b); nachgebauter iOS-Dialog läuft in den Knopf (4e); vierte Plus-Zeile halb verdeckt (11c).
- Lösung: 4b: Fußtext „Danach fragt iOS …“ entfällt (steht auf 4e), Schritte enger, Menükasten 8 pt Innenabstand, damit drei Schritte ganz passen. 4e: erledigte Schritte zu einer Zeile „3 von 4 erledigt“, Dialog auf 85 % und vollständig. 11c und 7: Beispielzeile und ein Kleintext entfallen, Vergleich vollständig über dem Preis.
- Abnahme: Auf 4b, 4e, 9b, 11c ist beim Öffnen jede Zeile vollständig.
**Heimtunnel-D5: Farbe sagt immer dasselbe** (Heimtunnel-1, 1d, 1e, 2) Stört: Über „Unterwegs“ leuchtet ein grüner Punkt, während der Bildschirm „Ungeschützt“ meldet. „Prüfung ansehen“ hat nur einen roten Punkt ohne Aussage.
- Lösung: Menüpunkt-Marke wird 16 × 2 pt Strich #14171A; Grün nur für „geschützt“. Zeile heißt „1 Problem in diesem WLAN“. Auf 2 rückt „Nur mit Tunnel“ als Überschrift (30 pt) über den WLAN-Namen (16 pt).
- Abnahme: Auf 1, 1d, 1e und 2 ist Grün nur an echten Haken zu sehen.
**Heimtunnel-D6: Zuhause und Tagebuch angleichen** (Heimtunnel-3, 5, 8c) Stört: 3 hat statt Titel ein graues „Meine Zuhause · 2“ und zweimal Verbinden; Uhrzeiten in Schreibmaschinenschrift mit Lücken (5) wirken fremd; Kleintext um 11–13 pt.
- Lösung: 3: Titel „Zuhause“ 34 pt wie Tagebuch, Plus-Symbol 44 pt rechts; Zeilen mit Haus-Symbol, Knopf nur beim gewählten Ziel. 5: normale Schrift mit gleich breiten Ziffern, 15 pt; Tagesleiste 6 auf 12 pt als kleine Röhre mit runden Enden. Kleintext mindestens 13 pt.
- Abnahme: Titel auf 3, 5 und 6 gleich groß an gleicher Stelle; keine Schreibmaschinenschrift.
