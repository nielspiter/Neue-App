# Briefklar: Nachprüfung

# 28.12., Funktion nach Umbau

Frischer Prüfer, nichts gebaut. Nur Funktion, keine Design-Noten. Quelltext gelesen; Fristen, Zeiträume, Vorlagen, IBAN-Prüfung und Schwärz-Wörter mit dem echten App-Code unter Linux nachgerechnet. Kein iPhone, kein Mac.

| Stand | Commit | Beleg |
|---|---|---|
| Letzter Stand mit Lauf bei GitHub | `6a8a1440c` (22.12.) | Lauf 51145629342: App gebaut und getestet grün, Teil „Übersetzungen und Proxy“ rot, Kern-Tests übersprungen |
| Letzter Stand mit grünen Tests laut Commit-Text | `f08952dac` (26.12., 03:23) | „82 Tests grün“, kein Lauf dazu bei GitHub |
| Heute | `23295c134` (26.12., 15:33) | zwei Commits später, **kein Lauf**; 84 Tests im Quelltext |

Pfade ohne Ordner liegen unter `Apps/Briefklar/Sources/` oder `Sources/Views/`.

**Urteil: noch nicht bestanden.** Kein schwerer Mangel, keine Funktion verloren, die Fristrechnung selbst ist fehlerfrei. Aber acht mittlere Mängel (N1 bis N8), alle ohne Mac am Quelltext behebbar.

Ältere Aufgaben: `koordination/pruefung-apps/Briefklar.md` gibt es nicht. `design/Briefklar.md` enthält nur Design-Aufgaben, hier nicht bewertet.

## 1. Was geprüft wurde

| Punkt | Ergebnis | Beleg |
|---|---|---|
| Fristrechnung DE/AT/CH | bestanden | 20.000 Zufallsfälle 2025 bis 2030 gegen eigenen zweiten Rechenweg (Python, andere Osterformel): **0 Abweichungen**. Dabei Tage, Wochen, Monate, Monatsende, Wochenende, landesweite Feiertage, 24.12. und Karfreitag bei AT-Behörden, 4-Tage-Regel, förmliche Zustellung, Ankunft bekannt und unbekannt |
| Werktage | bestanden | zählt alle Tage, Ende eher zu früh, steht dabei (Deadlines, `deadline.workdays`) |
| Regionale Feiertage | bestanden | verschieben bewusst nicht, steht dabei (`deadline.rule`) |
| Keine Zahl ohne wörtliche Stelle, Zeitraum gegen den Satz geprüft | bestanden | Deadlines:108-130, `testNoQuoteMeansNoNumber`, `testWrongPeriodShowsTheEarlierEndAsOpen` |
| Unsicherheit sichtbar | bestanden | „geschätzt“ an Ergebnis, Start, Liste, Mitteilung und Kalender-Eintrag; Ausnahme N2 |
| Kontonummer | bestanden | 554 Fälle mit einer falschen oder zwei vertauschten Ziffern: alle erkannt. Ungültige IBAN wird nicht zum Kopieren angeboten (LetterParts:103-125) |
| Beträge und Nummern auf der Seite | bestanden | unsicher Gelesenes erst nach „Stimmt“; Betrag in der Ansage nur, wenn er im Satz oder bei den Beträgen steht (Letters:98-111). In der Vorlage nicht: N5 |
| Betrugsbriefe | teilweise | Warnung steht zuerst, Hauptknopf lenkt nie zum Zahlen (Headline:78, `testSuspiciousLetterNeverAsksToPay`); Rest N4 |
| Schwärzen vor dem Senden | teilweise | Vorschau vor jedem Versand; Name, Aktenzeichen und IBAN bleiben mit Ansage lesbar. Wortliste der App lückenhaft: N8 |
| Mehrere Seiten, PDF | bestanden | 4 Fotos; bei längerem PDF steht, wie viele Seiten fehlen (RootView:62-67) |
| Antwortentwurf | teilweise | Platzhalter werden gezählt, kein „fristgerecht“, Hinweis bei Fristverlängerung; Fehler N1, N5, N6 |
| Erinnerungen | bestanden | 3 Tage, 1 Tag, am Tag; Termin vor 11 Uhr schon um 7; zeigt nur wirklich Geplantes (ReminderPlan:98-134) |
| Löschen | bestanden | einzeln und alles, auch zugestellte Mitteilungen, Absender, PDFs (OtherViews `AllData`, ReminderPlan:155) |
| Sicherung | bestanden | keine eigene Sicherung und kein Versprechen dazu; Datenschutzseite nennt die Gerätesicherung richtig |
| Sprachen | bestanden | alle acht, je 407 Texte, Platzhalter gleich, `check_strings.py` in Ordnung. Fristtexte in allen acht gelesen, kein Bedeutungsfehler. **Keine Bauaufgabe.** |
| Keine Rechtsberatung | bestanden | steht unter jeder Erklärung, im Profil und in der Hilfe |
| Datenblatt | bestanden | nennt Fotos, Sprache, Land, Datum, Hinweis, Rückfrage und Kennung, wie im Code (AnalysisClient:134-141) |
| Bau ohne KI-Adresse | **nicht bestanden** | N3 |
| `PrivacyInfo.xcprivacy` | **nicht bestanden** | K1 |

**Verlorene Funktionen:** keine. Texte vom 22.12. gegen heute verglichen, weggefallen sind nur Überschriften und die alte Aufteilung der Liste. **Tests:** nur `testTint` entfernt (Farbregel gibt es nicht mehr), nichts abgeschwächt.

## 2. Mittlere Mängel

### N1, mittel (der wichtigste): Muss man klagen, zeigt die App „Widerspruch“
- **Ablauf:** Im Brief steht „Gegen diesen Bescheid kann innerhalb eines Monats Klage beim Verwaltungsgericht erhoben werden“. Nachgerechnet: Die Zeile heißt „Widerspruch bis …“, und die feste Vorlage schreibt „lege ich hiermit Widerspruch ein“ an das Amt. Dasselbe bei jedem Widerspruchsbescheid (Klage beim Sozialgericht) und bei „Berufung“; in Österreich wird aus „Vorlageantrag“ eine „Beschwerde“, in der Schweiz aus „Rechtsvorschlag“ eine „Einsprache“.
- **Häufigkeit:** Alltag. In Nordrhein-Westfalen, Bayern und Niedersachsen ist der Widerspruch in vielen Fällen abgeschafft; Widerspruchsbescheide vom Jobcenter sind häufig.
- **Schaden:** Wer die Vorlage abschickt, kann die Klagefrist verlieren. Der Zusatz „gilt dieses Schreiben als solches“ ersetzt eine Klage beim Gericht nicht verlässlich. Milderung: Der Wortlaut des Briefs steht auf derselben Seite.
- **Ursache:** Reply:49-57 kennt vier Wörter und nimmt sonst das im Land übliche. Gezeigt in LetterPage:264-266. Auch die Anweisung an die KI nennt nur diese vier (`proxy/src/recipes/letter.ts:102`).
- **Lösung:** Klage, Berufung, Revision, Vorlageantrag und Rechtsvorschlag erkennen. Dann das Wort aus dem Brief zeigen, keine Widerspruch-Vorlage anbieten, stattdessen „Das geht nur beim Gericht. Hol dir Beratung, die Rechtsantragstelle hilft kostenlos.“ Steht gar kein Wort im Satz, neutral „Einspruch oder Widerspruch“ und Hinweis auf das Ende des Bescheids.
- **Test:** die sechs Sätze gegen `remedyWord`; `kinds(for:)` enthält bei „Klage“ kein `.objection`. `testRemedyWordFollowsLetterThenCountry` prüft heute nur die vier bekannten Wörter.

### N2, mittel: Ohne Briefdatum beginnt die Frist heute, also oft zu spät
- **Ablauf:** Nur die Rückseite fotografiert oder Datum nicht lesbar, Frist „ein Monat nach Bekanntgabe“. Nachgerechnet: Foto am 20.1.2027 ergibt „Bis 22. Feb., geschätzt“. Stammt der Brief vom 20.11., war das Ende am 28.12. Auch die Erinnerungen liegen dann im Februar.
- **Häufigkeit:** gelegentlich (die Belehrung steht meist hinten, das Datum vorn). Milderung: „geschätzt“ und die Frage „Wann kam der Brief an?“ stehen darunter. Dass das Briefdatum fehlt, steht nirgends.
- **Ursache:** Deadlines:34 nimmt ohne Briefdatum `now`. Das widerspricht der eigenen Regel „nie zu spät“ und Sperrfehler 1 im SOLL.
- **Lösung:** Ohne Briefdatum keine Zahl und keine Erinnerung, bis der Ankunftstag angetippt ist: „Frist: ein Monat ab Ankunft. Wann kam der Brief an?“ Ein Briefdatum in der Zukunft gilt als nicht gelesen.
- **Test:** `letterDate = ""`, kein Ankunftstag: `plan.date == nil`, `asksForReceipt == true`; nach `confirmReceipt` steht das Datum da.

### N3, mittel: Bau ohne KI-Adresse zeigt den Beispielbrief als Ergebnis des eigenen Fotos
- **Ablauf:** Fehlt `PROXY_BASE_URL`, erscheint nach dem eigenen Foto „Finanzamt Musterstadt, 412 € zahlen“, nur mit der kleinen Zeile „Beispielbrief“. „In meine Briefe übernehmen“ legt es mit dem eigenen Foto als echten Brief samt Frist ab. Ein Gratis-Brief ist verbraucht.
- **Ursache:** `core.analysis.isDemo` wird durchgereicht (RootView:116), LetterResultView:72,90-91,148; gezählt wird im Kern (`ScanFlow.swift`, `recordSuccessfulScan`), weil `isUsable` stimmt.
- **Lösung:** Ohne Adresse vor der Kamera „Zurzeit nicht möglich, es wurde nichts verschickt“, nichts zählen. Das Beispiel nur für Bildschirmfotos (`-shotScan`).
- **Test:** ohne Adresse und ohne `shotScan`: kein Ergebnis, Zähler unverändert. Vor jedem Hochladen prüfen, dass die Adresse gesetzt ist.

### N4, mittel: Bei Betrugsverdacht fordert die App trotzdem zum Zahlen auf
- **Ablauf:** Brief „Zahlen Sie unverzüglich 490 € per Gutschein“. Es gibt keinen festen Tag, darum zeigt die Hauptseite den Satz der KI fett: „Du musst sofort 490 € zahlen.“ Direkt darüber steht „Zahle nicht“. „Vorlesen“ liest nur die Aufforderung vor, **ohne** Warnung. Auch „Nächste Schritte“ zeigt weiter „490 € überweisen“.
- **Häufigkeit:** „sofort“ ohne Datum ist die übliche Form solcher Briefe, und Vorlesen nutzen gerade Menschen, die schlecht lesen.
- **Ursache:** LetterPage:158-164 prüft `scamSigns` nur im Zweig mit Datum (Zeile 151). LetterPartPages:124-127 (Schritte) und 199-204 (Vorlesen) prüfen gar nicht. Der Kommentar in LetterPage:143 verspricht das Gegenteil.
- **Lösung:** Bei Warnzeichen den Satz, die Schritte und „Wenn du nichts tust“ weglassen oder hinter die Warnung als „Im Brief steht:“ setzen; Vorlesen beginnt mit Warnung und Rat.
- **Test:** verdächtiger Brief ohne Tag: kein `inOneSentence` auf der Hauptseite; Vorlesetext beginnt mit `scam.title` und `scam.advice`.

### N5, mittel: Unsichere Nummern und falsche Beträge landen ungeprüft im Antwortbrief
- **Ablauf:** Aktenzeichen „8B 7719/26“ ist unsicher gelesen. Unter „Beträge und Nummern“ steht „bitte am Brief prüfen“, in der Vorlage steht es ohne Hinweis im Betreff. Die Ratenvorlage nimmt den **ersten** Betrag der Liste, auch wenn er unsicher ist oder nicht der fällige: Nachgerechnet steht dort 89,00 € statt der zu zahlenden 412,50 €.
- **Häufigkeit:** jede Vorlage zu einem schlecht fotografierten Brief; mehrere Beträge stehen in fast jeder Mahnung.
- **Schaden:** Der Einspruch wird nicht zugeordnet, oder man bietet Raten über den falschen Betrag an.
- **Ursache:** Reply:81-84 sieht `isUncertain`, `checkedValues` und den Betrag der Frist nicht an.
- **Lösung:** Unsicheres nur nach „Stimmt“ einsetzen, sonst `[Aktenzeichen, bitte vom Brief abschreiben]`. Beim Betrag den aus Fristsatz oder Handlung nehmen, sonst `[Betrag]`. Im KI-Entwurf dieselben Werte suchen und darauf hinweisen.
- **Test:** unsicheres Zeichen erscheint nicht im Betreff, `openPlaceholders` zählt es; zwei Beträge ergeben den fälligen.

### N6, mittel: Ratenvorlage kann eine Schuld anerkennen, ohne Hinweis
- **Ablauf:** Inkasso-Brief, vielleicht unberechtigt oder verjährt. Die App bietet „Ratenzahlung beantragen“ an: „den … genannten Betrag … kann ich derzeit nicht auf einmal bezahlen.“ So ein Satz kann als Anerkenntnis gelten, die Verjährung beginnt dann neu (§ 212 BGB). Davor warnen Verbraucherzentralen.
- **Häufigkeit:** Inkasso und Mahnungen gehören zu den häufigsten Briefen; die Vorlage steht dort weit oben (Reply:42).
- **Ursache:** `caution` liefert für `.instalments` nichts (Reply:21-29).
- **Lösung:** Hinweis „Nur, wenn die Forderung stimmt. Mit dieser Bitte erkennst du sie womöglich an.“ Im Text „ohne Anerkennung einer Rechtspflicht“ ergänzen. Bei Inkasso, Mahnung und Betrugszeichen zuerst eine Vorlage „Forderung nachweisen lassen“.
- **Test:** `caution(.instalments)` ist nie leer; der Text enthält den Vorbehalt.

### N7, mittel: Kündigung vom Arbeitgeber heißt „Keine Frist“
- **Ablauf:** Eine Kündigung nennt meist keine Frist. Die App zeigt groß „Keine Frist“, auf Start und in der Liste „ohne Frist“. Für die Klage gegen die Kündigung gelten aber drei Wochen ab Zugang (§ 4 KSchG). Auch bei jedem anderen Brief ohne gefundene Frist ist die Überschrift eine Behauptung.
- **Häufigkeit:** Kündigungen sind selten je Person, aber ein Kernfall der App (Absender „Arbeitgeber“). Der Verlust ist endgültig. Milderung: Darunter steht „Keine Frist gefunden. Lies den Brief trotzdem ganz“, und die KI soll Beratung empfehlen.
- **Ursache:** `deadline.none.title`, `deadline.none.short`; LetterPage:105, LetterPartPages:175, Headline:17. Die Anweisung an die KI kennt keine gesetzlichen Fristen, die nicht im Brief stehen.
- **Lösung:** Überschrift „Keine Frist gefunden“ in acht Sprachen. Eigene Briefart „Kündigung“ mit festem Text je Land, für Deutschland: „Dagegen klagen geht meist nur drei Wochen lang ab Zugang. Hol dir sofort Beratung.“ Kein gerechnetes Datum.
- **Test:** Kündigung ohne Fristsatz zeigt den festen Hinweis; „Keine Frist“ allein steht in keiner Sprache mehr.

### N8, mittel: Versicherungsnummern bleiben lesbar, obwohl die App das Überdecken ankündigt
- **Ablauf:** Nachgerechnet mit der Wortliste der App bleiben offen: „Versicherungsnummer: …“ (so steht es in Briefen der Rentenversicherung, die Nummer enthält das Geburtsdatum), „Versicherten-Nr.“, „KV-Nr.“, „Vers.-Nr.“, „SV-Nr.“ und „SVNR“ (Österreich), „AHV-Nr.“ (Schweiz), „geboren am“.
- **Häufigkeit:** fast jeder Brief von Rente und Krankenkasse, in Österreich und der Schweiz nahezu immer. Milderung: „wo wir sie gefunden haben“ und die Vorschau; der Nutzer kann selbst schwärzen. Das Datenblatt (`APP.md`) sagt aber ohne Einschränkung „werden überdeckt“.
- **Ursache:** Liste in Recipe:94-95, also App und nicht Kern.
- **Lösung:** Diese Wörter ergänzen; nach Übernahme der Kern-Korrektur (ganze Wörter) neu prüfen. Besser zusätzlich nach der Form suchen (deutsche Rentennummer, Krankenversichertennummer, 756.…).
- **Test:** alle genannten Zeilen gegen `Redaction.rects` mit der Liste der App.

## 3. Kleine Mängel

| ID | Mangel | Lösung |
|---|---|---|
| K1 | **Vor dem Hochladen Pflicht:** `PrivacyInfo.xcprivacy` ohne **C617.1** und ohne **Geräte-Kennung**; der Kern liest Dateizeiten (ResultCache:40-41, 62-65) und schickt `X-Device-Id` (AnalysisClient:136) | beides eintragen, Test auf die Datei |
| K2 | Zählt die Frist ab Briefdatum und liest die KI das Datum falsch (sogar in der Zukunft), gilt das Ende als sicher (Deadlines:141-145) | Datum in der Zukunft verwerfen, Briefdatum mit der Texterkennung vergleichen, sonst „geschätzt“ |
| K3 | „ab Rechnungsdatum“, von der KI als „nach Erhalt“ gemeldet, endet 1 bis 4 Tage zu spät (als geschätzt gekennzeichnet) | Satz auf „ab Datum“, „Rechnungsdatum“ prüfen |
| K4 | „bis 14. Dez. 2026“ und „14.Dezember“ gelten als „steht nicht genau so im Satz“, obwohl es dasteht | Kurzformen der Monate und fehlendes Leerzeichen zulassen |
| K5 | „Kalendermonats“, „Kalenderwochen“, „einundzwanzig“ werden nicht gelesen, die Frist bleibt unnötig offen | Muster ergänzen |
| K6 | IBAN mit Vorsatz („IBAN: DE…“) wird nicht geprüft und ist kopierbar | Vorsatz abstreifen |
| K7 | Österreich: Einschreiben mit Rückschein kann schon am nächsten Tag zugestellt sein, vorgeschlagen werden 3 Tage (als geschätzt gekennzeichnet) | bei „Zustellung“ auch in AT 1 Tag |
| K8 | Weitere Frist mit abweichendem Datum: „geschätzt“, aber ohne Grund und ohne Weg zum Bestätigen (LetterPartPages:284-316) | Hinweis und „Datum stimmt“ wie bei der Hauptfrist |
| K9 | Hinweis der KI „Seite fehlt“ oder „unlesbar“ steht nur ganz unten auf „In einfachen Worten“ (LetterPartPages:136) | auf die Hauptseite |
| K10 | Einspruchs-Vorlage reicht die Begründung nach. In Österreich und der Schweiz wird sie bei Beschwerden meist gleich verlangt (Rechtslage nicht abschließend geprüft) | Hinweis für AT und CH |
| K11 | Beträge in der deutschen Vorlage folgen der App-Sprache (englisch „€412.50“), Bezeichnungen ebenso möglich | fest deutsch schreiben |
| K12 | Datenschutzseite: „Nur die Zahl der Gratis-Briefe bleibt im Schlüsselbund“; die Geräte-Kennung bleibt dort auch. Die Rückfrage beim Löschen nennt beides nicht | ergänzen |
| K13 | Zwischenspeicher „höchstens 14 Tage“: ältere Ergebnisse werden nicht mehr benutzt, aber erst ab 80 Dateien gelöscht. Einen einzelnen Brief löschen lässt sein Ergebnis dort liegen (Kern) | beim Start aufräumen; Satz berichtigen |
| K14 | Impressum, Support-Adresse auf den Webseiten fehlen noch | braucht Inhaber |

## 4. Nicht prüfbar

- Lesequalität der KI an echten Briefen, Kamera, Texterkennung, Mitteilungen und Kalender am Gerät. `letter.test.ts` startet hier nicht (Pakete des Vermittlers nicht installiert).
- Der heutige Stand ist weder gebaut noch getestet; vor der Freigabe ist ein voller Lauf Pflicht. Kauf-Test fehlt (gilt für fast alle Apps).
- **Wartet auf Fotos:** Ergebnis mit Betrugswarnung ohne Datum, „Keine Frist“, Ankunftstag, Schwärzen, Antwort als Brief mit Hinweis.

# 28.12., Funktion nach Lauf 1

Geprüft: `57d026f2faad40a5a2941ff5049112a2f1de899b` gegen `23295c134`. Quelltext gelesen, Rechenteile mit dem echten App-Code unter Linux nachgerechnet. Der Bericht des Bauers (`ergebnis/Briefklar-1.md`) galt nur als Behauptung.

**Laufstand: offen.** Prüflauf 52212930072 und Fotolauf 52212938770 (Prüfzweig `653fd7d18`, App-Code gleich) warten auf einen Mac. „Übersetzungen und Proxy“ ist grün. Bau, Tests und Fotos sind damit **nicht belegt**.

**Urteil: noch nicht bestanden, aber knapp.** N1 bis N8 sind in der Sache behoben, K1 bis K13 bis auf Reste auch. Es bleiben **zwei mittlere Mängel**: N9 ist durch Lauf 1 deutlich schwerer geworden, N10 bestand schon vorher und wurde erst jetzt gefunden.

## 1. Mittlere Mängel

### N9, mittel (neu durch Lauf 1): Eine falsch gelesene Ziffer der Kontonummer macht aus einem echten Bescheid einen „verdächtigen Brief“
- **Ablauf:** Echter Widerspruchsbescheid vom Jobcenter, Klage nötig, eine Ziffer der IBAN falsch gelesen. Nachgerechnet: Titel „Brief prüfen“, Ansage „erst prüfen“, kein KI-Entwurf. Die Mitteilung am Tag vor der Frist heißt „Der Brief von Jobcenter Köln wirkt auffällig. Prüfe ihn, bevor du etwas zahlst.“ statt „Morgen ist die Frist: Widerspruchsbescheid“. Der Hinweis „Das geht nur beim Gericht“, der Hinweis bei einer Kündigung, die Schritte und „Wenn du nichts tust“ verschwinden. Das Datum bleibt sichtbar.
- **Nicht aufzuheben:** Auch wenn der Nutzer die Nummer mit „Stimmt“ bestätigt, bleibt der Verdacht (nachgerechnet).
- **Häufigkeit:** Alltag. Eine IBAN steht auf fast jedem Zahlungsbescheid, 22 Zeichen, oft klein gedruckt.
- **Schaden:** Die Erinnerung nennt die Frist nicht mehr; Dringendes wirkt wie ein Werbe- oder Betrugsbrief.
- **Ursache:** `ScamCheck.signs` (Checks.swift) zählt „Vielleicht falsch gelesen“ als Betrugszeichen. Früher hing daran wenig, seit N4 hängt `isSuspicious` an Titel, Mitteilung, Schritten, `RemedyBlock` und `TerminationBlock`.
- **Lösung:** Ungültige IBAN ist nur ein Hinweis bei der Nummer („bitte vergleichen“, nicht kopierbar), kein Betrugszeichen. Verdacht nur bei Zeichen der KI oder Auslandskonto einer Behörde. Und auch beim Verdacht nennt die Mitteilung die Frist: „Morgen endet eine Frist aus diesem Brief. Er wirkt auffällig, prüfe ihn zuerst.“ Gericht- und Kündigungshinweis immer zeigen.
- **Test:** Klage-Bescheid mit falscher Prüfziffer: `isSuspicious == false`, Titel bleibt, `RemedyBlock` da, Nummer nicht kopierbar. Verdächtiger Brief mit Frist: Mitteilung enthält das Wort Frist.

### N10, mittel (bestand schon): Österreich, hinterlegter Brief, Frist ab dem Abholtag ist zu spät
- **Ablauf:** RSa- oder RSb-Brief, niemand zu Hause, gelber Zettel, Abholung bei der Post Tage später. Die App fragt „Wann kam der Brief an?“, der Nutzer tippt den Abholtag. Danach gilt die Frist als sicher. Rechtlich zählt meist der **erste Tag, an dem der Brief zur Abholung bereitlag** (§ 17 Abs. 3 ZustG). Die Frist liegt so viele Tage zu spät, wie der Brief bei der Post lag, bis etwa zwei Wochen.
- **Häufigkeit:** Hinterlegung ist in Österreich bei Bescheiden mit Rückschein üblich.
- **Ursache:** ReceiptPage `hint` gibt für alles außer Deutschland nur den allgemeinen Text.
- **Lösung:** In Österreich bei „Zustellung“, Gericht und Polizei ein eigener Text in acht Sprachen: „Lag der Brief bei der Post? Dann zählt meist der erste Abholtag. Er steht auf dem gelben Zettel. Wähle diesen Tag, nicht den Tag, an dem du ihn geholt hast.“
- **Test:** `hint` bei AT und „Zustellung“ liefert diesen Text, bei CH und DE nicht.

## 2. K7 im Einzelnen: 1 Tag bei „Zustellung“ in Österreich

- **Richtung: vorsichtig.** Eigene Rechnung: Kam der Brief wirklich am 1., 2. oder 3. Tag, lag die geschätzte Frist in 0 von 1.830 Fällen zu spät. Die alte Regel (3 Tage) lag bei Ankunft am 1. Tag meist zu spät. Einzige Ausnahme bleibt Übergabe am selben Tag (dann 1 Tag, sehr selten).
- **Beleg:** § 26 ZustG (ohne Rückschein) gilt ab dem 3. **Werktag** nach Übergabe an die Post; mit Rückschein zählt der wirkliche Tag, frühestens also der nächste. 1 Tag ist demnach **keine gesetzliche Annahme**, sondern eine bewusst frühe Schätzung. Bei normaler Post kann sie einige Tage zu früh sein. Das ist richtig so. Nur über die Websuche gelesen, die Gesetzesseiten sind hier gesperrt: [§ 26 ZustG](https://www.ris.bka.gv.at/eli/bgbl/1982/200/P26/NOR40096041), [§ 17 ZustG](https://www.ris.bka.gv.at/eli/bgbl/1982/200/P17/NOR40096031).
- **Sichtbar geschätzt: ja.** „geschätzt“ am Datum, Zeile „Wann kam der Brief an? Die Frist ist geschätzt, bis du den Tag prüfst“, auf der Kalenderseite „Der Tag hier ist ein Vorschlag“.
- **Rest (klein):** Steht „Zustellung“ nicht im gefundenen Satz („binnen vier Wochen“), bleiben 3 Tage. Bei einem Einschreiben, das am 1. oder 2. Tag kam, ist das bis 2 Tage zu spät, als geschätzt gekennzeichnet. Lösung: in Österreich immer 1 Tag.

## 3. Eigene Zufallsfristen

20.000 neue Fälle (andere Startzahl, Jahre 2026 bis 2031, dritte Osterformel, gut ein Drittel an Randtagen: Monatsende, 28. Februar, Weihnachten, Ostern). Mit Zustellung, Bekanntgabe, „ab Rechnungsdatum“, Terminen, bekannter Ankunft, fehlendem und zukünftigem Briefdatum: **0 Abweichungen**, auch bei „geschätzt“ und „kein Tag“. In Deutschland liegt die 4-Tage-Regel bei früherer Ankunft später als der echte Tag; das ist bei Behörden richtig (es zählt der 4. Tag).

## 4. 40 eigene Briefe

Vor dem Lesen des neuen Codes geschrieben: Sätze auf Deutsch, Französisch, Italienisch, Englisch, aus DE, AT und CH. Geprüft ist nur, was die App aus den Angaben der KI macht, nicht das Lesen der KI selbst.

| Gruppe | Ergebnis |
|---|---|
| Klage, Berufung (6) | nie eine Widerspruch-Vorlage, Gericht richtig genannt, Hilfe „Anwalt“ |
| Vorlageantrag, Rechtsvorschlag | richtiges Wort, keine Vorlage |
| Einspruch, Widerspruch, Beschwerde, Einsprache beim Amt oder Gericht | richtiges Wort, Vorlage da. Zwei echte Behördensätze, die auch „Klage“ erwähnen, verlieren die Vorlage (L1) |
| Mahnbescheid, „opposition“, „reclamo“ | Weg bleibt offen, Lücke in der Vorlage, Hinweis „Welcher Weg gilt, stand nicht im Satz“ |
| Kündigung vom Arbeitgeber (6) | 5 mit „Kündigung: jetzt prüfen“; „Beendigung des Arbeitsverhältnisses“ nur, wenn die KI selbst „Kündigung“ schreibt (L2) |
| Kündigung vom Vermieter (2) | „keine Frist gefunden“, auch bei fristloser Kündigung (L3) |
| Betrug (3) | nie Zahlung als Rat, „Forderung nachweisen lassen“ zuerst |
| Inkasso, Stromsperre, Vollstreckung | dringend, mit Datum; Raten mit Hinweis |
| Fehlende Seite (2) | Hinweis der KI jetzt auf der Hauptseite |
| Harmlos (1) | bleibt ruhig |

**Dringendes als harmlos?** Mit Fristsatz nie. Ohne Fristsatz bei L2 und L3 zu leise, der Text darunter warnt aber („Manche Fristen stehen nur im Gesetz“). Falsch eingeordnet wird Dringendes bei N9.

## 5. Punkte einzeln

| Punkt | Ergebnis | Beleg |
|---|---|---|
| N1 Klage | behoben | Remedy.swift, 40 Briefe; Reste L1, L4, L5 |
| N2 Ohne Briefdatum | behoben | kein Tag, keine Erinnerung, Ankunftstag wird erfragt; Zufallsfälle |
| N3 Bau ohne KI-Adresse | behoben | RootView `UnavailablePage` vor Kamera, Zustimmung und Zähler; Beispiel nur mit Foto-Schaltern |
| N4 Betrug | behoben | LetterPage, `Spoken`, Mitteilung; Preis dafür ist N9 |
| N5 Unsichere Werte | behoben | Lücke bis „Stimmt“, fälliger Betrag oder Lücke, auch im KI-Entwurf |
| N6 Raten | behoben | Hinweis, Vorbehalt, Nachweis-Vorlage zuerst |
| N7 Kündigung | behoben | fester Hinweis je Land, „Keine Frist gefunden“ in acht Sprachen; Reste L2, L3 |
| N8 Schwärzen | weitgehend behoben | alle früher gemeldeten Schreibweisen überdeckt; Rest L6 |
| K1, K3 bis K6, K8 bis K13 | behoben | Code und Texte gelesen, K3 bis K6 nachgerechnet; K9 ohne Test |
| K2 | behoben | Briefdatum bleibt „geschätzt“ bis zur Bestätigung |
| K7 | behoben, siehe Abschnitt 2 | |
| K14 | offen | braucht den Inhaber |

**Tests:** Kein alter Test geändert oder entfernt, zwei neue Dateien. Die neuen Tests prüfen echte Aussagen. Es fehlen N9, N10 und K9. **Neue Ansichten:** gelesen, keine Typfehler gefunden; das ersetzt keinen Bau. **Sprachen:** alle acht, je 443 Texte, neue Texte in allen acht gelesen, kein Bedeutungsfehler. **Keine Bauaufgabe.**

## 6. Kleine Mängel

| ID | Mangel | Lösung |
|---|---|---|
| L1 | Nennt der Satz „Einspruch“ und nebenbei „Klage“ (üblich in Steuerbescheiden), gibt es keine Vorlage und keinen Entwurf. Vorsichtig, aber unnötig | Wort bei „ist der … gegeben“ oder „kann … erhoben werden“ zuerst nehmen |
| L2 | „Beendigung des Arbeitsverhältnisses“ ohne das Wort Kündigung wird nicht erkannt | „beend“ mit „arbeitsverhältnis“ ergänzen, dazu „rozwiąz“, „disdett“, „résili“ |
| L3 | Kündigung vom Vermieter heißt in der Liste „keine Frist gefunden“ | „Kündigung: jetzt prüfen“ auch dort, mit eigenem Text zu Mieterberatung |
| L4 | „beim Verwaltungsgericht angefochten“, „Klageerhebung“, „Antrag auf gerichtliche Entscheidung“: Vorlage ans Amt steht vorn, nur mit Lücke und Hinweis | Steht ein Gericht im Satz und kein Wort für das Amt: wie Klage behandeln |
| L5 | Bei Klage-Briefen öffnet „Als Brief schreiben“ zuerst „Fristverlängerung“ (mit fettem Hinweis, dass das meist nicht geht) | dort „Unterlagen“ zuerst, Verlängerung weglassen |
| L6 | Offen bleiben „Versicherungs-Nummer“, „Versicherten-Nummer“, „SV Nummer“, „KV Nr.“, „Nr. AHV“, „N° AVS“, „né le“, „nato il“ | ergänzen |
| L7 | „Datum stimmt“ bei einer weiteren Frist speichert nur, plant die Mitteilung nicht neu; sie sagt weiter „voraussichtlich“ (LetterPartPages:72, 85) | `onSave` wie bei der Hauptfrist |
| L8 | Vordatierter Bescheid (Datum ein paar Tage voraus) gilt als „nicht lesbar“, obwohl er lesbar ist | Text „liegt in der Zukunft oder war nicht lesbar“ |

## 7. Nicht prüfbar

- KI-Lesung mit dem neuen Rezept `letter` Fassung 3 (noch nicht veröffentlicht), Kamera, Mitteilungen und Vorlesen am Gerät.
- Rechtstexte zu N1, N6, N7, K7, K10 und N10: vor dem Start von einer rechtskundigen Person lesen lassen.
- **Wartet auf Fotos:** Klage, Betrug, Kündigung, ohne Briefdatum, „Zurzeit nicht möglich“, Vorlage mit Lücken, große Schrift.

# 28.12., Funktion nach Lauf 2

Geprüft: `claude/pruefung-briefklar`, Commit `6f76bd1950b9d80f8d0f9dd56804c97515c78ac3` gegen `57d026f2faad40a5a2941ff5049112a2f1de899b`. Nur N9, N10, L1 bis L8, Kündigungen, geänderte alte Tests und neue Fehler.
Laufstand: **offen**. Prüflauf 52217176618 (Prüfzweig, Commit `8a4957329af0c3248a0bef1cefdbf6115d02dfc4`) und Fotolauf 52217175337 stehen in der Warteschlange; grün ist bisher nur „Übersetzungen und Proxy“. Die neuen Ansichten hat noch kein Mac übersetzt.
Gerechnet unter Linux mit dem echten Code der App. Die Angaben der KI sind dabei von mir gesetzt, ihre Lesung ist nicht geprüft.

**Urteil: noch nicht bestanden. Kein schwerer, drei mittlere Mängel (N11, N12, N13).** N9 ist für echte Bescheide behoben, N10 für Österreich und die Schweiz. N11 und N12 sind neu durch Lauf 2, N13 bestand schon.

## 1. Mittlere Mängel

### N11, mittel (neu durch Lauf 2): Eine Ankündigung vom Vermieter wird zur Kündigung
- **Ablauf:** Brief vom Vermieter, „Modernisierungsankündigung“, „Ankündigung einer Mieterhöhung“, „Ankündigung Wohnungsbesichtigung“ oder „Der Vermieter kündigt Bauarbeiten an“. Die App zeigt „Kündigung vom Vermieter?“ mit dem Rat, sofort zum Anwalt oder Mieterverein zu gehen, stuft den Brief als dringend ein und schreibt „jetzt prüfen“ in die Liste.
- **Ebenso falsch:** „Du hast ein Sonderkündigungsrecht“ (steht oft bei Mieterhöhungen), „Du hast die Wohnung gekündigt. Die Übergabe ist am 31. März“, „Das Mietverhältnis endete am 31. Oktober. Du bekommst 800 Euro zurück“ (Kaution).
- **Häufigkeit:** Alltag. Mieterhöhung, Modernisierung und Besichtigung sind häufige Vermieterbriefe. Beim Arbeitgeber gilt dasselbe für „Ankündigung Betriebsferien“; das bestand schon.
- **Schaden:** falsche Aussage, Schreck, unnötiger Weg zur Beratung.
- **Ursache:** `Termination.words` sucht „kündig“ an jeder Stelle im Wort (Remedy.swift 151 und 178).
- **Lösung:** Vor der Suche „ankündig…“, „Ankündigung“, „kündigt … an“, „Sonderkündigungsrecht“ und „Kündigungsrecht“ entfernen. Eigene Kündigung („du hast … gekündigt“) und Kautionsabrechnung ausnehmen. Echte Kündigungen müssen erkannt bleiben.
- **Test:** die sieben Sätze oben ergeben nichts; „Der Vermieter kündigt dir zum 30. Juni“, „Fristlose, hilfsweise ordentliche Kündigung“ und „Das Mietverhältnis endet am 31. März“ ergeben weiter die Kündigung.

### N12, mittel (neu durch Lauf 2): Falscher Bankbrief mit QR-Code, die App wiederholt die Aufforderung ohne Warnung
- **Ablauf:** Brief „deiner Bank“: Daten über einen QR-Code bestätigen. Die KI meldet ein Zeichen, die Art der Frist ist „antworten“ oder „Unterlagen schicken“, nicht „zahlen“. Oben steht dann als eigene Aussage der App „Bis 15. Januar Kontodaten über den QR-Code eingeben“. Der Warnkasten ist da, aber **Vorlesen nennt die Aufforderung ganz ohne Warnung**, und die Mitteilung sagt nur „In 3 Tagen: Daten bestätigen. Schau, was noch zu tun ist.“
- **Umfang:** 7 meiner 20 Betrugsbriefe (B6, B7, B10, B12, B13, B18, B19); vier davon mit Frist und wiederholter Aufforderung. Vor Lauf 2 genügte ein Zeichen für die Warnung.
- **Häufigkeit:** Gefälschte Bankbriefe mit QR-Code sind eine bekannte Masche. Meldet die KI zwei verschiedene Zeichen, greift der Schutz.
- **Ursache:** `hidesDemand` lässt bei einem Zeichen nur „zahlen“ und Mahnungen zu; `Spoken.text` liest Warnungen nur bei `isDoubtful`.
- **Lösung:** (1) Die Themen „Link/QR-Code“ und „Gutschein/Krypto“ genügen allein, bei jeder Art außer Rechtsmittel und Termin. (2) Vorlesen nennt vorhandene Warnzeichen und den Rat immer zuerst, auch bei einem einzigen.
- **Test:** Bank, „antworten“, ein Zeichen „QR-Code“: Überschrift „erst prüfen“, Vorlesen beginnt mit der Warnung, Mitteilung mit „zuerst prüfen“; Frist und Entwurf bleiben.

### N13, mittel (bestand schon, Rest von N10): Deutschland, gelber Umschlag und „nach Bekanntgabe“
- **Ablauf:** Die Behörde stellt mit Zustellungsurkunde zu, im Brief steht aber der übliche Satz „innerhalb eines Monats nach Bekanntgabe“. Niemand zu Hause, der Brief wird Tage später bei der Post geholt. Die App fragt nicht nach der Post, sondern sagt „Kam er später? Dann tippe auf den Tag“. Der Nutzer tippt den Abholtag, die Frist gilt als **sicher**.
- **Rechnung:** 1.436 von 1.555 solchen Zufallsfällen zu spät, ohne „geschätzt“. Es zählt der Tag des Zettels.
- **Häufigkeit:** selten, die meisten Bescheide kommen mit normaler Post. Der Schaden ist aber eine verpasste Frist; nach der Vorgabe deshalb mittel. Beim Einschreiben mit Übergabe zählt dagegen der Abholtag.
- **Lösung:** Keine Frage für alle. Nur wenn der Nutzer in Deutschland bei einer Behörde einen **späteren** Tag als den Vorschlag antippt, einmal die vorhandene Frage zeigen („Lag der Brief zur Abholung bei der Post?“), mit dem Hinweis auf den gelben Umschlag.
- **Test:** Behörde, „Bekanntgabe“: Vorschlag übernehmen ohne Frage; späterer Tag nur mit Antwort; bei „Ja“ zählt der Tag des Zettels, bei „weiß nicht“ geschätzt.

## 2. N9 mit eigener Liste (vor dem Lesen des Codes geschrieben)

| Gruppe | Ergebnis |
|---|---|
| 20 echte Bescheide mit Lesefehlern | **0 als Betrug eingestuft.** 8 mit falsch gelesener IBAN: nur „bitte vergleichen“. 6 Zahlungen mit einem KI-Zeichen: „Bis 15. Januar erst prüfen“, 6 andere mit einem Zeichen: Handlung bleibt genannt |
| Frist, Schritte, Entwurf | in allen 20 sichtbar. Schritte stehen bei Zweifel unter „Das behauptet der Brief“, der Entwurf mit Warnung. Rechtsmittel werden nie verdrängt |
| 20 Betrugsbriefe | 19 mit Warnkasten. 11 von 12 Zahlungsforderungen zeigen „erst prüfen“ statt „zahlen“. 7 Lücken siehe N12 |
| ohne jede Warnung | B2: Inkasso mit Konto in Litauen, wenn auch die KI nichts meldet (K15) |

Ergebnis: **N9 behoben**, der Preis dafür ist N12.

## 3. N10 mit eigenen Zufallsfristen

- 20.000 gewöhnliche Fristen DE, AT, CH (neue Startzahl): **0 Abweichungen**.
- 20.000 mit Zustellversuch: direkt, abgeholt am ersten, mittleren oder letzten Tag, gar nicht abgeholt.

| Land und Fall | Antwort nach dem Hinweis | „Ich weiß den Tag nicht“ |
|---|---|---|
| AT Behörde, Gericht, Polizei | 0 zu spät | 0 zu spät, immer „geschätzt“ |
| CH ebenso | 0 zu spät | 0 zu spät, immer „geschätzt“ |
| DE Gericht, Polizei, „Zustellung“ | 0 zu spät | 0 zu spät, immer „geschätzt“ |
| DE Behörde, „Bekanntgabe“ | **1.436 von 1.555 zu spät und sicher (N13)** | Frist teils bis zum 4. Tag gerechnet, immer „geschätzt“ |

Die Rechnung setzt voraus, dass der Nutzer den Tag wählt, den der Hinweis nennt. Private Absender (Vermieter, Versicherung) sind nicht gewertet, dort gelten andere Regeln.

**Fragt die App zu oft? Nein.** Die Frage steht nur auf der Seite „Wann kam der Brief an?“, die der Nutzer selbst öffnet. Ein gewöhnlicher Brief läuft ohne sie durch. Nur ohne lesbares Briefdatum führt der Hauptknopf dorthin. In AT und CH kommt sie auf dieser Seite bei jeder Behörde; ein Tipp, vertretbar.

## 4. L1 bis L8 und Kündigungen

| Punkt | Ergebnis |
|---|---|
| L1 Einspruch und Klage im selben Satz | behoben für die üblichen Sätze; Rest K16 |
| L2 Ende des Arbeitsverhältnisses | behoben, acht Sprachen |
| L3 Kündigung vom Vermieter | echte Kündigungen erkannt (Eigenbedarf, fristlos, „Mietverhältnis endet“), aber zu viele falsche: N11 |
| L4 Gericht ohne übliches Wort | behoben |
| L5 Klage und Vorlagen | behoben, Unterlagen zuerst, keine Verlängerung |
| L6 Schwärzen | behoben; „né le“ am Zeilenanfang offen, vom Bauer genannt |
| L7 „Datum stimmt“ | behoben, Mitteilung wird neu geplant |
| L8 Datum in der Zukunft | behoben, acht Sprachen |
| K9 Test für fehlende Seite | vorhanden |

## 5. Geänderte alte Tests: nicht abgeschwächt

| Test | Bewertung |
|---|---|
| MarkerTests, Betrugsbrief fordert nie zum Zahlen auf | richtig: zwei echte Zeichen statt der falschen IBAN; Aussage bleibt |
| Einschreiben in Österreich (3 auf 1 Tag) | strenger, vorsichtiger |
| Betrugsbrief wiederholt die Forderung nicht | richtig: Frist bleibt genannt, Warnung kommt davor |
| Kündigung | richtig: Vermieter hat jetzt einen eigenen Text |
| Proxy, Rezept `letter` | neue Fassung 4; die alte Zeile „keine Antwort bei Warnzeichen“ ist durch die gegenteilige, gewollte Regel ersetzt |

Lücke in den neuen Tests: `testOrdinaryLettersAreNoTermination` enthält kein „Ankündigung“. `testDoubtNeverHidesWhatIsUrgent` schreibt für ein einzelnes Gutschein-Zeichen bei „Unterlagen schicken“ das Verhalten aus N12 fest und muss mit angepasst werden.

## 6. Kleine Mängel

| ID | Mangel | Lösung |
|---|---|---|
| K15 | Inkasso oder Firma mit ausländischem Konto ohne KI-Zeichen: kein Hinweis | ruhiger Hinweis „Konto im Ausland: bitte vergleichen“, kein Verdacht |
| K16 | „Sie haben Widerspruch erhoben. Gegen diesen Bescheid kann Klage beim Sozialgericht eingereicht werden“: App wählt Widerspruch samt Vorlage. Vor Lauf 2 blieb der Weg offen. Selten, weil der Vorsatz im Zitat stehen muss, aber mit großem Schaden: mit beheben | „eingereicht, einreichen“ ergänzen; „haben … erhoben/eingelegt“ zählt nicht als eröffnet |
| K17 | „Bitte räumen Sie den Keller Ihrer Wohnung“ gilt als Kündigung | „Keller“, „Treppenhaus“, „Balkon“ ausnehmen |
| K18 | Der Knopf „Stimmt, der Brief ist echt“ löscht die Warnung mit einem Tipp, ohne Weg zurück | „Rückgängig“ anbieten |

## 7. Ansichten, Sprachen, nicht prüfbar

- Neue und geänderte Ansichten samt Aufrufern gelesen: **kein Typfehler gefunden**. Das ersetzt keinen Bau.
- Alle acht Sprachen vollständig (je 458 Texte, Prüfskript ohne Fehler), neue Texte gelesen, kein Bedeutungsfehler.
- **Nicht prüfbar:** Lesung der KI mit Rezept Fassung 4, Vorlesen und Mitteilungen am Gerät. Proxy-Tests nur gelesen. Rechtstexte zu Hinterlegung und Vermieterkündigung vor dem Start rechtskundig lesen lassen.
- **Wartet auf Fotos:** Frage nach der Post, Kündigung vom Vermieter, IBAN-Hinweis, Betrugsbrief, große Schrift.

# 28.12., Funktion nach Lauf 3

Geprüft: `claude/pruefung-briefklar`, Commit `8fa6ff2940f1ba37dae18bf65668fc0a2ca06afe` gegen `6f76bd1950b9d80f8d0f9dd56804c97515c78ac3`. Nur N11 bis N13, K15 bis K18, geänderte Tests und neue Fehler.
Laufstand: **offen**. Prüflauf 52221060438 (Prüfzweig, Commit `3933a6f39d00e0de1ec38bb4c695e2e53c2e6be0`): Übersetzungen, Proxy und Kern-Tests grün, der App-Bau wartet noch. Fotolauf 52221059229: App-Bau wartet noch. Die Oberfläche hat noch kein Mac übersetzt.
Gerechnet unter Linux mit dem echten Code der App. Die Angaben der KI, auch die Warnzeichen, sind von mir gesetzt; ihre Lesung ist nicht geprüft.

**Urteil: noch nicht bestanden. Kein schwerer, zwei mittlere Mängel (Rest von N13, N14).** N11 und N12 sind in den gemeldeten Fällen behoben, K15, K17 und K18 ebenso, K16 für deutsche Sätze.

## 1. Mittlere Mängel

### N13, mittel, weiter offen: zu späte Frist als sicher, und zwar öfter als gemeldet
Der Bauer hat nur den abgeholten gelben Brief gezählt. 6.000 eigene Zufallsfälle (DE, AT, CH, acht Zustellwege, Ankunft 1 bis 5 Tage nach dem Briefdatum) zeigen drei weitere Wege:

| Weg | Zu spät und **als sicher** gezeigt | Höchstens |
|---|---|---|
| DE „Bekanntgabe“, Vorschlag (4. Tag) nur bestätigt: Zustellungsurkunde, Einschreiben, persönlich übergeben | 317 von 1.143 | 6 Tage |
| DE „Bekanntgabe“, gelber Brief, ehrlich der Abholtag getippt, keine Frage | 21 von 143 | 6 Tage |
| Alle Länder: nach dem Urlaub den **Fundtag** getippt statt des Tages im Briefkasten | 1.480 von 1.493 | 18 Tage |
| AT, CH, DE förmlich: am Brieftag persönlich übergeben, Vorschlag bestätigt | 313 von 595 | 5 Tage |

Wer die Seite nie öffnet, bekommt in 630 von 6.000 Fällen ein zu spätes Datum, immer als „geschätzt“. Die Anteile gelten für meine gleich verteilten Zustellwege, nicht für den Alltag: Dort kommt die meiste Post normal, und dabei war nichts zu spät.
Der Knopf „Frist 15. März übernehmen“ ist der naheliegende Tipp. Deshalb wiegt der erste Weg am schwersten.

**Trägt die Richtung „frühestmögliches Datum ohne Frage“? Ja, mit drei Änderungen.**

| Regel | Zu spät (6.000 Fälle) | Preis bei normaler Post in DE |
|---|---|---|
| Heute (4. Tag) | 630 sicher oder geschätzt | keiner |
| Start am Tag nach dem Briefdatum | 370, alle „am selben Tag übergeben“ | im Schnitt 3,5 Tage früher |
| **Start am Briefdatum selbst** | **0** | im Schnitt 4,4 Tage früher, höchstens 8 |

1. **Ab dem Briefdatum rechnen**, nicht ab dem Tag danach. Nur so sind es 0 auch bei Übergabe am Schalter oder durch Boten.
2. **Anders formulieren.** „Frühestens, spätestens dann handeln“ widerspricht sich. Vorschlag: „Handle bis 12. März. Dann bist du rechtzeitig, egal wie der Brief kam.“
3. **Die freiwillige Angabe verschiebt das Hauptdatum und die Mitteilungen nicht nach hinten.** Sie ergibt eine zweite Zeile: „Nach deiner Angabe läuft die Frist bis 16. März.“ Sonst kommt der Fehler über den Fundtag zurück. Dazu der Satz: „Es zählt der Tag, an dem der Brief im Briefkasten lag, nicht der Tag, an dem du ihn gefunden hast.“

Sonderfall: Ist das sichere Datum schon vorbei, darf die App nie „zu spät“ sagen. Dann: „Der sichere Tag ist vorbei. Nach deiner Angabe geht es vielleicht noch bis 16. März. Handle heute.“ und die Zeile „Wann kam der Brief an?“ nach vorn. Ohne Briefdatum bleibt es bei der Rückfrage. Voraussetzung ist ein richtig gelesenes Briefdatum.
- **Test:** alle Zustellwege oben, Vorschlag bestätigt, Tag getippt, Fundtag, „weiß nicht“: Hauptdatum und jede Mitteilung nie nach dem wahren Ende. Der heutige Test `testNoCertainDeadlineIsTooLate` lässt den bekannten Rest zu und prüft das reine Bestätigen nicht; beides ändern.

### N14, mittel (bestand schon): Belehrung nicht auf Deutsch, die App rät falsch zum Widerspruch
- **Antwort auf die Frage zu K16: falsch sicher, nicht vorsichtig.**
- **Ablauf:** Schweiz, Bescheid auf Französisch oder Italienisch: „Un recours peut être interjeté dans les 30 jours auprès du Tribunal administratif.“ Die App erkennt keinen Weg und schreibt trotzdem groß „widersprechen, wenn du nicht einverstanden bist“. An erster Stelle bietet sie den KI-Entwurf an, danach die Vorlage Widerspruch. Wer das ans Amt schickt, verpasst womöglich die Frist beim Gericht.
- **Was bremst:** der Satz „Welcher Weg gilt, stand nicht im gefundenen Satz“. Am KI-Entwurf selbst steht kein Hinweis.
- **Rechnung:** 13 fremdsprachige Sätze (fr, it, rätoromanisch, en, es, pl, tr), 12 nicht erkannt, alle 12 mit Entwurf und Vorlage. Auch der deutsche Satz „innerhalb eines Monats den Rechtsweg beschreiten“ fällt durch.
- **Häufigkeit:** Alltag für Nutzer in der West- und Südschweiz, sonst selten.
- **Lösung (Regel 23, Unbekanntes heißt „nachfragen“):** Erkennt die App bei einer Rechtsmittelfrist kein Wort, gilt derselbe Weg wie bei K16: „Welcher Weg gilt?“, keine Vorlage, kein Entwurf mit Rechtsmittel, Überschrift ohne „widersprechen“. Zur Wahl „an die Behörde“, „ans Gericht“, „weiß ich nicht“. Danach gern Wörter ergänzen: recours, réclamation, opposition, tribunal, ricorso, reclamo, tribunale.
- **Test:** die 13 Sätze: nie eine Vorlage ohne Antwort; „Tribunal“ und „Tribunale“ führen zum Gericht.

## 2. 60 eigene Briefe und Mails (vor dem Lesen des Codes geschrieben, erste Messung)

22 Betrugsfälle, 38 echte (Mahnung, Werbung, Behörde, Bank, Kündigung), acht Sprachen.

| Frage | Ergebnis |
|---|---|
| Betrug ganz ohne Hinweis | **0 von 22** |
| Betrug mit Warnung | 21 von 22 (10 voller Verdacht, 11 Warnkasten). Einer nur mit ruhigem Hinweis: Inkasso, Konto in Litauen, kein Zeichen der KI |
| Betrug, Aufforderung steht trotzdem als Überschrift | 6: PIN, Passwort, Kartendaten, Rückruf, Vorladung (K19) |
| Fehlalarm bei echten Briefen | 4 von 38: Krankenkasse und Jobcenter mit Link oder QR-Code zum Formular, Werbung mit QR-Code, echte Vollstreckung (K20) |
| Kündigung richtig erkannt oder verneint | 60 von 60 |

Weil ich die Zeichen selbst gesetzt habe, misst das nur die Regeln der App, nicht das ganze Erkennen.

**Härteprobe Kündigung:** 36 weitere Sätze ohne das Wort im Betreff: 23 richtig, 8 übersehen, 5 Fehlalarme. Vier der acht sind auslaufende Befristungen, also Ansichtssache. Die 100 von 100 des Bauers gelten nur für die eigene Liste. Im Betrieb hilft, dass die KI das Wort in den Betreff schreiben soll.

## 3. Punkte einzeln

| Punkt | Ergebnis |
|---|---|
| N11 Ankündigung vom Vermieter | behoben, alle gemeldeten Sätze; Rest K21 |
| N12 Bankbrief mit QR-Code | behoben: Überschrift, Vorlesen und Mitteilung warnen zuerst, Frist bleibt; Rest K19 |
| N13 | teilweise, siehe oben |
| K15 Auslandskonto | behoben, ruhiger Hinweis |
| K16 | behoben für deutsche Sätze, auch „Nachdem Sie Widerspruch eingelegt haben …“; andere Sprachen N14 |
| K17 Keller | behoben |
| K18 Warnung zurückholen | behoben, acht Sprachen |
| Gewöhnliche Fristen | 20.000 Zufallsfälle, 0 Abweichungen |

**Geänderte alte Tests:** nicht abgeschwächt. `testDoubtNeverHidesWhatIsUrgent` prüft jetzt mehr Stufen und passt zu N12. In `testSuspiciousLetterNeverRepeatsTheDemand` ist nur die Reihenfolge gedreht, Warnung zuerst. Proxy: Fassung 5, ein Test mehr.

## 4. Kleine Mängel

| ID | Mangel | Lösung |
|---|---|---|
| K19 | PIN, Passwort und Kartendaten genügen nicht allein. Die Überschrift sagt „Bis 15. Januar PIN eingeben“, die Warnung steht darüber und wird vorgelesen. Meist nennt die KI auch Link oder QR-Code | als eigene Masche aufnehmen, acht Sprachen |
| K20 | Echte Behörde oder Krankenkasse mit QR-Code zum Fragebogen: „Warnzeichen: erst prüfen“. Frist und Entwurf bleiben. Das Rezept verlangt dieses Zeichen selbst | bei Absendern aus der Behördenliste ruhiger Hinweis: „Öffne die Seite selbst, nicht über den Code“. Vorher an echten Briefen messen |
| K21 | Übersehen: „Du musst bis Ende Juni ausziehen“, „trennt sich von dir“, „ontslaat je“, „zwalnia cię“. Falsch erkannt: „Dein Arbeitsvertrag wird verlängert und endet nun am …“, „Die Firma kündigt den Tarifvertrag“, „Kündigung des Hausmeisters“, „dejar libre el balcón“, „Your holiday ends … your job“ | Wörter ergänzen, „verlängert“ ausnehmen; Sätze in die Testliste |
| K22 | „Welcher Weg gilt?“ bietet nur Wege aus dem Satz sowie Widerspruch und Klage. Vorlageantrag oder Einspruch können fehlen | „etwas anderes“ und „weiß ich nicht“ ergänzen, dann ohne Vorlage |
| K23 | Überschrift „Gericht, wenn du nicht einverstanden bist“ klingt unfertig | „ans Gericht wenden, wenn …“ |

## 5. Ansichten, Sprachen, nicht prüfbar

- Alle geänderten Ansichten gelesen: **kein Typfehler gefunden**. Das Muster `a < b, c > (…)` kommt in Quellen und Tests nicht vor. Die Rechenteile übersetzen unter Linux ohne Fehler. Beides ersetzt keinen Bau.
- Alle acht Sprachen vollständig (je 464 Texte, Prüfskript ohne Fehler), neue Texte gelesen, kein Bedeutungsfehler.
- **Nicht prüfbar:** Lesung der KI mit Rezept Fassung 5, Vorlesen und Mitteilungen am Gerät. Zustellregeln (Einschreiben, Zustellungsurkunde, Hinterlegung) vor dem Start rechtskundig lesen lassen; für das Einschreiben in Deutschland habe ich keine Quelle nachgeschlagen.
- **Wartet auf Fotos:** Frage bei späterem Tag, „Welcher Weg gilt?“, Bankbrief mit QR-Code, „Rückgängig“, große Schrift.

# 28.12., Funktion nach Lauf 4

Geprüft: `claude/pruefung-briefklar`, Commit `36b4d42b9bfe1601633dfe18482e942db8cc4dc8` gegen `8fa6ff2940f1ba37dae18bf65668fc0a2ca06afe`.
Laufstand: **offen**. Prüflauf 52269515446 und Fotolauf 52269514521 (Prüfzweig, Commit `2e6f2c37462b65de6a7398f6cfcab991916d0ade`): Übersetzungen und Proxy grün, Kern-Tests und App-Bau warten noch. Die Oberfläche hat noch kein Mac übersetzt.
Gerechnet unter Linux mit dem echten Code der App. Die Angaben der KI sind von mir gesetzt; ihre Lesung ist nicht geprüft.

**Urteil: am Quelltext nicht bestanden. Kein schwerer, zwei mittlere Mängel, beide neu durch Lauf 4 (N15, N16).** N13 und N14 sind behoben. Beide Lösungen sind klein.

## 1. Mittlere Mängel

### N15, mittel, neu: Der freiwillige Einspruch verdrängt die Zahlung von der Startseite
- **Ablauf:** Steuerbescheid vom 20. November, Einspruch ein Monat, Nachzahlung 412 € bis 28. Dezember. Ab dem 22. Dezember zeigen Start und Liste bis zum 11. Januar „Bis 21. Dezember Einspruch, … sicherer Tag vorbei, heute klären“. Der Hauptknopf fragt nach dem Ankunftstag. Die Zahlung am 28. Dezember steht dort **nie**, auch nicht am Tag selbst. Erst danach heißt es „412 € zahlen, seit 18 Tagen vorbei“.
- **Nachgerechnet** mit `Headline` und `NextMove`, in beiden Reihenfolgen der Fristen.
- **Ursache:** `DueDate.isPast` hält jeden sicheren Tag 21 Tage lang für offen, und `nextDue` nimmt einfach die früheste offene Frist. `earliestDeadlineFirst` macht beim Speichern dasselbe.
- **Häufigkeit:** Alltag. Betrifft jeden Brief mit einer Frist ab Zustellung und einer späteren Zahlung, Unterlage oder einem Termin.
- **Was bremst:** Im Brief steht die Zahlung als weitere Zeile, und die Mitteilung zur Zahlung kommt, wenn Mitteilungen erlaubt sind.
- **Lösung:** Fristen von heute an gehen immer vor. Ein vorbeier sicherer Tag steht nur vorn, wenn im Brief nichts Kommendes mehr ist; sonst bleibt er als Zeile im Brief. Für den Hauptknopf gilt dasselbe. Zu überlegen: Ein freiwilliger Einspruch braucht drei Wochen lang kein „heute klären“ auf der Startseite.
- **Test:** der Fall oben am 20., 22., 27. und 28. Dezember: ab dem 22. nennen Start, Liste und Hauptknopf die Zahlung. Dazu ein Brief, der erst am 22. Dezember fotografiert wird. Der Beispielbrief zeigt den Fehler nicht, dort liegen beide Fristen auf demselben Tag.

### N16, mittel, neu (aus K20): Das gefälschte Amt mit Link wird nicht mehr als Verdacht gezeigt, und die App nennt den Link als Aufgabe
**Antwort auf die Frage: ja, das ist ein Schaden im Alltag.** Gefälschte Briefe im Namen von Finanzamt, Rentenversicherung oder Krankenkasse mit Link oder QR-Code sind eine übliche Masche. Wer dem folgt, gibt Zugangs- oder Ausweisdaten preis.

- **Gemessen:** Von meinen 22 Betrugsfällen aus Lauf 3 haben jetzt nur noch 18 eine Warnung statt 21. Neu herabgestuft: Finanzamt „**Ein Link führt nicht zur echten Seite des Finanzamts**“, „ID Austria läuft ab“, niederländische Steuererstattung mit Anmeldung. Von fünf weiteren gefälschten Ämtern mit Link, ohne Wort zu Geld oder Konto, bekamen alle fünf nur den ruhigen Hinweis.
- **Das Schlimmere ist die Überschrift:** Groß steht „QR-Code scannen und anmelden“ oder „Link öffnen“. Die Startseite zeigt nur das, ohne Hinweis. Vorlesen nennt den Hinweis gar nicht. Oben im Brief steht zugleich „Öffne die Seite selbst, nicht über den Code“. Die App widerspricht sich.
- **Regel 23 verletzt:** Entwarnt wird, weil die KI den Absender „Amt“ nennt. Genau das behauptet der Fälscher.
- **Zugleich nur halb gelöst:** Das echte Jobcenter mit „Unterlagen über einen Link hochladen“ bleibt voller Verdacht, weil in der Aufgabe „Kontoauszüge“ steht.

**Lösung, ohne echte Ämter zu verdächtigen:**
1. **Nie den Link als Aufgabe nennen.** Bei jedem Link-Zeichen eines Amtes heißt es auf Start, im Brief, in Mitteilung und Vorlesen: „Seite selbst öffnen, nicht über den Code“. Das ist auch beim echten Amt richtig und verdächtigt niemanden.
2. **Ruhig bleibt nur sicher Harmloses.** Feste kurze Liste: Formular, Fragebogen, Unterlagen hochladen. Alles andere warnt: anmelden, Daten bestätigen, Ausweis, verlängern, läuft ab, Erstattung, „nicht die echte Seite“.
3. **Später besser: das Ziel prüfen.** Den QR-Code auf dem iPhone auslesen und die Adresse mit einer festen Liste der App vergleichen (elster.de, arbeitsagentur.de, gv.at, admin.ch und so weiter). Nur eine Adresse aus der Liste entwarnt, eine unbekannte heißt „nachfragen“.
4. „Kontoauszüge“ in der Aufgabe zählt nicht als Geldforderung.
- **Test:** die drei herabgestuften Fälle warnen; Krankenkasse mit Fragebogen und Jobcenter mit Hochladen bleiben ruhig; in keinem Fall mit Link-Zeichen enthält die Überschrift „Link“, „QR“ oder „scannen“.

## 2. N13: keine zu späte Frist mehr

2.500 meiner zufälligen Zustellfälle (DE, AT, CH, acht Zustellwege), je mit fünf Verhaltensweisen: nichts angegeben, nur bestätigt, Fundtag getippt, richtiger Tag, „weiß nicht“.

| Anzeige | Zu spät |
|---|---|
| Hauptdatum | **0 von 12.500** |
| Alle Fristen für Start, Liste und weitere Fristen | **0 von 25.000** |
| Mitteilungen | **0 von 37.500** |
| Kalender | nimmt das Hauptdatum, mit Erinnerung drei Tage und einen Tag vorher |
| Zweite Zeile „Nach deiner Angabe …“, richtiger Tag | 0 von 2.500 |
| Zweite Zeile, Fundtag oder Abholtag getippt | 857 von 2.500, höchstens 15 Tage |
| Ohne lesbares Briefdatum, Fundtag getippt | 857 von 2.500, höchstens 15 Tage |

- Die zweite Zeile ist hinnehmbar: Sie heißt „nach deiner Angabe“, das sichere Datum bleibt groß darüber, und die Seite sagt, dass der Tag im Briefkasten zählt.
- Ohne Briefdatum bleibt der bekannte Rest (K25).

**14 eigene Fristfälle von Hand gerechnet, alle 14 richtig und keiner zu spät:** Monatsende (31. Januar, auch Schaltjahr), Wochenende, Karfreitag und Ostern, Himmelfahrt, Weihnachten, Einspruch, Widerspruch, Mahnbescheid, Vollstreckungsbescheid, Bußgeld, Klage in drei Wochen auch bei Übergabe am Brieftag, vier Wochen in Österreich, 30 Tage in der Schweiz, Zahlung an Vermieter.
Bei einer Kündigung nennt die App bewusst kein Datum, sondern „meist nur drei Wochen, ab dem Tag, an dem du die Kündigung bekommen hast“. Das ist richtig.
Voraussetzung bleibt ein richtig gelesenes Briefdatum. Es steht zum Vergleichen darunter.

## 3. Die neun geänderten alten Tests: keiner unberechtigt

| Test | Bewertung |
|---|---|
| `testPlanCountsFromTheLetterDate` | berechtigt; nennt jetzt beide Tage genau (21. und 24. Dezember) |
| `testDeadlineStaysOpenUntilConfirmed` | berechtigt; prüft jetzt den Fall ohne Briefdatum |
| `testDeadlineStaysWhereItWasSaved` | berechtigt und strenger: das Datum wandert gar nicht mehr |
| `testEditorInventsNothing` | berechtigt, aber Aussage umgedreht: Unverändertes Sichern bestätigt jetzt ein geschätztes Datum. Passt zum Knopf „Datum stimmt“, siehe K25 |
| `testTemplateNeverGuessesTheRemedy` | berechtigt und strenger: ohne Weg keine Vorlage |
| `testWithoutLetterDateNoDayIsNamed` | berechtigt und strenger: ein Schritt mehr bis „sicher“ |
| `testDepositedLetterCountsFromTheFirstCollectionDay` | berechtigt; Hauptdatum fest, zweite Zeile weiter geprüft |
| `testLaterDayNeedsAnAnswer` | berechtigt und strenger: nichts vorausgewählt |
| `testNoCertainDeadlineIsTooLate` | berechtigt und deutlich strenger trotz 1.500 statt 4.000 Fällen: kein erlaubter Rest, Mitteilungen dabei. Kleine Lücke: Die zweite Zeile wird nicht mehr zufällig geprüft |

## 4. Kündigung, die weder Liste noch KI erkennt

**Was der Mensch sieht:** groß „Keine Frist gefunden“, darunter „Lies den Brief trotzdem ganz … Manche Fristen stehen nur im Gesetz“, dann den Satz der KI zum Inhalt, dann klein als Textlink „Ist das eine Kündigung? Hier antippen“. In der Liste steht nur „keine Frist gefunden“. Vorlesen nennt den Link nicht. Es kommt keine Erinnerung. **Die drei Wochen erfährt nur, wer tippt.**

Meine 20 Umschreibungen, vor dem Lesen des Codes geschrieben:

| | erkannt | gefragt | nur Link |
|---|---|---|---|
| ohne Meldung der KI | 2 | 9 | 9 |
| KI meldet „möglich“ | 2 | 18 | 0 |

Acht harmlose Briefe: nie fälschlich als Kündigung behauptet.

**Bewertung: kein schwerer Mangel mehr, klein (K24).** Drei Dinge müssen zusammenkommen: ungewöhnliche Worte, die KI übersieht es trotz eigener Frage, und der Mensch erkennt es selbst nicht. Übliche Kündigungen enthalten das Wort. Der Hinweis allein reicht aber nicht, denn er sagt nicht, warum man tippen soll. Weil die Folge groß ist und die KI nicht gemessen wurde, bitte beides vor dem Start erledigen:
1. Text mit Grund: „Kündigung? Dann hast du oft nur drei Wochen. Hier antippen.“ (je Land passend). Bei diesen Absendern in der Liste „Kündigung? Bitte prüfen“ statt „keine Frist gefunden“, außer bei fest erkannten harmlosen Briefen wie Lohnabrechnung oder Mieterhöhung.
2. **Lücke im Netz:** „Die Meldung der KI führt immer zur Frage“ stimmt nicht. Ist der Absender „Firma“ oder „sonstige“ und das Thema „allgemein“, passiert auch bei der Meldung „ja“ nichts. Ist der Absender „Firma“ oder „Anwalt“ mit Thema Arbeit und fehlt die Meldung, bleibt sogar „Wir kündigen Ihr Arbeitsverhältnis“ ohne Frage und ohne Link. Lösung: Thema Arbeit oder Wohnen zählt bei jedem Absender, und eine Meldung der KI führt immer zur Frage.
3. Mit echter KI 20 umschriebene Kündigungen messen.

## 5. Übrige Punkte

| Punkt | Ergebnis |
|---|---|
| N14 | behoben. Zehn neue Sätze (fr, it, tr, uk, de, es, rätoromanisch): kein fremdsprachiger bekam Vorlage oder Entwurf. „ricorso al TAR“ führt zur Frage, das ist vorsichtig genug |
| K19 | behoben: PIN, Passwort, Kartendaten, Rückruf, falsche Vorladung genügen allein. Rest K26 |
| K20 | siehe N16 |
| K21 | die gemeldeten Sätze behoben; Rest K24 |
| K22, K23 | behoben |
| Fund 35, Schwärzung | behoben. Balken sind nie Warnzeichen, verdecktes Datum wird nie geraten. Fristsatz, Betrag und Aktenzeichen im Text bleiben frei; Geburtsdatum, Versicherten- und AHV-Nummer werden verdeckt. Rest K27 |
| Verlorene Funktionen | keine. „Geschätzt“ und der Vorschlag des Ankunftstags sind gewollt entfallen |
| Nutzen | gestiegen: ein klares Datum ohne Rückfrage. Preis: bei normaler Post in Deutschland im Schnitt gut vier Tage früher |

## 6. Kleine Mängel

| ID | Mangel | Lösung |
|---|---|---|
| K24 | Unerkannte Kündigung, siehe Punkt 4 | siehe Punkt 4 |
| K25 | Ohne lesbares Briefdatum: Wer den Fundtag tippt und „Datum stimmt“ wählt, bekommt ein zu spätes Datum ohne „geschätzt“, auch in Mitteilungen. Selten, und die Seite nennt den richtigen Tag | auch nach dem Bestätigen „nach deiner Angabe“ stehen lassen; besser zuerst nach dem Briefdatum fragen, dann gilt wieder das sichere Datum |
| K26 | Meldet die KI trotz Verbots eine echte Vorladung oder „Sperrung der Kreditkarte“ als Zeichen, genügt das allein für „erst prüfen“. Der Tag bleibt genannt | Vorladung nur zusammen mit Daten, Geld oder Anruf |
| K27 | Direkt unter einem leeren „Geburtsdatum:“ wird eine Zeile „Frist 14.12.2026“ verdeckt (nachgestellt). In derselben Zeile wie die Versichertennummer auch das Briefdatum. Die App fragt dann nach, wenn die KI den Balken meldet | Zeilen mit „Frist“, „bis“, „fällig“, „Datum:“ nicht als Eintrag zählen (Kern) |

## 7. Ansichten, Sprachen, nicht prüfbar

- Geänderte Ansichten gelesen: **kein Typfehler gefunden**. Das Muster `a < b, c > (…)` kommt nicht vor. `@MainActor`: Die Testklassen mit Zugriff auf Ansichten tragen es, kein falscher Aufruf gefunden. Die Rechenteile übersetzen unter Linux ohne Fehler. Das ersetzt keinen Bau.
- Alle acht Sprachen vollständig (Prüfskript ohne Fehler), wichtigste neue Texte gelesen, kein Bedeutungsfehler.
- **Nicht prüfbar:** Lesung der KI mit Rezept Fassung 6, Vorlesen und Mitteilungen am Gerät, Schwärzung an echten Fotos. „Dann bist du rechtzeitig, egal wie der Brief kam“ rechtskundig lesen lassen.
- **Vor dem Start nötig:** Rezept Fassung 6 veröffentlichen. Ohne sie fehlen die Meldung zur Kündigung und die Nachfrage bei Balken.
- **Wartet auf Fotos:** `29-*`, `28-weg-franzoesisch*`, `22-pin`, `23-kuendigung-fragen*`, `24-verdeckt`, große Schrift.

# 28.12., Funktion nach Lauf 5

Geprüft: `claude/pruefung-briefklar`, Commit `e12bf13f66a6910e683a83205c229ff332275b72` gegen `36b4d42b9bfe1601633dfe18482e942db8cc4dc8`.
Laufstand: **offen**. 52285628430, 52285640543 und 52269515446 stehen in der Schlange. Kein Mac hat die Oberfläche übersetzt.
Gerechnet unter Linux mit dem echten Code beider Stände. Briefe und Zeichen der KI sind von mir, die Kernlisten vor dem Lesen des Codes geschrieben. Die Lesung der KI ist nicht geprüft.

**Urteil: bestanden NEIN. Kein schwerer, drei mittlere Mängel (N17, N18, N19).** N15 und K25 sind behoben, N16 für alle Fälle, in denen die KI den Link meldet.

## 1. Mittlere Mängel

### N17, neu durch K26: Offensichtlich falsche Vorladung und „Karte einschicken“ werden milder gezeigt
| Zeichen der KI | Lauf 4 | Lauf 5 |
|---|---|---|
| „Die Vorladung nennt eine falsche Behörde“, „droht mit Verhaftung“, „sieht gefälscht aus“, „The summons looks fake“ | Alarm, Forderung verdeckt | nur ruhiger Hinweis, groß steht „zum Termin gehen“, „sofort antworten“, „per E-Mail antworten“ |
| „Du sollst deine Kreditkarte einschicken“, „einem Boten übergeben“, „Foto der Kreditkarte“ | Alarm, Forderung verdeckt | Warnkasten im Brief, aber groß und auf der Startseite steht „Kreditkarte einschicken“ |

- **Ursache:** `isPlainSummons` und `isOnlyCard` prüfen nur, ob ein Wort der Forderungsliste fehlt. Alles Unbekannte gilt als harmlos. Das ist das Gegenteil von Regel 23. Meine eigene Empfehlung zu K26 war dafür zu grob.
- **Häufigkeit:** falsche Vorladungen und das Abfragen oder Abholen von Bankkarten sind übliche Maschen.
- **Lösung:** Ruhig bleibt nur ein Satz, der **nichts außer** der Vorladung nennt („Der Brief ist eine Vorladung“), und nur „Sperrung der Kreditkarte“. Jedes weitere Wort wie falsch, gefälscht, Haft, Verhaftung, Fehler, einschicken, abholen, übergeben, Foto warnt wie bisher.
- **Test:** die Sätze der Tabelle, acht Sprachen: Alarm, Forderung verdeckt.

### N18, neu durch K24: Fast jeder Brief einer Firma oder eines sonstigen Absenders fragt nach einer Kündigung
- **Gemessen:** 20 gewöhnliche Briefe ohne Zahlung oder Termin von Firma, Arztpraxis, Verein, Kindergarten, Bücherei, Kirche: **20 von 20** zeigen groß „Ist das eine Kündigung? Dann zählen oft nur drei Wochen“ und in der Liste „Kündigung? Bitte prüfen“. In Lauf 4 waren es 0. Beispiele: „Dein Rad ist fertig repariert“, „Die Kirche lädt zum Konzert ein“.
- **Falsche Aussage:** Bei „Wir bestätigen die Kündigung deines Handyvertrags“ steht dieselbe Frage. Die drei Wochen gelten nur für die Arbeit. Tippt jemand „Ja“, führt das in die Irre.
- **Der Bauer hat das nicht gemeldet:** Seine 49 von 57 betreffen nur Arbeit und Miete.
- **Lösung:** Bei Firma und „sonstige“ ohne Wort zu Arbeit oder Wohnung und ohne Meldung der KI nichts zeigen, höchstens den kleinen Satz am Ende der Seite, ohne Listenhinweis.
- **Test:** 20 solche Briefe ohne große Frage und ohne Listenhinweis; „letzter Arbeitstag“ von einer Firma fragt weiter.

### N19, bestand schon: Zahlung an ein Amt über Link oder Code ganz ohne Hinweis
- **Ablauf:** Gefälschtes Parkbußgeld, KI meldet kein Zeichen. Der Kurzsatz lautet „Zahle 35 € über den QR-Code“, die Aufgabe „35 € über den Code zahlen“. Groß steht „35 € über den Code zahlen“, **kein Hinweis**. Ebenso „Du sollst 35 € über einen Link zahlen“.
- Damit stimmen zwei Sätze des Bauers nicht: „der Link wird auch dort nie als Aufgabe genannt“ und „der Rat steht dann als Hinweis darunter“.
- **Ursache:** `LinkTask.isUsed` lässt Zahlungen aus, `acts` kennt „Code“ nur zusammen mit „scannen“. Das Rezept nennt den Code auf einer Rechnung ausdrücklich kein Zeichen.
- **Lösung:** Betrag und „zahlen“ behalten, Link und Code aus der Aufgabe streichen. Bei jedem Amt mit Zahlung über Link oder Code der ruhige Satz: „Prüfe Empfänger und Kontonummer auf der selbst geöffneten Seite des Amts, bevor du zahlst.“ „über den Code“ in allen acht Sprachen erkennen.

## 2. Die Abweichung zu N16
- **Termin und Rechtsmittel: richtig so.** Der Tag muss stehen bleiben, der Hinweis genügt. Nur „Termin über den Code bestätigen“ darf nicht mehr groß dastehen (gemessen, sogar bei Alarm).
- **Zahlung: reicht nicht.** Meldet die KI den Link, ist die Forderung verdeckt, das ist gut. Meldet sie ihn nicht, warnt nichts, siehe N19.

## 3. N16 mit eigenen Briefen
| 20 Betrugsbriefe, 20 echte Briefe | Lauf 4 | Lauf 5 |
|---|---|---|
| Betrug, KI meldet das Zeichen: gewarnt | 9 von 20 | **19 von 20** |
| der letzte Fall (Formular, Adresse endet auf „.top“) | Hinweis | Hinweis, aber Überschrift „Seite selbst öffnen“: hinnehmbar |
| Betrug, KI meldet nichts (19 Fälle): ganz ohne Hinweis | 19 | 16 |
| Echt, zu Unrecht Alarm | 5 von 20 | 7 von 20 |

- Die zweite Zeile zeigt die Grenze: Alles hängt daran, dass die KI den Link nennt. Rezept Fassung 7 verlangt das, gemessen ist es nicht. **Vor dem Start mit echter KI messen.**
- Neu zu Unrecht: Rentenversicherung „Code führt zur Seite der Rentenversicherung“, Führerschein „über einen Link umtauschen“. Die Überschrift „Seite selbst öffnen“ passt trotzdem, deshalb klein (K28).

## 4. N15, K25, Fund 40
- **N15 behoben:** 400 Zufallsbriefe mit zwei bis vier Fristen an je acht Tagen, 3.200 Prüfungen: 0 Fehler, Lauf 4 hatte 583. Der Fall Steuerbescheid zeigt ab 22.12. die Zahlung, auch am Tag selbst und nach dem Öffnen. Ein eigenes Datum wird richtig behandelt.
- **K25 behoben:** Ohne Briefdatum fragt der Hauptknopf zuerst danach. Der Fundtag bleibt auch bestätigt „nach deiner Angabe“, auch in der Mitteilung. Mit eingetragenem Briefdatum gilt wieder der sichere Tag.
- **Fund 40, 9.000 eigene Zufallsbriefe** (auch leere, unsinnige und sehr große Werte): 453 strenger, 1.088 milder. Der hohe Wert kommt daher, dass ich mehr Sätze zu Vorladung und Karte eingestreut habe. Die drei Gründe des Bauers stimmen der Art nach, sind aber **zu weit gefasst**: 464 mildere Fälle nennen selbst Fälschung oder Verhaftung, 243 verlangen die Karte selbst (N17). Ein vierter, unbekannter Grund kam nicht vor.

## 5. K24 im Alltag (Fund 27)
- **Arbeit und Miete: noch brauchbar, aber zu laut.** Von meinen 20 harmlosen Briefen fragen 10 groß, darunter „Bitte stell keine Räder in den Hausflur“ und „Das Wasser wird abgestellt“. Ein Tipp auf „Nein“ genügt je Brief. Wer die Frage bei jedem zweiten Brief wegtippt, tippt sie aber auch beim echten weg.
- **Andersherum lückenhaft:** 4 von 9 versteckten Kündigungen bekommen nur den kleinen Satz, weil ein harmloses Wort im Brief steht („Lohnabrechnung liegt bei. Es ist die letzte, ab Februar brauchen wir dich nicht mehr“). Hier hilft nur die Meldung der KI.
- **Vorschlag (K24 bleibt klein):** Bei Arbeit und Miete ohne jedes Anzeichen die Frage im Brief behalten, aber kleiner und **ohne** Listenhinweis. Groß und in der Liste nur bei passendem Wort oder Meldung der KI. Ein harmloses Wort entwarnt nur, wenn alle Sätze harmlos sind.

## 6. Die fünf geänderten alten Tests: keiner abgeschwächt
| Test | Bewertung |
|---|---|
| `testEveryJobOrHomeLetterHasAWayToSayTermination` | berechtigt, strenger. Lücke: kein Test für gewöhnliche Firmenbriefe, deshalb blieb N18 unbemerkt |
| `testDoubtNeverHidesWhatIsUrgent` | berechtigt; lässt genau zwei Warntexte zu |
| `testWithoutLetterDateNoDayIsNamed` | berechtigt, strenger |
| `testNoQuoteMeansNoNumber` | berechtigt, fester Tag statt heute |
| `testEstimatedDeadlineSaysSo` | berechtigt, war seit N13 veraltet; prüft jetzt beide Seiten |

## 7. Kleine Mängel, nicht prüfbar
- **K28:** echte Links zu Unrecht als Alarm: Kundenportal der Versicherung, Zählerstand, Terminbuchung im Bürgeramt, Führerschein, Rentenversicherung. Nur, wenn die KI sie als Zeichen meldet.
- **K29:** „Seite aufrufen“ und „Seite im Brief öffnen“ bleiben als Überschrift stehen, weil nur „Link“, „QR“ und „Code scannen“ erkannt werden. Webadresse, „www“ und „Seite im Brief“ ergänzen.
- K27 (Balken über „Frist …“) unverändert offen, liegt im Kern.
- Geänderte Ansichten gelesen: kein Typfehler gefunden. Rechenteile übersetzen unter Linux. Prüfskript für acht Sprachen ohne Fehler; nur die deutschen neuen Texte gelesen.
- **Nicht prüfbar:** Lesung der KI mit Rezept Fassung 7, Mitteilungen und Vorlesen am Gerät. **Wartet auf Fotos:** `32-amt-link*`, `33-einspruch-vorbei*`, `23-kuendigung-grund*`.

# 28.12., Funktion nach Lauf 6

Stand `3dee8c363f34bf213f6694d049aff218386bde53` gegen `e12bf13f6`. **Bestanden: NEIN** (ein neuer mittlerer Mangel, N20).
Gemessen unter Linux mit dem App-Code (ohne Ansichten): 77 frische Briefe je mit und ohne Meldung der KI (soweit sie eine haben), dazu 30 Briefe mit E-Mail, Webadresse, Code, 18 weitere Warnsätze und 24.000 Zufallsbriefe alt gegen neu. Kein Mac-Lauf, Ansichten nur gelesen. Die Tests des Bauers habe ich gelesen, nicht selbst laufen lassen.

## Neu
**N20, mittel: E-Mail-Adressen und Firmennamen mit „.de“ oder „.com“ gelten als Link.** Neu durch K29 (`LinkTask.pages` in `Checks.swift`, dazu `safe` jetzt bei jedem Absender).
- Jobcenter, „Mietvertrag per E-Mail an post@jobcenter-ort.de schicken“: groß steht „Seite selbst öffnen, nicht über den Code“, dazu der Hinweis „Der Brief führt über einen Link oder Code ins Internet“. Beides ist falsch, im Brief ist kein Link und kein Code. Lauf 5 zeigte „Unterlagen schicken“ und die Adresse. Ebenso bei Krankenkasse und Versicherung.
- Praxis, Vermieter, Arbeitgeber, Laden: Der Schritt „An info@praxis.de schreiben“ wird durch „Seite selbst öffnen, nicht über den Code“ ersetzt, der Satz „Schreib an info@praxis.de“ auch.
- Betreff „Ihre Bestellung bei zalando.de“, „Rechnung von Booking.com“: Der Titel heißt „Brief prüfen“. „Du hast bei Booking.com ein Zimmer gebucht“ wird ganz ersetzt.
- 12 von 12 echten Briefen mit E-Mail-Adresse oder solchem Firmennamen waren verfälscht, in Lauf 5 keiner. Häufig: E-Mail-Adressen stehen in vielen Briefen. Die Adresse bleibt nur in der längeren Erklärung und im Foto lesbar.
- Lösung: E-Mail-Adressen vor der Prüfung herausnehmen. Eine Adresse ohne „www.“ oder „http“ nur dann als Link werten, wenn im selben Satz aufrufen, öffnen, besuchen, eingeben, anmelden oder „unter … zahlen“ steht; verdächtige Endungen (.top, .xyz) wie bisher. Im Betreff nur Link, Code und Klick.
- Test: die genannten Sätze bei Amt, Kasse, Praxis, Vermieter, Laden: Überschrift, Schritt, Satz und Titel unverändert, kein Hinweis; „www.beispiel.top aufrufen“ bleibt ersetzt.

## Geprüfte Punkte
- **N17 behoben.** Falsche Behörde, Fälschung, Haft, Karte einschicken oder abholen: Alarm, Forderung verdeckt. Bloße Vorladung bleibt ruhig. Rest klein: „Haftbefehl“, „ziet er vals uit“, „spedire la carta“, „odesłanie karty“ geben nur den Warnkasten, die Forderung bleibt groß.
- **N18 behoben.** 12 von 15 Firmen- und Praxisbriefen ohne Meldung still, 2 zeigen die kleine Frage im Brief („Arbeitsvertrag“, „neue Wohnung“), „Unser Mitarbeiter hat gekündigt“ fragt groß (klein).
- **N19 behoben.** Zahlung ans Amt über Code: Betrag bleibt, Weg ist weg, Hinweis steht da, in allen geprüften Sprachen. Termin über Code: „zum Termin gehen“. Rest klein: „Bußgeld über die Seite im Code zahlen“ und „28 € mit Smartphone und Code zahlen“ stehen noch groß, ohne Hinweis. Das Rezept verbietet der KI solche Aufgaben, deshalb selten.
- **K24 behoben.** Ohne Anzeichen kleine Frage, nicht in der Liste. Versteckte Kündigung neben Lohnabrechnung oder Nebenkosten fragt jetzt.
- **K28 behoben.** Terminbuchung, Führerschein, Rentenversicherung, Zählerstand, Kundenportal ruhig; mit Passwort, Geld oder Sperrung Alarm. Rest klein: Führerschein „sofort … sonst Strafe“ und Rentenseite „Geburtsdatum nennen“ nur Hinweis; der Rat „Seite selbst öffnen“ schützt dort.
- **K29:** Links sind weg, aber zu viel getroffen (N20).
- **Zufallsvergleich:** 0 mildere Stellen, 2.855 strengere.
- **Drei angepasste Tests:** nicht abgeschwächt. Sie folgen N18 und K24, der Weg „Es ist eine Kündigung“ bleibt geprüft. Die entfernte Möbelhaus-Zeile fragt jetzt nie.

## Die genannte Grenze
Umschriebene Kündigung einer Firma ohne Arbeitswort und ohne Meldung: vertretbar, klein. Die KI müsste Absender, Thema und Meldung zugleich falsch lesen, und die Gegenseite war eine falsche Frage bei jedem Firmenbrief.
Die Grenze ist aber enger beschrieben, als sie ist: Auch „Hiermit sprechen wir die fristlose Kündigung aus“, „Wir kündigen Ihnen ordentlich zum 31. März“ und der Betreff „Kündigung“ führen zu keiner Frage, die Liste sagt „keine Frist gefunden“ (Lauf 5 fragte). Ebenfalls klein aus demselben Grund, aber mitbeheben: Das Rezept lässt die KI bei Kündigungen immer „Kündigung“ in den Betreff schreiben. Steht das Wort im Betreff oder Satz und ist kein anderer Vertrag genannt, soll die App fragen. Das gilt nur, wenn Fassung 7 des Rezepts vor der App veröffentlicht ist; ohne sie fehlt die Meldung der KI immer, dann wäre es mittel.

# 28.12., Funktion nach Lauf 7

Stand `812f65ff7c1bb8792ed4f24e61990568b720a9fb` gegen `3dee8c363`. **Bestanden: NEIN** (ein mittlerer Mangel, N21, Folge der Lösung zu N20).
Gemessen unter Linux mit dem App-Code (ohne Ansichten): 18 gewöhnliche und 20 Betrugsbriefe mit Adressen, 17 zur Kündigung, 10 zu den kleinen Punkten, dazu 840 gebildete Aufgabensätze alt gegen neu. Die Zufallsbriefe des Bauers liegen nicht vor; statt seiner 3.281 Fälle habe ich 168 eigene mildere Fälle durchgesehen. Seine Tests nur gelesen, kein Mac-Lauf.

**N21, mittel: Eine bloße Webadresse steht wieder groß als Aufgabe, und eigene Alarme der App fallen weg.** Mein Vorschlag zu N20 war zu eng: Er nannte nur wenige Tätigkeitswörter, der Bauer hat sie so umgesetzt.
- Ohne Meldung der KI, Absender Amt, Finanzamt, Polizei, Krankenkasse: „Ausweis auf portal-beispiel.de hochladen“, „Erstattung unter … beantragen“, „Registriere dich auf …“ gaben in Lauf 6 Alarm mit verdeckter Forderung. Jetzt steht der Satz groß, ohne jeden Hinweis.
- „Verwarngeld über strafzettel.com begleichen“ (Polizei), „Daten auf buerger-portal.net eintragen“ (Amt): in Lauf 6 allgemeiner Text und Hinweis, jetzt groß mit Adresse, ohne Hinweis.
- 7 von 20 frischen Betrugsbriefen zeigen die Webadresse groß, in Lauf 6 keiner. Mit Meldung der KI steht wenigstens der Warnkasten da, die Aufgabe bleibt aber oft groß („Daten auf … eintragen“, „Erstattung bei … beantragen“).
- Aufrufen, öffnen, besuchen, anmelden und „auf/unter … zahlen“ werden weiter ersetzt.
- Häufigkeit: eher selten, weil das Rezept Adressen als Aufgabe nicht will; der Schaden ist aber genau der, vor dem die App schützen soll.
- Lösung: nicht das Tätigkeitswort entscheiden lassen, sondern das Wort vor der Adresse. In Aufgabe und Schritt-Titel zählt „auf, unter, über, via + Adresse“ immer als Link, bei Amt, Polizei, Gericht, Kasse und Bank auch „bei“. „an, von, mit + Adresse“ und E-Mail-Adressen bleiben Namen. In Erklärungen zählt die Adresse, wenn der Satz etwas verlangt (Daten, Ausweis, Karte, Konto, Erstattung, Geld, bestätigen, registrieren); „Mehr dazu steht auf stadtwerke.de“ bleibt stehen. Acht Sprachen.
- Test: die genannten Sätze wie in Lauf 6 (Alarm oder Hinweis, Adresse nie groß); alle Zeilen aus `Prueftafel.adressen` unverändert.

**In Ordnung**
- N20 behoben: 18 von 18 gewöhnlichen Briefen mit E-Mail, Firmenname oder Webadresse unverfälscht, kein falscher Hinweis, Titel bleiben.
- Kündigung: 5 von 5 echten fragen (deutsch, englisch, französisch), 12 von 12 anderen ohne Meldung still, auch „Unser Mitarbeiter hat gekündigt“.
- Haftbefehl, Niederländisch, Italienisch, Polnisch: Alarm, Forderung verdeckt. „über die Seite im Code“ und „mit Handy und Code“ gekürzt, Hinweis steht da.

**Klein, selten:** „Mit der Handykamera auf den Code 28 € zahlen“ steht noch groß. „PIN an … @… schicken“ steht ohne Meldung der KI wieder groß, wie in Lauf 5.

# 28.12., Funktion nach Lauf 8 und Kern-Pakete

Stand `592c1ebadd043b4db8c8a32772a9b64eafe31d11` gegen `812f65ff7`, danach `b669cec8cc557c5fccc60ccfe8435483a323b83a`. **Bestanden: NEIN** (ein mittlerer Mangel, N22, erst mit den Kern-Paketen gekommen). N21 selbst ist behoben.
Gemessen unter Linux mit dem App-Code (ohne Ansichten): 20 Betrugsbriefe mit und ohne Meldung der KI, 25 gewöhnliche Briefe (8 davon auch mit Meldung), 20 Fälle zur Schwärzung. Tests des Bauers nur gelesen, kein Mac-Lauf.

**N22, mittel: Der neue Balken für „Anschrift:“ und „Adresse:“ verdeckt Fristen.** Die Regel sucht das Wort mit Doppelpunkt irgendwo in der Zeile und schwärzt dann die ganze Zeile von vorn.
- „Der Widerspruch ist bis 14.12.2026 zu richten an folgende Anschrift:“, „Bitte schicken Sie das Formular bis spätestens 14.12.2026 an die Adresse:“, „Termin am 14.12.2026 um 9 Uhr, Adresse: Rathausplatz 1“, „E-Mail-Adresse: … Frist: 14.12.2026“: ganz schwarz. Ebenso die geprüften Sätze auf Englisch, Französisch, Spanisch, Italienisch, Niederländisch und Polnisch. Mit der Wortliste aus Lauf 7 war keine dieser Zeilen verdeckt.
- Schaden: Die KI sieht Frist, Betrag oder Termin nicht, die App kann sie nicht nennen. Solche Sätze sind in Rechtsbehelfen und Aufforderungen üblich. Der Balken ist in der Vorschau zu sehen und der Hinweis sagt, man solle ihn über einer Frist wegtippen; wer das übersieht, verliert die Frist.
- Der Test des Bauers prüft nur Sätze ohne Doppelpunkt am Ende, deshalb blieb es unbemerkt.
- Lösung: Die neuen Adresswörter nur als Feld werten, wenn sie am Zeilenanfang stehen (höchstens „Ihre“, „Deine“, „Name und“ davor) und die Zeile weder Datum noch Betrag enthält. Die Wortliste allein kann das nicht ausdrücken; geht es im Kern nicht schnell, die neuen Adresswörter wieder herausnehmen und Datenschutzseite und APP.md anpassen.
- Test: die Sätze oben in acht Sprachen bleiben frei; „Anschrift: Lindenweg 12, 12345 Musterstadt“ und „Anschrift:“ über einem Adressblock bleiben verdeckt.

**„Anschrift“ nur mit Doppelpunkt:** vertretbar. Ohne Doppelpunkt über einem Adressblock bleibt die Adresse sichtbar, wie in jedem Brief im Anschriftfeld; Hinweis und Datenschutzseite sagen das richtig.

**In Ordnung**
- N21: Bei 20 von 20 Betrugsbriefen steht die Adresse nirgends als Aufgabe, in acht Sprachen, mit und ohne Meldung. Ämter bekommen Hinweis oder Alarm.
- Gewöhnliche Briefe: 22 von 25 unverändert.
- Kern-Pakete: Übernahme aus dem alten Stand nachgespielt, Ergebnis in `Packages` ohne jede Abweichung. Die zwei Konflikte sind nach Vorschrift gelöst, keine eigene Kern-Änderung verloren, keine Konfliktmarken.
- `reusesAnswers: false` wirkt: nichts wird gelesen oder gespeichert, der alte Speicher wird beim Start geleert. Löschtext in acht Sprachen, Datenschutzseite und APP.md passen dazu.
- Preise und Beträge: neue Aufrufe gelesen, die gerufenen Funktionen gibt es im Kern. Textprüfung ohne Fehler.

**Klein**
- „Den Antrag bekommst du auf musterstadt.de oder im Rathaus“: Überschrift wird „Seite selbst öffnen, nicht über den Code“ statt „Kitaplatz-Antrag einreichen“. „bekommst, erhältst, liegt“ als Auskunft ergänzen.
- „Il tuo ordine su libri-casa.it è partito“ wird ersetzt, ebenso der Schritt „Rückgabe bei schuhe24.de anmelden“.
- „Bitte zahlen Sie bis zum 14.12.2026.“ direkt ohne Abstand unter einem Adressblock wird mit verdeckt (Kern); mit Absatz dazwischen nicht.
- Der Hinweis am Foto nennt „Anschrift:“ nicht als überdeckt.

# 28.12., Funktion nach Lauf 9

Stand `0638dc67c3e07e5bd48d2387d6adee8b6bd69525`, nur der Unterschied zu `b669cec8c`. **Bestanden: JA.** Gerechnet unter Linux, kein Mac-Lauf; Tests nur gelesen.
- **N22 behoben:** 13 Zeilen mit Frist, Termin oder Betrag und Adresswort in acht Sprachen bleiben frei. Geburtsdatum und Versichertennummer bleiben verdeckt. Die Wortliste ist gleich der aus Lauf 7.
- **Aussagen wahr:** Datenschutzseite (deutsch, englisch), APP.md und der Hinweis am Foto in acht Sprachen sagen: Geburtsdatum und Versicherungsnummern werden überdeckt, Name und Adresse deckt man selbst ab.
- **Kleine Änderungen:** „Den Antrag bekommst du auf musterstadt.de“ und „Il tuo ordine su libri-casa.it è partito“ bleiben stehen. 11 von 15 frischen Betrugssätzen werden weiter ersetzt oder geben Alarm (Geld, Erstattung, Karte, Ausweis, Gewinn, PIN, Rimborso).
- **Klein:** „Den Zuschuss / Deinen Bonus / Den neuen Zugang / Dein Paket bekommst du auf …“ bleibt jetzt mit Adresse im Erklärsatz und Schritt stehen; bei Amt und Kasse entfällt dabei der Hinweis. Lauf 8 ersetzte sie. Es ist keine Aufforderung und nie die Überschrift, deshalb klein. Lösung: Zuschuss, Bonus, Prämie, Förderung, Zugang, Paket zu den Wörtern in `demands` nehmen, in acht Sprachen.
