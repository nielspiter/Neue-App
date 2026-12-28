# Briefklar, Bau-Lauf 1 nach der Nachprüfung (28.12.2026)

## Stand
- App-Zweig `claude/pruefung-briefklar`, Commit `57d026f2faad40a5a2941ff5049112a2f1de899b` (Ausgang `23295c1341d6656c698e01a908e08c0b9c82eb80`).
- Prüfzweig `claude/pruef-briefklar1`, Commit `653fd7d188ca4a825b7483c911444984004fa494` (nur Mac-Typ, Zeitgrenze, aktive App geändert).
- Prüflauf (Bau, Tests): **52212930072**. Voller Fotosatz (72 Fotos, 3 Teile): **52212938770**. Bei Übergabe ist „Übersetzungen und Proxy“ grün; Mac-Bau, Tests und Fotos warten noch auf einen freien Mac bei GitHub.
- **Der Swift-Code der Oberfläche ist noch nirgends übersetzt worden.** Das zeigt erst der Prüflauf.
- Hier geprüft (Linux, ohne Mac): `check_strings.py` „Übersetzungen OK“; Proxy `typecheck` sauber, 166 von 166 Tests; 20 neue Logik-Tests ohne Fehler;
  49 alte Tests ohne Oberfläche: 48 ohne Fehler, 1 Fehler nur durch den Linux-Ersatz für Sprachnamen. Tests mit Oberfläche, Fotos, Speicher und die 5 Kern-Tests laufen erst im Prüflauf.
- Nicht geprüft: ob die alten Fassungen an jedem neuen Test einzeln scheitern (die meisten Tests benutzen neue Bausteine und lassen sich mit dem alten Stand nicht übersetzen).

## „Übersetzungen und Proxy“ rot (Lauf 51145629342)
Ursache war nicht Briefklar: `scripts/check_strings.py` stolperte über `Apps/Restitu/Resources` (nur `verfahren.json`, keine App). Schon behoben mit `41a6a9c07`, im jetzigen Stand enthalten.

## Fristrechnung, 20.000 Zufallsfälle
- Gegenrechnung mit der neuen Regel K7: 0 Abweichungen.
- Gegenrechnung mit der alten Erwartung: 397 Abweichungen, alle Österreich + „Zustellung“ ohne Ankunftstag (3 Tage → 1 Tag, K7). Sonst nichts verändert.
- Dieselben Fälle ohne Briefdatum und mit Briefdatum in der Zukunft: in 0 Fällen wird ein Tag genannt.

## Punkte (Tests: `NachpruefungTests.swift` = N, `NachpruefungKernTests.swift` = K)
| Punkt | Änderung | Test |
|---|---|---|
| N1 | Neue Datei `Remedy.swift`: Wort und Stelle genau aus dem Satz. Klage, Berufung, Revision, Vorlageantrag, Rechtsvorschlag, Rekurs: keine Vorlage, sondern wohin, bis wann, wer hilft. KI-Entwurf mit falschem Rechtsmittel wird verworfen. Ohne Wort im Satz: Lücke | N: testRemedyIsExactly…, testCourtLetters…, testDraftWithAnotherRemedy…, testTemplateNeverGuesses…; Proxy-Test |
| N2 | Ohne lesbares Briefdatum kein Tag, keine Erinnerung, „vermutlich früher, bitte Datum prüfen“; Hauptknopf „Ankunftstag angeben“; Kalender ohne Vorschlag | N: testWithoutLetterDate…, testCalendarOffersDays… |
| N3 | Beispiel nur noch für automatische Fotos. Ohne KI-Adresse Seite „Zurzeit nicht möglich“ vor der Kamera, nichts gesendet, nichts gezählt | K: testWithoutService… |
| N4 | Bei Warnzeichen neutral: Titel, Start, Liste, Kalender, Mitteilung; Vorlesen beginnt mit Warnung und Rat; Inhalt nur unter „Das behauptet der Brief, nicht Briefklar“ | N: testSuspiciousLetterNeverRepeats… |
| N5 | Unsichere Werte als Lücke, bis bestätigt; Betrag aus dem Fristsatz statt des ersten | N: testUncertainReference…, testTemplateUsesTheAmount… |
| N6 | Raten „ohne Anerkennung einer Rechtspflicht“ mit Hinweis; bei Inkasso, Mahnung, Verdacht zuerst „Forderung nachweisen lassen“ | N: testInstalmentsWarn… |
| N7 | Kündigung vom Arbeitgeber: Hinweis je Land, ohne gerechnetes Datum; „Keine Frist“ heißt überall „Keine Frist gefunden“ | N: testDismissal…, testNoLanguageClaims… |
| N8 | Wortliste erweitert (Vers.-Nr., KVNR, SV-Nr., AHV-Nr. usw.), Kern unverändert | K: testInsuranceNumbers… |
| K1 | `PrivacyInfo.xcprivacy`: C617.1, Geräte-Kennung; dazu „andere Nutzerinhalte“, weil Hinweis und Rückfrage gesendet werden | K: testPrivacyManifest… |
| K2 | Briefdatum in der Zukunft zählt nicht; Fristen ab Briefdatum bleiben „geschätzt“, bis bestätigt | N: testLetterDateInTheFuture… |
| K3 | „ab Rechnungsdatum“ zählt ab Briefdatum | N: testPeriodFromLetterDate… |
| K4, K5 | „14. Dez.“, „14.Dezember“, Kalendermonat, Kalenderwoche, weitere Zahlwörter | N: testShortMonths…, testMorePeriodWords… |
| K6 | IBAN mit Vorsatz wird geprüft | N: testIBANWithPrefix… |
| K7 | Österreich, „Zustellung“: 1 Tag | N: testRegisteredLetter… |
| K8 | Weitere Frist: Hinweis und „Datum stimmt“ | N: testOtherDeadlineCanBeConfirmed |
| K9 | Hinweis „Seite fehlt/unlesbar“ auf der Hauptseite | **kein eigener Test**, nur Foto `24-ohne-briefdatum` |
| K10 | AT/CH: Begründung in die Vorlage, Hinweis dazu | N: testReasonsBelong… |
| K11 | Beträge in der Vorlage immer deutsch | N: testTemplateUsesTheAmount… |
| K12 | Datenschutzseite und Lösch-Rückfrage nennen Geräte-Kennung und Gratis-Zahl | K: testDeleteQuestion… (Rückfrage; Webseite ohne Test) |
| K13 | Beim Start werden Zwischenergebnisse über 14 Tage gelöscht | K: testOldCachedResults… |
| K14 | nicht erledigt | braucht den Inhaber (Impressum, Support-Adresse) |

## Entscheidungen
- Mehrere verschiedene Rechtsmittel in einem Satz: keine Vorlage.
- Frist ab Briefdatum, Datum nicht lesbar: Nutzer trägt die Frist selbst ein; der Ankunftstag wäre zu spät. Das Briefdatum wird nicht mit der Texterkennung verglichen (K2), sondern bleibt „geschätzt“.
- „Versicherungsnummer“ wird auch bei privaten Versicherern überdeckt.
- Apple-Datenschutzangaben beim Einreichen müssen zu K1 passen: Fotos, andere Nutzerinhalte, Geräte-ID, alle nicht verknüpft.

## Vor dem Hochladen
1. Rezept **`letter`** (Fassung 3, `proxy/src/recipes/letter.ts`) veröffentlichen. Die neuen Anweisungen sind nicht an echten Briefen mit der KI erprobt.
2. Rechtskundige Person lesen lassen:
   - N1: `remedy.*` (Gericht, Rechtsantragstelle, Amtstage, Anwalt bei Berufung)
   - N6: Ratentext „ohne Anerkennung einer Rechtspflicht“, Vorlage „Forderung nachweisen lassen“, beide Hinweise
   - N7: `termination.DE/AT/CH`. Quellen: DE § 4 KSchG (gesetze-im-internet.de/kschg/__4.html); AT § 105 ArbVG (ris.bka.gv.at, NOR40191763; Text „oft nur ein bis zwei Wochen“); CH Art. 336b OR (gerichte-zh.ch). Nur über die Websuche gelesen, die Gesetzesseiten selbst waren hier gesperrt.
   - K7 (1 Tag bei Zustellung in AT) und K10 (Begründung in AT/CH; dafür keine Quelle gefunden)
3. Übersetzungen der neuen Rechtstexte in 7 Sprachen hat niemand mit Muttersprache gelesen.

## Offen, Kern (nicht geändert)
- Einen einzelnen Brief löschen lässt sein Ergebnis bis zu 14 Tage im Zwischenspeicher (steht jetzt so in der Datenschutzseite).
- Das Schwärzen sucht Wortteile: „geb.“ trifft auch Wörter, die darauf enden.
