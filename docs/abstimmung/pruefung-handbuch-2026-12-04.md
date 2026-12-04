# Schlussprüfung des Handbuchs als Neuer (Auftrag A-2026-12-04-0)

- Datum: 4.12.2026
- Geprüft von: Zugang 2, Modell Fable 5.2
- Stand der gelesenen Zweige: Regelwerke `claude/project-thread-cznay1` @ `e6699259`; Sammelzweig `claude/project-thread-hebc7k` @ `ba12e584`
- Gelesen (vollständig): `CLAUDE.md`, `docs/BAUHANDBUCH.md`, `docs/ERFAHRUNG.md`, `docs/UEBERGABE.md`, `docs/LEHREN.md`, `docs/MESSLATTE.md`, `docs/PORTFOLIO.md` (cznay1). Stichproben: `docs/SCHLEIFE.md`, `docs/NEUE_APP_HINZUFUEGEN.md`, `docs/VARIANTEN.md`, `docs/abstimmung/*` (cznay1); `CLAUDE.md`, `docs/NEUE_APP_HINZUFUEGEN.md`, `scripts/aktive_apps.txt`, `proxy/wrangler.toml`, `Apps/*/APP.md`, `Recipe.swift` (Sammelzweig).
- Zeilennummern beziehen sich auf die Datei im genannten Stand. Nichts am Repo geändert außer dieser Datei.

## 1 Was ein Neuer am ersten Tag falsch machen würde

1. **Vom falschen Zweig starten.** Auf dem Sammelzweig nennen `CLAUDE.md` Z. 21 und `docs/NEUE_APP_HINZUFUEGEN.md` Z. 10–11 weiter „Basis-Zweig `t4magn`“. Das Handbuch sagt, beides sei „am 4.12. berichtigt“ (BAUHANDBUCH Teil E, Vorrang-Tabelle, Zeile „Basis-Zweig“, Z. 334); berichtigt ist es nur auf cznay1. Wer nach Vorschrift vom Sammelzweig startet, bekommt die alte `CLAUDE.md` automatisch geladen.
2. **Die Regelwerke gar nicht finden.** `BAUHANDBUCH.md`, `ERFAHRUNG.md`, `UEBERGABE.md`, `LEHREN.md`, `docs/design/PREMIUM_LEITFADEN.md` und `docs/abstimmung/` fehlen auf dem Sammelzweig; die dortige `CLAUDE.md` erwähnt weder Handbuch noch zweiten Zugang. Einzige Brücke ist UEBERGABE Abschnitt 0, die man dafür schon kennen muss.
3. **Alte Regelfassungen lesen.** `SCHLEIFE.md`, `MESSLATTE.md`, `PORTFOLIO.md`, `VARIANTEN.md`, `RUNDEN.md` liegen auf beiden Zweigen in verschiedener Fassung (Portfolio auf dem Sammelzweig: Stand 28.11., ohne Tabelle „Alle Apps heute“). Wer im eigenen App-Zweig `docs/PORTFOLIO.md` öffnet, liest Überholtes. Die Regel „nur per `git show FETCH_HEAD:`“ steht nur in UEBERGABE Abschnitt 0 (Z. 20).
4. **cznay1 einmischen**, um die Regeln „dabeizuhaben“. Verboten (UEBERGABE Abschnitt 0, Z. 20: alter Code), aber naheliegend, weil das Handbuch die Regelwerke als normale Pfade `docs/…` nennt.
5. **Die Kopiervorlage übernehmen und damit die Design-Abnahme reißen.** `NEUE_APP_HINZUFUEGEN.md` Checkliste 3 sagt `cp -R Apps/Restlos` und Z. 121 empfiehlt `theme.font(...)`. Handbuch Schritt 6 (Z. 225) verlangt von Anfang an `theme.system = .premium` und nur `textRole`. Auf dem Sammelzweig hat Restlos kein `.premium` und 49 Stellen `theme.font`.
6. **Drei Abos anlegen lassen.** `NEUE_APP_HINZUFUEGEN.md` Checkliste 6 (Z. 58) und `docs/EINRICHTUNG.md` Z. 55 sagen „drei Abos“; Messlatte Nr. 23 (Z. 263) und dieselbe Datei Z. 41 sagen „kein Wochenabo“ (also zwei).
7. **Mac-Läufe verbrennen.** `[fotos:<App-Name>]` statt Bild-Präfix; Bau von Hand über `workflow_dispatch`; Push während des eigenen Baus; Push mit nur `.md` während ein Bau wartet; Datei unter `scripts/` ändern (baut alle Apps); `git pull --rebase`. Alles steht da, aber verteilt auf Handbuch Schritt 5 „Fallen“ (Z. 196–208) und ERFAHRUNG G3 (Z. 101–107), nicht in der Checkliste, nach der man baut.
8. **Den Inhaber im Chat fragen** oder ihm eine Klick-Anleitung schreiben. Verboten für Zugang 2 (UEBERGABE Abschnitt 3, Z. 102 und Z. 113; Handbuch Teil E, Z. 472–476). Die Form der Karte ist beschrieben, das Dateiformat für „Fragen als Datei“ nicht.
9. **Selbst messen oder bewerten.** Modellvergleich fahren (Handbuch Schritt 7 liest sich wie eine Anleitung dazu), Astra selbst aufrufen, die App selbst mit Punkten bewerten. Verboten nach Handbuch Teil E „Schluss mit Modellvergleichen“ (Z. 427) und UEBERGABE Abschnitt 3 (Z. 98) und 5 (Nr. 3, 5).
10. **Preise aus dem Code für gültig halten.** `scripts/asc_preise.json` (Sammelzweig) trägt alte Preise; ERFAHRUNG G2 Z. 61 nennt selbst die Abweichung bei Wiederwert (30,99 gegen 39,99 €).
11. **Werkzeuge suchen, die es hier nicht gibt.** `scripts/ci_zeiten.py` („vor jeder Runde ansehen“, ERFAHRUNG G3 Z. 103) und `scripts/mac-bauer/` (Handbuch Teil D Z. 315, Teil E Z. 557) fehlen auf cznay1 und auf dem Sammelzweig.
12. **Überholtes als geltend lesen**, weil „fest“ davorsteht: Handbuch Schritt 7 „weitere Apps 3 bis 5 €“ (Z. 250) ist laut Vorrang-Tabelle (Z. 329) überholt, trägt aber weiter „fest“; ebenso LEHREN Abschnitt 6 (Z. 67).

## 2 Regeln, die einander widersprechen

| Nr. | Stelle A | Stelle B | Aufgelöst? |
|---|---|---|---|
| W1 | Rangfolge im Handbuch-Kopf (Z. 10): Inhaber, dann Messlatte, dann Handbuch | Handbuch Teil E „Vorrang“ (Z. 323): Teil E geht auch gegen die Messlatte; Messlatte Fassung 3.1 (Z. 197): geht allen älteren Stellen vor, auch `CLAUDE.md` | nein. Offen ist vor allem, ob Einträge „Von: Projekt“ in Teil E (Z. 352, 354) die Messlatte schlagen |
| W2 | Standard-Zweig „zeigt einen alten Stand vom 27.11.“, Hauptzweig fehlt (UEBERGABE Abschnitt 0 Z. 12, Abschnitt 8 Z. 256) | „Standard-Zweig auf `hebc7k` umgestellt“ über den Chrome des Inhabers (Handbuch Teil E, Z. 562) | nein |
| W3 | Den Standard-Zweig stellt nur der Inhaber um, die Sicherheitsprüfung lehnt es ab (ERFAHRUNG G2 Z. 83) | Claude hat ihn selbst umgestellt (Handbuch Teil E, Z. 562) | nein |
| W4 | Pushes direkt auf den Sammelzweig lehnt die Sperre ab (ERFAHRUNG G3 Z. 107); „nie direkt auf dem Sammelzweig“ (UEBERGABE Weg B Nr. 3) | Weg B Nr. 1: Paket belegen, indem die Zeile „auf dem Sammelzweig geändert und hochgeladen wird“ (UEBERGABE Z. 59–63) | nein |
| W5 | TestFlight „je App nur mit seinem Ja“ (Handbuch Schritt 10, Z. 274) | „Seit 2.12. gilt für TestFlight: immer von selbst, höchstens einmal am Tag“ (ERFAHRUNG G2 Z. 85, im selben Satz wie „nur nach dem Ja“) | nein |
| W6 | Höchstens 1 Foto-KI-App je Monat, ähnliche 3 Wochen auseinander (Handbuch Schritt 11, Z. 281) | Wiederwert und Zutatenklar „marktreif bis 31.12.“, GainPlate „Start Anfang Januar“ (PORTFOLIO Z. 24–26), Fangbuch „Einreichen 11.1.“ (ERFAHRUNG G4 Z. 174); dazu „viel mehr Apps viel schneller“ (ERFAHRUNG G1 Z. 36) | nein. Alle bisherigen Apps sind Foto-KI-Apps |
| W7 | Fangbuch „wartet, nicht im Fokus“ (PORTFOLIO Z. 28) | Fangbuch: Saison treibt den Termin, Einreichen 11.1. (ERFAHRUNG G4 Z. 174) | nein |
| W8 | „Erst bei 100 % startet der zweite Zugang“ (UEBERGABE Abschnitt 5 Nr. 1, Z. 195) | Probe 2 ergab 81 %, „Probe 3 folgt“ (Abschnitt 8, Z. 253–255); Zugang 2 ist eingerichtet und hat Aufträge (`auftraege.md`) | nein |
| W9 | Eine App gehört zu jedem Zeitpunkt genau einem Zugang; Wechsel steht in Spalte „Zugang“ (UEBERGABE Abschnitt 2, Z. 49–52) | Wiederwert und Zutatenklar: Zugang 1, zugleich Aufträge A-…-1 und -2 an Zugang 2 (PORTFOLIO Z. 25; `auftraege.md`) | teilweise (nur neue Dateien), steht aber nicht als Ausnahme in der Regel |
| W10 | A1 Sperrpunkt: erstes Ergebnis ohne Kauf, mindestens eine Gratis-Auswertung (MESSLATTE Z. 49); B6 Nr. 4 „tägliche Gratis-Auswertungen“ (Z. 136) | „Wer nicht zahlt, verursacht nach dem Test keine KI-Kosten“ (Handbuch Schritt 4, Z. 135); GainPlate: Foto nur im Test und mit Premium, kein Gratis-Topf (ERFAHRUNG G2 Z. 59) | unklar. Nirgends steht, ob der Start der Gratis-Testzeit als „ohne Kauf“ im Sinn von A1 zählt |
| W11 | Kaufart: kein Einmalkauf (ERFAHRUNG G2 Z. 58, Messlatte Nr. 23) | Messlatte B2 Nr. 4: Einmalpreis für begrenzte Lebensphasen (Z. 107); Handbuch Schritt 4 Art N: Einmalkauf, Saison, Paket prüfen (Z. 161) | teilweise (Nr. 23 nennt es „offen, entscheidet der Inhaber“) |
| W12 | A7 „Spanne und Sicherheitsstufe statt einer Zahl“ (MESSLATTE Z. 60); Fehlerliste „eine einzelne Zahl“ (Z. 551) | Nr. 38a und Handbuch Teil E „Zahl bei unsicherer Schätzung“: GainPlate eine Zahl mit „ca.“, keine Sicherheitsstufe | ja (Teil E, drei Fälle); A7 selbst ist nicht angepasst |
| W13 | Messlatte Nr. 25: „Je App wird gemessen, mit welchem Modell“ (Z. 284); Nr. 36: kein bezahlter Modellvergleich (Z. 374) | Handbuch Teil E: zwei Aufgabentypen, keine Vergleiche je App (Z. 427); zugleich „bezahlte Messungen Wiederwert und Zutatenklar bis 10 €“ (Z. 357) | teilweise (Vorrang-Regel); Nr. 25 steht unverändert |
| W14 | Tagesbericht „morgens und abends“ (SCHLEIFE Z. 249) | einmal abends, 19 Uhr Wien (ERFAHRUNG G1 Z. 13) | ja, aber nur in ERFAHRUNG „Überholt“; SCHLEIFE ist nicht berichtigt |
| W15 | „Keine Kanzlei und kein Steuerberater als fester Schritt“ (Handbuch Teil E, Z. 371–372) | Fahrtenbuch: „Bau startet erst nach der Steuerberater-Antwort“ (ERFAHRUNG G4 Z. 189; PORTFOLIO Z. 30); Abnehmen „bis jemand vom Fach es angesehen hat“ (Handbuch Z. 435) | teilweise; wer die Fachprüfung wann beauftragt, bleibt offen |
| W16 | Autonomie-Regel: jede eigene Entscheidung mit Astra als Gegenstimme (Handbuch Teil E, Z. 360–364) | Zugang 2 entscheidet ohne Gegenstimme (UEBERGABE Abschnitt 3, Z. 95) | ja, als Ausnahme benannt; im Handbuch fehlt der Verweis |
| W17 | Einspruchsfrist Zugang 2: sieben Tage (UEBERGABE Z. 96) | „Nach der Frist gilt die Empfehlung“, Fragen brauchen „ein bis drei Tage“ (Handbuch Z. 406; UEBERGABE Z. 103) | unklar, welche Frist wofür gilt |

## 3 Fragen, die sich aus den Dateien nicht beantworten lassen

1. Welches Modell und welche Reserve gelten für „Erkennen und Einordnen“? (UEBERGABE Abschnitt 8 nennt es offen; Abschnitt 5 Nr. 5 sagt trotzdem „steht im Handbuch“.)
2. Welche Preise haben die Stränge für Zutatenklar, Fundwert, Fangbuch, Fahrtenbuch gewählt, und wer ist dort jeweils der Marktführer? (Handbuch Teil E Preis-Regel nennt nur „uneinig“.)
3. Was genau ist eine „Test-Fassung“ (Kriterien), bei der eine App zu Zugang 2 wechselt? Was ist „bereit zum Einreichen“ gegenüber „einreichbar“ (Messlatte Nr. 11)?
4. Welche Apps sind Zugang 2 zugeteilt? (PORTFOLIO: überall „1“; die Projekt-Anweisungen stehen bewusst nicht im Repo, UEBERGABE Abschnitt 6.)
5. In welcher Form liefert Zugang 2 „Fragen als Datei“, Entwürfe für Anleitungen und Bitten ans zweite Modell (Dateiname, Aufbau)?
6. Was steht im „Plan 6.5“, im „Portfolio-Plan“, im Branchenreport und im Fragebogen? Alle sind Artefakte oder `/mnt/project-files/…` und für Zugang 2 unlesbar (ERFAHRUNG „Verweise“).
7. Hat der Inhaber gegen die Entscheidungen mit Einspruch bis 8.12. und 11.12. widersprochen? Wo sieht Zugang 2 das Ergebnis?
8. Was liefert `get_session` zum Kontingent, in welcher Einheit, und wann beginnt bei Konto 2 die Woche (für „Wochenmitte“)?
9. Erreicht Konto 2 das MacBook des Inhabers? (UEBERGABE Abschnitt 3 Z. 109: offen.) Darf Zugang 2 überhaupt am Rechner des Inhabers arbeiten („Konto 2 nur in Firefox“, Handbuch Z. 550)?
10. Kann Zugang 2 auf cznay1 hochladen, wenn die Sperre Pushes auf den Sammelzweig ablehnt? Gilt die Sperre je Zweig?
11. Welcher Zweig ist heute wirklich Standard-Zweig (W2)?
12. Wie fordert Zugang 2 einen Prüfer-Lauf oder Freigabetest an, und was heißt „bereitet vor“ (UEBERGABE Abschnitt 2)?
13. Wer setzt einen Auftrag von „wartet“ auf „offen“, und woran erkennt Zugang 2 das Ende von A-…-0?
14. Wie laufen Schritt 12 (Start und Pflege) und Art L (Länder-Start)? Beide sind ausdrücklich ungeschrieben (Handbuch Z. 287, Teil B).
15. Welche App fällt in welche Gruppe der Rangliste vom 4.12. (9, 5, 4, 9)? (PORTFOLIO Z. 38–39 sagt selbst: offen.)
16. Gilt der schmale erste Stand für alle Apps außer dem Kalorienzähler? (Handbuch Schritt 3, Z. 126: offen im Durchlauf 6.)
17. Ist das Small Business Program bestätigt, steht eine Geschäftsanschrift, ist GitHub Pages an? (ERFAHRUNG G2 Z. 69, 71, 84 nennen nur den Stand von damals.)
18. Wann und in welcher Form erscheint der „Wochenbericht“? (Nur erwähnt: Handbuch Z. 365, UEBERGABE Abschnitt 5 Nr. 6.)
19. Welcher Name ersetzt GainPlate, und bis wann?
20. Wo liegen die Skills „genaue-klick-anleitung“ und „selbst-erledigen-software“? (Nicht im Repo gefunden.)

## 4 Unklare Begriffe

- **Doppelt belegte Kürzel:** „A1 bis A12“ meint in Messlatte Nr. 40 den Leitfaden, sonst sind A1 bis A21 Punkte der Messlatte. „Teil A/B/C“ gibt es im Handbuch und in der Messlatte. „Schritt“ meint 12 Schritte (Handbuch) oder sechs Schritte je Runde (SCHLEIFE). „Sperrpunkt“ ist in Messlatte Nr. 11 als Punkt aus Teil A definiert, wird aber auch für die Leitfaden-Fragen 4, 6, 7, 8, 29 und in Handbuch Schritt 4 („Sperrpunkte 6 und 8“) benutzt.
- **„Test“:** Gratis-Testzeit des Abos, Mess-Test mit Fotos, TestFlight, „Test-Fassung“ und „Testmodell“ heißen alle „Test“.
- **„Pilot“:** Pilot der ersten Einreichung (Wiederwert), „Pilot-App“ für Kern-Änderungen (Messlatte Nr. 9), „erste App als Probe“ (UEBERGABE Abschnitt 5). Dazu Vorrang, Haupt-App, Champion, Träger, Prioritäts-App.
- **Durchlauf, Runde, Lauf, Fragebogen, Bogen, Karte, Liste:** in UEBERGABE „Begriffe“ nur zum Teil erklärt; LEHREN und ERFAHRUNG nutzen noch „Entscheidungs-Liste“.
- **Stränge ohne Erklärung:** Bau-Strang, Koordinator, Übersicht-Strang, Tempo-Strang, Apple-Strang, Messlatten-Strang, Nachschub-Strang, Branchenreport-Strang (UEBERGABE „Begriffe“ nennt nur sieben andere).
- **Zwei Gruppierungen der Apps:** acht Familien (PORTFOLIO) und sechs Nischen-Gruppen B1 bis B6 (Messlatte); Fundwert ist Familie 1, aber Gruppe B5.
- **Kürzel ohne Auflösung in den gelesenen Dateien:** „Plan 6.5“, „Autonomie-Stufe 4“ (ERFAHRUNG Z. 50), „Absicherung K“ (Z. 147), „G-15 Fassung d“, „G-44“, „M1 bis M14“ (Z. 219), Belegstufen „S, F, B, V, R1“ (Z. 120), Gewichte „Z30 S12 F10 …“ (Z. 140), „Stufe 1 ohne Befund hoch“, N2, F1, G4, N3, G2, N5, W4 (Messlatte; erklärt erst in `docs/ERLEBNIS_KENNZAHLEN.md`, das in keiner Lesereihenfolge steht).
- **Modellnamen:** Astra und Terra sind erklärt; Sol, Ergo, Kimi nicht. „Kalorienzähler“ und GainPlate werden abwechselnd benutzt.
- **Sonstiges:** „Gerätesitzung“, „Wochenmitte“, „Agenten-Tag“, „Bau-Tag“, „Datenblatt“ gegen „Steckbrief“ gegen „Bedarfsblatt“ gegen „Vorlagen-Blatt“, „Schalter“, „Verbrauch“ (Kontingent oder Geld).

## 5 Schätzung: etwa 75 % (Spanne 70 bis 80 %)

Begründung:

- **Regelwissen: etwa 85 bis 90 %.** Was erlaubt ist, wer entscheidet, Geld, Recht, Daten, Preis-Regel, Kostenregel, Freigaberegel, Form der Karten und die meisten Fallen stehen mit Datum und Quelle da. Teil E „Vorrang bei Widersprüchen“ und ERFAHRUNG „Überholt“ fangen viele alte Stellen ab. Das passt zur Probe 2 (81 %, UEBERGABE Abschnitt 8).
- **Handeln am ersten Tag: etwa 60 %.** Abzüge:
  - Der Einstieg trägt nicht allein: Auf dem Sammelzweig, von dem man starten soll, stehen die alte `CLAUDE.md`, die alte Anleitung und alte Regelfassungen (Abschnitt 1 Nr. 1 bis 3, 5, 6).
  - Sechs Widersprüche sind nicht aufgelöst und betreffen den Alltag: Rangfolge, Standard-Zweig, Hochladen auf den Sammelzweig, TestFlight, Einreich-Takt, Startbedingung für Zugang 2 (W1 bis W6, W8).
  - Werte, die man zum Arbeiten braucht, fehlen: Modell für „Erkennen und Einordnen“, gewählte Preise, Definition der Test-Fassung, zugeteilte Apps, Dateiformate für Fragen und Bitten (Abschnitt 3 Nr. 1 bis 5).
  - Ein Teil der Arbeitsweise hängt an Dingen außerhalb des Repos: Fragebogen, Pläne, Branchenreport, Projektablage, Skills, Astra, Prüfer-Strang. Zugang 2 kann darauf nur warten.
  - Die Menge selbst: rund 2.000 Zeilen in sieben Dateien mit vielen Verweisen auf Commits, Läufe und Gedächtnis-Dateien, die Zugang 2 nicht öffnen kann. Dieselbe Regel steht oft an drei Stellen in leicht verschiedener Fassung.
- **Nicht gemessen:** Diese Zahl ist eine Schätzung aus dem Lesen, kein Ergebnis einer App-Übergabe. UEBERGABE sagt selbst (Z. 7–8), dass an einer echten Übergabe noch nichts gemessen ist.

Die drei Punkte mit der größten Wirkung, falls nur wenig Zeit ist: (a) `CLAUDE.md` und `NEUE_APP_HINZUFUEGEN.md` auf dem Sammelzweig angleichen, (b) W1 bis W6 und W8 je mit einem Satz in Teil E entscheiden, (c) eine kurze Seite „Erster Tag für Zugang 2“ mit den Fallen aus Abschnitt 1 Nr. 7 und den Dateiformaten aus Abschnitt 3 Nr. 5.
