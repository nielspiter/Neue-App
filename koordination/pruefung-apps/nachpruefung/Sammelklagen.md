# Nachprüfung Restitu (Sammelklagen) · Zweig claude/sammelklagen-leitbild

## Lauf 1 · 22.12.2026 · Commit 1016c6c8e · CI 50933979250 grün (63 Tests)
Nachprüfer: frischer Unter-Agent, hat nicht gebaut. Funktion; Design folgt mit neuen Bildschirmfotos (Lauf 50934340087).

| ID | Urteil | Beleg / Rest |
|---|---|---|
| P1 | bestanden (Gerät ungeprüft) | Models.swift markSent→markRegistered, CaseDetailView RegistrationBody, Tests testRegisteredProceedingHasNoDeadline, testProceedingTextsHaveNoPaymentWordsInAllLanguages. Rest: alte Klagen-Akten im Stand „wartet“ behalten eine Frist (→ Lauf 2) |
| P2 | teilweise | Datei passt zur Befundtabelle; BfJ-Register nicht erreichbar, alle `verified:false`, Registerlink nur allgemein |
| P3 | im Code bestanden, Gerät ungeprüft | SentFlow.afterSent bei erstem „wartet“, Hinweis bei Ablehnung in 8 Sprachen |
| P4 | bestanden mit Vorbehalten | Netzdatei auf hebc7k erreichbar (200, gleich der mitgelieferten). Vorbehalte: eine unbekannte Angabe lässt ganze Datei scheitern; Hinweis „alter Stand“ nur in der Liste (→ Lauf 2) |
| P5 | bestanden (Gerät ungeprüft) | Models.swift CaseFlow, Test testOverdueCaseCanBeClosed |
| P6 | überwiegend bestanden | 7 Klagen in 8 Sprachen, „7 laufende“ entfernt |
| neu | durchgefallen | docs/restitu/privacy.html sagt noch „in der App enthalten“ (→ Lauf 2) |
| P7 | braucht Inhaber | Rechtsprüfung Briefe/RDG, App-Eintrag |

Design-Noten: offen (warten auf Fotos).

### Lauf 1 · Design (frischer Prüfer, alte Noten unbekannt) · Fotos b71d88f35 (Lauf 50934340087, Teil 1 abgebrochen: 1, 9, 11 u. a. noch alter Stand)
leicht/modern 8 · menschlich 7 · eigenständig 6 · Klarheit 7 · Handwerk 5 (vorher 8/8/7/9/7) → Ziel 9 nicht erreicht, Lauf 2.
Neue Aufgaben (Prüfer): D1 Begrüßungsfoto leer · D2 Fristbalken doppelt (Linie + Striche), im Dunkelmodus fehlt er · D3 Hauptknopf in 3b und Summe in 2 von der Menüleiste angeschnitten · D4 Ich/Bezahlseite grau, Du/Sie gemischt, abgeschnittene Zeile, Testtext „Beispielpreise“ (Teil davon im Kern) · D5 „Angaben prüfen“ in jeder Klagen-Zeile · D6 Beispieldaten widersprüchlich („Dez..“, „LUFTHANSA Lufthansa“, drei Reisetage), Platzhalter zu blass.
Hinweis: Marktführer-Bilder fehlen im Repo (Vergleich nur aus Kenntnis).

## Lauf 2 · 22.12.2026 · Umsetzung
Teil A b2abbe2bf (CI 50951749142 grün, 65 Tests): alte Klagen-Akten ohne Frist + Umstellung, Datenschutzseite, Netzliste überspringt kaputte Einträge, Hinweis „alter Stand“ auch im Einzelbild, Bezahlwort-Test über proc.*/reg.*.
Teil B b656b0bc9 (CI 50960140962 grün, 66 Tests): D1 eigene Begrüßung, D2 ein Fristbalken, D3 Knopf über der Leiste, D4 Ich-Seite, D5 Hinweis einmal über der Liste, D6 einheitliche Beispieldaten.
Bleibt im Kern: Du-Form der Kern-Texte, Kartenradius Ich-Seite, Bezahlseiten-Hinweis „Beispielpreise“, Vergleichsbalken. Offen: Platzhalterfarbe #9CA3AF hat nur 2,5:1.
Nachprüfung Lauf 2: wartet auf Fotos-Lauf 50960283500.

### Lauf 2 · Nachprüfung Funktion (frischer Prüfer) · 6d10d9b73 · CI 50951749142/50960140962/50969323370 grün (66 Tests)
A1 alte Klagen-Akten bestanden · A2 Datenschutzseite bestanden (support.html sagt noch „laufende“) · A3 kaputte Einträge bestanden · A4 Hinweis im Einzelbild bestanden · A5 Bezahlwort-Test teilweise (Wortliste lückenhaft) · B1 Begrüßung teilweise (kein Blättern bei sehr großer Schrift → Knopf kann verschwinden; kein Schutzschritt entfallen) · B2 Fristbalken im Code ok, aber Punkt liegt auf der falschen Seite · B3 Knopf über Leiste bestanden (Begriffe Brief/Anschreiben gemischt) · B4 teilweise (Kern-Texte in Du-Form auf Bezahlseite/Erinnerung) · B5 bestanden · B6 bestanden.
→ Lauf 3 beauftragt (alle Punkte oben).

## Lauf 3 · 22.12.2026 · 6377f32f2 · CI 50980813622 grün (67 Tests)
Nachprüfung Funktion (frischer Prüfer): Begrüßung scrollt bestanden · förmliche Kern-Texte DE/ES/IT/NL bestanden, PL 4 Bezahlseiten-Texte noch Du-Form (durchgefallen) · Platzhalter alle passend · Bezahlwörter bestanden · „Brief“ statt „Anschreiben“ teilweise (Store-Text, privacy.html) · Hilfeseite bestanden · Liste/Doppel-IDs/EU-Erkennung bestanden · Fristbalken teilweise (bei 1–6 Tagen Punkt neben „Sie“, aber Gegenseite hervorgehoben; am Fristtag „Sie am Zug“).
→ Lauf 4 beauftragt. Design-Noten: warten auf Fotos-Lauf 50987416009.

### Lauf 3 · Design (neuer frischer Prüfer, Fotos 453bf5791 von 6377f32f2)
leicht/modern 8 · menschlich 7 · eigenständig 6 · Klarheit 7 · Handwerk 6 (Lauf 1: 8/7/6/7/5) → Ziel nicht erreicht.
Neue D-Aufgaben → Lauf 5: D1 Fristband maßstäblich (1 Feld je Fristtag, Markenzeichen, Mini-Band in Akten) · D2 Begrüßung mit Beispielkarte statt Logo · D3 nichts hinter dem Hauptknopf · D4 Bezahlseite (teils Kern) · D5 Ich-Seite mit Summe, ohne Funkel-Symbol · D6 weniger Grautext (Verfahren, Fristen).
Lauf 4 (b637308e6, Funktions-Rest) wartet auf CI 50998118684.

## Lauf 4+5 · 22.12.2026 · b637308e6, 30de7e765 · noch nie gebaut (Mac-Läufer knapp, CI 51019312142 neu angestoßen)
Nachprüfung Funktion (frischer Prüfer, nur Quelltext, daher höchstens „halb“): PL förmlich halb · Kern-Text-Test halb (schlägt laut fehl, wenn Kern fehlt) · Brief/Hilfeseite Text bestanden · Mehrzahl halb (IT/ES „1 aperte/abiertos“) · Fristband halb (Vorlesetext bei Tag 0/überfällig/Stufe 2) · Akten-Miniband halb · BallLine-Reste bestanden · Begrüßung halb · **Prüfen-Haken durchgefallen**: auch einschränkende Gründe bekommen ✓; außerhalb EU-Recht zeigt die App „Der Flug fällt unter das EU-Recht“ (falsche Aussage, alter Fehler) · Ich-Kopf halb · Verfahren halb · Fristen-Zeile teilweise (Bahn/Bus leer, „FRA → “).
→ Lauf 6 beauftragt.

## Lauf 6 · 22.12.2026 · 221c9642e · CI 51043144215 grün (72 Tests, erster Bau von Lauf 4–6)
Nachprüfung Funktion (frischer Prüfer, mit Testbelegen): bestanden: Flug außerhalb EU (testInboundNonEUCarrierNotCovered, testReasonKinds), Haken/Minus-Einordnung aller Gründe, Ich-Kopf 8 Sprachen (testPluralTexts), Fristband maßstäblich + Vorlesetext (testFristbandIsProportional, testFristbandAccessibility), Fristen-Zeile (testRouteLine), PL förmlich (testCoreTextOverridesAreFormal), Prozentzeichen, P1, P5, P6. halb: Ansicht ReasonRow, Stand-Zeile, Begrüßungskarte, P2 (Register gesperrt), P4 (Nachladen am Gerät ungeprüft). Am Gerät ungeprüft: P3.
Neu offen: am Fristtag „hat noch 0 Tage“ ohne eigenen Satz; BEGRUENDUNG.md nennt noch DeadlineThread/Fristfaden; Förmlichkeitstest lückenhaft (DE-Verben, PL-Befehlsknöpfe aus dem Kern); DE Ich-Kopf ohne „im Jahr“.
Design-Noten Lauf 6: warten auf Fotos-Lauf 51092184261.
