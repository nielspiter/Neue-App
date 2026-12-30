# Soll-Konzept: Nachtbuch (Schlaf-Tagebuch und sanfter Wecker)

Stand: 14.12.2026 · Leitbild: Sleep Cycle (`LEITBILD.md`) · Code-Stand: noch kein Code · Punktzahl: keine (prüft Zugang 1) ·
Vermerk: Vorsprung ungeprüft

## Spitzenplan (30.12.2026)
**Hauptsache:** Abends ein Tipp auf die Sonne, morgens leise geweckt, ein Wort zur Nacht, fertig.

| Seite | Wozu | Hauptaktion | Wie es weitergeht |
| --- | --- | --- | --- |
| Nacht | sehen, ob der Wecker steht und ob er sicher klingelt | Wecker stellen, danach Bettzeit merken | Nachtbildschirm |
| Weckzeit | Uhrzeit und sanften Anstieg wählen | Wecker auf 7:00 stellen | zurück zu Nacht, mit Haken |
| Es klingelt | schlaftrunken das Richtige treffen | Aufstehen, Ton aus | Morgen-Eintrag |
| Morgen-Eintrag | ein Wort genügt, der Rest ist freiwillig | Eintrag speichern | Tagebuch, die neue Linie wächst |
| Tagebuch | jede Nacht finden | Nacht antippen | ändern oder löschen |
| Verlauf | was die eigenen Einträge zeigen | Zeitraum wählen | Nacht antippen |
| Ich | Schlafplan, Protokoll, Einstellungen | Zeile antippen | je eine kurze Seite |

**Signaturmoment:** „Bettzeit merken“: Die Sonne geht unter und die Startseite wird zur Nacht (0,8 Sekunden, ein leiser Ruck beim Tippen). Er ist
schon da und bleibt so: Die Knöpfe gehen währenddessen, bei „Bewegung reduzieren“ ist es sofort dunkel. Kein zweiter Moment dazu.

**Gefunden und behoben**
- ✓ „Später“ und „Abbrechen“ im Morgen-Eintrag warfen Eingetragenes still weg. Jetzt fragt die App, wenn etwas geändert wurde.
- ✓ Klingelte der Wecker, während ein Eintrag offen war, ging er verloren. Jetzt kommt er nach dem Aufstehen wieder.
- ✓ Nacht oder Schläfchen löschen: sofort, danach „Rückgängig“ statt Nachfrage. Zurück kommt alles, auch Notizen, Weckzeit und Ort.
- ✓ Misslang das Löschen, konnte eine andere, noch nicht gesicherte Nacht mit verschwinden. Jetzt wird sie zuerst gesichert.
- ✓ Eigene Notizen ließen sich nur durch Gedrückthalten entfernen. Jetzt gibt es dafür ein Wort zum Antippen.
- ✓ „Weiter“ bei der Aufstehzeit wurde grau, ohne zu sagen, warum. Jetzt steht der Grund unter dem Rad.
- Weckzeiten-Rechnung geprüft: kein Fehler belegt, nichts geändert.

**Bleibt mit Nachfrage:** Wecker ausschalten (sonst verschläft man durch einen Fehltipp), Nacht beenden oder verwerfen, Vorschlag nicht
eintragen, alle Daten löschen.

**Mögliche Probleme und Vorsorge**
| Problem | Vorsorge | Wie prüfen |
| --- | --- | --- |
| iOS beendet die App nachts | Ersatzwecker des iPhones, dazu Mitteilungen; die Startseite nennt, was wirklich steht | eine Nacht am Gerät, App beendet |
| Zu leise, Kopfhörer, stumm | Warnung auf der Startseite und nachts; Liste „So klingelt der Wecker“ | am Gerät je einmal |
| Erlaubnis abgelehnt | App läuft weiter, sagt „Es klingelt nur, solange Tintono offen ist“ | Bild 02-nacht-ohne-erlaubnis |
| Datenverlust | ganz oder gar nicht sichern, Fehler wird gemeldet | `FunktionTests`, `SpitzenTests` |
| Apple fragt nach dem stillen Ton | läuft nur bei gestelltem Wecker, Grund steht in `APPREVIEW.md` | vor dem Einreichen |
| App wirkt wie ein Medizinprodukt | misst nichts, stellt nichts fest, „kann auch Zufall sein“ | Texte in 8 Sprachen |
| KI-Ausfall | betrifft die App nicht, sie nutzt keine KI | – |

**Am echten iPhone prüfen:** eine ganze Nacht gesperrt; einen Eintrag ändern, während der Wecker klingelt; löschen und zurückholen mit
VoiceOver; „Rückgängig“ in größter Schrift auf dem SE; Akkuverbrauch.

**Nur Niels:** Name und Marke; Preis; Ja zum Einreichen nach der Nacht am eigenen iPhone.

## 1. Anspruch
Wer abends kurz einträgt und morgens sanft geweckt werden will, führt mit Nachtbuch in unter 30 Sekunden pro Tag ein
vollständiges Schlaf-Tagebuch, das beim Arzttermin als Protokoll vorliegt, ohne dass Daten das iPhone verlassen.
Stärkste Alternativen: Sleep Cycle (misst, aber fast alles Abo), der eingebaute iPhone-Wecker (gratis, kein Tagebuch),
ein Papier-Schlaftagebuch vom Arzt.

## 2. Bedarfsblatt
| Wer zahlt | Moment | Wie oft | Heutige Alternative | Modell | Beleg |
| --- | --- | --- | --- | --- | --- |
| Erwachsene mit unruhigem Schlaf, Schichtarbeit, „will regelmäßiger schlafen“ | Morgens nach schlechter Nacht; vor dem Arzttermin | täglich | Sleep Cycle 39,99 €/Jahr (vermutet), Papier | Abo Jahr/Monat | mittel (Leitbild verkauft seit Jahren) |

Zurückstellen, wenn nach 4 Wochen Test weniger als 20 % der Testnutzer an 5 von 7 Tagen eintragen.

## 3. Freigabetest (keine Foto-KI)
- Die App misst nichts; sie zeigt nur, was der Nutzer einträgt, und Zeiten aus Start/Stopp der Nacht.
- Schluss: Durchschnitte und Vergleiche („Nächte mit Kaffee: Gefühl 2,9 statt 3,8“) mit dem Satz „Zusammenhang, keine Ursache“.
- Nie: Diagnose, „Schlafstörung“, „Schlafapnoe“, Schlafphasen, Gesundheitswert. Hinweis „bei anhaltenden Beschwerden ärztlich
  abklären“ im Profil und im PDF.
- Sperrfehler: Wecker klingelt nicht (siehe Pflicht 2).

## 4. Konkurrenz
| App oder Weg | Stärke | Schwäche | Beleg |
| --- | --- | --- | --- |
| Sleep Cycle | Wecker im Fenster, Verlauf, bekannt | gratis kaum nutzbar, Wecker-Ausfälle, viel Werbung fürs Abo | LEITBILD.md |
| iPhone-Wecker + Schlafen-Fokus | gratis, zuverlässig | kein Tagebuch, keine Auswertung | – |
| Papier-Schlaftagebuch | vom Arzt verlangt | lästig, keine Auswertung | – |

## 5. Pflicht
| Nr. | Punkt | Woran ein Test es erkennt |
| --- | --- | --- |
| P1 | Menü wie Leitbild: Nacht · Tagebuch · [Gute Nacht] · Verlauf · Ich | Bildschirmfoto Leiste |
| P2 | Wecker zuverlässig: sanft ansteigend im Fenster bei offener App; Sicherung über Mitteilungen mit Ton zur Weckzeit (AlarmKit ab iOS 26 als nächster Schritt) | Test Wecker-Planer; Hinweis „Sicherung aktiv“ auf dem Nachtbildschirm |
| P3 | „Gute Nacht“ in höchstens 2 Tipps ab Start | Zählung |
| P4 | Morgen-Eintrag in höchstens 4 Tipps | Zählung |
| P5 | Tagebuch je Nacht, Verlauf mit Woche/Monat | Bildschirmfotos |
| P6 | Ehrliche Bezahlseite, Jahr + Monat, kein Wochenabo, 7 Tage Test | Bildschirmfoto |

## 6. Vorsprung
| Nr. | Punkt | Woran ein Test es erkennt |
| --- | --- | --- |
| V1 | Schlafprotokoll als PDF (14 Nächte, Abend- und Morgenfragen) für den Arzttermin | PDF-Test |
| V2 | Gratis bleibt brauchbar: Wecker, Tagebuch, 7 Tage Verlauf; Abo für ganzen Verlauf, Notizen-Vergleich, PDF | Bezahlseite „was gratis bleibt“ |
| V3 | Notizen-Vergleich mit ehrlichem Satz | Verlauf-Foto |

## 7. Vermeiden
Wecker ohne Sicherung; Abo-Werbung bei jedem Öffnen; Gesundheitsversprechen; Meditations-/Geräusch-Inhalte; Daten in der Cloud.

## 8. Datenblatt
Nichts verlässt das iPhone. Keine KI, kein Proxy-Rezept. Mitteilungen/Wecker nur lokal. PDF nur, wenn der Nutzer teilt.

## 9. Preis (Preis-Regel Teil E)
Marktführer Sleep Cycle DE: 39,99 € (vermutlich Jahr), Monat vermutlich 9,99 €. Vorschlag: **35,99 €/Jahr, 8,99 €/Monat**,
7 Tage Test. Am iPhone nachprüfen; der Inhaber kann widersprechen.

## 10. Sprachen (Inhaber 14.12.2026, SOLL.md Nachträge 04:30/04:40)
Erste Fassung in 8 Sprachen: DE, EN, FR, ES, IT, PT, NL, PL. Profil „Ich“ → „Sprache“: „Wie das iPhone“ (Standard) und die 8 Sprachen
im eigenen Namen; wirkt sofort, Datum und Zahlen folgen der Wahl. Kern-Bildschirme (Bezahlseite, Fragebogen) folgen bis zur zentralen
Kern-Aufgabe der Sprache des iPhones. App-Store-Texte und Bildschirmfotos je Sprache vor dem Einreichen.

## 11. Zweiter Schritt (Leitbild-Info, Stand 14.12.2026)
Sleep Cycle hat ein eigenes Konto (auch „Mit Apple anmelden“) und eine Online-Sicherung zum Geräte-Abgleich (nur Premium); eine
Webversion war nicht zu finden (Quellen: support.sleepcycle.com „What is Online backup“, „How do I transfer sleep data between devices“).
Darum als **2. Schritt** nach der ersten Testversion: Abgleich zwischen iPhone und iPad über die **eigene iCloud des Nutzers** (SwiftData
mit CloudKit, privater Bereich, kein eigenes Konto, kein Server, nichts an uns) und auf Wunsch Anmeldung mit Apple-ID nur, falls
der Abgleich sie braucht. Webversion: keine (Leitbild hat keine). Datenblatt bleibt „nichts an den Anbieter“.

## 12. Kein KI-Look (Inhaber 14.12.2026, SOLL.md Nachtrag 18:15 B)
Nachtbuch darf nicht wie „mit KI gebaut“ wirken. Höchstens ein verbotenes Standardmuster (z. B. gleich runde Karten mit Schatten,
Pastell-/Lila-Verläufe, Fortschrittsring als Hauptelement, Symbol im Farbkreis vor jeder Zeile). Pflicht: eigenes Raster mit bewusster
Ungleichheit (Weckzeit groß, Nebensachen klein), mindestens 3 Schriftstufen, eigene Symbole im App-Stil, Diagramme passend zum Schlaf
erfunden (z. B. Nachtstreifen statt Standard-Balken), echte Beispielinhalte, Tonfall ruhig und freundlich. Prüfung blind durch einen
Claude-Unter-Agenten und Astra („KI-Standard oder Agentur?“); Ergebnis in `entwuerfe/abstimmung.md`. Der Gesamtsieger der
Abstimmung wird ohne Rückfrage eingebaut (Vorab-Zusage 18:15 A); alle anderen Entwürfe bleiben in `entwuerfe/` erhalten.

## 13. Marke und Gestaltung (SOLL.md Nachträge 19:40/19:50, 14.12.2026)
1. Internationaler Name: „Nachtbuch“ ist deutsch und wird ersetzt (Funktionen bleiben). Claude und Astra schlagen unabhängig je ≥ 8 Namen vor,
   blinde gemeinsame Bewertung, bis zu 3 Runden, Ergebnis ohne Rückfrage. Vorschläge Claude: `marke/namen-claude-1.md` (Favorit „Aubade“),
   Astra: `frage-name-nachtbuch-1` (cznay1). Marken-, App-Store- und Domainprüfung: Hürde vor Veröffentlichung (aus der Cloud gesperrt).
2. Mehrsprachig von Anfang an: 8 Sprachen, Umschalter Ich → Sprache (gebaut). Name gleich in allen Ländern, Untertitel je Sprache.
3. Reihenfolge: Name → Markenidee (1 Satz) → App-Symbol → Grundstil → Bildschirme. Der Grundstil „Nachtdruck“ (Design-Abstimmung Runde 2) wird nach
   der Namenswahl auf die Markenidee geprüft und bei Bedarf angepasst.
4. Bis zur Wahl bleibt „Nachtbuch“ Anzeigename; Bundle-ID `com.nielspiter.nachtbuch` bleibt (für Nutzer unsichtbar).
