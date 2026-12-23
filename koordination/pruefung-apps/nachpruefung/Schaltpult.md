# Schaltpult (Zapuno) – Nachprüfung
Lauf 2, 23.12.

**Stand:** `claude/fernbedienung-leitbild` 2ff73e9d1. Mac-Lauf 51041286585 grün (49 Tests, 0 Fehler), Prüf-Commit e269faa74; App-Quelltext gleich dem Zweig. Texte in allen 8 Sprachen gleich vollständig. Pfade ab `Apps/Schaltpult/`. Kein Fernseher.

| ID | Ergebnis | Beleg |
|---|---|---|
| P7 / N3 „Gesendet“ bei Google TV | bestanden | `ATVState.openField`, sonst `.noField`; Tests mit und ohne Feld prüfen auch die gesendeten Daten. Rest nach geschlossenem Feld: M3 |
| N1 stumme Tasten | bestanden (Gerät offen) | Verbindung höchstens 2,5 s, Anklopfen 1,5 s, also bis 4 s; im Mac-Lauf fünf Tasten zusammen unter 3 s; wartende Tasten verworfen. Nebenwirkung: M1 |
| N2 neue Adresse | bestanden (Gerät offen) | gleiche Kennung → übernommen, unklar → Rückfrage, alter antwortet → zweiter; Kopplung hängt an der Geräte-Kennung und bleibt. Rest: M2 |
| P8 echte Geräte | offen (Inhaber) | – |

**Zählung:** durchgefallene ID P7 jetzt bestanden · N1–N3: 3 bestanden · durchgefallen 0 · offen 1

## Neue Aufgaben
**Schaltpult-M1 Neu koppeln geht nicht mehr (neu durch den Umbau, schwerster Befund)** · Hat der Fernseher die Kopplung vergessen (zurückgesetzt, Gerät dort gelöscht, bei Sony neuer Schlüssel), führt kein Weg zurück: (1) Samsung und LG zeigen „Zulassen“, die App wartet mit altem Schlüssel aber nur 6 s statt 45 s (Clients.swift, `known == nil ? 45 : 6`) und sagt „Keine Antwort in der Zeit“, ohne auf den Fernseher zu verweisen. (2) Google TV sagt „Bitte den Fernseher zuerst verbinden“; die Suche blendet bekannte Geräte aber aus (`scan`, DevicesView.swift) und meldet „Nichts gefunden“. (3) Über die Adresse von Hand springt `adopt` nur zurück aufs Pult, weil noch ein alter Schlüssel da ist. Vorher koppelte Antippen neu. Einziger Ausweg: Fernseher entfernen und neu anlegen. · Änderung: im Menü des Geräts und an der Fehlermeldung „Neu koppeln“ (alten Schlüssel löschen, `start`); bei LG-„PROMPT“ und Samsung-Wartezeit Hinweis „Bitte am Fernseher Zulassen wählen“ und 45 s. · Abnahme: Test mit Nachbau, der den alten Schlüssel ablehnt und nach 10 s zulässt → gekoppelt, ein Eintrag, gleicher Name.

**Schaltpult-M2 Neue Adresse, während die App offen war** · Nachgesehen wird nur, wenn das Pult neu erscheint oder der Fernseher gewechselt wird (`probe`, PultView.swift). Kommt der Nutzer in die im Hintergrund offene App zurück, meldet jede Taste nur „Der Fernseher antwortet nicht“. · Änderung: `probe` auch bei Rückkehr in die App und nach dem ersten `.notReachable`, höchstens einmal je Minute. · Abnahme: Test: Taste scheitert → `findAgain` läuft einmal, danach neue Adresse.

**Schaltpult-M3 „Gesendet“ nach geschlossenem Suchfeld (Google TV, am Gerät bestätigen)** · `seen` bleibt für die ganze Verbindung an, auch wenn der Fernseher danach Feldzähler 0 meldet. Dann gilt Text wieder als gesendet und wird im Eingabefeld gelöscht. · Änderung: Meldung mit Feldzähler 0 ohne Eingabe-Zähler setzt `seen` zurück. · Abnahme: Test: Feld 3/5, dann „kein Feld“ → `.noField`.

**Urteil:** Alle Aufgaben aus Lauf 1 erledigt. Funktion wegen M1 noch **nicht bestanden**.


---
# Design neu benotet (blind), Lauf 2

# Schaltpult (Zapuno) – Design-Blindprüfung
| Kriterium | Note | Beleg im Bild |
|---|---|---|
| leicht/modern | 8 | 4-pult: großer weißer Ring, klare Tasten; der grauviolette Grund auf jeder Seite macht es matter als Weiß |
| menschlich statt KI | 8 | Fernseher-Umriss mit Füßchen zeigt „Lautstärke 18“; 1-begruessung mit Häkchenliste ist dagegen Standard |
| eigenständig | 8 | Hoher Lautstärke-Schieber mit Zahl am Daumen ist eigen; Steuerkreuz mit grünem OK kennt man |
| Klarheit | 9 | 5-tafel: „Ein / Aus“, „Leiser“, „Lauter“ versteht jeder sofort |
| Handwerk | 7 | 26-tafel-groesste-schrift: Hinweis „Gesperrt …“ füllt vier Riesenzeilen, die Tasten darunter wachsen nicht mit |

Dunkel, Englisch sauber. Polnisch: „Poprzedni kanał“ bricht um, der Pfeil sitzt höher als bei „Następny kanał“ (31).

## Aufgaben nach Wirkung
**Schaltpult-D1 (Markenzeichen) – 4-pult, 5-tafel, 6-apps, 14, 29, 30.** Der Fernseher-Umriss ist die beste Idee, zeigt aber nur eine Textzeile und fehlt auf Tafel und Apps.
Lösung: Umriss 96 pt hoch auf Pult, Tafel und Apps an derselben Stelle; er spiegelt jede Taste: Lautstärke als Balken, Pfeil wandert in Druckrichtung, Sendername „ARD“ 28 pt, App-Name beim Öffnen, nach 2 s Ruhe zurück zum Gerätenamen. Ausschalten: Bild zieht sich zu einem Strich zusammen.
Abnahme: gleicher Umriss auf drei Seiten; nach Tipp auf ARD steht „ARD“ darin.

**Schaltpult-D2 – 26-tafel-groesste-schrift, 25-pult.** Gerade die Seite für Großeltern wächst nicht mit.
Lösung: Hinweis auf „Gesperrt“ mit Schloss kürzen (eine Zeile, höchstens 28 pt); Tasten 120 pt hoch, Schrift 30 pt; Sender zweispaltig. Auf 25 „Zurück“ und „Home“ nur als Symbol 28 pt.
Abnahme: Tastenschrift größer als der Hinweis; „Zurück“ nicht mehr kleiner als „Quelle“.

**Schaltpult-D3 – 18-pult-aus.** Fernseher antwortet nicht, aber alle Tasten sehen voll bedienbar aus; der Hinweis ist grau und 15 pt klein.
Lösung: Ring, Tasten und Schieber auf 35 % Deckkraft, OK grau #C9CED1; im Umriss „Keine Verbindung“ 20 pt schwarz, darunter grüner Knopf „Prüfen“ 44 pt.
Abnahme: genau ein farbiger Knopf auf der Seite (außer Ein/Aus).

**Schaltpult-D4 – 13-bezahlseite und 23-bezahlseite-kern.** Zwei verschiedene Bezahlseiten: „Einmal kaufen/Jahresabo“ gegen „Für immer/Jährlich“; 23 hat drei lose Verweiszeilen und eine Karte, die am Rand abgeschnitten ist.
Lösung: überall Fassung 13; in die leere Mitte den Umriss mit drei kleinen Fernsehern („Wohnzimmer, Küche, Oma“).
Abnahme: jeder Weg zur Bezahlseite zeigt dasselbe Bild.

**Schaltpult-D5 – alle hellen Seiten.** Grund #F2F2F7 wirkt wie iOS-Einstellungen, die weiße Menüleiste schneidet hart ab.
Lösung: Grund #FFFFFF, Tasten #F3F5F6 mit Haarlinie #E3E7E9, Schatten weg; Leiste gleicher Grund mit Haarlinie.
Abnahme: kein Farbsprung zwischen Inhalt und Menüleiste.

**Schaltpult-D6 – 6-apps, 20-zulassen.** YouTube als 120-pt-Kasten mit nur einem Wort, der Rest nackte Liste; beim Zulassen verblasst die Seite zu Nebel mit kleinem Kästchen.
Lösung: Apps als zweispaltige Kacheln 80 pt, Name 20 pt, zuletzt benutzte zuerst. 20: Umriss 200 pt mit nachgezeichnetem Knopf „Zulassen“, darunter Satz 22 pt und „Abbrechen“.
Abnahme: alle Apps gleich groß; auf 20 ist zu sehen, wie es am Fernseher aussieht, und es gibt einen Ausweg.


---

