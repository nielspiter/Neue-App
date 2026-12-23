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

