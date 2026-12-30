# Soll-Konzept: Bibel & Glaube

Stand 14.12.2026 · Verfahren: Leitbild (`LEITBILD.md`, YouVersion) · Code-Stand: Zweig `claude/bibel-leitbild` · Punktzahl: keine
(Zugang 2 bewertet nicht selbst) · Vermerk: Vorsprung ungeprüft.

## Spitzenplan (30.12.2026)
**Hauptsache:** Jeden Tag ein Stück Bibel lesen und sehen, wie das Gelesene golden wird, still und nur auf dem iPhone.

| Seite | Zweck | Hauptaktion | Nächster Schritt |
| --- | --- | --- | --- |
| Heute | Tagesvers und Kapitel des Tages | „Psalm 23 lesen“ | Lesen |
| Lesen | lesen, hören, markieren | „Gelesen, weiter mit …“ | nächstes Kapitel, am Ende „Tag geschafft“ |
| Tag geschafft | der Moment nach dem Lesen | „Fertig“ | „Morgen“ oder „Als Nächstes“ steht da |
| Pläne | Stand und Rückstand | nächstes Kapitel lesen | Lesen, „Alle Tage“ |
| Entdecken | Vers zu einem Thema | Vers antippen | Lesen an der Stelle |
| Ich | was schon gelesen und notiert ist | keine auffällige | Bücher, Markierungen, Gebete |

**Signaturmoment:** Gelesenes wird golden. Das Gold steigt vom Buch her am Blatt hinauf (0,6 s), beim Abhaken auf „Heute“ und auf
„Tag geschafft“ am zuletzt gelesenen Kapitel. „Fertig“ geht sofort. „Bewegung reduzieren“: gleich golden. ✓

**Verstöße und Abhilfe**
- ✓ Plan mit späterem Starttag, vorher fertig gelesen und neu begonnen: Es stand „Plan geschafft“ statt „Tag geschafft“. Jetzt zählt der laufende Durchgang.
- ✓ Bei einem Plan, der erst später beginnt, stand „Morgen“ statt „Als Nächstes“.
- ✓ Ließ sich etwas nicht sichern, schwieg die App. Jetzt steht „Nicht gesichert“ mit dem, was zu tun ist, und nichts sieht gesichert aus, das es nicht ist.
- ✓ Notiz, Gedanke und Gebet: Bei vollem Speicher ging das Blatt zu oder das Feld wurde leer. Jetzt bleibt der Text stehen.
- ✓ „Alle Daten löschen“ setzte die Einstellungen auch dann zurück, wenn das Löschen scheiterte. Jetzt bleibt dann alles.
- ✓ Löschen ging nur über Wischen (Markierungen, Notizen, Lesezeichen) oder langen Druck (Gebete): jetzt auch sichtbar über „…“.
- ✓ Wochentage, Menüleiste und Werkzeuge am Vers konnten kleiner als 11 Punkt werden: jetzt nicht mehr.
- ✓ „Nichts gefunden“ sagt jetzt, was man versuchen kann.
- Bleibt: Die Werkzeuge am Vers öffnen sich nur durch langes Drücken. Ein kurzer Tipp störte beim Rollen; der Hinweis steht im Text, bis man es einmal getan hat.

**Mögliche Probleme**
- Technik: voller Speicher. Vorbeugung: ein Weg zu sichern (`keep`). Prüfung: `testFailedSavingIsSaidAndUndone`, Bild `20-nicht-gesichert`.
- Bedienung: Rückstand entmutigt. Vorbeugung: „Plan ab heute fortsetzen“, Gelesenes bleibt golden.
- Recht: nur gemeinfreie Texte. Vorbeugung: `LIZENZ.md`, Prüfsummen im Test. Keine Lehraussagen, kein „geprüft“.
- Apple-Prüfung: Abo ohne Netz. Vorbeugung: „Käufe wiederherstellen“, Bibel immer gratis. Widget braucht die App-Gruppe bei Apple.
- KI-Ausfall: betrifft die App nicht, sie nutzt keine KI.
- Daten: nur auf dem iPhone, kein Konto. Folge: Beim Löschen der App ist alles weg, außer in der iPhone-Sicherung.

**Am Gerät prüfen:** Gold am Blatt (hell und dunkel, ruckelfrei), „…“ neben langen Versen in größter Schrift, Vorlesen mit Anruf,
Erinnerung, Widget nach Mitternacht.

**Nur Niels:** „Lucevia“ endgültig (Marke, App Store)? App-Gruppe für das Widget bei Apple freischalten.

## 1. Anspruch
Für Christen und Suchende im deutschsprachigen Raum: täglich in der Bibel lesen, einem Leseplan folgen, Verse markieren und
Gedanken notieren, still und privat, ohne Konto. Besser als das Leitbild, wenn: Tagesvers und heutiger Plan-Tag ohne Tippen
sichtbar, ein Plan-Tag in 2 Tipps abgeschlossen, jede Notiz in höchstens 2 Tipps wiederzufinden, keine Daten verlassen das iPhone.
Stärkste Alternative: YouVersion (gratis, riesig) und die gedruckte Bibel.

## 2. Bedarfsblatt
Wer zahlt: Menschen mit festem Lese-Ritual, die viele Pläne und Notizen nutzen und Wert auf Ruhe und Privatsphäre legen.
Moment: nach dem ersten geschafften Plan, beim zweiten Plan. Häufigkeit: täglich. Alternative: YouVersion gratis, Bible Chat
und Scroll The Bible im Abo (ca. 20–40 $/Jahr). Kaufart: Abo Jahr/Monat, 7 Tage Test. Belegstärke: dünn (Leitbild gratis;
Rangliste „in DE wenig Nachfrage“). Zurückstellen, wenn nach 3 Monaten unter 1 % der Nutzer zahlen.

## 3. Freigabetest (statt Foto-Test)
- Bibeltext: 66 Bücher vollständig, Wortlaut der Ausgabe (Prüfsumme der Quelldatei und Bereinigung in `LIZENZ.md`, Test zählt jeden Vers).
- Pläne: jeder Plan-Tag verweist nur auf vorhandene Kapitel (Test).
- Sperrfehler: falscher oder fehlender Vers; Daten verlassen das Gerät; Bibeltext hinter der Bezahlseite.
- Keine KI-Auswertung in Fassung 1 (heikel: Lehrfragen).

## 4. Konkurrenten
| App oder Weg | Größte Stärke | Größte Schwäche | Beleg |
| --- | --- | --- | --- |
| YouVersion | gratis, 2.000+ Übersetzungen, riesige Planauswahl | Startseite unübersichtlich; Notizen schwer wiederzufinden; Konto und Gemeinschaft | `LEITBILD.md` |
| Bible Chat | KI-Gespräch | teuer, KI-Antworten zu Glaubensfragen heikel | `LEITBILD.md` |
| Scroll The Bible | kurze Häppchen zum Wischen | Abo, wenig Tiefe | `LEITBILD.md` |
| Die-Bibel-App der DBG | Luther 2017 | lizenzierte Texte, eher Nachschlagen | `LEITBILD.md` |

## 5. Pflicht
| Nr. | Punkt | Woran ein Test es erkennt | Stand |
| --- | --- | --- | --- |
| 1 | Menü Heute · Bibel · Pläne · Entdecken · Ich | Bildschirmfotos | offen |
| 2 | Lesen mit Buch/Kapitel-Wahl, Übersetzung Luther 1912 / BSB, Schriftgröße, Nachtmodus | Ui-Test, Bildschirmfoto | offen |
| 3 | Vers antippen → Farbe, Notiz, Lesezeichen, Kopieren, Teilen | Ui-Test | offen |
| 4 | Lesepläne mit Tagen, Abhaken, Aufholen, Erinnerung | Unit-Test `PlanProgress` | offen |
| 5 | Tagesvers jeden Tag anders (feste Liste, Datum → Vers) | Unit-Test | offen |
| 6 | Suche im Bibeltext | Unit-Test | offen |
| 7 | Ich: Markierungen, Notizen, Lesezeichen, Gebete, Einstellungen, Über die Texte | Bildschirmfoto | offen |
| 8 | Ehrliche Bezahlseite, Bibeltext immer gratis | Bildschirmfoto Bezahlseite | offen |

## 6. Vorsprung
| Nr. | Punkt | Woran ein Test es erkennt |
| --- | --- | --- |
| V1 | Ganz privat: kein Konto, kein Netz nötig, alles auf dem iPhone | Datenblatt, Flugmodus-Test |
| V2 | Heute-Seite: Tagesvers und Plan-Tag ohne Tippen, Plan-Tag in 2 Tipps erledigt | Tipp-Zählung |
| V3 | Notizen und Markierungen durchsuchbar, nach Buch geordnet | Ui-Test |

## 7. Hauptaufgabe mit Tippern
App öffnen → „Heute“ zeigt Tagesvers und Plan-Karte (0) → „Lesen“ (1) → Kapitel lesen → „Gelesen“ (2) → „Geschafft“-Seite
mit Serie → „Fertig“ (3). Übergabe: zurück auf „Heute“, Karte zeigt morgen.

## 8. Vorlagen-Blatt (Leitbild-Methode)
Übernommen aus YouVersion: Menü, Lesen-Kopf, Vers-Leiste, Plan-Tage mit Abhaken und Aufholen, Tagesvers. Weggelassen:
Gemeinschaft, Videos, KI, Konto, Hörbibel. Eigene Zusätze: Gebetsliste mit „erhört“, Notiz-Suche, alles gemeinfrei und offline.

## 9a. Projektstandard Design (koordination/DESIGN_STANDARD.md, 14.12. 23:25, Vorrang vor Punkt 9)
- Grund Weiß #FFFFFF (dunkel #0B0B0F), Flächen #F6F7F9, feine Linien #ECEDF0, Radius 16, Hauptknöpfe als Pille, Systemschrift SF Pro,
  keine Großbuchstaben-Etiketten. Einziger Akzent Indigo #2D3A9E (Register-Eintrag seit 14.12.), Gold nur klein für die Serie.
- Literata bleibt nur für den Bibeltext (langes Lesen); alle Titel und Bedientexte in SF Pro.
- Offen: Blindtest Claude-Unter-Agent + Astra („leicht, menschlich, keiner anderen App ähnlich“), Entwurfs-Frage v2.

## 9. Kein KI-Look (Pflicht, koordination/SOLL.md Nachtrag 14.12. 18:15 B)
- Verbotene Standardmuster höchstens eins, begründet. Stand Laudes: keine Schatten-Karten (Haarlinien, 2 px Ecken), kein
  2×2-Kachelraster, keine Symbole in Farbkreisen, kein „Guten Morgen“-Kopf (stattdessen große Tageszahl), kein
  Fortschrittsring (Haken je Kapitel, „Tag x von y“), keine Verläufe, kein Emoji, keine Funkel-Symbole, keine Systemschrift
  (Literata + Familjen Grotesk), kein Creme mit Grün/Rost (kühles Hellblau-Weiß + Indigo).
- Pflicht: Rangordnung mit 3 Stufen (Tageszahl groß · Titel Grotesk · Lesetext Literata · Kapitälchen-Etiketten),
  Markenzeichen auf der Startseite: (1) Kalenderblatt mit großer Tageszahl, (2) Lesebändchen-Menüleiste mit „Weiterlesen“;
  echte Beispielinhalte (Luther 1912), Tonfall ruhig und kirchennah ohne Frömmelei.
- Prüfung: Claude-Unter-Agent ohne Vorwissen + Astra blind („KI-Standard oder Agentur?“), Ergebnis in
  `entwuerfe/abstimmung.md`. Nur „Agentur“ besteht.

## Marke und Gestaltung (koordination/SOLL.md Nachträge 14.12. 19:40 + 19:50; entschieden 17.12.2026, Einzelheiten `marke/README.md`)
1. **Internationaler Name: Lucevia** (luce + via = Licht auf dem Weg). 7 Zeichen, kein Wortspiel aus nur einer Sprache, in allen 8 Sprachen
   sprechbar, keine unpassende Bedeutung. Websuche ohne gleichnamige App, Marke oder Website; 12 weitere Kandidaten mit Prüfergebnis in
   `marke/README.md`. Store-Untertitel je Sprache (DE „Bibel lesen, still & privat“, EN „Quiet, private Bible reading“, FR, ES, IT, PT, NL, PL
   siehe README); der Name bleibt in allen Ländern gleich. Offen vor Veröffentlichung: App-Store-Name, DPMA/EUIPO/USPTO (Kl. 9/41), Domains.
2. **Mehrsprachig:** 8 Sprachen und Sprachumschalter (Profil → Sprache) wie bisher; Store-Texte und Bildschirmfotos je Sprache.
3. **Reihenfolge:** (a) Name Lucevia → (b) Markenidee: „Lucevia ist das Licht für den nächsten Schritt: eine kleine Öllampe, die jeden Morgen
   genau so weit leuchtet, wie man heute lesen will (Ps 119,105); still, warm, privat; Indigo-Dämmerung mit einem goldenen Lichtpunkt.“
   → (c) Logo: Öllampe mit goldener Flamme auf Indigo (`marke/logo-gewaehlt-lucevia-hell|dunkel.svg`) → (d) Grundstil „Laudes leicht“
   bleibt und ist aus derselben Idee abgeleitet: Indigo = Dämmerung, Gold nur als Flamme (Serie/Markierung), SF Pro, Literata nur Bibeltext,
   ruhiger Tonfall → (e) Bildschirm-Varianten in diesem Stil.
4. **Abstimmung:** Astra nicht verfügbar, deshalb Claude allein mit blindem Unter-Agenten. Runde 1: Prüfer Lucerna + Lampe; eine Verbesserungsrunde.
   Danach Durchschnitt: Lucevia 30,5 vor Lucerna 30,0 (Lucerna liegt einen Buchstaben neben der Bibel-App „Lucernia“). Logo Lampe 32,0 (einig).
5. **Umsetzung:** Der App-Name in Code, Texten und Symbol ist noch „Bibel & Glaube“. Die Umstellung auf Lucevia und das neue App-Symbol
   kommen als eigener Schritt nach dem Ja der Steuerung; Funktionen und Abläufe bleiben.
