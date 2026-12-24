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
