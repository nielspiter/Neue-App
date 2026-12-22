# Schaltpult (Zapuno) – Nachprüfung
Lauf 1, 22.12.

**Stand:** `claude/fernbedienung-leitbild` 80a03c83b. Mac-Lauf 50956081195 grün (36 Tests, 0 Fehler), Prüf-Commit 623356313; Quelltext danach **nicht** geändert (kein Unterschied zum Zweig). Seit dem Umbau gibt es noch keinen TestFlight-Bau.
Pfade ab `Apps/Schaltpult/`. Nur Quelltext und Testprotokoll, kein Fernseher.

| ID | Ergebnis | Beleg |
|---|---|---|
| P1 Router als „Sony“ | bestanden | Sources/TV/Discovery.swift:129-146; Test gegen echten Nachbau-Server (404 und 200-Webseite), Tests/WirkungTests.swift:117 |
| P2 Zeit zum Zulassen, Trennung | bestanden | TV/TVSocket.swift:22-27, Clients.swift:237, :285-290; Tests/WirkungTests.swift:10. Nebenwirkung: siehe N1 |
| P3 neuere Philips | bestanden (ehrliche Absage, keine Kopplung) | Clients.swift:549-587, Discovery.swift:80-83; Tests :151, :160 |
| P4 Einschalten | bestanden, Satz kommt aber evtl. sehr spät (N1) | Store.swift:84-86, :121; `err.power`, `guide.lg.2`, `guide.philips.2` in 8 Sprachen geprüft. Test nutzt 127.0.0.1, das sofort ablehnt; ein ausgeschalteter Fernseher tut das nicht |
| P5 LG-Antworten | bestanden | Clients.swift:426-434, :449-461; Tests :81, :93. Leere Signatur (:322) nur am Gerät klärbar |
| P6 Beispiel zählt nicht mit | bestanden | Store.swift:124-128, DevicesView.swift:206; Test :177 |
| P7 Bezahlseite, „Gesendet“ | **durchgefallen** (nur Google TV) | Bezahlseite stimmt (Recipe.swift:58-69). Aber AndroidTV.swift `type` sendet ohne offenes Suchfeld mit Zählern 0/0 und meldet Erfolg; Anzeige: „Gesendet – erscheint im Suchfeld am Fernseher.“ (`kb.sent`). Test prüft nur Beispiel und Sony |
| P8 echte Geräte | offen (Inhaber) | – |

**Zählung:** bestanden 6 · durchgefallen 1 · offen 1

## Neue Aufgaben
**Schaltpult-N1 Fernseher aus: Taste bleibt lange stumm (neu durch den Umbau, schwerster Befund)** · Problem: Die neue WebSocket-Sitzung hat 3600 s Frist (TVSocket.swift:25). Ist der Fernseher vom Netz, wartet Samsung bis zu 45 s (Clients.swift:237). LG hängt in `ws.send` ganz ohne eigene Frist (:362), bei Befehlen über `request` zweimal hintereinander (:420-423). Vorher waren es 4 s. Kein Hinweis „Verbinden …“; weitere Tasten stauen sich in der Warteschlange (Store.swift:77 begrenzt nur Wiederhol-Tasten). Genaue Dauer hängt von iOS ab, am Gerät messen. Dazu: Bricht das Netz ohne Abmeldung weg, gilt ein Samsung-Tastendruck als gesendet, obwohl nichts ankam. · Änderung: vor jedem Verbinden `TVFinder.isOpen(host, controlPort, 1.5)`, sonst sofort `.notReachable`; nach 10 s Ruhe vor der Taste `sendPing` mit 2 s Frist; bei Fehler wartende Tasten verwerfen. · Abnahme: Test mit einem Port, der nie antwortet (Verbindung angenommen, kein Handschlag) → Fehler nach höchstens 4 s; 5 Tasten hintereinander → zusammen höchstens 5 s.

**Schaltpult-N2 Neue Adresse vom Router: Bezahlseite für den eigenen Fernseher** · Problem: Gespeichert ist nur die IP. Vergibt der Router eine neue, antwortet das Gerät nicht mehr, und „Verbinden“ mit dem neu gefundenen Fernseher gilt als zweites Gerät (`isNew` vergleicht `host`, DevicesView.swift:205-207) → Bezahlseite. · Änderung: gefundenes Gerät gleicher Marke mit gleichem Namen/Modell (oder wenn das alte nicht antwortet, nach Rückfrage) als dasselbe übernehmen, IP ändern, Kopplungs-Schlüssel behalten. · Abnahme: Test: LG auf .5 gespeichert, Suche findet denselben auf .9 → keine Bezahlseite, ein Eintrag.

**Schaltpult-N3 „Gesendet“ bei Google TV ohne offenes Suchfeld** · Änderung: `IMEState` merkt, ob je ein Feld gemeldet wurde; sonst `type` mit eigenem Fehler „Erst am Fernseher das Suchfeld öffnen“. `kb.sent` für Samsung und Google TV auf „Gesendet.“ kürzen (8 Sprachen). · Abnahme: Test ohne IME-Meldung → `type` liefert false.


---
# Design neu benotet (blind), Lauf 1

# Schaltpult (Zapuno) – Design-Blindprüfung
Nicht vorhanden: Koppeln/Code am Fernseher, „nicht erreichbar“, Pult in größter Schrift, Tafel dunkel. Diese Zustände sind nicht bewertet.

| Punkt | Note | Bilddetail |
|---|---|---|
| Leicht/modern | 8 | 4-pult: weißes Steuerkreuz auf #F4F8FB, eine Akzentfarbe, viel Luft. 10-typenschild und 12-profil sind dagegen kartenlastig |
| Menschlich statt KI | 7 | Pult und Wischfläche wirken wie ein echtes Gerät. 10-typenschild (drei Karten mit Symbol im Kästchen) und 1-begruessung (drei Haken) sind KI-Standard |
| Eigenständig | 8 | Lautstärke-Säule mit „18“ als Griff hat keine andere App des Hauses. 6-apps und 7-geraete könnten überall stehen |
| Klarheit | 8 | Pult sofort verständlich; in 3-geraete-leer stehen drei gleich starke Textlinks ohne Hauptweg |
| Handwerk | 6 | 6-apps und 7-geraete über die Hälfte leer; 13-bezahlseite schneidet die Vergleichstabelle nach der Kopfzeile ab; „Sie“ und „du“ gemischt; „Voll“ und „Premium“ für dasselbe |

## Aufgaben nach Wirkung
**Schaltpult-D1 · Markenzeichen „Bild des Fernsehers“ (4-pult, 14-pult-dunkel)**
Stört: Unter „Prog“ bleiben rund 100 pt leer, und das Pult zeigt nicht, was am Fernseher geschieht. Lösung: zwischen Kopfzeile und Tasten ein flacher Fernseher-Umriss, volle Breite × 72 pt, Linie 1,5 pt #101418, Ecken 10 pt, zwei kurze Füße. Darin nur der letzte bestätigte Zustand in 20 pt halbfett: „ARD“, „Netflix“, „Lautstärke 18“, „Stumm“. Bei jedem Tastendruck läuft 0,2 s ein Lichtpunkt #0F8055 von der Taste in den Umriss, erst die Antwort des Fernsehers lässt den Rahmen kurz grün werden. Ohne Rückmeldung nur der Gerätename, nichts erfinden. Der Umriss kehrt klein (44 × 28 pt) in 7-geraete wieder.
Abnahme: Umriss mit Zustand oben; Abstand unterste Tastenreihe zur Menüleiste höchstens 40 pt.

**Schaltpult-D2 · 13-bezahlseite, 16-bezahlseite-dunkel, bezahlseite-groesste-schrift**
Stört: Tabelle endet nach „Gratis / Premium“, was man bekommt, bleibt unsichtbar; drei Fußlinks stehen je etwa 45 pt auseinander. Bei größter Schrift ist kein Preis im Angebot lesbar. Lösung: App-Symbol und Tabelle weglassen; Titel linksbündig 32 pt; darunter drei Zeilen 17 pt mit den echten Zusatzleistungen; dann die zwei Preise. Fußlinks in eine Zeile, 13 pt #5B6470, Tippfläche 44 pt. Bei größter Schrift Einleitung auf einen Satz kürzen, Preis unter den Namen.
Abnahme: Leistungen, beide Preise, Knopf ganz sichtbar; nichts angeschnitten; überall „Zapuno Voll“, nirgends „Premium“.

**Schaltpult-D3 · 6-apps**
Stört: sechs gleiche weiße Textkästen, 60 % des Bildschirms leer. Lösung: eine Spalte mit Zeilen, je 64 pt, Name 20 pt halbfett, Trennlinie #E3E8ED, keine Karten; zuletzt geöffnete App oben als 120-pt-Fläche weiß mit Name 28 pt. Letzte Zeile „Reihenfolge ändern“ in #0F8055.
Abnahme: eine App klar größer als die anderen, Liste füllt mindestens zwei Drittel der Höhe.

**Schaltpult-D4 · 3-geraete-leer, 7-geraete**
Stört: Suche ist grauer 13-pt-Text mit Balken, darunter drei gleichrangige Links; in 7-geraete ist „hinzufügen“ lauter als das Gerät. Lösung: beim Suchen großer Umriss aus D1 (200 × 120 pt) mittig, darunter „Fernseher einschalten“ 28 pt, „Wir suchen im WLAN“ 17 pt. Darunter ein weißer Knopf „Typenschild fotografieren“ 52 pt; die anderen zwei als 15-pt-Textlinks. In 7-geraete „Fernseher hinzufügen“ als Textzeile mit Plus, grüne Fläche entfällt; Gerätezeile 88 pt.
Abnahme: ein Hauptweg je Bildschirm; in 7-geraete keine grüne Vollfläche.

**Schaltpult-D5 · 1-begruessung, 10-typenschild, 11-typenschild-ergebnis, 12-profil**
Stört: „Ihr Fernseher“ neben „dein Foto“; Fragebogen und Profil auf #F2F2F7, Pult auf #F4F8FB; im Prüfschein grüner Platzhalter statt Foto. Lösung: durchgehend „Sie“, Grund überall #F4F8FB. 10-typenschild: drei Zeilen mit Trennlinie, ohne Karten und Symbolkästchen, je höchstens zwei Zeilen. 11: Foto des Schilds in voller Breite × 160 pt, erkannte Modellnummer grün umrandet, „Geht“ 40 pt daneben.
Abnahme: kein „du/dein“, ein Grundton, echtes Schild im Bild.

**Schaltpult-D6 · 4-pult gegen 14-pult-dunkel**
Stört: „Quelle/123/Tastatur“ hell oben, dunkel unten. Finger lernen Orte. Lösung: in beiden unten (Daumennähe), Tasten mindestens 52 pt hoch; „Zurück“ hat links und rechts mindestens 10 pt Rand.
Abnahme: helles und dunkles Bild sind deckungsgleich angeordnet.
