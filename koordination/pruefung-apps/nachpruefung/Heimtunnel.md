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


# Heimtunnel (Homevia) – Funktionsprüfung Runde 5, 24.12.
**Urteil: nicht bestanden.** Die vier alten Punkte sind im Quelltext behoben, der WireGuard-Wächter ist sorgfältig gebaut. Offen ist ein mittlerer Punkt: Reißt ein WireGuard-Tunnel ab, hält die App ihn unbegrenzt fest. Das iPhone hat dann kein Internet, und nach einer neuen Adresse zu Hause kommt der Tunnel von selbst nicht wieder.

**Stand:** 0a3358035 gegen fa0214784. Lauf 51471923191 selbst nachgesehen: grün, 117 Tests, 0 Fehler. Der App-Ordner des Prüfstands 2f754f0fd unterscheidet sich nur in `screenshots.txt`. Der Kern wird von dieser App nicht benutzt. Pfade ab `Apps/Heimtunnel/`.

| Punkt | Ergebnis | Beleg |
|---|---|---|
| P1 WireGuard „Verbunden“ ohne Antwort | behoben (Quelltext) | `Tunnel/PacketTunnelProvider.swift:112-140`, `Sources/Logik/HandschlagWaechter.swift:58-112`; am Gerät ungeprüft. Rest: H1 |
| P2 Alter Fehler bleibt stehen | behoben | `Sources/Dienste/TunnelController.swift:328-333,379-388`, `StartAnsicht.swift:199-202` |
| P3 Bearbeiten beendet die Pause | behoben | `Bedienung.swift:58-61`, `EinrichtenAnsicht.swift:514` |
| P4 Mitternacht | behoben | `RootView.swift:6-23,138`, `TagebuchAnsicht.swift`, `naehe` |

## Mittel
**H1 Abgerissener WireGuard-Tunnel sperrt das Internet ohne Ende** · `PacketTunnelProvider.swift:132-134`. Nach einem Abriss setzt die Erweiterung nur `reasserting = true` und wartet. Alle Wege führen weiter in den toten Tunnel, auch die Namensauflösung.
- **Router zu Hause aus:** Im Café lädt nichts mehr, auch ohne Notbremse. Der Text sagt nur „antwortet gerade nicht. Homevia versucht es weiter“, nichts vom fehlenden Internet. Einziger Ausweg ist „Abbrechen“, und das pausiert den Auto-Schutz.
- **Neue Internetadresse zu Hause** (dafür gibt es MyFRITZ!): Der Name wird nur beim Start aufgelöst. Danach nutzt der Adapter immer die alte Zahl (`PacketTunnelSettingsGenerator.swift:29-36,176-178`, `WireGuardAdapter.swift:425-432`), auch nach einem Netzwechsel. „Versucht es weiter“ stimmt dann nicht. Der Adapterteil ist alt, das endlose Halten im neuen Zustand kam jetzt dazu.
- Lösung: Bleibt die Lage 60 s `.abgerissen` und ist Netz da: Protokoll beenden, `adapter.stop`, `keineAntwort.merken()`, dann `cancelTunnelWithError(TunnelStartFehler.keineAntwort)`. Das Internet ist frei, die App zeigt „Zuhause antwortet nicht“, und der Auto-Schutz startet neu mit frischer Adresse. Mit Notbremse bleibt gesperrt, wie versprochen.
- Test: Regel „60 s abgerissen mit Netz: aufgeben; ohne Netz: warten; Antwort nach 40 s: weiter“. Am iPhone: Router aus, dann Webseite öffnen.

## Niedrig
- **H2 IKEv2 merkt ein totes Zuhause spät:** `deadPeerDetectionRate` ist nicht gesetzt (`TunnelController.swift:173-183`). Apples Vorgabe „medium“ fragt nach meiner Kenntnis nur alle 10 Minuten; so lange stünde „geschützt“ da. · Lösung: `p.deadPeerDetectionRate = .high`.
- **H3 „Geschützt“ bei halbem Tunnel:** `allesUeberZuhause` (`WireGuardKonfig.swift:27-29`) ist schon wahr, wenn nur `0.0.0.0/0` eingetragen ist. In einem WLAN mit IPv6 könnte ein Teil daneben laufen. Bei IKEv2 kann ein eigener Server nur das Heimnetz anbieten; die App weiß das nicht. · Lösung: „geschützt“ nur mit beiden Einträgen oder IPv6 im Tunnel sperren; am Gerät prüfen.
- **H4 Hotel mit Anmeldeseite:** Scheitert der Tunnel deshalb, steht „Ist dein Router an …?“, obwohl die Prüfung die Anmeldeseite schon kennt (`StartAnsicht.swift:205-208`). Die Startseite nennt sie nirgends. · Lösung: bei `anmeldeseite == .vermutet` den vorhandenen Satz `check.portal.first.text` zeigen.
- **H5 Adresse im Systemprotokoll:** Meldungen der Erweiterung sind `privacy: .public`, darunter Name und IP des Routers (`PacketTunnelProvider.swift:25-26,61`). Schlüssel und Kennwörter habe ich darin nicht gefunden. · Lösung: `.private`.
- **H6 Ungenannte Reste:** Im Schlüsselbund liegen auch `verbindungsprotokoll` (Zeiten, auch ohne Plus) und neu `letzterstartfehler`. „Tagebuch leeren“ löscht beide nicht, der Datenschutz-Text nennt sie nicht. · Lösung: mitlöschen oder einen Satz ergänzen.

## Zustände durchgesehen
- **WireGuard:** Aufbau ohne Grün bis zum Handschlag, nach 15 s Fehler. Ruhende Leitung: Keepalive 32 Byte alle 25 s, neuer Handschlag nach rund 120 s; bis dahin höchstens rund 300 Byte, die Schwelle liegt bei 750. Kein falscher Alarm. Schlaf und Netzwechsel: Zähler beginnen neu; „Unterbrochen“ kann dabei kurz erscheinen.
- **IKEv2/IPSec:** Grün nur, wenn iOS „verbunden“ meldet, `reasserting` heißt „Unterbrochen“. In iOS an- oder abgeschaltet: Zustand und Regeln werden beim Öffnen neu gelesen.
- **Zugangsdaten:** nur Schlüsselbund, nur dieses Gerät (`KeychainStore.swift:20-29`). **Eigener Tunnel** zählt nicht als Netzwechsel (`NetzWaechter.swift:21-25`), der Fehler bleibt also stehen.
- **Schutz-Satz:** stimmt bei vollem Tunnel; „nur Heimnetz“ verspricht keinen Schutz. Einschränkung H3.
- **Bezahlseite:** Einmalkauf, Preis von Apple, kein Test, keine Erinnerung nötig. STORE.md verspricht nichts Fehlendes. PrivacyInfo: nur Einstellungen, reicht für die App; die Erweiterung hat keine eigene Datei, beim ersten Hochladen auf Apples Hinweis achten.
- **Anzeige:** neue Texte in allen 8 Sprachen, Tippflächen 44 pt (nur der Name des Ziels bei großer Schrift hat keine feste Mindesthöhe), ruhige Fassung ohne Bewegung vorhanden.

## Tests
93 → 117: 24 neu in `Runde5Tests.swift`, keiner verschwunden, geändert oder abgeschwächt. Echte Regeln, auch an nachgestellter Leitung. Lücke: H1; die Erweiterung selbst läuft in keinem Test.

**Nur am Gerät:** Router aus und falscher Schlüssel, Internet während der wiederholten Versuche des Auto-Schutzes, WLAN zu Mobilfunk, über Nacht verbunden, IPv6-WLAN, Akku mit Keepalive, VoiceOver.
**Inhaber:** echte FRITZ!Box (IPSec und WireGuard), zweite VPN-App daneben, Ja zum Einreichen.

## Design Runde 5
Noten: leicht/modern 9 · menschlich 8 · eigenständig 9 · Klarheit 8 · Handwerk 7

**Muss bleiben:** der gezeichnete Tunnel zwischen iPhone und Haus samt undichter Stelle in Rot (1-start), grünem Fluss und gelb leuchtendem Fenster (1b, 8b); das abgerissene Ende (1d); dünne große Aussage oben, ein Knopf unten; ehrliche Prüfung „Ob jemand mitliest: nicht prüfbar“ (2); Einmalkauf mit „Bleibt gratis“ daneben (7).
**Stört nicht, nichts tun:** Prüfung (2, k10b), Einrichten-Anleitung (4b), Profil (6), Dunkelmodus (8, 8b, 8d), Start und Scheitern mit größter Schrift (k10, k10f).
## Aufgaben nach Wirkung
**Heimtunnel-D1 – Bei Störung fehlt „Bin ich gerade geschützt?“** (1d-gescheitert, 1f-unterbrochen, 8d, k1d, k1f)
Stört: Die wichtigste Frage bleibt offen. 1f sieht zudem genauso aus wie 1c-verbindet, nur der Titel ist anders.
Lösung: Direkt unter dem Titel eine Statuszeile 17 pt halbfett mit 8-pt-Punkt, nach dem echten Zustand: „Gerade ungeschützt im offenen WLAN“ (#D32F2F, dunkel #FF6B6B) oder bei aktiver Notbremse „Internet angehalten, nichts geht ungeschützt raus“ (#16191D). Für 1f eigenes Bild: beide Röhrenenden fest gezeichnet, in der Mitte 40 pt Lücke mit gezackten Rändern wie in 1d, Haus schwarz, Fenster aus. 1c bleibt.
Abnahme: 1c, 1d und 1f sind ohne Text unterscheidbar; 1d und 1f nennen den Schutz in der ersten Zeile unter dem Titel.

**Heimtunnel-D2 – Markenzeichen: Der Tunnel bleibt stehen und schließt sich** (1-start, 1c-verbindet, 1b-verbunden)
Stört: Beim Verbinden springt der Tunnel etwa 55 pt nach unten (Oberkante im Bild 277 gegen 332), weil oben „42 Min.“ dazukommt. Der stärkste Augenblick der App verliert so seinen Halt.
Lösung: Oberkante des Tunnels in allen Zuständen gleich (rund 300 pt auf dem großen, 250 pt auf dem kleinen iPhone), Textbereich darüber fest reserviert; „Verbunden“ 20 pt, darunter „42 Min.“ 52 pt. Beim Verbinden wird die rote Strichlinie von links nach rechts zur durchgezogenen grünen Röhre (#5AA50F), die undichte Stelle schließt sich zuerst, zuletzt geht das Fenster gelb (#F5BE32) an, dazu ein leichtes Tippen. Fortschritt nur nach echtem Verbindungsstand. Bei „Bewegung reduzieren“ nur überblenden.
Abnahme: 1, 1c, 1b und 1d übereinandergelegt: Röhre, iPhone und Haus liegen deckungsgleich.

**Heimtunnel-D3 – Kaufseite klein: Inhalt angeschnitten** (k7-bezahlseite, k11c-pl-bezahlseite)
Stört: Von vier Plus-Punkten sind nur ein bis zwei lesbar, der Rest verblasst über dem Preis; man soll zahlen, ohne die Liste zu sehen.
Lösung: Bei Höhe unter 700 pt Tunnel 56 pt statt rund 86 pt hoch, Beschriftung darunter weg, Titel 28 pt, Erklärsatz auf „Der Tunnel startet in jedem fremden WLAN.“ kürzen, Preis 36 pt, Zeilen je 24 pt.
Abnahme: k7 und k11c zeigen alle vier Plus-Punkte und alle drei Gratis-Punkte ohne Verblassen und ohne Scrollen.

**Heimtunnel-D4 – Einrichten, letzter Schritt: nachgemachter Dialog, blasser Name** (k4e-name, 4e-name)
Stört: Die Vorschau des iPhone-Dialogs ist unten abgeschnitten, sieht antippbar aus und konkurriert mit dem Hauptknopf; „FRITZ!Box Wien“ ist so blass, dass unklar ist, ob das Feld ausgefüllt ist.
Lösung: Name als echten Text vorausfüllen (17 pt, #16191D), mit Löschkreuz. Dialogbild entfernen, stattdessen eine Zeile 15 pt #5B6570: „Gleich fragt das iPhone nach einer VPN-Konfiguration. Tippe auf **Erlauben**.“
Abnahme: k4e zeigt alles ohne Anschnitt; genau eine Fläche sieht wie ein Knopf aus.

**Heimtunnel-D5 – Tagebuch: rote Striche ohne Erklärung, zwei Zeitformate** (5-tagebuch, k5, 8c, k10d)
Stört: Die zwei roten Striche bei Montag erklären sich nicht im Kopf des Tages. „2:15 Std.“ steht neben „1 Std., 30 Min.“. Bei größter Schrift (k10d) steht „Gestern“ doppelt und kein einziger Eintrag ist sichtbar.
Lösung: Rechts neben dem Datum in #D32F2F, 13 pt den Grund nennen, passend zum Ereignis (z. B. „1 Abbruch“). Überall ein Format: „1:30 Std.“, unter einer Stunde „45 Min.“. In großer Schrift entfällt „Mit FRITZ!Box Wien verbunden“ und die Tageszeile heißt nur „23. Dezember“.
Abnahme: Rot ist auf 5 direkt benannt; keine Dauer mit Komma; k10d zeigt mindestens den Balken und den Anfang des ersten Eintrags.

**Heimtunnel-D6 – Kleines iPhone: Namen brechen, Zeilen verblassen** (k3-zuhause, k11-pl-start, k1d-gescheitert)
Stört: „FRITZ! / Box Wien“ wird mitten im Namen getrennt; „Dein Ziel“ wiederholt den Namen, der schon unter dem Haus steht, und liegt mit „WLAN-Prüfung“ halb unter dem Knopf.
Lösung: Name in k3 einzeilig, bis 28 pt verkleinern, Trennung nur am Leerzeichen. Auf Unterwegs die Zeile „Dein Ziel“ streichen; „Ändern ›“ rückt rechts unter das Haus (15 pt, Tippfläche 44 pt). „WLAN-Prüfung“ rückt hoch.
Abnahme: k3 zeigt „FRITZ!Box Wien“ in einer Zeile; k11 und k1d zeigen „WLAN-Prüfung“ voll über dem Knopf.


# Heimtunnel (Homevia) – Funktionsprüfung Runde 6, 24.12.
**Urteil: nicht bestanden.** H1 bis H6 sind im Quelltext behoben, das Internet wird nach einem Abriss frei. Neu offen ist ein mittlerer Punkt als Kehrseite davon: Der Schutz endet dann still. Nur wer die App öffnet, erfährt es.

**Stand:** 7625751a3 gegen 0a3358035. Lauf 51592960676 selbst nachgesehen: grün, 138 Tests, 0 Fehler. App-Ordner des Prüfstands ee71e0db6 gleich bis auf `screenshots.txt`. Pfade ab `Apps/Heimtunnel/`. Kein Gerät: Was iOS wirklich tut, ist unten als Geräteprüfung genannt.

| Punkt | Ergebnis | Beleg |
|---|---|---|
| H1 Abriss sperrt Internet | behoben (Quelltext), Folge: H7 | `HandschlagWaechter.swift:103-113`, `PacketTunnelProvider.swift:156-206`, `Versuchspause.swift` |
| H2 IKEv2 merkt es spät | behoben | `TunnelController.swift:191` |
| H3 „geschützt“ ohne Beleg | behoben | `WireGuardKonfig.swift:36-38`, `StartAnsicht.swift:223-226` |
| H4 Anmeldeseite | behoben, Rest H9 | `StartAnsicht.swift:241-245,306,319`, Bild 1h |
| H5 Adresse im Protokoll | behoben | `PacketTunnelProvider.swift:31-32,104`; keine andere Protokollstelle in der App |
| H6 Ungenannte Reste | behoben | `VerbindungsProtokoll.swift:92-97`, `AppDaten.swift:184-189`, Texte `diary.clear.keeps`, `profile.storage.notes` |

## Mittel
**H7 Der Schutz endet, ohne dass es jemand erfährt** · `PacketTunnelProvider.swift:192-206`. Vor dieser Runde lud nach einem Abriss nichts mehr. Jetzt beendet die Erweiterung den Tunnel nach 60 s, und das iPhone surft im offenen WLAN direkt weiter. Eine Mitteilung gibt es nicht (die einzige der App gehört zur Pause, `TunnelController.swift:276-288`). Es bleibt nur, dass das VPN-Zeichen oben verschwindet.
- **Von Hand verbunden (gratis):** Router startet neu, oder das nächste WLAN sperrt VPN. Der Tunnel ist nach gut einer Minute weg und kommt nicht wieder, auch wenn das Zuhause längst zurück ist.
- **Auto-Schutz:** Er versucht es weiter, in Pausen bis 5 Minuten, auch nach der Hotel-Anmeldung, wenn man danach nicht die App öffnet. Die Liste „Greift nicht …“ (`profile.auto.whennot`) nennt diesen Fall nicht; die kurze Kaufseite sagt „startet in jedem fremden WLAN“.
- Beim Öffnen sagt die App es richtig: „Zuhause antwortet nicht“, „Gerade ungeschützt im offenen WLAN“.
- **Lösung:** 1. In `aufgeben`, nur ohne Notbremse, einmal je Ausfall eine Mitteilung aus der Erweiterung: „Tunnel beendet. Dein Zuhause antwortet nicht, du surfst gerade ohne Schutz.“ Beim nächsten Handschlag zurückziehen. Erlaubnis nach dem ersten gelungenen Verbinden erfragen. 2. `profile.auto.whennot` ergänzen: „… und nicht, solange dein Zuhause nicht antwortet. Dann läuft das Internet ohne Tunnel, außer mit Notbremse.“ 3. Test: eine Mitteilung je Ausfall, keine mit Notbremse, keine bei Trennen von Hand.

## Niedrig
- **H8 Start über die iOS-Einstellungen:** Der Schalter springt in der Pause ohne Grund zurück, bis 5 Minuten lang, auch ohne Plus (`Versuchspause.swift:27-31`). Die App nennt nur „Zuhause antwortet nicht“, wenn man sie öffnet; das Öffnen hebt die Pause auf. · Lösung: die Pause nur anwenden, wenn Regeln des Auto-Schutzes gesetzt sind (Merker in `providerConfiguration`).
- **H9 Notbremse im Hotel:** Die Notbremse sperrt voraussichtlich auch Apples Prüfseite, dann wird die Anmeldeseite nicht erkannt. Der Start zeigt „Internet angehalten“ und „Ist dein Router an …?“, der Ausweg steht nur unter „Ich“. · Lösung: bei `.angehalten` im WLAN nach einem Fehlversuch: „Im Hotel? Notbremse kurz ausschalten und anmelden.“
- **H10 Netz-Kennung:** Sie besteht aus Anschluss und Router-Adresse (`NetzKennung.swift:5-7`). Zwei WLANs mit 192.168.1.1 gelten als dasselbe, die Pause läuft dann im neuen WLAN bis 5 Minuten weiter. Selten. · Lösung: höchste Pause auf 2 Minuten senken oder als Grenze nennen.
- **H11 Notbremse ohne Regel:** Steht der Tunnel im Mobilfunk, den der Auto-Schutz auslässt, sagt „Unterbrochen“ „Internet angehalten, bis der Tunnel steht“. Nach 60 s ist es aber frei. · Lösung: `Schutzlage.haelt` bei `.verbindet` nur, wenn iOS hier neu verbindet; sonst `.still`.

## Ablauf nach einem Abriss, Zeile für Zeile
Erkannt nach 25 s ohne Antwort und mehr als 750 Byte, dann `reasserting`, 60 s mit Netz, dann Protokoll-Ende bei der letzten Antwort, Adapter aus, Fehler gemerkt, Tunnel beendet. Ohne Netz und nach Schlaf zählt die Minute neu. Neustart durch iOS: Kennung lesen (höchstens 0,5 s), in der Pause sofort ablehnen, bevor Wege gesetzt werden. Pausen 0, 15, 30, 60, 120, 300 s, ein Versuch bis 15 s: rund 5 % der Zeit. Anderes Netz: sofort. Tipp in der App: sofort. Notbremse: keine Pause. Jeder neue Versuch sucht die Adresse frisch. `stopTunnel` nach dem Aufgeben schadet nicht (`WireGuardAdapter.swift:223-225`). Kein Flackern in der App (`TunnelController.swift:334-352`).
**Schutzlage:** 25 Fälle durchgesehen, bei Störung nie leer, nie Grün ohne stehenden Tunnel. Fehlend: nur H11. „Geschützt“ steht bei WireGuard nur mit IPv4 und IPv6. Wessen Router nur IPv4 einträgt, sieht ohne Notbremse immer „Dein Tunnel steht“. Das ist ehrlich.
**Übriges:** Zugangsdaten nur im Schlüsselbund, nur dieses Gerät. 428 Texte in allen 8 Sprachen, Platzhalter gleich. Kein Knopf verloren; der nachgebaute iOS-Dialog und der alte Notbremsen-Satz sind ersetzt. Alte Einträge ohne `vollerTunnel` werden nachgelesen. Neue Knöpfe 44 pt, Bewegung und VoiceOver im Quelltext vorhanden. Bilder 1g, 1h, k1f, k7, k10f passen zum Code. Mitternacht unverändert.
**Kauf und Datenschutz:** Einmalkauf ohne Test, STORE.md verspricht keinen. PrivacyInfo (CA92.1) passt zum Code.

## Tests
117 → 138: 21 neu, keiner verschwunden. Geändert nur `testRoehreMachtPlatzAufDemKleinenIPhone`: verlangt jetzt eine Größe je Gerät und Schrift statt kleiner im Fehlerfall. Berechtigt, `testRoehreLiegtInJedemZustandGleich` misst es zusätzlich an der echten Seite. Lücke: Die Erweiterung selbst läuft in keinem Test.

**Nur am Gerät:** Router aus (Internet frei, auch während der Versuche), wie oft iOS nach Ablehnungen neu startet, Akku, Hotel-WLAN mit und ohne Notbremse, ob die Notbremse bei IPSec wirklich greift (dort hängt „geschützt“ daran), VoiceOver.
**Inhaber:** echte FRITZ!Box (IPSec und WireGuard), Ja zur Mitteilung in H7, Ja zum Einreichen.

## Design Runde 6
Noten: leicht/modern 9 · menschlich 9 · eigenständig 9 · Klarheit 8 · Handwerk 8

**Warum Klarheit 8:** „Zuerst anmelden“ verlangt die Anmeldeseite in Safari, bietet aber keinen Knopf dorthin; der Hauptknopf „Nochmal versuchen“ ist der falsche nächste Schritt (1h-anmeldeseite).
**Warum Handwerk 8:** Bei größter Schrift klebt die rote Warnung an der Zeichnung (10f, k10f), auf dem kleinen iPhone verschwindet Schritt 3 der Anleitung (k9b), im Tagebuch sieht „ohne Tunnel“ wie ein Pausezeichen aus (5-tagebuch).

**Muss bleiben:** Der Tunnel als einziges großes Bild mit klaren Zuständen: undicht, im Bau, dicht, gerissen (1, 1c, 1b, 1f) · das gelbe Licht im Haus nur bei Verbindung · Zustand als große dünne Überschrift · „Ob jemand mitliest: nicht prüfbar“ (2-wlan-pruefung) · ehrliche Bezahlseite mit „Bleibt gratis“ und Einmalkauf (7) · „Internet angehalten, bis der Tunnel steht“ (1g) · dunkle Fassung.

## Aufgaben nach Wirkung (Maße in pt)
**Heimtunnel-D1 · Der nächste Schritt fehlt als Knopf** (1h-anmeldeseite, k1h)
- Stört: Der Nutzer soll selbst Safari öffnen und die Anmeldeseite finden. Dazu dasselbe Bild wie bei „Zuhause antwortet nicht“ (1d), obwohl nicht das Zuhause, sondern das Café aufhält.
- Lösung: Hauptknopf „Anmeldeseite öffnen“, öffnet Safari direkt; darunter als Textknopf „Ich bin angemeldet“ (44 hoch), der neu verbindet. „Zugang prüfen“ entfällt hier. Text: „Das Café verlangt eine Anmeldung. Danach startet der Tunnel.“, bei ausgeschaltetem Auto-Schutz „Danach tippst du auf ‚Ich bin angemeldet‘.“ Im Bild rotes X weg; Tunnel endet am Café an einer geschlossenen senkrechten Tür (Linie 3, #16181C, kleiner Knauf), Haus in normalem Schwarz.
- Abnahme: 1h zeigt „Anmeldeseite öffnen“ als einzigen schwarzen Knopf und ein anderes Bild als 1d.

**Heimtunnel-D2 · Markenzeichen: der Tag als Tunnel** (5-tagebuch, 8c-tagebuch-dunkel, 10d)
- Stört: Die zwei roten Striche am 22. Dezember lesen sich als Pausezeichen, nicht als ungeschützte Zeit. Zugleich fehlt im Tagebuch das starke Bild der App; graue Balken hat jede App.
- Lösung: Jeder Tag wird eine schlanke Röhre: 20 hoch, volle Breite, Umriss 1 in #D5DAE0, Füllung weiß, an beiden Enden eine schmale Ellipse (8 breit). Geschützte Zeit: Stück mit Umriss 2 in #57A50F, Füllung #EDF5E3. Ungeschützte Zeit: Stück mit gestricheltem Umriss 2 in #D32F2F, oben offen, mindestens 16 breit. Dunkel: Linie #B7E04A bzw. #FF6B6B auf #0B0B0F. Stundenzahlen nur beim ersten Tag. Tipp auf ein Stück springt zum Eintrag.
- Abnahme: Auf 5 ist der 22. Dezember als undichtes rotes Tunnelstück erkennbar, kein Pausezeichen mehr; Grün wirkt wie der Tunnel auf 1b.

**Heimtunnel-D3 · Größte Schrift: Warnung klebt am Bild** (10f-gescheitert-groesste-schrift, k10f)
- Stört: „Gerade ungeschützt“ beginnt nur wenige Punkt unter der Röhre und wirkt wie deren Beschriftung; auf anderen Bildern steht die Warnung oben. „WLAN-Prüfung“ verliert den Pfeil und sieht wie eine Überschrift aus.
- Lösung: Reihenfolge wie in Normalgröße: Überschrift, 8 Abstand, rote Zeile, Frage, 20 Abstand, Röhre höchstens 84 hoch, erst danach der Rest. Pfeil „›“ rechts bei „WLAN-Prüfung“ behalten.
- Abnahme: Auf 10f und k10f steht Rot direkt unter der Überschrift, mindestens 16 Luft um die Röhre; Pfeil auf 10f sichtbar.

**Heimtunnel-D4 · Anleitung endet scheinbar nach zwei Schritten** (k9b-en-einrichten, k4b)
- Stört: Schritt 3 („Daten bereitlegen“) ist fast ganz ausgeblendet, der Knopf „Daten eintragen“ lädt zum Überspringen ein. Genau diese Daten braucht man danach.
- Lösung: Auf kleinen Geräten Pfad in Schritt 2 als eine Zeile „System › FRITZ!Box-Benutzer › VPN“ (15, letztes Wort halbfett) statt Baum im Kasten; der Satz „VPN-Einstellungen anzeigen“ darunter in 15. Zeilenabstände zwischen den Schritten 12, Einleitung nur „Etwa 3 Minuten, am besten am Computer.“
- Abnahme: Auf k4b und k9b sind die Überschriften 1, 2, 3 und mindestens die erste Zeile von Schritt 3 klar lesbar über dem Knopf.


# Heimtunnel (Homevia) – Funktionsprüfung Runde 7, 25.12.
**Urteil: nicht bestanden.** H7 (mittel) ist behoben, H8, H9 und H10 auch. Offen sind zwei mittlere Punkte: Nach „Anmeldeseite öffnen“ kann der Auto-Schutz unbemerkt ausbleiben (I1, neu). Im Mobilfunk behauptet die App mit Notbremse „Internet angehalten“, obwohl es frei läuft (I2, H11 wirkt nur im Test).

**Stand:** 27dce64e5 gegen 7625751a3, darüber nur Fotos. Pfade ab `Apps/Heimtunnel/`. Geprüft am Quelltext und an sieben Bildern, kein Gerät.

| Punkt | Ergebnis | Beleg |
|---|---|---|
| H7 Schutz endet still | behoben für WireGuard, Rest I4 | `PacketTunnelProvider.swift:199-214`, `Ausfallmeldung.swift:48-60` |
| H8 Start über iOS-Einstellungen | behoben | `PacketTunnelProvider.swift:61,71`, `TunnelController.swift:327-338` |
| H9 Notbremse im Hotel | behoben, Rest I6 | `Schutzlage.swift:80-82`, Bild k1j |
| H10 Netz-Kennung | behoben, höchstens 2 Minuten | `Versuchspause.swift:10` |
| H11 Notbremse ohne Regel | **nicht behoben**, siehe I2 | `WLANPruefung.swift:119` |

## Mittel
**I1 „Anmeldeseite öffnen“ schaltet den Auto-Schutz ab, ohne es zu sagen** · `TunnelController.swift:393-400`, Text `start.portal.back`
- **Ablauf:** Zuhause über das iOS-eigene VPN (FRITZ!Box-Standardweg) oder mit Notbremse, Plus, Auto-Schutz an. Hotel, Tipp auf „Anmeldeseite öffnen“, in Safari anmelden, dort weitersurfen. Die Regeln bleiben bei iOS aus, nicht nur hier, sondern in jedem fremden WLAN, bis jemand Homevia öffnet. Das kann Tage dauern.
- **Was die App sagt:** nur „Komm danach hierher zurück.“ Dass der Auto-Schutz bis dahin aus ist, steht vor dem Tipp nirgends. Die Erinnerung nach 15 Minuten kommt nur bei schon erteilter Erlaubnis. Beim iOS-eigenen VPN fragt die App danach nur in der Pause mit Zeitwahl, die meisten bekommen also nichts. In Runde 6 blieben die Regeln an.
- **Rückkehr nicht sicher:** Wieder eingeschaltet wird nur beim Aktivwerden und nur, wenn genau dann „keine Anmeldeseite“ vorliegt (`:404-407`, `RootView.swift:125-131`). Läuft schon eine Prüfung (Netzwechsel, Neustart der App), kehrt `wlanPruefen` sofort zurück (`AppDaten.swift:153-156`), und es zählt der alte oder kein Befund. „Erneut prüfen“ und ein Netzwechsel bei offener App schalten nie ein. Nach 15 Minuten hilft erst das nächste Öffnen.
- **Lösung:** 1. Nicht alle Regeln abschalten: für dieses eine WLAN eine Ignorieren-Regel (`ssidMatch`) voranstellen, der Rest bleibt an. Nur ohne WLAN-Namen wie heute pausieren. 2. Satz: „Auto-Schutz ruht, bis du zurück bist.“ und vor dem Öffnen einmal nach der Erinnerung fragen. 3. `anmeldungVorbei` nach jeder fertigen Prüfung aufrufen, nicht nur beim Aktivwerden. 4. Tests für Rückkehr mit laufender Prüfung und für „Erneut prüfen“; `anmeldungVorbei` hat heute keinen.

**I2 „Internet angehalten“ im Mobilfunk, obwohl es frei läuft** · `WLANPruefung.swift:119`, `Bedienung.swift:122-123`, `Schutzlage.swift:69-75`
- **Ursache:** Den Befund „kein WLAN“ (`.keinWLAN`) erzeugt keine Stelle der App. Im Mobilfunk liefert die Prüfung `.unbekannt`. Damit wird `.nurWLAN` nie erreicht. Der Test zu H11 setzt `.keinWLAN` künstlich ein und ist deshalb grün.
- **Ablauf:** Plus, Notbremse an, „Mobilfunk“ aus (Vorgabe). Im Mobilfunk von Hand verbinden, das Zuhause antwortet nicht. Die App zeigt dauerhaft „Internet angehalten, bis der Tunnel steht“ und „Im Hotel? …“. iOS verbindet hier aber nicht neu, alles läuft ohne Tunnel. Dasselbe gilt nach einem Abriss beim Wechsel vom WLAN ins Mobilnetz.
- Ohne Notbremse steht dort „Der Auto-Schutz versucht es weiter“, auch das stimmt nicht. Der Fehler ist älter als diese Runde; in Runde 6 war er als klein eingestuft, der Dauerzustand nach dem Fehlversuch fehlte dort.
- **Lösung:** In `WLANPruefung.pruefen` über `NWPath` lesen, ob ein WLAN da ist; ohne WLAN `.keinWLAN` setzen. Test ab dieser Stelle bis zur Schutz-Zeile: Mobilfunk, Notbremse, Fehlversuch ergibt „Kein Tunnel, direkt über Mobilfunk“.

## Klein
- **I3 Falscher Fehler nach der Anmeldung** · `TunnelController.swift:539-543`. Mit WireGuard gilt die Pause für die Anmeldung beim Zurückkommen (bis 150 s) als Fehlversuch: „Zuhause antwortet nicht“, obwohl es keiner versuchte, bis der Tunnel steht. Wer nur kurz zurückblickt, verliert die Pause, und die Seite kann wieder hängen. · Lösung: Merker „Anmeldung“ in `Versuchspause`; dann keinen Fehler zeigen und erst löschen, wenn das WLAN frei ist.
- **I4 Grenzen der Mitteilung fehlen** · Beim iOS-eigenen VPN fehlt die Zeile unter „Ich“ einfach; dass Homevia dort nicht Bescheid geben kann, steht nirgends. Sperrt ein neues WLAN den Tunnel von Anfang an, kommt auch mit WireGuard nichts (`:178-187` der Erweiterung). Führt der Tunnel nur ins Heimnetz, ist „Du surfst gerade ohne Schutz“ schief, denn geschützt war das Surfen nie. · Lösung: Satz bei `profile.auto.whennot`: „Bescheid geben kann Homevia nur mit WireGuard.“, bei `nurHeimnetz` eigener Text.
- **I5 Tagestunnel über Mitternacht** · `TagebuchAnsicht.swift:380-390`. Ein Stück, das am Vortag begann, gehört zu keinem Eintrag dieses Tages: Der Tipp tut nichts oder trifft den Nachbarn. Bild 5: Am 23. steht links ein rotes Stück ohne Eintrag und ohne „ohne Tunnel“. Bei Zeitumstellung rechnet der Tipp mit 24 Stunden, die Zeichnung mit 23 oder 25; die Uhrzeiten darunter liegen dann bis 1 Stunde daneben. · Lösung: `abschnitte` gibt die Eintrag-Kennung mit, der Tipp nutzt dieselben Stücke; Einträge ohne Dauer nur am eigenen Tag zeichnen.
- **I6 Texte** · „Zur Notbremse“ führt zum Ausschalten, ans Wiedereinschalten erinnert nichts. `check.portal.step2.text` nennt „Erneut prüfen“, dieses Wort steht dort nur noch als Pfeil-Zeichen. Mit WireGuard heißt es „Danach startet der Tunnel“; es kann bis zu 2 Minuten dauern.

## Neues, das in Ordnung ist
- **Technik der Mitteilung:** Eine Tunnel-Erweiterung darf Mitteilungen zeigen, es gilt die Erlaubnis der App. Eine App-Gruppe ist nicht nötig: Text und Merker liegen im gemeinsamen Schlüsselbund, beide Berechtigungsdateien nennen dieselbe Gruppe, lesbar nach dem ersten Entsperren.
- **Ablauf:** einmal je Ausfall, zurückgezogen beim nächsten Handschlag durch Erweiterung und App. Keine bei Trennen von Hand oder mit Notbremse. Gefragt wird erst nach dem ersten Verbinden, „Nein“ gilt und fragt iOS nicht; ändern unter „Ich“.
- **Tagebuch leeren:** räumt Merker, Mitteilung, Fehler und Pause weg, der Wunsch bleibt, eine laufende Verbindung auch.
- **Bisheriges:** kein Knopf verloren. Grün gibt es weiter nur bei stehendem Tunnel. Kaufseite und „Greift nicht …“ nennen das fehlende Zuhause.

## Tests
- Lauf 51660402600 selbst gelesen: grün, 153 Tests, 0 Fehler. Prüfstand a53c79c5c: App-Ordner gleich bis auf `screenshots.txt`, Packages gleich. Kern-Tests übersprungen, der Kern ist unverändert.
- 138 → 153: 15 neu, keiner verschwunden. Pausen 300 → 120 s und Röhre 84 sind berechtigt: Beides folgt aus H10 und D3 und bleibt genau geprüft.
- `check_strings.py`: Übersetzungen OK. Zu dieser App nur Hinweise auf angeblich unbenutzte Texte; viele davon werden über Schlüssel im Code benutzt.
- Lücken: I2 (Messung selbst), Rückkehr nach der Anmeldung, Mitternacht und Zeitumstellung beim Tipp, die Erweiterung selbst.

**Nur am Gerät:** Mitteilung bei geschlossener App und ihr Zurückziehen, echtes Hotel-WLAN auf allen drei Wegen, Notbremse im Mobilfunk.

## Design Runde 7 (Mittel 9/9/9/8/8)

### Prüfer 1
| leicht/modern | menschlich statt KI | eigenständig | Klarheit | Handwerk |
|---|---|---|---|---|
| 9 | 9 | 9 | 8 | 8 |

- **Leicht 9, menschlich 9, eigenständig 9:** weißer Grund, feine Linien, ein Hauptknopf; der Tunnel erklärt jeden Zustand (Leck, Riss, Tür, Licht im Haus), keine andere App auf start-1/start-2 hat Vergleichbares.
- **Klarheit 8:** 1f-unterbrochen meldet „Schutz gerade unterbrochen“, einziger Knopf ist „Abbrechen“ (was?). 4b lässt den Gruppennamen bereitlegen, in 4d fehlt das Feld.
- **Handwerk 8:** 5-tagebuch: Balken und Summe widersprechen sich; 8c-tagebuch-dunkel: 10 Minuten so breit wie 2:30 Std.; k10f: Zeile vom Knopf halb verdeckt.

#### Aufgaben nach Wirkung
**Heimtunnel-D1 · 1f-unterbrochen, 1g-notbremse (auch k1f, k1g).** Stört: „Abbrechen“ ist mehrdeutig und bei Gefahr der einzige Weg; Titel und rote Zeile sagen dasselbe; 1f (ungeschützt) und 1g (Internet angehalten) zeigen dasselbe Bild.
Lösung: Hauptknopf #16191D, 60 pt: „Jetzt neu verbinden“. Darunter Textknopf 15 pt, Tippfläche 44 pt: 1f „Tunnel beenden“, 1g „Zur Notbremse“. Rote Zeile in 1f: „Gerade ungeschützt im offenen WLAN“. Bild 1f: Bruchkanten #D32F2F, ein roter Punkt 10 pt tritt aus der Lücke aus. Bild 1g: Rohrenden mit senkrechter 3-pt-Linie #16191D verschlossen, kein Punkt draußen.
Abnahme: Kein „Abbrechen“ mehr; 1f und 1g sind ohne Text am Bild unterscheidbar.

**Heimtunnel-D2 · 5-tagebuch, 8c-tagebuch-dunkel.** Stört: „Heute 2:15 Std.“, der Balken zeigt aber zusätzlich 0:00 bis etwa 2:26 (Fahrt 23:56–02:26 zählt nur für gestern). „Hotel Sacher 00:05–00:15“ wirkt in 8c wie rund 2,5 Stunden.
Lösung: Fahrten über Mitternacht je Tag aufteilen, in Summe, Balken und Liste gleich; am Folgetag Zeile „0:00–2:26 · seit gestern“. Breite streng nach Dauer; unter 45 Minuten kein Rohr, sondern senkrechter Strich 3 × 18 pt, #5BA313 oder #D32F2F. Leck-Rohr erst ab 28 pt Breite.
Abnahme: Bild 5 zeigt „4:41 Std.“ mit drei Zeilen für heute; Hotel Sacher ist nur ein schmaler roter Strich.

**Heimtunnel-D3 · 4b-einrichten, 4d-zugang (auch 9b, k4d).** Stört: Schritt 3 verlangt den Gruppennamen, das Formular zeigt nur „Mehr“. In k4d läuft der Hinweis direkt am Knopf aus.
Lösung: „Mehr“ wird „Gruppenname (meist wie Konto)“, rechts der übernommene Wert „anna“, 15 pt, #5F6870; Tippen öffnet das Feld. 4b Schritt 3 statt Fließtext fünf kurze Zeilen, 15 pt: Konto · Kennwort · Shared Secret · Gruppenname · MyFRITZ!-Adresse; dafür entfällt der graue Kasten in Schritt 2 zugunsten der einen Zeile aus k4b („System › FRITZ!Box-Benutzer › VPN“). Hinweis in 4d: „Bleibt im Schlüsselbund dieses iPhones.“
Abnahme: Jeder Begriff aus 4b steht wortgleich in 4c/4d; in k4d ist der Hinweis vollständig lesbar.

**Heimtunnel-D4 · 6-profil.** Stört: Sieben graue Zeilen unter „Auto-Schutz“; die wichtige Ausnahme (Zuhause antwortet nicht = Internet ohne Tunnel) geht unter.
Lösung: Nur zwei Sätze, 15 pt: „Startet in jedem fremden WLAN von selbst.“ (#5F6870) und „Antwortet dein Zuhause nicht, surfst du ohne Tunnel – außer mit Notbremse.“ (#16191D). Rest hinter „Wann greift er nicht? ›“. Notbremse rückt direkt unter Auto-Schutz.
Abnahme: Höchstens drei Textzeilen unter dem Schalter (ohne den Link); Notbremse ist die nächste Zeile.

**Heimtunnel-D5 · k10f-gescheitert-, 10c-bezahlseite-groesste-schrift.** Stört: „WLAN-Prüfung“ ist in beiden waagrecht durchgeschnitten; in 10c fehlt „Gratis bleiben“ im ersten Blick.
Lösung: k10f: Tunnelbild 56 pt hoch, fest unten nur der Hauptknopf; „Zugang prüfen“, danach „WLAN-Prüfung“ in den Rollbereich, Abstand so, dass keine Zeile angeschnitten endet. 10c: „Gratis bleiben“ (17 pt, 44 pt Tippfläche) fest unter den Kaufknopf, „Bleibt gratis“ beginnt erst nach dem Rollen.
Abnahme: Keine halbe Textzeile über dem Knopf; „Gratis bleiben“ ist in 10c ohne Rollen sichtbar.

**Heimtunnel-D6 · Markenzeichen „Licht im Fenster“ · 1c, 1b, 3b, Sperrbildschirm.** Stört: Das schönste Detail, das gelbe Fenster im Haus, misst in 1b nur rund 12 pt und wird leicht übersehen.
Lösung: Haus in 1b von rund 36 auf 48 pt, Fenster 20 pt, #FFC23D; die Rohröffnung rechts entsprechend 72 pt breit. Beim Verbinden wächst das Rohr von links; berührt es das Haus, geht das Licht in 0,4 s an, mit leichtem Tippgefühl; beim Trennen geht es aus. Dasselbe Haus als Live-Anzeige auf Sperrbildschirm und Dynamic Island: Licht an = Tunnel steht, immer mit Wort daneben. Gelb kommt sonst nirgends vor.
Abnahme: Auf 1b fällt das leuchtende Fenster in Blattgröße sofort auf; ein neues Bild vom Sperrbildschirm zeigt Haus, Licht und „42 Min.“.

### Prüfer 2
Grundlage: Blatt, 35 Einzelbilder in voller Größe (hell, dunkel, kleines Gerät, größte Schrift, Polnisch), Vergleichsblätter start-1 und start-2.

| Leicht/modern | Menschlich | Eigenständig | Klarheit | Handwerk |
|---|---|---|---|---|
| 8 | 9 | 9 | 8 | 8 |

- **Leicht 8:** Der Hauptbildschirm ist vorbildlich ruhig. `6-profil` beginnt aber mit sieben Zeilen grauem Fließtext, `4b-einrichten` ist bis an den Knopf gefüllt.
- **Menschlich 9:** Der Tunnel zeigt den echten Zustand (dicht, leck, gerissen, Tür), das Fenster leuchtet erst bei Verbindung. Keine Kartenstapel.
- **Eigenständig 9:** Keine andere App des Hauses hat ein solches Bild. Es trägt auch Tagebuch und Bezahlseite.
- **Klarheit 8:** Start und Verbunden sind sofort klar. In `1j-notbremse-hotel` ist der einzige Ausweg im Hotel nur ein kleiner Textlink, der schwarze Knopf hilft dort nicht.
- **Handwerk 8:** Im Tagebuch widersprechen sich Balken, Summe und Liste (`5-tagebuch`, `8c-tagebuch-dunkel`). Sonst sauber, auch dunkel und auf Polnisch.

#### Aufgaben nach Wirkung
**Heimtunnel-D1 · 5-tagebuch, 8c-tagebuch-dunkel – Balken, Summe und Liste stimmen nicht überein**
- Stört: „Heute 2:15 Std.“, der Balken zeigt aber drei grüne Stücke. Das Stück ab 0:00 fehlt in Summe und Liste. Gestern hat ein rotes Leck, aber keinen Eintrag dazu. In 8c wirken 10 Minuten (00:05–00:15) so lang wie gut 2 Stunden.
- Lösung: Verbindungen über Mitternacht am Tageswechsel teilen; jeder Teil zählt in Summe und Liste seines Tages (heute „0:00 – 2:26 · ÖBB Railjet · seit gestern“). Stücke maßstäblich zeichnen, Mindestbreite 6 pt. Unter 16 pt Breite nur ein gefüllter Strich mit 3 pt Radius, #5AA10F oder #D32F2F, ohne Ellipse, Leck und Punkte. Jedes rote Stück bekommt eine Zeile „ohne Tunnel“.
- Abnahme: Je Tag gleich viele Balkenstücke wie Zeilen; Summe = Addition der grünen Zeilen; 10 Minuten sind ein schmaler Strich.

**Heimtunnel-D2 · 4c-adresse, 4d-zugang, 4e-name – Markenzeichen: Du baust deinen Tunnel (macht die App außergewöhnlich)**
- Stört: Ausgerechnet beim Einrichten steht eine übliche Nummernleiste mit Kreisen; der Tunnel fehlt.
- Lösung: Nummernkreise, senkrechte Linie, „x von 4 erledigt“ und die Vorschau kommender Schritte entfallen. Unter dem Titel liegt der Tunnel über die volle Breite, 56 pt hoch, links iPhone, rechts Haus. Vier gleich lange Abschnitte: fertig = Linie #16181C 2 pt, Füllung #EFF3F7; offen = gestrichelt #9AA3AB. Bei jedem „Weiter“ wächst er in 0,4 s um einen Abschnitt. Nach „Fertig“ wird er grün (#5AA10F, Füllung #EDF6E3), das Fenster leuchtet #F5B82E. Darunter „Schritt 3 von 4“ in 13 pt #5B636B, dann Frage in 22 pt halbfett und Felder linksbündig am Rand. Bei „Bewegung reduzieren“ ohne Animation.
- Abnahme: 4c zeigt 1, 4d 2, 4e 3 fertige Abschnitte; keine Nummernkreise mehr; auf `k4d` sind drei Felder und der ganze Hinweis über dem Knopf sichtbar.

**Heimtunnel-D3 · 1j-notbremse-hotel – der rettende Schritt ist der schwächste**
- Stört: Das Internet ist angehalten, aber der schwarze Knopf „Nochmal versuchen“ kann vor der Hotel-Anmeldung nicht helfen. „Zur Notbremse“ sagt nicht, was passiert. Zwei Ursachen stehen an zwei Stellen.
- Lösung: Titel „Internet angehalten“ (34 pt leicht), darunter nur „Im Hotel-WLAN musst du dich zuerst anmelden.“ in 17 pt #16181C. Schwarzer Knopf „Notbremse 5 Min. aussetzen“, darunter Textlink „Nochmal versuchen“. Antippen zeigt vorher die Rückfrage „In dieser Zeit bist du ungeschützt“. Punktzeile und Router-Satz unter der WLAN-Prüfung entfallen.
- Abnahme: Ein Titel, ein Satz; der schwarze Knopf nennt die Pause samt Dauer; keine Router-Frage.

**Heimtunnel-D4 · 6-profil – graue Textwüste am Anfang**
- Stört: Sieben Zeilen Grau (rund 145 pt) unter „Auto-Schutz“; das Wichtigste (ohne Antwort von zu Hause kein Schutz) steht am Schluss.
- Lösung: Nur „Startet den Tunnel in fremden WLANs von selbst.“ in 15 pt #5B636B. Darunter Zeile „Wann er nicht greift ›“, 44 pt hoch, 15 pt #16181C; sie öffnet ein Blatt mit vier kurzen Zeilen: vertraute WLANs, Pause, Mobilfunk, Zuhause antwortet nicht. Notbremse-Text kürzen auf „Hält das Internet an, bis der Tunnel steht.“
- Abnahme: Höchstens zwei graue Zeilen unter Auto-Schutz; „Datenschutz & Hilfe“ steht mit mindestens 60 pt Luft über der Menüleiste.

**Heimtunnel-D5 · 4b-einrichten, k4b-einrichten – Nebenwege drängen sich um den Knopf**
- Stört: „Mit WireGuard einrichten“ klebt über dem Knopf und wirkt am kleinen Gerät angeschnitten; „Keine FRITZ!Box? …“ steht darunter. Zwei Auswege an zwei Orten, beide mit Fachwort.
- Lösung: Beide durch einen Textlink unter dem Knopf ersetzen: „Anderer Router oder WireGuard“, 15 pt #5B636B, öffnet eine Auswahl mit zwei Zeilen. Den grauen Kasten auch am großen Gerät durch die Pfadzeile aus k4b ersetzen („System › FRITZ!Box-Benutzer › VPN“).
- Abnahme: Zwischen Schritt 3 und Knopf mindestens 24 pt leer; genau ein Textlink darunter; kein grauer Kasten.

**Heimtunnel-D6 · 2-wlan-pruefung – Text erklärt den Knopf**
- Stört: Drei Zeilen „Nächster Schritt: Tippe auf …“ beschreiben den Knopf, der ohnehin unten steht.
- Lösung: Ersetzen durch „Bank und E-Mail erst öffnen, wenn der Tunnel steht.“ in 17 pt #16181C. Die Zeile „Offenes WLAN, kein Kennwort“ halbfett setzen, die übrigen normal.
- Abnahme: Höchstens zwei Zeilen Text; das Wort „Tippe“ kommt nicht vor; der rote Befund fällt zuerst auf.

### Prüfer 3
Geöffnet in voller Größe: 36 Bilder (hell, dunkel, größte Schrift, Polnisch, kleines iPhone). Maße in pt, Einzelbilder etwa 1:1.

| Leicht/modern | Menschlich statt KI | Eigenständig | Klarheit | Handwerk |
|---|---|---|---|---|
| 9 | 9 | 9 | 8 | 8 |

- Leicht 9: weißer Grund, eine Zeichnung, ein Hauptknopf, dünne große Zeilen. Kein Kasten zu viel.
- Menschlich 9: Bruchkante, Tür und leuchtendes Fenster sind eine eigene Bildsprache, kein Baukasten.
- Eigenständig 9: Die Tunnelröhre trägt Start, Bezahlseite und Tagebuch; keine andere App des Hauses sieht so aus.
- Klarheit 8: Der Start sitzt in 2 Sekunden. `4b-einrichten` nimmt jedoch ungefragt eine FRITZ!Box an und zeigt drei Textblöcke auf einmal; `6-profil` erklärt den Auto-Schutz in 7 grauen Zeilen.
- Handwerk 8: In `5-tagebuch` widersprechen sich Summe, Balken und Einträge; in `4b`/`k4b` klebt eine Textzeile am Hauptknopf; die untere Hälfte von `1-start` ist lose verteilt.

#### Aufgaben nach Wirkung

**Heimtunnel-D1 · `5-tagebuch`: Balken und Zahlen passen nicht zusammen** · **Stört:** „Heute 2:15 Std.“, der Balken zeigt aber drei grüne Stücke, auch 0:00–2:26, das in der Liste erst unter „Gestern“ steht. „Gestern“ hat ein rotes Stück ohne Eintrag darunter, „Dienstag“ heißt „ohne Tunnel“ und zeigt Grün. **Lösung:** Jede Sitzung an Mitternacht teilen und je Tag Summe, Balken und Liste aus denselben Teilen bilden. Fortsetzung als eigene Zeile „0:00 – 02:26 · ÖBB Railjet · seit gestern“. Bei gemischten Tagen rechts die Tunnelzeit in #5B6470, darunter „10 Min. ohne Tunnel“ in #D32F2F, 13 pt; nur „ohne Tunnel“, wenn es kein grünes Stück gibt.
Abnahme: Je Tag gleich viele Stücke wie Einträge; Summe der grünen Zeilen = große Zahl (hier 4:41 Std.).

**Heimtunnel-D2 · `4b-einrichten`, `k4b-einrichten`: Weiche fehlt, Zeile klebt am Knopf** · **Stört:** Wer keine FRITZ!Box hat, findet seinen Weg erst ganz unten; „Mit WireGuard einrichten“ steht rund 20 pt über dem Knopf und wirkt halb verdeckt. **Lösung:** Davor ein Bildschirm „Was steht bei dir zu Hause?“ (34 pt, dünn) mit drei Zeilen je 64 pt, Trennlinie #E6E9ED, Pfeil rechts: „FRITZ!Box“, „WireGuard“, „Eigener Server (IKEv2)“. In 4b beide Verweise streichen; Schritt 3 als Liste mit vier kurzen Zeilen: Konto, Gruppenname, Shared Secret, MyFRITZ!-Adresse.
Abnahme: 4b zeigt nur drei Schritte und „Daten eintragen“; über dem Knopf mindestens 24 pt frei, auch auf dem kleinen iPhone.

**Heimtunnel-D3 · `6-profil`: Textwüste unter dem ersten Schalter** · **Stört:** 7 graue Zeilen mit fünf Ausnahmen; niemand liest das, dabei steckt darin die wichtigste Warnung. **Lösung:** Eine Zeile „Startet den Tunnel in fremden WLANs von selbst.“ (15 pt, #5B6470), darunter „Antwortet dein Zuhause nicht, bist du ungeschützt.“ (15 pt, #16191D). Der Rest hinter „Wann greift er nicht? ›“ (44 pt hoch). Notbremse direkt unter Auto-Schutz, mit einer Zeile: „Hält das Internet an, bis der Tunnel steht.“
Abnahme: Höchstens 4 Textzeilen vor der ersten Trennlinie; die Notbremse ist die zweite Zeile der Seite.

**Heimtunnel-D4 · `1-start`, `1c`, `1f`, `1g`: „WLAN-Prüfung“ schwimmt im Leeren** · **Stört:** Rund 85 pt Leere darüber, 90 pt darunter, die Zeile gehört zu nichts. Der Knopf ragt 4 pt über die Textkante (16 statt 21), auf `7-bezahlseite` auch der Preis. **Lösung:** Zeile fest 16 pt über den Hauptknopf setzen, 52 pt hoch, mit Ergebnis: „WLAN-Prüfung“ links, „offen, kein Kennwort ›“ rechts in #5B6470. Röhre von 155 auf 180 pt Höhe. Alle Knöpfe, Preis und Fußzeilen auf 21 pt Seitenrand.
Abnahme: Nur noch eine freie Fläche unter der Röhre; Titel, Röhre, Zeile und Knopf beginnen auf derselben Linie.

**Heimtunnel-D5 · Markenzeichen: das Licht zu Hause (`1c-verbindet`, `1b-verbunden`)** · **Stört:** Der schönste Einfall, das gelbe Fenster, ist nur rund 12 pt groß und geht unter; der Moment des Ankommens bleibt unbemerkt. **Lösung:** Haus von 34 auf 48 pt, Fenster 18 pt in #FFC233. Beim Verbinden wächst die Röhre von links; trifft sie das Haus, geht das Fenster in 0,4 s an, ein kurzer Tastimpuls, dann werden die Linien grün. Verbunden: Hausöffnung flach in #FFF4D1 statt Weiß (dunkel #3A2F10), ohne Verlauf. Dasselbe Fenster als Punkt am Reiter „Zuhause“ und auf dem Sperrbildschirm. Bei „Bewegung reduzieren“ nur Farbwechsel.
Abnahme: Auf dem verkleinerten Blatt erkennt man „verbunden“ allein am leuchtenden Haus.

**Heimtunnel-D6 · `2-wlan-pruefung`: doppelte Anweisung** · **Stört:** Drei Zeilen erklären den Knopf, der auf derselben Seite steht; er heißt hier auch anders als auf dem Start. **Lösung:** Ersetzen durch „Bank und E-Mail erst öffnen, wenn der Tunnel steht.“ (17 pt, #16191D). Knopf auf beiden Seiten gleich: „Nach Hause tunneln“.
Abnahme: Höchstens zwei Textzeilen vor der Liste, kein Knopfname im Fließtext.


# Heimtunnel (Homevia) – Funktionsprüfung Runde 8, 26.12.
**Urteil: nicht bestanden.** I1 bis I6 sind behoben. Offen ist ein neuer mittlerer Punkt: Unter „Ich“ verspricht die Notbremse „Kein Internet, bis der Tunnel steht“, auch wenn nichts angehalten wird (J1). Dazu vier kleine.

**Stand:** cdf93bffe gegen 27dce64e5, darüber (98ddd8c5a) nur Fotos. Pfade ab `Apps/Heimtunnel/`, Ansichten in `Sources/Ansichten/`. Geprüft am Quelltext, an fünf Bildern und mit eigenem Nachbau, kein Gerät.

| Punkt | Ergebnis | Beleg |
|---|---|---|
| I1 Anmeldeseite | behoben: nur dieses WLAN ruht, Rückkehr nach jeder fertigen Prüfung | `AutoSchutzRegeln.swift:37-43`, `RootView.swift:104-120`, `Bedienung.swift:178-182` |
| I2 Netz messen | behoben, gemessen statt angenommen | `NetzArt.swift:9-36`, `WLANBewertung.swift:52-64` |
| I3 Falscher Fehler | behoben | `Versuchspause.swift:56-59`, `TunnelController.swift:486-489` |
| I4 Grenzen der Mitteilung | behoben, neuer Rest J3 | Bild 6b, `ProfilAnsicht.swift:238` |
| I5 Mitternacht | behoben; Nachbau mit 20.000 Fällen samt Zeitumstellung ohne Fehler | `Tagebuch.swift:23-44` |
| I6 Texte | behoben | – |

## Kommt der Schutz nach der Hotel-Anmeldung wieder?
- **Ja, sobald Homevia offen ist:** beim Zurückkommen, bei „Erneut prüfen“, bei Netzwechsel, spätestens nach 15 Minuten. Läuft schon eine Prüfung, misst sie noch einmal. Misslingt das Schreiben, bleibt es gemerkt. Nach dem Verlassen prüft die App noch etwa 20 Sekunden weiter.
- **Bleibt die App zu:** In anderen WLANs startet der Auto-Schutz weiter von selbst (nur ohne WLAN-Namen ruht er in jedem fremden WLAN mit Anmeldeseite). Die Notbremse bleibt überall aus. Das steht vor dem Tipp da, eine Erinnerung wird einmal angeboten. Mehr lässt iOS nicht zu.

## Mittel
**J1 „Notbremse: Kein Internet, bis der Tunnel steht“ stimmt oft nicht** · `ProfilAnsicht.swift:104`, Text `profile.killswitch.one`, neu in dieser Runde
- **Ursache:** Angehalten wird nur, wenn der Auto-Schutz an ist und hier greift. Der Schalter lässt sich aber auch ohne Auto-Schutz einschalten, die Zeile Mobilfunk darunter ist dann gesperrt, die Notbremse nicht. Der alte Satz („Hilft, Verbindungen am Tunnel vorbei zu verhindern, solange er aufgebaut wird oder abreißt“) war richtig.
- **Ablauf 1:** Plus, Auto-Schutz aus, Notbremse an, ins offene WLAN. Kein Tunnel, das Internet läuft frei. Unter „Ich“ steht „Kein Internet, bis der Tunnel steht“, ohne Einschränkung.
- **Ablauf 2:** dasselbe mit WireGuard, von Hand verbunden, das Zuhause fällt aus. Nach etwa einer Minute gibt die Erweiterung das Internet frei, und wegen der Notbremse kommt nicht einmal die Mitteilung (`Ausfallmeldung.swift:49`).
- Auch in der Pause, im vertrauten WLAN und im Mobilfunk (Vorgabe) hält nichts an. „Antwortet dein Zuhause nicht, hält die Notbremse das Internet an“ (`:70`) steht auch in der Pause da. „Unterwegs“ sagt in all diesen Fällen das Richtige; der Kombinationen-Test prüft nur diese Seite.
- **Lösung:** Notbremse wie Mobilfunk sperren, solange der Auto-Schutz aus ist, mit „Wirkt nur mit Auto-Schutz“. Zeile: „Hält das Internet an, wo der Auto-Schutz greift“. In der Pause den Satz aus `:70` ersetzen. Test: Zeile gegen `angehalten` für alle Auto-Stände.

## Klein
- **J2 Zu viel versprochene Rückkehr** · `profile.killswitch.rests`: „… nach 15 Minuten auf jeden Fall“. Bei geschlossener App stimmt das nicht, dann erst beim nächsten Öffnen (alle 8 Sprachen). `limit.pause.sub`: „So lange, wie du es wählst“; auch die Pause endet erst, wenn man die App öffnet, ohne Zeitwahl erst mit dem nächsten Verbinden. `limit.portal.sub` nennt nicht, dass die Notbremse überall ruht. · Lösung: „spätestens nach 15 Minuten, sobald du Homevia öffnest“; „Bis du nach Ablauf Homevia öffnest“; mit Notbremse eigener Satz.
- **J3 „Bescheid, wenn der Schutz endet“ neben der Notbremse** · `ProfilAnsicht.swift:163`, Bild 6a. Beide Schalter sind an, mit Notbremse kommt aber nie eine Mitteilung. Der Hinweis „Nicht mit Notbremse“ stand bisher in der Zeile, jetzt nur unter „Datenschutz & Hilfe“. Gibt die Erweiterung im Mobilfunk frei, surft man ohne Schutz und ohne Bescheid. · Lösung: Hinweis zurück in die Zeile; Mitteilung nur unterdrücken, wo wirklich angehalten wird.
- **J4 Altes WLAN bis zur neuen Prüfung** · `WLANBewertung.swift:67-71`, `AppDaten.swift:178-182`. Wechsel von WLAN zu WLAN: Name und Urteil des vorigen bleiben stehen, bis die Prüfung fertig ist (bis etwa 8 Sekunden, bei hängender Namenssuche länger). Wer die App im Café öffnet, liest so lange „Vertrautes WLAN – hier ist kein Tunnel nötig“. Älter als diese Runde; laut Baubericht behoben, das gilt nur für andere Netzarten. · Lösung: bei neuer Netz-Kennung auch hier Name und Sicherheit auf „unbekannt“ setzen.
- **J5 „Dein Verkehr läuft über …“ nach wieder eingeschalteter Notbremse** · `StartAnsicht.swift:181-184`. Steht beim Zurückschreiben schon ein Tunnel (iOS-VPN, anderes WLAN), begann er ohne Notbremse. Die App liest nur die Einstellung und sagt sofort „geschützt“. Ob iOS sie auf den laufenden Tunnel anwendet, ist nicht belegt. Dasselbe beim Umlegen des Schalters. · Lösung: beim iOS-VPN erst nach einer neuen Verbindung „belegt“, bis dahin „Der Tunnel steht“.

## Neue Oberfläche
- Eigene Liste der Knöpfe aus 27dce64e5 gezogen und verfolgt: Start, Prüfung, Zuhause, Einrichten, Tagebuch, Ich, Bezahlseite. Nichts verloren, alles verdrahtet. „Trennen“ bei angehaltenem Internet geht über den Reiter Zuhause (`ZuhauseAnsicht.swift:244`), solange iOS gerade verbindet; dazwischen gab es ihn auch vorher nicht.
- Keine wichtige Anzeige hängt an einer Bewegung. Nur die Beispiel-Röhre der Bezahlseite wird beim Erscheinen grün, sie ist als Beispiel beschriftet.
- Alte Daten lesbar: Ablage unverändert, neue Felder freiwillig. Grün gibt es weiter nur bei stehendem Tunnel.

## Tests
- Lauf 51797018855 selbst gelesen: grün, 191 Tests, 0 Fehler. Prüfstand a6f21688f: Packages gleich, App-Ordner gleich bis auf Fotoliste und eine Foto-Hilfe in `HeimtunnelApp.swift`. Kern-Tests übersprungen, Kern unverändert. Lauf 51732700704 ist grün.
- 153 → 191: 38 neu, einer umbenannt (`testAnmeldungUndPauseSindZweiDinge`), keiner weggefallen. Geänderte Erwartungen folgen aus I1 oder dem Entwurf; lockerer ist nur die Luft um Haus und Tür.
- `check_strings.py`: Übersetzungen OK. Lücke: Sätze unter „Ich“ und im Blatt „Wann greift er nicht?“ werden nicht gegen die Wirklichkeit geprüft.

**Nur am Gerät:** ob iOS die Prüfseiten-Regel so auswertet; Notbremse aus und wieder an; Hotel-WLAN bei eingeschaltetem Mobilfunk: Leitet iOS vor der Anmeldung über Mobilfunk, hält die App das WLAN für verlassen und schaltet die Notbremse womöglich nach Sekunden wieder ein (`AnmeldeAusnahme.swift:32`; Abhilfe: nicht beenden, solange `NEHotspotNetwork` noch dieses WLAN nennt).

## Design Runde 8 (Mittel 9/9/9/9/8)

### Prüfer 1
| leicht/modern | menschlich | eigenständig | Klarheit | Handwerk |
|---|---|---|---|---|
| 9 | 9 | 9 | 8 | 8 |

Begründung: Der gezeichnete Tunnel ist Name, Zustand und Fortschritt in einem; er trägt Start, Einrichtung, Tagebuch und Bezahlseite. Dunkel und größte Schrift stimmen.
Klarheit 8: „Der Tunnel startet gleich von selbst“ steht grau über dem großen schwarzen Knopf „Jetzt nach Hause tunneln“ (1-start, 12-lange-namen). Muss ich tippen oder warten?
Handwerk 8: Unter dem Tunnel bleiben rund 180 pt leer, die Namen darunter sind mit etwa 13 pt das Kleinste auf dem Bild (1-start, 1b-verbunden).

#### Aufgaben nach Wirkung

**Heimtunnel-D1 · 1-start, 8-start-dunkel, k1-start, 10-start-groesste-schrift: warten oder tippen?**
Stört: Text und Knopf widersprechen sich, der wichtige Satz ist grau.
Lösung: Bei Auto-Schutz an: Zeile unter dem Titel „Startet gleich von selbst“ in 17 pt halbfett #14171A, Café-Name nur noch unter dem Tunnel. Knopf wird umrandet (1,5 pt #14171A, weißer Grund) mit „Sofort starten“. Der schwarze Knopf „Jetzt nach Hause tunneln“ bleibt nur bei Auto-Schutz aus.
Abnahme: Bei „Auto-Schutz an“ kein schwarzer Knopf; der Satz ist nach dem Titel das Auffälligste.

**Heimtunnel-D2 · 1-start, 1b-verbunden, 1l-mobilfunk: tote Fläche, kleine Namen**
Stört: Der Tunnel hängt oben, darunter klafft Leere bis zur Zeile „WLAN-Prüfung“.
Lösung: Tunnel von 200 auf 250 pt Höhe, senkrecht mittig zwischen Untertitel und Trennlinie. Namen 15 pt halbfett, 12 pt unter dem Tunnel. Telefon und Haus im Verhältnis mitwachsen lassen (Haus 66 pt). Auf dem kleinen iPhone 180 pt.
Abnahme: Abstand über und unter dem Tunnel unterscheidet sich höchstens um 24 pt; kein Leerraum über 90 pt.

**Heimtunnel-D3 · 1c-verbindet, 1b-verbunden: Ankommen als Markenzeichen**
Außergewöhnlich: Der Moment „zu Hause angekommen“ ist der Kern der App und bisher nur ein Farbwechsel.
Lösung: Beim Verbinden wächst der Tunnel vom Telefon zum Haus (echter Fortschritt, nicht Zeit). Berührt er das Haus, geht das Fenster in #FBBF24 an, ein Lichtschein #FEF3C7 füllt genau die rechte Öffnung und bleibt, solange der Tunnel steht. Erst dann wird die Röhre grün. Beim Trennen geht zuerst das Licht aus. Gleiches Fenster als Bild in der Live-Aktivität. Bei „Bewegung reduzieren“ nur Endbild.
Abnahme: Drei Standbilder (halb gebaut, Licht an, grün); auf 1b ist die rechte Öffnung hellgelb, die linke weiß.

**Heimtunnel-D4 · 4b-fritzbox-vorbereiten: schwerster Schritt als Textliste**
Stört: Fünf Angaben und drei Menüwege in zwei Textgrößen; man verliert am Computer die Stelle.
Lösung: Schritte einzeln abhaken: links Kreis 28 pt mit Zahl, nach Antippen Haken #55A313 und Zeile auf eine Höhe von 44 pt eingeklappt. Nur der offene Schritt zeigt Einzelheiten; der Menüweg darin 17 pt #14171A statt grau.
Abnahme: Im Bild ist genau ein Schritt aufgeklappt, erledigte sind einzeilig mit Haken.

**Heimtunnel-D5 · 3-zuhause: halber Bildschirm leer, Hinweis erklärt die Bedienung**
Stört: „Tippe auf ein Zuhause, um es als Ziel zu wählen“ ist nötig, weil die Liste nicht nach Auswahl aussieht.
Lösung: Beide Zuhause als gleich gebaute Zeilen von 88 pt mit Haus 44 pt und Name 20 pt; das gewählte mit Haken rechts und gelbem Fenster nur bei stehendem Tunnel. Hinweis und „Weitere Zuhause“ entfallen, Verbinden-Knopf an den unteren Rand wie auf 1-start.
Abnahme: Kein Erklärsatz, Haken beim Ziel, Knopf an derselben Stelle wie auf dem Startbild.

### Prüfer 2
Gesehen: Blatt + 19 Einzelbilder (hell, dunkel, kleines iPhone, größte Schrift, Einrichtung, Französisch).

| leicht/modern | menschlich | eigenständig | Klarheit | Handwerk |
|---|---|---|---|---|
| 9 | 9 | 9 | 9 | 8 |

- Handwerk 8: Auf 1-start, 1b-verbunden und 1e-ohne-zuhause klafft zwischen Zeichnung und „WLAN-Prüfung“ ein Loch von rund 180 pt; die Zeichnung klebt oben, der Bildschirm wirkt halb leer.
- Stark: Die Röhre zeigt jeden Zustand ohne Worte, das Fenster leuchtet, wenn man daheim ankommt; auch Einrichtung und Tagebuch nutzen sie.

#### Aufgaben nach Wirkung

**Heimtunnel-D1 – 1-start, 1b, 1c, 1e, 8, 8b**
Stört: Tote Fläche unter der Zeichnung.
Lösung: Röhre 260 pt statt 200 pt hoch, Ellipsen im gleichen Verhältnis, Telefon und Haus 1,3-fach; Zeichnung samt Beschriftung mittig zwischen Text und WLAN-Zeile. Kleines iPhone: 190 pt hoch.
Abnahme: Abstand über und unter der Zeichnung unterscheidet sich höchstens um 12 pt, keiner ist größer als 80 pt.

**Heimtunnel-D2 (Markenzeichen) – 1c-verbindet, 1b-verbunden**
Stört: Der schönste Moment, das Ankommen zu Hause, ist nur ein Farbwechsel.
Lösung: Beim Verbinden wächst die Röhre vom iPhone zum Haus; berührt sie es, läuft ein Punkt hindurch, dann geht das Fenster an (#F5B93A) und wirft 0,6 s lang einen Lichtkegel von 60 pt Länge, 18 % Deckkraft, in die Röhre; ein kurzer leichter Tastschlag. Im Ruhezustand bleibt ein Lichtschein von 24 pt. Kein Lichtschein in allen anderen Zuständen; bei „Bewegung reduzieren“ sofort das Endbild.
Abnahme: 1b zeigt am Haus warmes Licht in der Röhre; 1-start und 1d haben dunkle Fenster.

**Heimtunnel-D3 – 1-start, 1b, k1-start**
Stört: Drei gleich gewichtete 13-pt-Wörter; das mittlere rückt dicht an „FRITZ!Box Wien“ (k1: 20 pt Luft) und erklärt nicht, dass es das WLAN ist.
Lösung: WLAN-Namen aus der Reihe nehmen und 15 pt #5B6270 mit WLAN-Zeichen mittig in die Röhre setzen, 28 pt über die Unterkante. Unten bleiben nur „iPhone“ und „FRITZ!Box Wien ›“, je 15 pt, mittig unter ihrer Ellipse, am Rand bündig.
Abnahme: Unten stehen zwei Beschriftungen; das WLAN steht im Tunnel und berührt keinen Punkt.

**Heimtunnel-D4 – 1i-bescheid**
Stört: Drei Knöpfe übereinander, „Trennen“ ist der auffälligste, obwohl eine Frage gestellt wird.
Lösung: „Ja, gern“ schwarz #15181C mit weißer Schrift, „Nein“ grau #EAEDF2; „Trennen“ solange als Textzeile 17 pt ohne Rahmen.
Abnahme: Nur ein kräftiger Knopf auf dem Bild, er beantwortet die Frage.

**Heimtunnel-D5 – 4b-fritzbox-vorbereiten**
Stört: Punkt 3 ist eine Liste aus sechs Zeilen, „Shared Secret · Gruppenname“ versteht kein Laie.
Lösung: Drei Zeilen mit leerem Kreis 22 pt zum Abhaken: „MyFRITZ!-Adresse“, „Benutzer und Kennwort“, „Geheimer Schlüssel (Shared Secret)“, darunter je der Weg in 15 pt. Gruppenname entfällt hier, er wird in 4d ohnehin vom Konto übernommen.
Abnahme: Drei abhakbare Zeilen, das Wort Gruppenname fehlt auf diesem Bild.

**Heimtunnel-D6 – 3-zuhause**
Stört: Untere Hälfte leer, das Zuhause ist nur Text mit kleinem Zeichen.
Lösung: Haus 120 pt hoch, mittig über „FRITZ!Box Wien“, Fenster dunkel, bei Verbindung #F5B93A; technische Adresse nur unter „Bearbeiten“.
Abnahme: Großes Haus als Blickfang; „myfritz.net“ steht nicht mehr auf der Seite.

### Prüfer 3
Leicht/modern 9 · Menschlich 9 · Eigenständig 9 · Klarheit 9 · Handwerk 8

Gesehen: Blatt plus 18 Einzelbilder (hell, dunkel, kleines iPhone "k", größte Schrift, Einrichten, Tagebuch, Ich, Bezahlseite).

Begründung unter 9
- Handwerk 8: Auf dem Startbild klafft zwischen Tunnel und "WLAN-Prüfung" ein Loch von rund 180 pt, während die Ortsnamen direkt darüber nur etwa 13 pt klein sind (1-start, 1b-verbunden, 1l-mobilfunk). Das Bild wirkt oben voll, in der Mitte vergessen.

Stark, bitte nicht anfassen: Der Tunnel erzählt jeden Zustand ohne Text (undicht, gerissen, Schranke, Pause, Licht im Haus). Er trägt auch Einrichten, Tagebuch und Bezahlseite.

#### Aufgaben nach Wirkung
**Heimtunnel-D1 · 1-start, 1b bis 1m (großes iPhone)** – Totes Loch unter dem Tunnel.
Lösung: Freie Höhe nutzen: Tunnelhöhe von rund 193 auf 240 pt, Ellipsenbreite 80 auf 96 pt, Handy- und Haussymbol um 20 % größer. Rest gleichmäßig verteilen: Abstand Text–Tunnel und Beschriftung–Trennlinie höchstens 72 pt. Kleines iPhone unverändert.
Abnahme: Auf 1-start ist keine leere Fläche höher als 80 pt.

**Heimtunnel-D2 · gleiche Bilder** – Ortsnamen unter dem Tunnel sind die wichtigste Auskunft und zugleich die kleinste Schrift.
Lösung: Netzname und Zuhause 15 pt Semibold #15181C, "iPhone" 15 pt Regular #5B636B; 10 pt Abstand zum Tunnel. Lange Namen zweizeilig.
Abnahme: Beschriftung ist so groß wie "Auto-Schutz an" oben; 12-lange-namen bleibt ohne Überlappung.

**Heimtunnel-D3 · 1b-verbunden, 8b-verbunden-dunkel (Markenzeichen)** – Der stehende Tunnel ist ruhig, zeigt aber nicht, dass er gerade arbeitet.
Lösung: Die vier Punkte wandern langsam vom iPhone zum Haus (eine Strecke 2,4 s); beim Ankommen leuchtet das Fenster #FFC53D kurz heller. Beim Verbinden schiebt sich das Rohr einmal zum Haus, dann geht das Licht an, dazu ein leichter Tastimpuls. Bei "Bewegung reduzieren" Standbild wie heute.
Abnahme: Zwei Bilder im Abstand von 1 s zeigen versetzte Punkte; das Fenster ist nur bei stehendem Tunnel gelb.

**Heimtunnel-D4 · 3-zuhause** – Untere Bildhälfte leer; der Hauptknopf klebt mitten im Bild, auf allen anderen Bildern sitzt er unten.
Lösung: Knopf "Mit FRITZ!Box Wien verbinden" fest an den unteren Rand (16 pt über der Menüleiste). Haussymbol beim Ziel 50 auf 72 pt. Satz "Tippe auf ein Zuhause …" direkt unter "Weitere Zuhause" setzen.
Abnahme: Knopf liegt auf derselben Höhe wie in 1-start.

**Heimtunnel-D5 · 10-start-groesste-schrift, k10h-notbremse-hotel-groesste-schrift** – Bei großer Schrift verschwinden alle Namen am Tunnel; in k10h steht nirgends mehr, welches WLAN gemeint ist.
Lösung: Unter dem Tunnel eine Zeile "Café Hawelka → FRITZ!Box Wien", 20 pt, bis zwei Zeilen; dafür entfällt in 10-start die Zeile "Zuhause".
Abnahme: Netzname ist in beiden Bildern lesbar.

**Heimtunnel-D6 · 5-tagebuch** – Die Fahrt 23:56–24:00 ragt als grüner Strich über das Rohrende, der rote Strich über den Rand; das sieht nach Zeichenfehler aus.
Lösung: Alle Marken innerhalb des Rohrs halten, Mindestbreite 6 pt, letzte Marke endet an der rechten Ellipse. "Ohne Tunnel" als roter Punkt 8 pt #D22F2F in der Rohrmitte.
Abnahme: Keine Marke überschreitet den Rohrumriss.


# Heimtunnel (Homevia) – Funktionsprüfung Runde 9, 26.12. (zweite)
**Urteil: BESTANDEN.** Kein schwerer, kein mittlerer Punkt offen. J1, J2, J5 behoben; von J3 und J4 bleibt je ein kleiner Rest. Fünf kleine Punkte (K1 bis K5).

**Stand:** 6a429ab71 (Kopf daa6bfa0d, darüber nur Fotos) gegen cdf93bffe. Pfade ab `Apps/Heimtunnel/`, Ansichten in `Sources/Ansichten/`. Geprüft am Quelltext, an sieben Bildern und mit eigenem Nachbau, kein Gerät.

| Punkt | Ergebnis | Beleg |
|---|---|---|
| J1 Notbremse | behoben: gesperrt ohne Auto-Schutz, eigene Sätze für Pause, Anmeldung, nur Heimnetz | `StartLage.swift:161-172`, `ProfilAnsicht.swift:105`, Bilder 6a, 6c, 6d |
| J2 Rückkehr | behoben, deckt sich mit dem Ablauf | `profile.killswitch.rests`, `limit.pause.sub`, `limit.portal.sub.brake` |
| J3 Bescheid | behoben, Rest K1 | `Ausfallmeldung.swift:53-60` |
| J4 Altes WLAN | behoben bei anderem Router, Rest K4 | `NetzKennung.swift:20-22` |
| J5 „läuft über …“ | behoben | `TunnelController.swift:590-595` |

## Zustände gegen die iOS-Regeln (eigener Nachbau, 7.168 Lagen)
| Lage | iOS tut | App sagt | Stimmt |
|---|---|---|---|
| Fremdes WLAN, Auto-Schutz an | verbindet; mit Notbremse angehalten | „startet gleich“ oder „Internet angehalten“ | ja |
| Auto-Schutz aus, von Hand verbunden | hält nach dem Ende nichts an | „Hält das Internet nur mit Auto-Schutz an“ | ja |
| Pause / vertraut / Mobilfunk (Vorgabe) / Kabel | startet und hält nichts | „pausiert“ / „vertraut“ / „gilt nur im WLAN“ / „nicht am Kabel“ | ja |
| Anmeldeseite, Notbremse ruht | nichts hält an, überall | „Ohne Schutz, Notbremse ausgesetzt“ | ja |
| Nur Heimnetz | Notbremse nie gesetzt | „Für dieses Zuhause aus“ | ja |
| iOS hat das Schreiben abgelehnt | behält die alten Regeln | Auto-Schutz und Notbremse richtig, Rest nicht | K2 |

Liegt bei iOS dasselbe wie in der App, fand der Nachbau keinen falschen Satz, weder zu viel noch zu wenig Schutz. IKEv2/IPSec und WireGuard haben dieselben Regeln. Bezahlseite und Hilfe versprechen nicht mehr als das. Kurzbefehle gibt es in der App nicht.

## Klein
- **K1 Mitteilung kennt nur die Schalter vom Start des Tunnels** · `PacketTunnelProvider.swift:61-71, 217-222`. Ablauf: WireGuard, Notbremse und Auto-Schutz an, Tunnel steht. Unter „Ich“ Auto-Schutz ausschalten, später fällt das Zuhause aus: Das Internet wird frei, die Mitteilung bleibt aus, obwohl die Zeile sie zusagt. Umgekehrt (Notbremse erst bei stehendem Tunnel eingeschaltet) kann sie „ohne Schutz“ melden, obwohl angehalten ist. Ebenso beim Mobilfunk-Schalter. Alte Einträge ohne `auchMobilfunk` gelten als „hält auch im Mobilfunk an“, bis die App neu schreibt. Außerdem still: Im WLAN angehalten, dann hinaus in den freien Mobilfunk. · Lösung: Die App legt die drei Schalter nach jedem gelungenen Schreiben in die gemeinsame Ablage, die Erweiterung liest sie beim Aufgeben. Beim Öffnen fehlende Angaben nachtragen. Die letzte Grenze in `lost.row.help` nennen.
- **K2 Schreiben bei iOS gescheitert** · `TunnelController.swift:270-277, 291-298`, `Bedienung.swift:161`.
  a) Scheitert beim „Trennen“ das Schreiben, liest die App ihre eigene, nicht gespeicherte Änderung und sagt „Gerade pausiert … nichts hält das Internet an“. iOS hat die Regeln aber noch.
  b) Scheitert das Schreiben beim Beenden der Pause, hält der zweite Tipp es für erledigt und zeigt „Auto-Schutz an“; bei iOS ist er aus. Erst das nächste Öffnen stellt es richtig.
  c) Kommt „Auch im Mobilfunk“ nicht an, steht dort „startet gleich“, und es bleibt so, weil niemand vergleicht. Bei WireGuard kann das auch durch zwei schnelle Schalter nacheinander entstehen (zwei Schreibvorgänge gleichzeitig, der zweite veraltet; am Gerät zu prüfen).
  · Lösung: nach jedem Fehler neu laden, dann erst lesen; Schreibvorgänge nacheinander; beim Öffnen die Regeln mit den Einstellungen vergleichen und bei Abweichung noch einmal schreiben.
- **K3 Rat nennt einen Knopf, den es nicht gibt (neu)** · `WLANAnsicht.swift:191-198`, Text `check.advice.tunnel`. Ablauf: Plus, Auto-Schutz an, fremdes WLAN mit Kennwort, WLAN-Prüfung öffnen. Dort steht „Nächster Schritt: Tippe auf ‚Nach Hause tunneln‘“, der Knopf heißt seit dieser Runde „Tunnel sofort starten“, und nötig ist der Tipp nicht. · Lösung: Wenn `startetVonSelbst`, stattdessen `start.auto.soon` zeigen.
- **K4 Gleiche Router-Adresse** · `RootView.swift:142-155`, `NetzKennung.swift:20`. Ablauf: App bleibt im Hintergrund, zu Hause und im Café gibt es 192.168.178.1. Beim Öffnen steht bis zum Ende der Prüfung (bis etwa 8 Sekunden) „Vertrautes WLAN – hier ist kein Tunnel nötig“. Liegt erkannter Mobilfunk dazwischen, tritt es nicht auf. Im Alltag gering: Der Auto-Schutz geht nach dem Namen des WLANs, nicht nach dem Router, und startet trotzdem. Heikel nur bei Auto-Schutz in der Pause oder aus. · Lösung: beim Öffnen und bei jedem Netzwechsel zuerst nur den WLAN-Namen holen (`aktuellesWLAN()`); weicht er ab oder fehlt er, sofort auf „unbekannt“.
- **K5 Häkchen wandern zum anderen Weg (neu)** · `EinrichtenAnsicht.swift:213-216, 223-229`. Ablauf: FRITZ!Box wählen, Schritt 1 und 2 abhaken, zurück, „Eigener Server“ wählen. „Server-Adresse“ und „Konto und Kennwort“ sind schon abgehakt und ihre Erklärung ist eingeklappt, weil beide Wege dieselben Merker „1“ und „2“ nutzen. · Lösung: Merker je Weg benennen, zum Beispiel „fritz1“ und „ike1“.

## Oberfläche und Neues
- **„Tunnel sofort starten“ nur mit Rand:** erscheint nur, wenn iOS von selbst verbindet und kein Fehler da ist. In allen Lagen, in denen man tippen muss (Auto-Schutz aus, Pause, vertraut, Mobilfunk, Kabel, Fehlversuch, angehalten, Netz noch unbekannt), ist der Knopf schwarz. Ausnahme nur bei K2 c.
- **Abhakliste:** Innerhalb eines Wegs merkt sie Häkchen richtig, auch bei Vor und Zurück; nach dem Schließen des Blatts sind sie weg. „Fertig“ sagt die App nie zu früh: „Daten eintragen“ geht immer, die Pflichtfelder werden danach geprüft.
- **Funktionen:** eigene Liste der Knöpfe aus cdf93bffe gezogen (Start, Prüfung, Zuhause, Einrichten, Tagebuch, Ich, Bezahlseite): alle da und verdrahtet, auch der Weg zum Zuhause bei größter Schrift. Keine Anzeige hängt an einer Bewegung. Gespeicherte Daten unverändert lesbar.

## Tests
- Lauf 51890444845 selbst gelesen: grün, **201 Tests, 0 Fehler**. Prüfstand 39e06c591: Packages gleich, App-Ordner gleich bis auf Fotoliste und Foto-Hilfe in `HeimtunnelApp.swift`. Kern-Tests übersprungen, Kern unverändert.
- 191 → 201: zehn neu, keiner weggefallen oder umbenannt. Geänderte Erwartungen folgen aus dem Entwurf (Größen, roter Punkt), keine Schutz-Erwartung gelockert. `check_strings.py`: Übersetzungen OK.
- Lücke: Die Kombinationen setzen voraus, dass iOS und App dieselben Schalter haben; genau dort liegen K1 und K2.

**Nur am Gerät:** Notbremse an, aus und während eines stehenden Tunnels; Mitteilung nach 60 Sekunden; Café mit demselben Adressbereich wie zu Hause: Sind Heimgeräte erreichbar, und gehen Namensabfragen an 192.168.178.1 wirklich durch den Tunnel?

## Design Runde 9 (Mittel 9/9/9/9/8)

### Prüfer 1
Gesehen: Blatt, zwei Vergleichsblätter, 47 Einzelbilder (hell, dunkel, kleines iPhone, größte Schrift, PL, FR).

| Leicht/modern | Menschlich statt KI | Eigenständig | Klarheit | Handwerk |
|---|---|---|---|---|
| 9 | 9 | 9 | 9 | 8 |

- **Leicht 9:** weißer Grund, feine Linien statt Kasten an Kasten, ein klarer Hauptknopf je Bildschirm.
- **Menschlich 9:** Die Tunnelzeichnung erzählt den Zustand (Riss, Tür, Sperre, leuchtendes Fenster). Kein Schmuck, kurze Sätze.
- **Eigenständig 9:** Keine andere App auf den Vergleichsblättern hat so ein Bild. Es trägt auch Einrichtung, Tagebuch und Bezahlseite.
- **Klarheit 9:** Zustand und nächster Schritt sind auf den Startbildern in zwei Sekunden klar. Kleine Stolperstellen: D2 bis D4.
- **Handwerk 8:** In `4g2-wireguard-tastatur` ist der Titel „Passt das so?“ oben angeschnitten, über dem Knopf scheint eine halbe Textzeile durch. `k4g2` zeigt die halbe Zeile ebenso, der Titel fehlt dort ganz. Sonst sauber, auch dunkel und in größter Schrift.

#### Aufgaben nach Wirkung

**Heimtunnel-D1 · `4g2-wireguard-tastatur`, `k4g2-wireguard-tastatur`** – Titel angeschnitten, Hinweis halb sichtbar.
Lösung: Bei offener Tastatur Tunnelbild, „Schritt 2 von 2“, die drei Angabenzeilen und den Hinweis „Gleich fragt das iPhone …“ ausblenden. Es bleiben: Titel (unverändert groß, 16 pt unter der Kopfzeile), 24 pt darunter „Name für dieses Zuhause“ mit Feld, dann der Knopf 12 pt über der Tastatur. Beim Schließen kommt alles zurück.
Abnahme: Auf beiden Geräten Titel, Feld und Knopf vollständig; keine angeschnittene oder blasse Zeile.

**Heimtunnel-D2 · `1i-bescheid`, `k10i-bescheid-groesste-schrift`** – Drei fast gleich starke Knöpfe; „Nein“ sitzt dicht über „Trennen“, Fehltipp beendet den Schutz.
Lösung: „Ja, gern“ und „Nein“ als reine Textknöpfe linksbündig nebeneinander, 17 pt halbfett, #15181B und #59636B, Tippfläche je 44 pt hoch, 24 pt Abstand; graue Flächen #E9EDF3 entfallen. Danach Trennlinie #E3E6E9 und 16 pt Luft bis „Trennen“. Dunkel: #F2F2F7 und #A5ABB0.
Abnahme: Nur „Trennen“ hat eine Knopfform; zwischen Frage und „Trennen“ liegt eine Linie.

**Heimtunnel-D3 · `4b-fritzbox-vorbereiten`, `4b2-abgehakt`, `k4b`** – Sechs Kreise für drei Schritte; Punkt 3 und seine drei Angaben sind doppelt abzuhaken.
Lösung: Kreis neben „Diese Angaben bereitlegen“ streichen. Sind alle drei Angaben abgehakt, werden „3“ und die Überschrift grau #59636B wie bei 1 und 2.
Abnahme: Fünf statt sechs Kreise, keiner in der Zeile „Diese Angaben bereitlegen“.

**Heimtunnel-D4 · `4d-zugang`, `k10l-zugang-groesste-schrift`** – In Schritt 1 heißt es „Geheimer Schlüssel (Shared Secret)“, hier nur „Shared Secret“.
Lösung: Feld „Geheimer Schlüssel“ nennen, darunter „Shared Secret“ in 13 pt #59636B (größte Schrift: mitwachsend). Zeile wächst auf etwa 64 pt, Werte bleiben in derselben Spalte.
Abnahme: „Geheimer Schlüssel“ steht wortgleich in Schritt 1 und 3.

**Heimtunnel-D5 · `1k-notbremse-ausgesetzt`, `1h-anmeldeseite`, je dunkel und klein** – Text sagt rot „ungeschützt“, das Bild zeigt eine ruhige, geschlossene schwarze Tür.
Lösung: Tür um etwa 20 Grad geöffnet zeichnen, Türkante und Türknauf in #D12F2F (dunkel #FF6B6B), ein roter Punkt mit 12 pt Durchmesser im Spalt. Rest der Zeichnung unverändert.
Abnahme: Ohne Text erkennbar: Tür offen, etwas dringt nach außen.

**Heimtunnel-D6 · Markenzeichen „Licht am Ende des Tunnels“ · `3b-zuhause-verbunden`, `8b`-Farben für dunkel** – Der Tunnel fehlt ausgerechnet im Bereich „Zuhause“; dort steht nur ein Haus-Symbol.
Lösung: Statt des Hauses links ein Blick durch den Tunnel nach vorn, volle Inhaltsbreite, 160 pt hoch: vier ineinanderliegende Ovale, Linie 2 pt #55A514, Füllung #EDF6E1, das innerste 72 pt breit in #FFF2C9 mit dem Haus und gelbem Fenster #FFC233. Getrennt (`3-zuhause`): Ovale gestrichelt #9AA1A8, ohne Füllung, Fenster dunkel. Beim Verbinden schließen sich die Ovale einmal von außen nach innen (0,8 s), zuletzt geht das Fenster an; bei „Bewegung reduzieren“ sofort Endbild. Auf kleinem iPhone und in größter Schrift 112 pt hoch. Name und Rest bleiben darunter.
Abnahme: Bild `3b` zeigt Ovale mit gelb erleuchtetem Haus in der Mitte, Bild `3` dieselben gestrichelt; Hauptknopf bleibt ohne Scrollen sichtbar.

### Prüfer 2
Gesehen: Blatt, Vergleichsblätter und rund 60 Einzelbilder (großes und kleines iPhone, dunkel, größte Schrift, DE/FR/NL/PL).

| Leicht/modern | Menschlich | Eigenständig | Klarheit | Handwerk |
|---|---|---|---|---|
| 9 | 9 | 9 | 9 | 8 |

- **Leicht 9:** weißer Grund, feine Linien, ein Hauptknopf, keine Karten. Dunkel ist gleich gut (k8b).
- **Menschlich 9:** Der gezeichnete Tunnel trägt jede Aussage (ganz, löchrig, gerissen, Tür, Sperre). Kein Baukasten-Eindruck.
- **Eigenständig 9:** Keine andere App auf den Vergleichsblättern hat dieses Bild. Tunnel, Fenster und Tagesröhre gehören zusammen.
- **Klarheit 9:** Lage, Folge und nächster Schritt sind sofort lesbar, auch in größter Schrift (k10f, k10h).
- **Handwerk 8:** Kennwort und Shared Secret nur als Punkte, kein Zeichen zum Anzeigen (k4d, k10l). Lange WLAN-Namen enden mit „…“ (k12).

#### Aufgaben nach Wirkung

**Heimtunnel-D1 – Geheime Felder prüfbar machen** (k4d-zugang, k10l-zugang-groesste-schrift)
Stört: Ein langer Schlüssel wird blind abgetippt; einen Tippfehler sieht man erst, wenn das Verbinden scheitert.
Lösung: rechts in „Kennwort“ und „Shared Secret“ ein Augen-Symbol, 20 pt, #5B626B (dunkel #A5ABB3), Tippfläche 44 × 44 pt, rechtsbündig am Rand. Antippen zeigt den Klartext in fester Zeichenbreite, 17 pt, bei Bedarf zweizeilig; beim Verlassen des Schritts wieder Punkte. Feld „Shared Secret“ heißt wie in Schritt 1 „Geheimer Schlüssel“, darunter 13 pt grau „Shared Secret“.
Abnahme: je ein Bild verdeckt und sichtbar; Auge in beiden Zeilen, gleicher Name wie in k4b, nichts abgeschnitten.

**Heimtunnel-D2 – Markenzeichen: „Licht an“ als Abschluss** (nach k4e-name und 4g-wireguard-gelesen)
Stört: Der Tunnel wächst über die Schritte, aber kein vorliegendes Bild zeigt, wie er ankommt. Der stärkste Moment fehlt.
Lösung: nach „Erlauben“ dasselbe Blatt ohne Formular. Tunnel 180 pt hoch, volle Breite, schließt in 0,6 s bis zum Haus; dann wird der Umriss grün #57A30F und das Fenster gelb #FFC02E, ein leichtes Tippen spürbar. Darüber 34 pt dünn „Dein Zuhause ist verbunden.“, darunter 17 pt „FRITZ!Box Wien“. Ein schwarzer Knopf „Fertig“, sonst nichts. Bei „Bewegung reduzieren“ sofort das Endbild. Nur nach echter Verbindung; sonst Tunnel schwarz, Fenster leer, „Dein Zuhause ist eingerichtet.“
Abnahme: neues Bild hell und dunkel: geschlossener Tunnel, leuchtendes Fenster, ein Satz, ein Knopf.

**Heimtunnel-D3 – Pause im Profil ehrlich und beendbar** (k6d-pause)
Stört: Beide Schalter stehen schwarz auf „an“, obwohl gerade nichts schützt. Beenden lässt sich die Pause hier nicht erkennbar.
Lösung: Pausentext kürzen auf „Pausiert. Gerade startet kein Tunnel von selbst.“ (15 pt, davor 8-pt-Punkt #D12D2D). Darunter Textknopf „Pause beenden“, 17 pt halbfett, 44 pt hoch. Solange die Pause läuft, beide Schalter in Grau #9AA1A9 statt Schwarz. „Wann greift er nicht?“ entfällt in diesem Zustand.
Abnahme: Pause ist ohne Lesen des Kleintexts erkennbar; „Pause beenden“ steht sichtbar im ersten Block.

**Heimtunnel-D4 – Lange WLAN-Namen vollständig** (k12-lange-namen)
Stört: „WIFIonICE-Gastzugang_Bi…“ bricht ab, obwohl darunter rund 45 pt frei sind.
Lösung: Passt ein Name nicht in zwei Zeilen, wechselt die Beschriftung auf zwei volle Zeilen: „WLAN“ und „Zuhause“ links grau 15 pt, Name rechts 17 pt halbfett, Zeilenhöhe 28 pt, Pfeil nur bei Zuhause. „iPhone“ entfällt dann.
Abnahme: k12 zeigt beide Namen ohne „…“; Knopf und Tunnelgröße unverändert.

**Heimtunnel-D5 – Haken ohne Doppelung** (k4b-fritzbox-vorbereiten, 8h-einrichten-dunkel)
Stört: Punkt 3 hat einen eigenen Kreis und darunter drei weitere; unklar, welcher zählt. Sechs Kreise wirken nach mehr Arbeit als nötig.
Lösung: Kreis bei „Diese Angaben bereitlegen“ entfällt; die 3 wird grau #5B626B, sobald alle drei Unterpunkte abgehakt sind.
Abnahme: fünf Kreise statt sechs; k4b2 zeigt bei Punkt 3 nur die Unterpunkte mit Haken.

### Prüfer 3
Gesehen: 64 Einzelbilder (Ersteinrichtung, Hauptzustände, Zuhause, Tagebuch, Ich, Bezahlseite; hell, dunkel, kleines iPhone, größte Schrift, PL/FR/NL, lange Namen), dann das Blatt und start-1/start-2.

| leicht/modern | menschlich | eigenständig | Klarheit | Handwerk |
|---|---|---|---|---|
| 9 | 9 | 9 | 8 | 9 |

- Leicht 9: weißer Grund, eine Zeichnung, feine Linien, ein Hauptknopf. Keine Karten, keine Verläufe.
- Menschlich 9: Der Tunnel erklärt jeden Zustand selbst (offen, im Bau, gerissen, verschlossen, Tür). Kurze, ehrliche Sätze.
- Eigenständig 9: Keine andere App auf start-1/start-2 hat dieses Bild. Es trägt auch Einrichtung, Tagebuch und Bezahlseite.
- Klarheit 8: Der Erststart schickt den Nutzer im Café in eine Einrichtung, die das Heimnetz verlangt (1e-ohne-zuhause, dann 4b-fritzbox-vorbereiten). Dieselbe Handlung heißt zudem dreimal anders (1-start, 1n-pause, 3-zuhause).
- Handwerk 9: Dunkel, kleines iPhone und größte Schrift sauber, nichts überlappt. Nur Kleinigkeiten (D4, D5).
#### Aufgaben nach Wirkung
**Heimtunnel-D1 · 1e-ohne-zuhause, 4a-was-steht-zuhause.** Stört: „Richte dein Zuhause ein, danach reicht ein Tipp“ steht im Café. Erst danach erfährt man „Am Computer fritz.box öffnen, im Heimnetz“ und steckt fest.
- Lösung: Unterzeile in 1e: „Am besten zu Hause einrichten, du brauchst deinen Router.“ (Größe wie bisher). In 4a die Zeile über dem Titel: „Etwa 3 Minuten, am besten im Heimnetz“. In 4a unten ein Textknopf „Zu Hause daran erinnern“ (17 pt halbfett, #15181C, 44 pt hoch, 20 pt über dem unteren sicheren Rand); er legt eine Mitteilung für heute 19 Uhr an. Kein weiterer Kasten.
- Abnahme: Auf 1e und 4a steht vor dem ersten Schritt, dass man zu Hause sein sollte; 4a zeigt den Erinnerungsknopf.
**Heimtunnel-D2 · 1-start, 1n-pause, 3-zuhause, k12b-lange-namen-zuhause.** Stört: „Tunnel sofort starten“, „Nach Hause tunneln“ und „Mit FRITZ!Box Wien verbinden“ sind derselbe Vorgang; man fragt sich nach dem Unterschied.
- Lösung: Überall „Nach Hause tunneln“. In 1-start bei laufendem Auto-Schutz „Jetzt nach Hause tunneln“, Umrissknopf bleibt. Das Ziel steht ohnehin über dem Knopf.
- Abnahme: Auf allen vier Bildern steht „nach Hause tunneln“, kein Knopf nennt den Routernamen.
**Heimtunnel-D3 · 4b-fritzbox-vorbereiten, 4b2-abgehakt, 4d-zugang.** Stört: Punkt 3 hat einen eigenen Kreis und darunter drei weitere; unklar, welcher zählt. Der „Geheime Schlüssel“ heißt im späteren Formular nur „Shared Secret“.
- Lösung: Kreis bei „Diese Angaben bereitlegen“ entfernen, nur die drei Unterpunkte sind abhakbar; sind alle drei erledigt, wird die 3 grau wie 1 und 2. In 4d die Beschriftung „Geheimer Schlüssel“, darunter 13 pt #5B646D „Shared Secret“.
- Abnahme: 4b zeigt fünf statt sechs Kreise; 4b und 4d nennen denselben Begriff zuerst.
**Heimtunnel-D4 · 12-lange-namen.** Stört leicht: Das WLAN endet in „Gastzugang_Bibli...“; der unterscheidende Teil am Ende fehlt.
- Lösung: In der Mitte kürzen (Anfang … Ende), höchstens zwei Zeilen, Schrift wie bisher; voller Name in der WLAN-Prüfung.
- Abnahme: Anfang und Ende des Namens sind lesbar.
**Heimtunnel-D5 · 1c-verbindet.** Stört leicht: Die Füllung endet rechts ohne Linie und ragt über die schwarzen Kanten hinaus; in der Einrichtung (4c, 4d) hat dieselbe Front eine klare Kante.
- Lösung und Abnahme: Front wie in 4d: Bogen 3 pt #15181C, die waagerechten Kanten laufen bis zum Bogenansatz. Das halbe Rohr in 1c sieht dann aus wie das in 4d.
**Heimtunnel-D6 · Markenzeichen, nach 4e-name / 4g-wireguard-gelesen.** Kein Mangel, sondern der Schritt zum Außergewöhnlichen: Auf den gesehenen Bildern fehlt der Moment, in dem das Zuhause zum ersten Mal angeht.
- Lösung: Nach „Erlauben“ und bestandener erster Verbindung wächst das kleine Rohr in 0,6 s auf die große Form von 1b, die letzte Strecke schließt sich grün (#56A315), dann geht das Fenster gelb an (#FFC233), dazu ein sanfter Tastimpuls. Titel „Bei dir brennt Licht.“ (34 pt leicht), ein Knopf „Fertig“. Bei reduzierter Bewegung sofort das Endbild; antwortet das Zuhause nicht, 1d zeigen.
- Abnahme: Neues Bild „4i-erstes-licht“ mit geschlossenem grünem Rohr, gelbem Fenster, diesem Titel und nur einem Knopf.

---
# Heimtunnel (Homevia) – Lauf 10, 27.12., Funktion
**Urteil: BESTANDEN.** Kein schwerer, kein mittlerer Punkt. K1, K2, K4, K5 behoben, K3 behoben bis auf einen kleinen Rest (L3). Vier kleine Punkte (L1 bis L4). Aber: Was die letzte Änderung verspricht („Zugangsdaten auf dem kleinen iPhone mit Tastatur samt Titel ganz zu sehen“), widerlegen ihre eigenen Fotos (L1).

**Stand:** `claude/vpn-leitbild` 7399e911a gegen 6a429ab71 (Lauf 9). Pfade ab `Apps/Heimtunnel/`, Ansichten in `Sources/Ansichten/`. Geprüft an Quelltext, Tests, CI-Protokoll und Fotos; kein Gerät, kein Router. Keine Design-Noten.

**Prüfstand:** 9c8165e76 = Zweigkopf plus Prüfhilfe. Im App-Ordner weichen nur `screenshots.txt` und `Sources/HeimtunnelApp.swift` (Fenster auf 320 Breite für Fotos) ab; Tests, Erweiterung, Texte und `Packages` sind gleich.
**CI 52010650182 selbst gelesen:** grün, **215 Tests, 0 Fehler**, „TEST SUCCEEDED“. Kern-Tests übersprungen (Kern unverändert). 201 → 215: 15 neu (`Runde11Tests`), einer entfallen (`testKnopfNenntNurKurzeNamen`, die Funktion gibt es nicht mehr). Geänderte Erwartungen betreffen nur das Knopfwort, keine Schutzaussage. `check_strings.py`: Übersetzungen OK.
**Fotos 52010842468:** 18 neue, davon drei unbrauchbar (siehe Nicht prüfbar). Für die D-Punkte zusätzlich der große Satz auf `claude/pruef-heimtunnel11` (Stand 4560cd992) benutzt; danach änderten sich nur `EinrichtenAnsicht.swift` und `Grundformen.swift`.

| Punkt | Ergebnis | Beleg |
|---|---|---|
| K1 Mitteilung nach den Schaltern von jetzt | bestanden (Gerät offen) | Die App legt die Schalter nach jedem Lesen und gelungenen Schreiben ab (`TunnelController.swift:665-672`), die Erweiterung liest sie beim Aufgeben (`PacketTunnelProvider.swift`, `aufgeben`). Alte Einträge: beim nächsten Öffnen nachgetragen. Ablage auch bei gesperrtem iPhone lesbar. Grenze WLAN → Mobilfunk steht in `lost.row.help`, alle 8 Sprachen. Test `testBescheidNachDenSchalternVonJetzt` |
| K2 a Trennen abgelehnt | bestanden | „Pausiert“ erst nach Annahme, sonst neu gelesen (`TunnelController.swift:365-380, 155-163`). Tests `testTrennenAbgelehntHeisstNichtPausiert`, `testAbgelehntUndNichtLesbar` |
| K2 b Pausenende abgelehnt | bestanden | `TunnelController.swift:431-444`. Tests `testPauseBeendenAbgelehnt`, `testVerbindenNachAblehnung` |
| K2 c Schalter kommt nicht an | bestanden, Nebenwirkung L2 | Warteschlange `:112-120`, Abgleich beim Öffnen `:192-200`; schaltet nichts aus, beendet keine Pause, schreibt höchstens einmal je Öffnen. Tests `testSchreibtNacheinander`, `testBeimOeffnenNachschreiben`, `testKeineEndlosschleife`, `testAbgleichSchaltetNichtsAus` |
| K3 Rat nennt fehlenden Knopf | bestanden für den gemeldeten Ablauf, Rest L3 | `WLANAnsicht.swift` `ratKey`; Test in `Runde9Tests` |
| K4 Gleiche Router-Adresse | bestanden | `AppDaten.swift` `ortVergleichen`, aufgerufen vor allem anderen beim Öffnen und bei jedem Netzwechsel (`RootView.swift`). Test `testGleicheRouterAdresseAndererName` |
| K5 Häkchen je Weg | bestanden | `EinrichtenAnsicht.swift` `punkt(_:_:)`; Test `testHakenGehoerenZumWeg` |

## Design-Aufgaben: umgesetzt oder nicht (ohne Note)
| Aufgabe (Prüfer-Nr.) | Stand | Beleg |
|---|---|---|
| 1-D1 Tastatur bei WireGuard | umgesetzt | `4g2`, `k4g2`, `x4g2`: Titel, Feld, Knopf ganz. Auf der Seite „Dein Zugang“ nicht: L1 |
| 1-D2 „Ja, gern“ / „Nein“ | umgesetzt | `1i`, `k10i`: nur „Trennen“ ist ein Knopf, Linie dazwischen |
| 1-D3, 2-D5, 3-D3 Fünf Kreise | umgesetzt | `4b` |
| 1-D4, 3-D3 „Geheimer Schlüssel“ | umgesetzt | `4d`, `4b` |
| 1-D5 Tür offen und rot | **nicht umgesetzt** | `1k`: Tür schwarz und geschlossen |
| 1-D6 Tunnel unter „Zuhause“ | **nicht umgesetzt** | `3b`: weiter das Haus |
| 2-D1 Auge | umgesetzt, Rest L4 | `4d`, `4d2`, `k4d2`; verdeckt sich beim Verlassen von Seite oder App |
| 2-D2, 3-D6 „Licht an“ als Abschluss | **nicht umgesetzt** | kein neues Bild, keine neue Seite im Quelltext |
| 2-D3 Pause unter „Ich“ | teilweise | `6d`: „Pause beenden“ da und wirksam; Schalter weiter schwarz, „Wann greift er nicht?“ bleibt |
| 2-D4, 3-D4 Lange WLAN-Namen | umgesetzt nach 3-D4 | `12`, `k12`: Mitte gekürzt, Anfang und Ende lesbar |
| 3-D1 Am besten zu Hause einrichten | teilweise | Sätze da (`1e`); „Zu Hause daran erinnern“ fehlt |
| 3-D2 Überall „Nach Hause tunneln“ | umgesetzt | `12`; `ZuhauseAnsicht.swift`, `Bedienung.swift` |
| 3-D5 Klare Kante beim Verbinden | umgesetzt | `1c` |

## Neue Mängel
- **L1 „Dein Zugang“ mit Tastatur: oben weggerollt (klein; die Zusage der letzten Änderung ist nicht erfüllt)** · Fotos `4d3` und `k4d3`. Ablauf: FRITZ!Box einrichten, Schritt 3, in „Gruppenname“ tippen. Großes iPhone: Titel halb abgeschnitten, obwohl unter dem Feld Platz frei ist. Kleines iPhone: Titel **und** Zeile „Konto“ fehlen, ebenfalls mit freiem Platz darunter. Vor der letzten Änderung war „Konto“ dort noch zu sehen (`k4d3` auf `pruef-heimtunnel11b`): Die Zeilen wurden niedriger, die Rollstellung blieb. Das Zurückrollen in `Grundformen.swift` (`HTSeite`, `passt`) wirkt hier also nicht; auf den kurzen Seiten `4e2` und `4g2` stimmt das Bild. Warum, ist aus dem Quelltext nicht sicher zu sagen. Die Eingabe selbst geht. · Lösung: Rollstellung selbst führen und, sobald alles passt, ohne Verzögerung auf 0 setzen (oder dann gar nicht rollen lassen). · Test: Oberflächentest auf großem und kleinem iPhone, der nacheinander in alle vier Felder tippt und verlangt, dass Titel und „Konto“ unter der Kopfzeile liegen; dazu Fotos `4d3`, `k4d3`, `x4d3`.
- **L2 Pause kann verloren gehen (klein, neu)** · `Bedienung.swift` `regelnSchreiben` und `aenderungSchreiben`, `TunnelController.swift:212-215, 363-380`. Ablauf: „Trennen“ tippen und, bevor iOS geantwortet hat, unter „Ich“ „Mobilfunk“ oder „Notbremse“ umlegen. `autoPausiert` wird seit dieser Runde erst nach der Antwort wahr, der Schalter liest es aber schon vor dem Anstellen: Er schreibt „nicht pausiert“, und der Auto-Schutz verbindet gleich wieder. Früher stand die Pause sofort fest. Fenster meist unter einer Sekunde, länger, wenn beim Öffnen noch gelesen und geschrieben wird. Schützt eher zu viel als zu wenig, aber gegen den Wunsch. Am Quelltext gefunden, nicht nachgestellt. · Lösung: Ob pausiert ist, erst entscheiden, wenn der Vorgang an der Reihe ist (`self.autoPausiert && autoSchutz?.aktiv == true` innerhalb von `nacheinander`), mit eigenem Aufruf für „Pause ausdrücklich beenden“. · Test mit `FalschesVPN`: `trennen()` starten, `Task.yield()`, `regelnSchreiben` mit Mobilfunk an, beide abwarten: `vpn.ios.auto` muss falsch sein, `autoPausiert` wahr, die Mobilfunk-Regel da.
- **L3 Rest von K3 (klein)** · `WLANAnsicht.swift` `urteil`/`ratKey`. Ablauf: WLAN mit Kennwort, WLAN-Prüfung offen, der Tunnel baut sich gerade auf: Der Rat sagt weiter „Tippe auf ‚Nach Hause tunneln‘“, der Knopf heißt „Verbinden abbrechen“. Nach einem Fehlversuch heißt er „Nochmal versuchen“. `startetVonSelbst` gilt nur bei Zustand „aus“ ohne Fehler. · Lösung: beim Aufbau „Der Tunnel nach … wird aufgebaut“ zeigen, nach einem Fehler den Knopf so nennen, wie er heißt. · Test: Tabelle über alle Zustände: Nennt der Rat einen Knopf, muss es dessen Wort sein.
- **L4 Sichtbares Kennwort: iOS kann Zeichen ersetzen (klein, am Gerät zu bestätigen)** · `EinrichtenAnsicht.swift` `geheimeZeile`. Ablauf: Auge antippen, dann ein Kennwort mit `"`, `'` oder `--` tippen. Das sichtbare Feld ist ein gewöhnliches Textfeld; `autocorrectionDisabled` schaltet nur die Korrektur ab. Laut Apple hängen typografische Anführungszeichen von der Tastaturart ab und sind nur bei Kennwort- und E-Mail-Tastatur aus (developer.apple.com/documentation/uikit/uitextsmartquotestype/default). Gespeichert würde dann ein anderes Kennwort, das Verbinden scheitert mit „Prüfe Benutzername und Kennwort“. Verdeckt eingegeben tritt es nicht auf. · Lösung: Für diese Felder smarte Anführungszeichen und Striche ausdrücklich abschalten (UIKit-Feld mit `smartQuotesType = .no`, `smartDashesType = .no`). · Test: Oberflächentest tippt `a"b'c--d` ins sichtbare Feld und liest genau diese Zeichen zurück. Dabei auch prüfen: Halb getippten Schlüssel aufdecken, kurz in Safari nachsehen, zurück, weitertippen. Das Feld ist dann wieder verdeckt; der Anfang darf nicht verschwinden.

## Verlorene Funktionen
Keine gefunden. Verbinden, Trennen, Abbrechen, Löschen, Anmeldeseite, Pause mit Zeitwahl, WireGuard-Einlesen und Bearbeiten sind weiter verdrahtet. Entfallen ist nur der Routername auf dem Knopf unter „Zuhause“ (gewollt). Keine neue falsche Sicherheitsaussage gefunden; bei Ablehnung durch iOS behauptet die App jetzt nichts Unbelegtes mehr.

## Nicht prüfbar
- 320 Breite, „Dein Zugang“: `x4d`, `x4d2` und `x4d3` sind Byte für Byte dasselbe Bild und zeigen die Startseite. Der grüne Fotolauf belegt diese drei nicht; ältere Fotos (`pruef-heimtunnel11`, `11b`) zeigen dort mit Tastatur einen angeschnittenen Titel.
- Nur am Gerät: Notbremse an, aus und während eines stehenden Tunnels; Mitteilung nach 60 Sekunden mit umgelegten Schaltern; ob iOS das Schreiben wirklich so ablehnt wie die Attrappe; wie schnell der WLAN-Name beim Öffnen da ist; L2 und L4.

---
# Heimtunnel (Homevia) – Lauf 11, 27.12., Funktion
**Urteil: NICHT BESTANDEN.** Ein mittlerer Punkt (M1): Wer mit Plus ein weiteres Zuhause anlegt, während ein Tunnel steht, sieht danach das **neue** Zuhause als „Verbunden“, obwohl dorthin nie ein Tunnel aufgebaut wurde. Der Schreibweg ist alt; neu ist, dass die App an dieser Stelle zusagt, den laufenden Tunnel in Ruhe zu lassen, und unter „Zuhause“ dazu Grün und Licht zeigt. L2, L3 und L4 sind im Code behoben, L1 im Code und Test, das Foto dazu fehlt noch. Fünf kleine Punkte (M2 bis M6). Beim ersten Zuhause zeigt die neue Abschluss-Seite „verbunden“ nur, wenn iOS es meldet.

**Stand:** `claude/vpn-leitbild` e68969061 gegen 7399e911a (Lauf 10). Pfade ab `Apps/Heimtunnel/`, Ansichten in `Sources/Ansichten/`. Geprüft an Quelltext, Tests und CI-Protokoll; kein Gerät, kein Router, keine Fotos. Keine Design-Noten.

**Prüfstand 2deee08ed:** weicht in `Sources/HeimtunnelApp.swift` nur um `PruefFenster` ab (setzt das Fenster auf die Breite aus `demoBreite`; ohne diesen Startwert tut es nichts), dazu `screenshots-klein.txt`, Abläufe und Simulator-Skripte. Alles nur Foto- und Prüfhilfe. Tests, Texte, Erweiterung und `Packages` sind gleich.
**CI 52124559237 selbst gelesen:** grün, **225 Tests, 0 Fehler**, „TEST SUCCEEDED“. Kern-Tests übersprungen (Kern unverändert). 215 → 225: zehn neue in `Runde12Tests`, kein alter Test geändert oder entfallen. `check_strings.py`: Übersetzungen OK.

## Wurde der Test abgeschwächt? Nein
- `testSeiteDiePasstBleibtOben` scheiterte in 52115639805 und 52119392786 mit derselben Abweichung (8 statt −62). Das zweite Protokoll nennt den Grund: Mit leerem Fuß war der untere Rand 358 von 420 pt groß, die Seite passte im Testaufbau also gar nicht hin. Danach bekam der Test einen echten Knopf als Fuß (c1f6b0986) und **zwei zusätzliche** Bedingungen, die den Aufbau absichern. Die geprüfte Erwartung ist dieselbe geblieben.
- Scheitert er ohne die L1-Änderung? Nach dem Quelltext ja: Der alte Code rollte nur zurück, wenn ein Feld aktiv war, der Test hat keines. Die Gegenprobe im Protokoll zeigt mit fast gleichem Aufbau ohne Wächter „weggerollt um 70.0“. Sie wird nur ausgedruckt, nicht verlangt. Einen Lauf des Tests gegen den alten Code gibt es nicht.
- Grenze: Der Test rollt von Hand und öffnet keine Tastatur. Den in Lauf 10 verlangten Oberflächentest über alle vier Felder gibt es nicht. Den echten Ablauf belegen erst die Fotos.

| Punkt | Ergebnis | Beleg |
|---|---|---|
| L1 Titel bei offener Tastatur | bestanden im Code, **Foto offen** | `Grundformen.swift` `RollWaechter`: misst an der rollenden Ansicht selbst und stellt bei jeder Bewegung zurück, solange alles hinpasst; zu lange Seiten rollen weiter. Tests `testSeiteDiePasstBleibtOben`, `testOhneWaechterBliebeSieWeggerollt` |
| L2 Pause geht verloren | bestanden | `TunnelController.swift:217-224`: Ob pausiert ist, entscheidet sich erst, wenn der Vorgang an der Reihe ist; alle Schalter und „Bearbeiten“ gehen diesen Weg (`Bedienung.swift:69, 81, 95`). Test `testSchalterGleichNachTrennenBeendetDiePauseNicht`, auch die Gegenrichtung. Er scheiterte nach dem Quelltext am alten Code. Rest beim Anlegen: M3 |
| L3 Rat nennt fehlenden Knopf | bestanden | `WLANAnsicht.swift` `rat`, `mitKnopf`. Test `testRatNenntNurDenKnopfDerDaIst` über alle Zustände und Sprachen |
| L4 Ersetzte Zeichen im Kennwort | bestanden (Gerät offen) | `Grundformen.swift` `OhneErsetzung`; Test `testSichtbaresKennwortOhneErsetzung` prüft die drei Schalter vor und nach dem Tippen. Halb getippt, App verlassen, zurück: `EinrichtenAnsicht.swift:97-106`, Test `testKlartextNachDemZurueckkommen` |

## Die erste Verbindung von selbst, Fall für Fall
| Fall | Ergebnis | Beleg |
|---|---|---|
| Ankündigung vor dem Tipp | stimmt | `setup.ios.then` auf beiden Wegen, alle 8 Sprachen; fehlt richtig, wenn schon ein Tunnel läuft. Dass er danach stehen bleibt, sagt erst die Abschluss-Seite („Trennen kannst du den Tunnel jederzeit …“). Die Datenschutz-Seite sagt dazu nichts und widerspricht nicht |
| „Nicht erlauben“ | in Ordnung | `EinrichtenAnsicht.swift:696-698`: kein Versuch, das Blatt schließt, das Zuhause bleibt gespeichert, der Grund steht auf „Unterwegs“ |
| Gleich auf „Fertig“ | in Ordnung | Der Versuch läuft weiter, „Unterwegs“ zeigt „Verbindet …“ mit „Verbinden abbrechen“ |
| Falsche Zugangsdaten | nie „verbunden“, aber falscher Rat | M2 |
| Kein Netz | nie „verbunden“, Rat passt nicht | M2 |
| Schon im Heim-WLAN | Satz dazu da | `setup.done.notyet`. Ist es mit Plus als vertraut eingetragen, gilt dort die Trennen-Regel: Verhalten nur am Gerät prüfbar |
| Notbremse | keine falsche Sicherheit | Ob das Internet gerade angehalten ist, sagt erst „Unterwegs“ (M2) |
| Pause, spätere Regeln | Pause endet ungesagt | M3. Ohne Plus werden keine Regeln geschrieben |
| „Verbunden“ und Licht beim ersten Zuhause | stimmt | `HeimErinnerung.swift` `ErstesLicht.von`: nur bei iOS-Zustand „verbunden“; reißt er ab, sind Grün und Licht weg. Test `testErstesLichtNurWennEsStimmt` |
| Weiteres Zuhause bei stehendem Tunnel | **falsch** | M1 |

Der Ablauf selbst (`abschliessen`: Erlaubnis, Versuch, laufender Tunnel) hat keinen Test; geprüft ist nur die Tabelle `ErstesLicht`.

## Neue Mängel
- **M1 Neues Zuhause steht als „Verbunden“ da, der Tunnel führt zum alten (mittel; am Quelltext gefunden, iOS-Verhalten am Gerät zu bestätigen)** · `EinrichtenAnsicht.swift:802-806` und `:818-820`, `TunnelController.swift:252, 257`, `ZuhauseAnsicht.swift:244-246`, `Bedienung.swift:99-101`. Ablauf (Plus): Tunnel zu „Wien“ steht, unter „Zuhause“ „Eltern“ mit FRITZ!Box oder eigenem Server anlegen. `anlegen` wählt „Eltern“ als Ziel, `uebernehmen` überschreibt sofort die einzige iOS-Konfiguration und merkt sich „Eltern“ als eingerichtet. Die Abschluss-Seite sagt richtig nur „eingerichtet“. Nach „Fertig“ steht aber unter „Zuhause“ bei „Eltern“ „Verbunden“ mit grünem Tunnel und Licht, und „Unterwegs“ nennt „Eltern“ als Ziel. Ob die Zugangsdaten stimmen, weiß niemand. Lässt iOS den Tunnel beim Überschreiben stattdessen fallen, oder ist das neue Zuhause WireGuard und das alte nicht, kann der laufende Schutz ohne ein Wort enden. In beiden Fällen stimmt „Den lässt Homevia in Ruhe“ nicht. `zielWaehlen` vermeidet genau das schon (`Bedienung.swift:68`). · Lösung: Läuft ein Tunnel, das neue Zuhause nur speichern und nicht an iOS geben; das alte bleibt gewählt und eingerichtet. iOS bekommt es beim ersten „Nach Hause tunneln“ dorthin. Den Satz „Gleich fragt das iPhone …“ dann weglassen. · Test mit `FalschesVPN`: „Wien“ eingerichtet, `zustandSetzen(.verbunden)`, „Eltern“ anlegen. `eingerichteteID` und `vpn.iosName` müssen „Wien“ bleiben, `laufendesZiel` ebenso. Dazu muss der Ablauf aus der Ansicht in `TunnelBedienung` wandern.
- **M2 Die Abschluss-Seite verschweigt den Grund (klein)** · `FertigSeite.swift:20-24`, `HeimErinnerung.swift` `satzKey`. Der Versuch soll Tippfehler zeigen (so auch `PRUEFNOTIZ.md`). Bei falschem Kennwort liegt `error.auth` vor, die Seite sagt aber „Im eigenen WLAN geht das bei manchen Routern nicht. Probier es noch einmal im Mobilfunk.“ Derselbe Satz kommt ohne Netz und wenn man schon im Mobilfunk ist. Der wahre Grund steht erst nach „Fertig“ auf „Unterwegs“ und verschwindet dort, sobald man dem Rat folgt und das Netz wechselt (`netzGewechselt`). Hält die Notbremse gerade an, fehlt auch das. · Lösung: bei bekanntem Grund dessen Satz zeigen (`StartAnsicht.fehlerTexte`), den WLAN-Satz nur bei „antwortet nicht“ im WLAN; hält die Notbremse, das dazusagen. · Test: Tabelle Fehler × Netz: `error.auth` nennt Benutzername und Kennwort, im Mobilfunk und ohne Netz kommt der WLAN-Satz nie.
- **M3 Ein neues Zuhause beendet eine Pause ohne Hinweis (klein, Schreibweg alt)** · `EinrichtenAnsicht.swift:805, 819`. Ablauf (Plus): Auto-Schutz pausiert, zweites Zuhause anlegen. Die Regeln werden ohne Pause geschrieben, dann verbindet die App. Angekündigt ist nur „gleich einmal“; danach verbindet der Auto-Schutz wieder in jedem fremden WLAN. Scheitert der Versuch, ist die Pause trotzdem weg. · Lösung: `uebernehmenPauseBleibt` nehmen und bei Pause nicht von selbst verbinden, oder das Ende der Pause vorher ansagen. · Test: Pause an, zweites Zuhause anlegen: `autoPausiert` bleibt wahr, `vpn.iosAuto` falsch.
- **M4 „Kam noch nicht zustande“, obwohl der Tunnel stand (klein)** · `FertigSeite.swift:69-71`. Ablauf: Die Seite zeigt „verbunden“, sie bleibt offen, der Tunnel endet (iOS-Einstellungen, Abriss). Dann steht da, die erste Verbindung sei nicht zustande gekommen. · Lösung: merken, dass er stand, und dann „Der Tunnel ist wieder getrennt“ sagen. · Test: Folge verbindet → verbunden → aus darf `setup.done.notyet` nicht liefern.
- **M5 Erinnerung nennt einen falschen Grund (klein)** · `FertigSeite.swift:98-102`, `HeimErinnerung.swift` `planen`. Nimmt iOS die Mitteilung trotz Erlaubnis nicht an, steht da „Mitteilungen sind … aus“. · Lösung: „nicht erlaubt“ und „nicht angenommen“ getrennt zurückgeben. · Test mit einer Attrappe der Mitteilungszentrale.
- **M6 Erinnerung auch, wenn schon ein Zuhause da ist (klein)** · `EinrichtenAnsicht.swift:621-626`. Beim zweiten Zuhause bietet die Seite „Zu Hause daran erinnern“ an; abends kommt „Homevia ist in etwa 3 Minuten eingerichtet“, obwohl Homevia längst läuft. · Lösung: Knopf nur ohne Zuhause zeigen oder eigener Text. · Test: Sichtbarkeit als reine Funktion mit 0 und 1 Zuhause.

## Verlorene Funktionen
Keine gefunden. „Wann greift er nicht?“ fehlt unter „Ich“ nur während einer Pause (so verlangt, Prüfer 2 D3). Verbinden, Trennen, Abbrechen, Löschen, Bearbeiten, Anmeldeseite, Pause und WireGuard-Einlesen sind weiter verdrahtet.

## Design-Aufgaben: im Code vorhanden (ohne Note, Bild offen)
- Offene rote Tür nur vor einer Anmeldeseite ohne Schutz: `StreckeAnsicht.swift` `tuer`, Test `testTuerOffenNurOhneSchutz`.
- Blick durch den Tunnel unter „Zuhause“: `TunnelBlick`, Test `testBlickDurchDenTunnel`. Grün folgt dem Zustand, mit der Ausnahme M1.
- „Licht an“ als Abschluss: `FertigSeite`. Prüfer 3 wollte bei Misserfolg das Bild 1d mit Grund; das fehlt (M2).
- Pause unter „Ich“: kurzer Satz, graue Schalter, „Pause beenden“ gleich darunter: `ProfilAnsicht.swift`. Der Punkt ist gelb statt rot, im Code begründet.
- Erinnerung am Abend: `HeimErinnerung.swift`, Test `testErinnerungAmAbend` (nur die Uhrzeit).

## Wartet auf Fotos (Lauf 52125029056 lief bei Abschluss noch)
- L1: `4d3`, `k4d3`, `x4d3` (Titel und „Konto“ ganz unter der Kopfzeile), dazu `4e2`, `4g2` und ihre kleinen Fassungen. Prüfen, ob die `x4d`-Bilder diesmal wirklich verschieden sind (in Lauf 10 dreimal dasselbe Bild).
- `4i`, `4i2`, `4i3`, `10v`, `8p`: Abschluss-Seite; `1k`, `8r`: Tür; `3`, `3b`, `8n`, `8o`, `10u`: Blick durch den Tunnel; `6d`, `8q`: Pause; `2b`, `2c`: Rat der WLAN-Prüfung.

## Nur am Gerät prüfbar
M1 (was iOS beim Überschreiben mit einem stehenden Tunnel macht); erste Verbindung aus dem eigenen WLAN und in einem vertrauten WLAN; falsches Kennwort bei echter FRITZ!Box; Notbremse beim ersten Versuch; L4 mit echter Tastatur; die Mitteilung um 19 Uhr.

# Heimtunnel (Homevia) – Lauf 12, 27.12., Funktion
**Urteil: BESTANDEN (am iPhone offen).** M1 bis M6 sind im Code behoben. In keinem gefundenen Fall sagt die App „verbunden“ oder zeigt Grün, ohne dass ein Tunnel steht. Es bleiben fünf kleine Punkte (N1 bis N5). Nur in einem davon nennt sie noch das falsche Zuhause (N1): Dafür müssen drei seltene Dinge zusammenkommen.

**Stand:** `claude/vpn-leitbild` 8479d491b gegen e68969061. Pfade ab `Apps/Heimtunnel/`, Ansichten in `Sources/Ansichten/`. Geprüft an Quelltext, Tests, CI-Protokoll und einem eigenen Nachbau; kein Gerät, kein Router, keine Fotos. Keine Design-Noten.

**Prüfstand e30818263:** Der App-Ordner gleicht 8479d491b bis auf zwei Dateien: `Sources/HeimtunnelApp.swift` (`PruefFenster`, wirkt nur mit dem Startwert `demoBreite`) und `screenshots-klein.txt`. Tests, Erweiterung, Texte, `project.yml` und `Packages` sind gleich.
**CI 52153086102 selbst gelesen:** Commit e30818263, grün, **239 Tests, 0 Fehler**, keiner übersprungen, „TEST SUCCEEDED“. Kern-Tests nicht gelaufen (Kern unverändert). `check_strings.py`: Übersetzungen OK.
**Tests abgeschwächt? Nein.** 225 → 239: 14 neue in `Runde13Tests`, an den alten Testdateien ist keine Zeile geändert.

**Eigener Nachbau:** der echte `TunnelController` und `TunnelBedienung` mit Swift 6.0.3 für Linux übersetzt, dazu ein Modell von iOS (iOS-eigenes VPN und WireGuard, Auto-Schutz, der von selbst neu verbindet, Ablehnung, Abriss, Neustart, Wechsel in den iOS-Einstellungen). Zufällige Abläufe, 724 geprüfte Lagen, davon 376 mit stehendem Tunnel: **keine falsche Aussage** über Zustand oder Zuhause. Das Modell ist meine Annahme über iOS, kein Beleg für das Gerät.

| Punkt | Ergebnis | Beleg |
|---|---|---|
| M1 Falsches Zuhause „Verbunden“ | bestanden (Gerät offen, Rest N1) | `TunnelController.swift:242-250`: Läuft ein Tunnel, bekommt iOS nichts. `:778-804`: Ziel zählt ab Beginn des Tunnels. `ZuhauseAnsicht.swift` `laufend`, `Bedienung.swift:145-159`. Sieben Tests, dazu der Nachbau |
| M2 Grund verschwiegen | bestanden | `HeimErinnerung.swift` `ErsterVersuch.warum`, `FertigSeite.swift:28-35`. `testAbschlussSeiteNenntDenGrund` prüft 6 Gründe, 5 Netze, 8 Sprachen. Nebenwirkung: N3 |
| M3 Pause endet ungesagt | bestanden beim Anlegen | `TunnelController.swift:246`, `Bedienung.swift:49-50`. `testNeuesZuhauseBeendetDiePauseNicht`. Beim Löschen nicht: N2 |
| M4 „Kam noch nicht zustande“ | bestanden | `ErstesLicht.wiederGetrennt`; `testWiederGetrenntIstNichtNieZustandeGekommen` |
| M5 Grund der Erinnerung | bestanden | `HeimErinnerung.planen` trennt „nicht erlaubt“ und „nicht angenommen“; `testErinnerungNenntDenRichtigenGrund` |
| M6 Erinnerung trotz Zuhause | bestanden | `EinrichtenAnsicht.swift` `fuss`; `testErinnerungNurOhneZuhause` |

## Welches Zuhause nennt die App?
| Fall | Ergebnis |
|---|---|
| Neu anlegen bei stehendem Tunnel | richtig; iOS und das gewählte Zuhause bleiben. Steht er nicht, sondern wird nur versucht: N4 |
| Wechseln, auch zwischen iOS-VPN und WireGuard | richtig (Nachbau). In den App-Tests fehlt der Weg über WireGuard: Die Attrappe ersetzt dort nur das Lesen, nicht das Einrichten |
| Abgelehnter Wechsel | richtig, der alte Tunnel wird genannt |
| Bearbeiten | richtig; lehnt iOS die neue Adresse ab: N5 |
| Löschen | richtig, der Tunnel endet; das nächste Zuhause wird erst genannt, wenn es dran ist |
| Neustart | richtig, auch wenn bei iOS schon ein anderes Zuhause steht |
| Wechsel in den iOS-Einstellungen | richtig, mit einer Ausnahme: N1 |

## Pause, Auto-Schutz, Notbremse
- Pause bleibt beim Anlegen, Bearbeiten und Umlegen eines Schalters; sie endet mit „Nach Hause tunneln“ und „Pause beenden“ (so gewollt). Ausnahme: Löschen (N2).
- „Angehalten“ steht nur da, wenn die Notbremse bei iOS an ist und der Auto-Schutz dort verbindet (`Schutzlage.haelt`, unverändert). In der Pause steht es nie.
- Kennt die App das Ziel nicht, sagt sie „Tunnel steht“ und nie „geschützt“ (`StartAnsicht.istBelegt` mit nil).

## Neue Mängel
- **N1 Nach einem Wechsel in den iOS-Einstellungen kann das alte Zuhause dastehen (klein, neu; im Nachbau gezeigt)** · `TunnelController.swift:784, 796`. Ablauf: Tunnel zu „Wien“, App ganz beendet. In den iOS-Einstellungen auf „Hof“ (WireGuard) wechseln und verbinden. Homevia genau dann öffnen, wenn dieser Tunnel sich gerade wiederherstellt. Die App nimmt „Wien“ aus der alten Verbindungsuhr und behält es, auch wenn der Tunnel wieder steht: „Wien, Verbunden“, in Wahrheit „Hof“. War „Wien“ ein voller Tunnel und führt „Hof“ nur ins Heimnetz, stimmte auch „geschützt“ nicht. War die App nur im Hintergrund, stimmt der Name danach. Klein, weil ein Tunnel wirklich steht und der Augenblick selten ist. · Lösung: Die Uhr nur glauben, wenn ihr Beginn zu dem von iOS passt; sonst das eingerichtete Zuhause nehmen oder keinen Namen nennen. · Test: Uhr mit „Wien“ und altem Beginn sichern, Attrappe mit „Hof“ in `.reasserting` und anderem Beginn, laden, dann `.connected`: `laufendeID` muss „Hof“ sein.
- **N2 Löschen beendet eine Pause ohne Hinweis (klein, alt; der Punkt unter „Offen“ des Bauers, im Nachbau bestätigt)** · `Bedienung.swift:97-101`. Ablauf (Plus): Auto-Schutz für eine Stunde pausiert, das eingerichtete Zuhause löschen. Das nächste bekommt die Regeln ohne Pause; Ende und Mitteilung der Pause sind weg, iOS verbindet sofort. Mit Notbremse ist das Internet angehalten, wenn dieses Zuhause nicht antwortet. Die Rückfrage vor dem Löschen sagt davon nichts. Klein, weil „Unterwegs“ danach alles richtig nennt (Zuhause, „an“, „angehalten“) und ein Tipp auf „Trennen“ genügt; es widerspricht aber M3. · Lösung: Pause und ihr Ende vor `entfernen()` merken und das nächste Zuhause pausiert schreiben. · Test: „Wien“ eingerichtet, trennen, Pause mit Zeit, „Wien“ löschen: `autoPausiert` bleibt wahr, `pauseBis` bleibt, `vpn.auto` falsch, kein Start.
- **N3 „Prüfe Benutzername und Kennwort“ steht beim falschen Zuhause (klein, durch M2 verschärft; im Nachbau gezeigt)** · `TunnelController.swift:866-873`, `Bedienung.swift:97-114`. Ablauf ohne Auto-Schutz: „Wien“ scheitert am Kennwort, dann „Eltern“ wählen oder „Wien“ löschen. „Unterwegs“ nennt „Eltern“ und dazu den Fehler von „Wien“. Früher verschwand er beim nächsten Netzwechsel, jetzt bleibt er bis zum nächsten Versuch oder Neustart der App. · Lösung: beim Wählen eines anderen Zuhauses und beim Löschen `fehlerKey` leeren, oder den Fehler mit der Kennung des Zuhauses merken. · Test: `fehlerMelden("error.auth")`, anderes Zuhause wählen und in einem zweiten Lauf löschen: `fehlerKey` ist nil.
- **N4 „Der bisherige Tunnel bleibt“, obwohl keiner steht (klein, neu; im Nachbau gezeigt)** · `TunnelController.swift:245`, `EinrichtenAnsicht.swift` `tunnelLaeuft`. Ablauf (Plus): „Wien“ antwortet nicht mehr, der Auto-Schutz versucht es immer wieder. „Unterwegs“ zeigt den Fehler, die kurzen Versuche verbirgt die App. Jemand legt deshalb „Eltern“ an. Vor dem Tipp steht „Gleich fragt das iPhone …“ und „Danach verbindet sich Homevia gleich einmal“. Fällt der Tipp in einen Versuch, geschieht beides nicht: „Eltern“ ist nur gespeichert, „Wien“ bleibt gewählt, und die Seite sagt „Der bisherige Tunnel bleibt, wie er ist“. Auch das Wählen eines anderen Zuhauses erreicht iOS in dem Augenblick nicht; darauf weist „Unterwegs“ aber hin (`start.auto.other`). · Lösung: Als belegt zählt nur ein Tunnel, der steht oder sich wiederherstellt. Einen bloßen Versuch darf das neue Zuhause ablösen; `aufgeben` beendet ihn schon. · Test: Attrappe in `.connecting` mit `fehlerKey`, „Eltern“ anlegen: Ergebnis `.probiert`, bei iOS steht „Eltern“.
- **N5 Neue Adresse kommt nach einer Ablehnung nie bei iOS an (klein, alt; im Nachbau gezeigt)** · `Bedienung.swift:16, 58-60`, `TunnelController.swift:200-203`. Ablauf: Adresse oder Kennwort des eingerichteten Zuhauses ändern, iOS nimmt es nicht an. Das Blatt schließt trotzdem. Die App hat den neuen Zugang, iOS den alten. „Nach Hause tunneln“ schreibt nicht neu, weil das Zuhause schon eingerichtet ist; `abgleichen` vergleicht nur Regeln. Danach steht „Verbunden“ bei der neuen Adresse, der Tunnel führt zur alten. Selten, weil iOS die Erlaubnis dann schon hat. · Lösung: nach einer Ablehnung merken, dass dieses Zuhause noch einmal geschrieben werden muss, und das vor dem nächsten Verbinden tun. · Test: verbunden, `lehntAb`, neue Adresse, dann Annahme wieder an und verbinden: Die Adresse bei iOS ist die neue.

Kleinigkeit ohne eigenen Punkt: Endet der erste Tunnel wieder und die Notbremse hält, sagt die Abschluss-Seite das nur bei „nicht geklappt“, nicht bei „wieder getrennt“ (`FertigSeite.swift:30`).

## Zugangsdaten und Datenschutz-Dateien
- **Zugangsdaten: bestanden.** Kennwort, Schlüssel und WireGuard-Text liegen nur im Schlüsselbund (`AppDaten.swift` `anlegen`, `aendern`, `anlegenWireGuard`); iOS bekommt Verweise. Die neuen Zeilen schreiben nichts ins Protokoll. Die Erweiterung protokolliert veränderliche Texte nur als `.private`. Die Verbindungsuhr speichert Kennung, Beginn und WLAN-Namen, keine Zugangsdaten.
- **Nichts aus `Packages/PhotoCore`: stimmt.** `project.yml` nennt als einziges Paket WireGuardKit und bindet es nur in die Erweiterung ein. In `Sources`, `Tunnel` und `Vendor` gibt es keinen Bezug auf PhotoCore und keinen Aufruf für Datei-Zeitstempel. Der Eintrag in der App wäre falsch.
- **`Tunnel/PrivacyInfo.xcprivacy`: richtig eingebunden.** Der Ordner `Tunnel` ist Quelle der Erweiterung, die Datei ist nicht ausgeschlossen. `testDatenschutzDateienLiegenBei` findet sie in der gebauten Erweiterung und lief im CI. Die Erweiterung benutzt keine UserDefaults, ein Eintrag dafür fehlt also nicht.
- **Unsicher:** ob C617.1 und 35F9.1 für die Go-Laufzeit vollständig sind. Das fertige Programm hat niemand durchsucht (zum Beispiel nach `statfs`, Gruppe Speicherplatz). Vor dem Einreichen `nm` auf die Erweiterung laufen lassen oder Apples Antwort auf das Hochladen abwarten.

## Acht Sprachen
Bestanden. Die fünf neuen Sätze sind in allen acht Sprachen da und nennen den Reiter so, wie er dort heißt.

## Angaben des Bauers, die nicht ganz stimmen
- „‚Ich‘ fragt nur noch danach“: Der Name der Bescheid-Zeile richtet sich noch nach dem eingerichteten Zuhause (`ProfilAnsicht.swift:193`). Ohne Folgen, denn der Bescheid hängt an der eingerichteten Verbindung.
- „In den iOS-Einstellungen gewechselt: nennt nach dem Öffnen das neue“: stimmt bis auf N1.

## Verlorene Funktionen
Keine, außer dem Sonderfall N4. Verbinden, Trennen, Neu verbinden, Anmeldeseite, Pause, Bescheid und WireGuard-Einlesen sind weiter verdrahtet. Ohne den Satz „Tippe auf ein Zuhause …“ auf 320 Breite geht nichts verloren, die Zeilen sind weiter antippbar.

## Wartet auf Fotos (Lauf 52153325099 lief bei Abschluss noch)
- Neu: `4i4` (falsches Kennwort), `4i5` (nur gespeichert), `4a` (jetzt ohne Zuhause, mit Erinnerungs-Knopf), `3` und `3b` auf 320 Breite (`x3b`: weiteres Zuhause ganz zu sehen).
- Noch offen aus Lauf 11: `4d3`, `4e2`, `4g2` und ihre kleinen Fassungen (Titel bei offener Tastatur), `4i` bis `4i3`, `10v`, `8p`, `1k`, `8r`, `8n`, `8o`, `10u`, `6d`, `8q`, `2b`, `2c`.
- Längere Sätze der Abschluss-Seite: Grund plus Notbremse sind bis zu vier Sätze, der freigehaltene Platz ist drei Zeilen hoch. Dazu gibt es kein Bild.

## Nur am Gerät prüfbar
- Was iOS beim Überschreiben, Wechseln und Löschen mit einem stehenden Tunnel macht.
- Ob iOS nach einem Fehlversuch erst „trennt“ meldet und dann „aus“. Die App holt den Grund nur, wenn der Tunnel davor „verbindet“ oder „verbunden“ war (`TunnelController.swift:814`, alt). Käme „trennt“ dazwischen, fehlte der Grund auch auf der Abschluss-Seite (M2). Beim falschen Kennwort an einer echten FRITZ!Box darauf achten.
- Notbremse beim ersten Versuch, Mitteilung um 19 Uhr, VoiceOver.

# Heimtunnel (Homevia) – Runde 13, 28.12., Funktion
**Urteil: BESTANDEN (am iPhone offen).** N1 bis N5 sind behoben, bei N3 und N5 bleibt je ein seltener Rest. In keinem gefundenen Fall sagt die App „verbunden“ oder „geschützt“, ohne dass ein Tunnel zum genannten Zuhause steht. Kein schwerer und kein mittlerer Mangel, vier kleine (O1 bis O4).

**Stand:** `claude/vpn-leitbild` 4f9d77ecfe349cac3504e9e6c3402f5cfb5168d1 gegen 8479d491bdb3fb71c22278860ee3a1e5fddcd5e6. Pfade ab `Apps/Heimtunnel/`, Ansichten in `Sources/Ansichten/`, `TunnelController.swift` in `Sources/Dienste/`. Geprüft an Quelltext, Tests, CI-Protokoll und eigenem Nachbau; kein Gerät, kein Router, keine Fotos. Keine Design-Noten.

**Prüfstand d0d06bd5f:** „derselbe Inhalt“ stimmt für alles, was Kunden sehen. In der App weichen nur `Sources/HeimtunnelApp.swift` (Fenster für Belegbilder) und `screenshots-klein.txt` ab, dazu Dateien für CI und Fotos. Tests, Texte, Erweiterung und `project.yml` sind gleich.
**CI 52188303401 selbst gelesen:** Commit d0d06bd5f, grün, **251 Tests, 0 Fehler**, „TEST SUCCEEDED“. Im Quelltext stehen genau 251 Tests. Das Protokoll zeigt nur die letzten 120 Zeilen, die neuen Tests stehen dort nicht einzeln. Kern-Tests nicht gelaufen (Kern unverändert). `check_strings.py`: Übersetzungen OK.
**Tests abgeschwächt? Nein.** 239 → 251: 12 neue in `Tests/Runde14Tests.swift`, an den alten Testdateien ist keine Zeile geändert. Zwischen 7ed81176b und 4f9d77ecf wurde nach einem roten Lauf der Code für die verdeckten Punkte berichtigt.

**Eigener Nachbau:** der echte `TunnelController` und `TunnelBedienung` unter Linux mit dem iOS-Modell aus Lauf 12, 200 zufällige Abläufe: 1.218 geprüfte Lagen, 633 mit stehendem Tunnel, **keine falsche Aussage** über Zustand oder Zuhause. Das Modell ist meine Annahme über iOS, kein Beleg für das Gerät.

| Punkt | Ergebnis | Beleg |
|---|---|---|
| N1 Altes Zuhause nach Wechsel in iOS | bestanden | `TunnelController.swift` `zielDesStehenden`: Die Uhr gilt nur bei gleichem Beginn, sonst das eingerichtete oder kein Name. `testDieUhrGiltNurFuerDenselbenTunnel`. Nachbau: nennt jetzt „Hof“ |
| N2 Löschen beendet die Pause | bestanden | `TunnelController.swift` `ersetzen`. `testLoeschenInDerPauseLaesstDiePauseStehen`. Nachbau mit und ohne Notbremse: Pause und Ende bleiben, Regeln bei iOS aus, Internet nicht angehalten |
| N3 Fehler beim falschen Zuhause | bestanden, Rest O1 | `fehlerVergessen` beim Wählen und Löschen, auch für späte Antworten von iOS. `testDerFehlerBleibtBeiSeinemZuhause` |
| N4 „Der bisherige Tunnel bleibt“ ohne Tunnel | bestanden | `stehtEiner`, `uebernehmenWennFrei`, `EinrichtenAnsicht.swift` `tunnelLaeuft`. `testEinBlosserVersuchHaeltDasNeueZuhauseNichtAuf`. Nachbau: iOS bekommt das neue Zuhause, auch beim Wählen |
| N5 Neue Adresse kommt nie an | bestanden, Rest O3 | `zugangMerken` überlebt den Neustart, `Bedienung.swift` `verbinden`. `testAbgelehnterZugangWirdVorDemVerbindenNachgeschrieben`. Nachbau: Der Tunnel führt zur neuen Adresse |

## Schwerpunkte
- **„Verbunden“ ohne Tunnel? Nein.** Abschluss: Titel, grüne Röhre und „Fertig“ kommen nur bei `.verbunden` (`HeimErinnerung.swift` `ErstesLicht`, `testAbschlussSagtNurWasStimmt`). „Gespeichert“, „pausiert“ und „wieder getrennt“ sagen selbst, dass nichts verbunden ist. Die neue Zeile der WLAN-Prüfung nennt nur Aufbau, Abriss und Fehler, nie Schutz.
- **Hängt das Internet fest?** In der Pause nicht. Mit Notbremse und Auto-Schutz hält iOS es an, wenn das Zuhause nicht antwortet; das ist gewollt, steht da, und der Weg hinaus ist da. Einziger neuer Sonderfall: O4.
- **Löschen in der Pause:** Die Frage „übernimmt ohne Pause?“ hat sich erledigt. Das nächste Zuhause übernimmt **mit** Pause, gleichem Ende und Mitteilung. Das passt zu M3.
- **Kennwörter und Schlüssel: bestanden.** Sie liegen nur im Schlüsselbund (`AppDaten.swift` `anlegen`, `aendern`, `aendernWireGuard`). Neu gespeichert wird außerhalb nur die Kennung eines Zuhauses (`heimtunnel.zugangOffen`). Auch „Zugang prüfen“ ändert den vorhandenen Eintrag und legt kein zweites Zuhause an.

## Neue Mängel
- **O1 Wählen während eines Versuchs: Der Fehler steht beim falschen Zuhause (klein, Rest von N3; im Nachbau gezeigt)** · `Bedienung.swift` `zielWaehlen`, `TunnelController.swift` `letztenFehlerHolen`. Ablauf: „Nach Hause tunneln“ zu „Wien“, während „Verbindet …“ unter „Zuhause“ auf „Eltern“ tippen. Scheitert „Wien“ danach, nennt „Unterwegs“ „Eltern“ mit „Prüfe Benutzername und Kennwort“, und „Zugang prüfen“ öffnet „Eltern“. Klein, weil es genau in die Sekunden des Versuchs fallen muss und der nächste Versuch es berichtigt. · Lösung: den Fehler mit der Kennung des Zuhauses merken, zu dem der Versuch ging, und nur dort zeigen. · Test: Attrappe in `.connecting` zu „Wien“, „Hof“ wählen, Versuch scheitert mit `error.auth`: Für „Hof“ steht kein Fehler da.
- **O2 „Zugang prüfen“ führt bei falscher Adresse auf die falsche Seite (klein, neu)** · `EinrichtenAnsicht.swift` `zugangPruefen`, `HeimErinnerung.swift` `liegtAmZugang`. Ablauf: Beim Einrichten die Adresse vertippt. Der Abschluss sagt „Die Adresse deines Zuhauses wurde nicht gefunden. Stimmt die Serveradresse?“, der Knopf öffnet aber Benutzername und Kennwort. Zur Adresse geht es nur über den Pfeil zurück. Kommt im Alltag vor, schadet aber nicht. · Lösung: bei `error.server.notfound` zur Seite `.adresse` wechseln. · Test: Ziel der Seite je Fehler prüfen (`error.auth` → Zugang, `error.server.notfound` → Adresse).
- **O3 Nachgeschriebener Zugang gilt nicht für den stehenden Tunnel (klein, Rest von N5; im Nachbau gezeigt)** · `TunnelController.swift` `abgleichenJetzt`. Ablauf (Plus, Auto-Schutz): Tunnel steht, neue Adresse wird von iOS abgelehnt, App später wieder öffnen. Sie schreibt die neue Adresse und vergisst den Merker; der Tunnel läuft bis zum nächsten Verbinden zur alten Adresse desselben Zuhauses. Selten, weil iOS die Erlaubnis dann schon hat. · Lösung: war `zugangOffen` gesetzt und führt der Tunnel dorthin, danach neu verbinden wie in `geaendert`. · Test: verbunden, Ablehnung, neue Adresse, Annahme an, `abgleichen`: `tunnelAdresse` ist die neue.
- **O4 Nimmt iOS das Löschen nicht an, bleibt das gelöschte Zuhause bei iOS (klein, durch N2 leicht verschärft; im Nachbau gezeigt)** · `TunnelController.swift` `ersetzen` (`guard eingerichteteID == nil`). In der App ist es weg, seine Kennwörter auch, iOS versucht es weiter; mit Notbremse ist das Internet angehalten. Früher schrieb die App das nächste Zuhause trotzdem darüber. Ein Tipp auf „Nach Hause tunneln“ behebt es (Nachbau). Dass iOS das Löschen ablehnt, ist sehr selten. · Lösung: nach einem Fehler trotzdem `uebernehmenJetzt(naechstes)` versuchen. · Test: `behaelt` an, `loeschen(wien)`: bei iOS steht „Hof“, Pause bleibt. Der vorhandene Test erwartet heute das Gegenteil und müsste mit.

## Verlorene Funktionen
Keine. „Fertig“ heißt jetzt je nach Lage „Schließen“, „Später“ oder „Im Hintergrund weiter“ und schließt weiter das Blatt; der Versuch läuft dabei weiter. In der WLAN-Prüfung ersetzt die Zeile „Zuhause antwortet nicht“ den Satz „Bank und E-Mail erst öffnen, wenn der Tunnel steht“; dass kein Tunnel steht, bleibt sichtbar.

## Acht Sprachen und Datenschutz-Dateien
Bestanden. Die sechs neuen Texte und der geänderte Satz sind in allen acht Sprachen da. An Datenschutz-Dateien, Erweiterung, `project.yml` und Kern ist nichts geändert, das Urteil aus Lauf 12 gilt weiter: C617.1 steht in der Datei der Erweiterung, die App selbst braucht es nicht. Es verlässt nichts Neues das Gerät.

## Wartet auf Fotos (Lauf 52188564135 stand bei Abschluss in der Warteschlange)
- Neu: `8s` und `10w` (falsches Kennwort dunkel und in größter Schrift), `8t` (gescheiterte WLAN-Prüfung dunkel) und die übrigen neuen Zeilen in `screenshots.txt`.
- Schlüssel in voller Breite, verdeckte Punkte ohne „…“, Antwort-Tasten.

## Nur am Gerät prüfbar
- Alles aus Lauf 12: iOS beim Überschreiben, Wechseln und Löschen mit stehendem Tunnel; ob der Grund nach falschem Kennwort an einer echten FRITZ!Box ankommt; Notbremse beim ersten Versuch; Mitteilung; VoiceOver.
- Neu: ob iOS beim Ablösen eines bloßen Versuchs (N4) sauber endet und danach das neue Zuhause verbindet; ob iOS beim Wiederherstellen den alten Beginn nennt (N1).

# Heimtunnel (Homevia) – Lauf 14, 28.12., Funktion
**Urteil: am Quelltext NICHT BESTANDEN**, wegen eines mittleren Mangels (P1). Er ist **alt**, nicht von Lauf 14, und mir in Runde 13 entgangen: Mit Auto-Schutz kann die App „Dein Verkehr läuft über Hof“ sagen, während der Tunnel zu „Eltern“ führt. Der Auftrag selbst ist erfüllt: O1 bis O4 sind behoben, bei O1 mit einer Nebenwirkung (P2). Schwer 0, mittel 1, klein 2.

**Berichtigung zu Runde 13:** Der Satz „In keinem gefundenen Fall …“ galt nur für die damals geprüften Abläufe. Den Ablauf von P1 zeigt der Nachbau auch am Stand 4f9d77ecf.

**Stand:** `claude/vpn-leitbild` dd5a29d99ccdfe4eb00682f7fe074a85b5bf2ac3 gegen 4f9d77ecfe349cac3504e9e6c3402f5cfb5168d1. Pfade ab `Apps/Heimtunnel/`. Geprüft an Quelltext, Tests und eigenem Nachbau (echter `TunnelController` und `TunnelBedienung` unter Linux; das iOS-Modell ist meine Annahme). Keine Design-Noten.
**CI 52266789753 und Fotos 52267037203:** beide standen bei Abschluss noch in der Warteschlange. Der Stand ist also **noch nie auf dem Mac gebaut oder getestet**. Im Quelltext stehen 258 Tests (vorher 251). `check_strings.py`: Übersetzungen OK.

| Punkt | Ergebnis | Beleg |
|---|---|---|
| O1 Fehler beim falschen Zuhause | bestanden, Nebenwirkung P2 | `TunnelController.swift` `gewaehlt`, `fehlerMelden(_:von:)`; `testFehlerEinesLaufendenVersuchsBleibtBeiSeinemZuhause` |
| O2 „Zugang prüfen“ zur Adresse | bestanden | `EinrichtenAnsicht.swift` `pruefSeite`; `testZugangPruefenOeffnetDieSeiteMitDemFehler` |
| O3 Später angenommener Zugang | bestanden | `abgleichen` verbindet neu; `testNachgeschriebenerZugangGiltAuchFuerDenStehendenTunnel`. Nachbau mit iOS-VPN und WireGuard: führt zur neuen Adresse |
| O4 Löschen abgelehnt | bestanden, Sonderfall unter P1 | `ersetzen`; `testAbgelehntesLoeschenLaesstNichtDasAlteStehen`. Nachbau: vier Paare aus iOS-VPN und WireGuard |

## O3 und O4: die drei Fragen
- **Zum falschen Zuhause?** Nein. O3 beginnt nur neu, wenn Tunnel und eingerichtetes Zuhause dasselbe sind. Nach O4 führt der Tunnel immer zum nächsten Zuhause. Nur der Name kann dabei fehlen (P1).
- **Notbremse still aus?** In allen gezielten O3- und O4-Abläufen nein: bei iOS und in der App danach an. Antwortet die neue Adresse nicht, steht „Internet angehalten“ da. Während des Neubeginns ist der Tunnel kurz weg; ohne Notbremse läuft das Internet so lange direkt, wie beim Ändern selbst.
- **Schutz angezeigt, obwohl keiner besteht?** Nein. Lehnt iOS Löschen und Schreiben ab, steht der alte Tunnel wirklich noch; die App sagt „verbunden“ ohne Namen und zeigt den Fehler.
- **Offen geblieben:** In 2 von 1.215 zufälligen Lagen (beide im selben Ablauf, nach dem Löschen des einzigen Zuhauses und „Trennen“) wichen App und Modell bei der Notbremse voneinander ab. Acht gezielte Versuche und ein zweiter Zufallslauf mit der Lösung zu P1 zeigten es nicht. Die Ursache kenne ich nicht, es kann am Modell liegen.

## Mängel
- **P1 Falsches Zuhause nach dem Wechsel von WireGuard zum iOS-VPN (mittel, alt; im Nachbau an beiden Ständen gezeigt)** · `TunnelController.swift:295` in `uebernehmenJetzt`. Ablauf (Plus, Auto-Schutz an): „Hof“ (WireGuard) antwortet nicht. Unter „Zuhause“ „Eltern“ (FRITZ!Box-IPSec oder IKEv2) wählen. iOS bekommt „Eltern“ und verbindet von selbst, oft bevor die App fertig nachgelesen hat. Bis dahin gilt noch „Hof“ als eingerichtet, und der neue Tunnel bekommt diesen Namen.
  - **Folge:** „Verbunden“, „Dein Verkehr läuft über Hof“, in Wahrheit „Eltern“. Der Name bleibt auch nach einem Neustart der App, bis der Tunnel endet. War „Hof“ ein voller Tunnel, behauptet die App für „Eltern“ mehr, als belegt ist.
  - **Häufigkeit:** 11 von 12 Versuchen im Nachbau, je nach Zeitabstand. Wie oft die Reihenfolge am iPhone so fällt, ist offen. Mittel, weil man gerade dann ein anderes Zuhause wählt, wenn eines nicht antwortet. Wer selbst auf „Nach Hause tunneln“ tippt, ist nicht betroffen, ebenso alle anderen Paare.
  - **Verwandt:** Nach abgelehntem Löschen von „Hof“ (O4) steht aus demselben Grund „verbunden“ ohne Namen da.
  - **Lösung:** im Zweig für das iOS-VPN `eingerichteteID = home.id` gleich nach `speichernRoh()` setzen. Im Nachbau ausprobiert: in allen 24 Kombinationen und 1.232 zufälligen Lagen kein falsches Ziel mehr.
  - **Test:** WireGuard-Attrappe „Hof“ eingerichtet und aus; iOS-Attrappe, die beim Sichern mit Auto-Schutz sofort `.connecting` und `.connected` meldet und erst danach das Laden beendet; „Eltern“ wählen: `laufendeID` ist „Eltern“. Die heutige Attrappe startet nie von selbst, darum fiel es nicht auf.
- **P2 „Der Tunnel startet gleich von selbst“, obwohl er immer wieder scheitert (klein, neu durch O1; im Nachbau gezeigt)** · `TunnelController.swift` `abgewaehltID`, `Bedienung.swift` `zielWaehlen`. Ablauf (Plus, Auto-Schutz): Während „Verbindet …“ zu „Wien“ „Eltern“ wählen, „Wien“ antwortet nicht. iOS behält „Wien“ und versucht es weiter, die App verschweigt jeden Fehler. Dauerhaft stehen „startet gleich von selbst“ und „Nicht warten, jetzt verbinden“ da. Wird „Eltern“ danach gelöscht, verschweigt sie die Fehler von „Wien“ sogar bei „Wien“, bis jemand tippt. Klein: Schutz wird nicht behauptet, der Hinweis „Der Auto-Schutz führt noch zu Wien“ steht da, mit Notbremse steht „Internet angehalten“, und ein Tipp behebt es. · Lösung: Scheitert der Versuch zum abgewählten Zuhause, iOS das gewählte geben wie in `zielWaehlen`; beim Löschen `gewaehlt` für das neue Ziel aufrufen. · Test: Auto-Schutz an, Versuch zu „Wien“, „Hof“ wählen, Versuch scheitert: bei iOS steht „Hof“.
- **P3 „Trennen“ während des Neubeginns wirkt nicht (klein, sehr selten; O3 öffnet den alten Weg auch beim Öffnen der App)** · `neuVerbinden` besteht aus zwei Vorgängen. Wer nach einem nachgeschriebenen Zugang in den Sekunden des Neubeginns „Trennen“ tippt, ist danach wieder verbunden, mit pausiertem Auto-Schutz. Die App zeigt beides richtig an. · Lösung: Beenden und Starten in einem Vorgang; wurde dazwischen getrennt, nicht starten. · Test: `abgleichen` und gleich danach `trennen`: Zustand aus.

## Die zwei geänderten Tests
- **`Runde11Tests`, lange Namen: berechtigt.** Die Auslassung in der Mitte ist abgeschafft, die alte Erwartung wäre falsch. Der neue Test prüft mehr: fünf Namen, 31 Breiten, höchstens zwei Zeilen, kein Bruch im Wort. Folge der Entscheidung: Zwei sehr lange WLAN-Namen, die sich nur am Ende unterscheiden, sehen gekürzt gleich aus.
- **`Runde14Tests`, abgelehntes Löschen: berechtigt.** O4 verlangt das Gegenteil, der neue Test prüft Zuhause, Pause, Ende und „kein Start“. Eine Kleinigkeit fehlt: Lehnt iOS alles ab, prüft er nur noch den Fehler, nicht mehr, dass die Pause bleibt.

## Texte
- **Sicherheitsaussagen:** keine neue ist stärker als die Wirklichkeit. „Bank und E-Mail noch nicht öffnen“ steht nur nach einem Fehler und nur, wo vorher „erst öffnen, wenn der Tunnel steht“ galt. Einzige falsche Erwartung: „startet gleich von selbst“ in P2.
- **Acht Sprachen:** alle vier neuen Texte und der gekürzte Satz sind überall da, der alte Hinweis ist überall entfernt.

## Verlorene Funktionen und Typfehler
- Verloren: keine. Bei größter Schrift fehlt der Erklärsatz zur Bescheid-Frage sichtbar, VoiceOver liest ihn weiter.
- Typfehler: beim Lesen keine gefunden. Die Dateien ohne Oberfläche und `Bedienung.swift` (bis zu den Ansichten) übersetzen unter Linux mit Ersatz für Apples Bausteine. Die Ansichten, besonders das neue `NamenReihe(…) { … }`, prüft erst die CI.

## Offen
- Ergebnis von CI und Fotos. Am Gerät: Reihenfolge bei P1, dazu alles aus Runde 13.

# Heimtunnel (Homevia) – Lauf 14, Nachbesserung, 28.12., Funktion

**Stand:** `ee06e9e9b65607ff210bef6f0f74fc6247e50e04` gegen `dd5a29d99ccdfe4eb00682f7fe074a85b5bf2ac3`. Pfade ab `Apps/Heimtunnel/`. Kein Mac, kein iPhone.
**Urteil: am Quelltext BESTANDEN.** P1, P2 und der Notbremse-Fehler sind behoben, P3 bis auf einen alten Nebenweg. Kein mittlerer Mangel. Noch nicht belegt: Bau und Tests auf dem Mac.

**Wie geprüft:** Diff ganz gelesen. Der echte Steuer-Code lief unter Linux gegen ein Modell von iOS, alter und neuer Stand mit denselben Abläufen und denselben Startwerten. Die Oberfläche wurde dabei nicht übersetzt.

| Prüfung | alt | neu |
|---|---|---|
| 6 Wege × 4 Paare × 12 Versuche: falsches Ziel oder kein Name | 29 von 288 | 0 von 288 |
| Zufall, ein Tipp nach dem anderen (Startwerte 1–6, 11, 12; 7.429 Lagen) | 2 falsche Namen | 0 falsche, 0 fehlende Namen, 0 Abweichungen der Notbremse |
| Zufall, bis zu 3 Tipps fast gleichzeitig, iOS braucht 0 bis 250 ms (Startwerte 1–8; neu 1.584 Lagen) | 1 falscher, 2 fehlende Namen, 5 Abweichungen der Notbremse | 0, 0, 1 (siehe Q3) |

## Die fünf Fragen
1. **P1: behoben.** Kein falscher Name mehr, in keinem Lauf. „Kein Name, obwohl er feststeht“ gibt es nur noch in Q2.
2. **P2: ehrlich.** Wer während eines Versuchs wechselt und wo der Auto-Schutz nicht greift, sieht im vertrauten WLAN ohne Kennwort „Ungeschütztes WLAN“, im Mobilfunk „Mobilfunk“ und „Der Auto-Schutz gilt nur im WLAN“. Kein „Verbunden“, kein „startet gleich“, auch nicht mit Notbremse. Oben rechts steht im vertrauten WLAN weiter „Auto-Schutz an“, wie bisher. In einem fremden WLAN verbindet iOS von selbst zum neuen Zuhause.
3. **P3: behoben** bei „Jetzt neu verbinden“, beim Ändern und beim Öffnen der App: „Trennen“ zu acht Zeitpunkten von 1 bis 230 ms, danach immer aus. Ein Tipp auf „Nach Hause tunneln“ verbindet danach wieder. Rest: Q1. **Testlücke geschlossen:** Lehnt iOS alles ab, prüft der Test jetzt Pause, Ende und Einrichtung; im Nachbau bleibt beides ebenso.
4. **Notbremse: behoben.** Der Bauer hat recht: Die zwei Abweichungen aus meinem letzten Bericht waren ein echter App-Fehler, nicht mein Modell. Alt steht nach „einziges Zuhause löschen, dann Trennen“ beim iOS-eigenen VPN die gelöschte Einrichtung samt Notbremse wieder bei iOS (4 von 4), neu nichts (0 von 4). Nimmt iOS das Löschen nicht an, bleibt die Einrichtung samt Notbremse dort, wie bisher; die Steuerung führt sie richtig als „an“. Ob das ohne Zuhause auf einem Bildschirm steht, ist nicht geprüft.
5. **Fund 40: kein Schutz verloren.** Alle 15.360 Kombinationen aus Zustand, Netz, Schaltern, Pause und Fehler verglichen: 36 ändern sich, alle nur, wenn bei iOS noch ein anderes Zuhause steht als das gewählte. Dort entfallen „startet gleich“ und „versucht es weiter“, was zum gewählten nicht stimmte. „Internet angehalten“ bleibt in jeder dieser Lagen gleich.

## Mängel (alle klein)
- **Q1 „Trennen“ mitten im Wechsel wirkt nicht immer (alt, unverändert).** „Nach Hause tunneln“ zu einem anderen Zuhause und „Zugang prüfen“ sind weiter mehrere Vorgänge. Wer währenddessen „Trennen“ tippt, ist danach verbunden; die App zeigt das richtig an, ein zweiter Tipp trennt. · Lösung: `trennStand` auch in `verbinden` und `nachgebessert` beachten, wie in `neuVerbindenJetzt`. · Test: Wechsel zu „Eltern“ und sofort `trennen`: Zustand aus.
- **Q2 Name fehlt nach abgelehntem Wechsel (neu, sehr selten).** Lehnt iOS das neue Zuhause ab und beginnt genau in diesen Millisekunden von selbst ein Tunnel zum alten, steht „Verbunden“ ohne Namen, bis die App wieder geöffnet wird. Nichts Falsches. · Lösung: `zielUngewiss = false` vor `nachFehler`. · Test: Schreiben ablehnen, Tunnel währenddessen beginnen lassen.
- **Q3 Tipps im selben Augenblick (alt, unverändert).** Löschen oder Notbremse umlegen, während iOS noch ein Zuhause einrichtet: Der Schalter kommt nicht an (die App zeigt, was bei iOS steht, und schreibt es beim nächsten Öffnen), oder die App nennt die Notbremse an, obwohl die Einrichtung schon weg ist. Nur mit Tipps im Abstand von Millisekunden erreicht.

## Tests, Funktionen, Typfehler
- 265 Tests im Quelltext (vorher 258). Keine alte Aussage entfernt. `check_strings.py`: OK.
- Verloren: keine Funktion.
- Typfehler samt `@MainActor`: beim Lesen keine gefunden; Steuerung und Logik übersetzen unter Linux im Swift-5-Modus. Tests und Ansichten prüft erst die CI.

## Offen
- CI 52275426289 (`0daca8a55`, enthält diesen Stand) und Fotos 52267037203 (`f1baf69b9`, noch **vor** dieser Nachbesserung): beide in der Warteschlange, die App ist nicht gebaut.
- Der Prüfzweig hat zusätzlich `PruefFenster` in `HeimtunnelApp.swift` und Änderungen an CI und Foto-Skripten. Das darf nicht in den App-Stand.
- Am Gerät: ob iOS gleich nach dem Speichern von selbst verbindet, wie das Modell annimmt.
