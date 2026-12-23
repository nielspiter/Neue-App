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


---
# Runde 4 (23.12.)

# Heimtunnel (Homevia) – Funktionsprüfung Runde 4, 23.12.
**Urteil: nicht bestanden.** T1 bis T3 sind behoben. Aber bei WireGuard zeigt die App „Verbunden“ und Grün, auch wenn das Zuhause gar nicht antwortet (P1), und ein alter Fehler bleibt neben „geschützt“ stehen (P2). Beides ist älter als diese Runde und wurde bisher übersehen.

**Stand:** fa0214784, verglichen mit 0c4f4fe79. Lauf 51300324200 (93 Tests, 0 Fehler) steht so nur in den Angaben der Erbauer; ich habe ihn **nicht selbst nachgesehen**, weder das Ergebnis noch den Stand. Geprüft an Quelltext, Tests und einer Auswahl der Fotos. Pfade ab `Apps/Heimtunnel/`.

| Punkt | Ergebnis | Beleg |
|---|---|---|
| T1 Mitteilung trotz Ausschalten | behoben | `Sources/Dienste/TunnelController.swift:297-310`; gilt beim Laden, Schreiben und Entfernen |
| T2 VoiceOver gegen Punkt | behoben | `Sources/Ansichten/StartAnsicht.swift:355-359,391` |
| T3 Test zu M1 | behoben | `testAusschaltenSchreibtNullRegeln`: schreibt Zuhause A mit 0 Regeln, obwohl B gewählt ist |

## Mittel
**P1 WireGuard: „Verbunden“ und „Du bist geschützt“ ohne Antwort von zu Hause** · `Tunnel/PacketTunnelProvider.swift:38-48`, `Vendor/WireGuardKit/…/WireGuardAdapter.swift:177-202`.
- Die Erweiterung meldet Erfolg, sobald WireGuard auf dem iPhone gestartet ist. Ob der Router geantwortet hat, prüft niemand. iOS meldet dann „verbunden“, die App zeigt grüne Röhre, laufende Dauer und „du bist geschützt“.
- Bei ausgeschaltetem Router oder falschem Schlüssel steht das genauso da, während nichts mehr lädt. Der neue Fehlerfall („Zuhause antwortet nicht“) kann bei WireGuard so nie erscheinen.
- Der Weg ist für Nutzer offen (`WireGuardFreigabe.sichtbar = true`). FRITZ!Box-IPSec und IKEv2 baut iOS selbst auf; dort habe ich nichts Vergleichbares gefunden.
- Lösung: Vor `completionHandler(nil)` mit `adapter.getRuntimeConfiguration` bis zu 15 s auf `last_handshake_time_sec` größer 0 warten. Damit der Handschlag ohne Datenverkehr beginnt, `PersistentKeepalive` auf 25 setzen, wenn er fehlt. Kommt keiner: Adapter stoppen und neuen Fehler `keineAntwort` melden, den `Fehlertexte` auf `error.server.noanswer` abbildet (Fehler der Erweiterung heißen dort bisher alle „Etwas ist schiefgegangen“). Im Betrieb `reasserting = true`, wenn der letzte Handschlag älter als 180 s ist.
- Abnahme: Regel „Handschlag da / fehlt / veraltet“ als Test; am iPhone mit ausgeschaltetem Router.

**P2 Alter Fehler bleibt stehen, auch wenn der Tunnel steht** · `TunnelController.swift:318-343`, `StartAnsicht.swift:74-80,184-190`. `fehlerKey` wird nur bei einem Tipp oder beim Schreiben der Einstellungen gelöscht, nie bei „verbunden“ oder beim Netzwechsel.
- Der Auto-Schutz scheitert einmal, iOS versucht es selbst noch einmal und verbindet: Oben „Verbunden“, darunter grün „du bist geschützt“ und rot „Dein Router antwortet nicht“.
- Endet dieser Tunnel später von selbst, etwa im vertrauten WLAN, steht groß „Zuhause antwortet nicht“, obwohl nichts gescheitert ist. Seit dieser Runde verdrängt das auch den Namen des WLANs.
- `testFehlerfallIstKeinStart` prüft nur Titel und Bild, nicht die rote Zeile.
- Lösung: in `statusUebernehmen` bei `.verbunden` `fehlerKey = nil`; in `letztenFehlerHolen` nur setzen, wenn der Zustand noch `.aus` ist; bei Netzwechsel (`RootView.swift:109`) löschen, wenn kein Versuch läuft; rote Zeile nie bei `.verbunden`. · Test: Fehler, dann verbunden → kein Fehlertext; danach aus → normaler Titel.

## Niedrig
- **P3 Bearbeiten beendet die Pause (nicht neu):** Wer in der Pause das eingerichtete Zuhause ändert (auch nur den Namen), schaltet den Auto-Schutz ungefragt wieder ein (`EinrichtenAnsicht.swift:514-516`, `pausiert` fehlt). · Lösung: `pausiert: tunnel.autoPausiert` mitgeben.
- **P4 Mitternacht (nicht neu):** Bleibt das Tagebuch über Mitternacht offen, heißt der alte Tag weiter „Heute“ (`TagebuchAnsicht.swift:98`), bis sich etwas ändert. · Lösung: auf `NSCalendarDayChanged` neu zeichnen.

## Zustände durchgesehen
- **Grün:** nur bei `.verbunden` (`StreckeAnsicht.swift:83-92`, `StartAnsicht.swift:333-343`, `ZuhauseAnsicht.swift:245-261`). Aufbau, Trennen und Fehler sind ohne Grün; mit „Nur Heimnetz“ bleibt die Prüfzeile ohne Grün. Die Röhre der Bezahlseite ist grün, heißt aber „Beispiel: Café“.
- **Netzwechsel:** Baut iOS neu auf, zeigt die App sofort „Verbindet …“, das Grün ist weg. WLAN wird neu geprüft. Rest: P2.
- **Pause, Ausschalten, Auto-Schutz:** Regeln gehen an das eingerichtete Zuhause; „aus“ steht nur da, wenn iOS keine Regeln mehr hat; „an“ nur bei stehendem Tunnel. Rest: P3.
- **Schlüssel:** nur im Schlüsselbund, nur dieses Gerät (`KeychainStore.swift:13-25`); die Datei der App enthält Verweise (`HomeTunnel.swift:25-43`), das VPN-Profil ebenso.
- **Verlorene Funktionen:** „Verbinden“ neben weiteren Zuhause fehlt absichtlich: Tippen wählt das Ziel, der große Knopf verbindet. „Zugang prüfen“ öffnet die Zugangsdaten. Alte Daten: kein Feld geändert.
- **Gratis-Test:** gibt es nicht, Einmalkauf; keine Erinnerung nötig.
- **Texte:** 395 Schlüssel in jeder der 8 Sprachen, kein entfernter wird noch benutzt; neue Texte mit gleichen Platzhaltern. Größte Schrift auf 10e und 10f lesbar.

## Tests
88 → 93, keiner verschwunden, keiner abgeschwächt, 5 neu. Sie prüfen echte Regeln; T1 prüft das gelöschte Ende, nicht die iOS-Mitteilung selbst. Lücke: P1 und P2.

**Nur am Gerät:** P1 mit ausgeschaltetem Router, Auto-Schutz ausschalten und danach in den iOS-Einstellungen nachsehen, Mitteilung nach Ausschalten in der Pause, Wechsel WLAN zu Mobilfunk, VoiceOver.
**Inhaber:** echte FRITZ!Box (IPSec und WireGuard), zweite VPN-App daneben, Ja zum Einreichen.


# Heimtunnel (Homevia) – Design-Blindprüfung
Noten: leicht/modern 8 · menschlich 8 · eigenständig 9 · Klarheit 8 · Handwerk 7
**Muss bleiben:** der gezeichnete Tunnel vom iPhone zum Haus mit seinen vier Zuständen (offen, im Bau, heil, abgerissen: 1, 1c, 1b, 1d); ein Hauptknopf je Bildschirm; die ehrliche Zeile „Ob jemand mitliest: nicht prüfbar“ (2); Einmalkauf mit „Bleibt gratis“ daneben (7); die Vorschau der iOS-Abfrage (4e); Bildschirme ohne Kästen.
**9 erreichbar?** Ja, mit gezielten Verbesserungen; die Grundidee Tunnel ist stark und sofort verständlich, nur Zeichnung und Text drumherum sind nicht fertig.
## Aufgaben nach Wirkung
**Heimtunnel-D1 – Tunnel sauber zeichnen** (1-start, 1b-verbunden, 1d-gescheitert, 7-bezahlseite, 8-start-dunkel)
Stört: Das Haus ragt über die Tunnelöffnung (1, 1b; in 7 berührt es sie), rote und grüne Punkte liegen auf dem Rand der Öffnung (1, 7), der Tunnel steht nur etwa 8 pt vom Bildschirmrand, aller Text 20 pt; das gestrichelte Haus in 1d zerfällt in Krümel.
Lösung: Tunnel von 20 pt bis 20 pt Rand; Öffnung 60 × 150 pt; Telefon 22 × 40 pt, Haus höchstens 34 pt breit, beide mittig, ringsum mindestens 10 pt Luft; Punkte (10 pt) starten 12 pt hinter der linken Öffnung und verschwinden 12 pt vor der rechten. Kleine Ausführung (7): Öffnung 36 × 84, Zeichen 18 pt. Haus in 1d durchgezogen in #9AA3AD statt gestrichelt.
Abnahme: Kein Zeichen und kein Punkt berührt eine Linie; Tunnel bündig mit der Überschrift.

**Heimtunnel-D2 – Markenzeichen: Zuhause geht das Licht an** (1b-verbunden, 1c, 1d, 3-zuhause, 5-tagebuch)
Stört: Der wichtigste Moment, das Ankommen zu Hause, ist nur ein Farbwechsel auf Grün wie bei jeder VPN-App.
Lösung: Das Haus bekommt ein Fenster. Verbunden: Fenster warmgelb #FFC93C gefüllt, geht in 0,4 s an, sobald der Tunnel das Haus erreicht. Sonst leer. Dasselbe Haus (28 pt) in 3-zuhause vor dem Ziel: Licht nur bei bestehender Verbindung. Gelb kommt sonst nirgends vor; das Wort „Verbunden“ bleibt.
Abnahme: 1b zeigt ein leuchtendes Fenster, 1, 1c und 1d ein dunkles; 3-zuhause zeigt dasselbe Haus.

**Heimtunnel-D3 – Start: einmal sagen, dann handeln** (1-start, 1c, 8, 9, 11)
Stört: „Ungeschütztes WLAN“, „kein Kennwort“ und „1 Problem in diesem WLAN“ melden dasselbe; oben rechts steht klein „Auto-Schutz startet gleich“, unten der Knopf: Muss ich tippen oder nicht? Zwischen Text und Tunnel etwa 110 pt tote Fläche. In 1c bleibt der kaputte rote Tunnel, obwohl schon gebaut wird.
Lösung: Unterzeile (17 pt, #5B646E): „Café Hawelka · kein Kennwort. Der Tunnel startet gleich von selbst.“; Knopf dann „Jetzt nach Hause tunneln“. Ohne Auto-Schutz endet die Unterzeile nach „kein Kennwort“. Oben rechts nur „Auto-Schutz an/aus ›“ (15 pt). Zeile „1 Problem …“ heißt „WLAN-Prüfung ›“ ohne Punkt. Tunnel 48 pt unter dem Text. In 1c der noch offene Teil gestrichelt #AEB7C0 ohne Bruchstelle.
Abnahme: Das Problem steht genau einmal, Lücke höchstens 56 pt, in 1c kein Rot am Tunnel.

**Heimtunnel-D4 – Größte Schrift: Knopf frisst den Inhalt** (10-start, 10b-pruefung, 10c-bezahlseite)
Stört: Text wird vom schwebenden Knopf mitten durch die Buchstaben geschnitten („FRITZ!Box Wien“, „von selbst auf“); in 10b ist kein einziges Prüfergebnis sichtbar; in 10c fehlen Tunnel und Leistungen.
Lösung: Knopftext einzeilig, höchstens 28 pt, Knopfhöhe 64 pt; darüber 24-pt-Ausblendung in der Grundfarbe. 10b: Absatz „Nächster Schritt …“ ans Ende, die vier Ergebnisse direkt unter den Titel. 10c: grauer Erklärtext ans Ende, „+ Auto-Schutz …“ direkt unter „Einmalkauf · kein Abo“.
Abnahme: Keine halbierten Buchstaben; 10b zeigt mindestens zwei Ergebnisse, 10c mindestens zwei Leistungen.

**Heimtunnel-D5 – Prüfung: Knöpfe als Knöpfe** (2-wlan-pruefung, 3-zuhause)
Stört: „„Café Hawelka“ als vertraut merken“, „Erneut prüfen“ (2) und „Bearbeiten“ (3) sind schwarzer Text wie jede Überschrift; dass man tippen kann, sieht man nicht. „Als vertraut merken“ für ein offenes Café ist zudem der falsche Rat an prominenter Stelle.
Lösung: 2: „Erneut prüfen“ als Zeichen ↻ (22 pt, Tippfläche 44 pt) oben rechts; „Als vertraut merken“ samt Hinweis in „So prüft Homevia“ verschieben, wenn das WLAN offen ist. 3: „Bearbeiten“ nach oben rechts neben den Zielnamen, 17 pt mit ›.
Abnahme: Unter den vier Ergebnissen steht nur noch „So prüft Homevia ›“; kein loser Text ohne Zeichen ist tippbar.

**Heimtunnel-D6 – Tagebuch: erst wovon, dann wie viel** (5-tagebuch, 8c-tagebuch-dunkel)
Stört: „2 Std., 15 Min.“ steht ohne Bezug und reicht bis zum Textrand; die Stundenleiste wiederholt je Tag fünf Uhrzeiten; WLAN-Zeilen nennen jedes Mal „FRITZ!Box Wien“.
Lösung: „Heute geschützt“ (17 pt, #5B646E) über die Zahl, Zahl „2:15 Std.“ 52 pt leicht; Uhrzeiten nur beim obersten Tag; zweite Zeile je Eintrag nur „Automatisch“ oder „Von Hand“, Zielname nur, wenn mehrere Ziele am Tag vorkommen.
Abnahme: Über der Zahl steht, was sie misst; „0:00 … 24:00“ kommt einmal vor.
