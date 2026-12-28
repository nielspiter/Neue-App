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
