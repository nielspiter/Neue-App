# Finmetra (Ordner Fangbuch): Prüfung gegen die Messlatte

> **Nachtrag 22.12.2026:** Die unten genannten Prüfdaten der Regel-Tabellen gelten nicht mehr. Kein Eintrag ist am amtlichen Volltext
> bestätigt; die App zeigt darum kein Grün, kein Prüfdatum und keine Erinnerung (`APP.md`, „Regel-Tabellen“). Sperrpunkt vor dem Einreichen.

- **Datum:** 16.12.2026
- **Geprüfter Stand:** Zweig `claude/fangbuch-leitbild`, App-Code `db7021a15` (16.12. 11:18 UTC, „faire Obergrenze“), Übergabe `6d0e80f07`.
  Prüflauf (Bau + Tests) grün: Lauf 49784187674. Testversion 6 auf TestFlight (Lauf 49790099241).
- **Maßstab:** `docs/MESSLATTE.md` Fassung 3.2 auf `claude/project-thread-cznay1` (Teil A, Teil B „Genauigkeit“ und B6,
  Nr. 11, 23, 35, 37–41, Belegfotos, Fehlerliste), `Apps/Fangbuch/SOLL.md`, Datenblatt in `APP.md`.
- **Methode:** nur gelesen (Code, Tests, Texte, Vermittler-Rezept, Datenschutzseite, Bildschirmfotos). Nichts gebaut, nichts geändert,
  kein bezahlter Lauf. „Erfüllt“ nur mit Beleg; nur Code zählt als „teilweise“, wenn ein Foto oder eine Messung möglich wäre.

---

## Kurz für Niels

**Ergebnis: Finmetra ist heute nicht einreichbar.** Die App ist weit gebaut und sieht gut aus. Die Regel-Ampel rechnet
vorsichtig auf dem iPhone, Fangbuch und Statistik funktionieren ohne Abo, die Bezahlseite ist ehrlich. Es fehlen aber Dinge,
die die Messlatte vor dem Einreichen zwingend verlangt:

1. **Die KI wurde nie mit echten Fischfotos geprüft.** Für Finmetra gibt es keinen einzigen Testfall, weder im offenen noch
   im verdeckten Fotosatz. Niemand weiß also, wie oft die KI Zander und Barsch verwechselt. Das kann ich in der Cloud
   vorbereiten (Testfälle anlegen); der Lauf selbst kostet wenige Cent Guthaben und braucht dein Ja zum Modell.
2. **Name, Anschrift und Support-Adresse fehlen** auf der Datenschutz- und Hilfeseite (dort stehen noch Platzhalter), und
   beide Seiten heißen noch „Fangbuch“ statt „Finmetra“. Name und Anschrift kannst nur du liefern.
3. **Name „Finmetra“ und Preis sind nicht entschieden.** Markenprüfung offen; Preis: Vorschlag 24,99 € im Jahr und 4,99 € im
   Monat, die Bildschirmfotos zeigen Beispielpreis 29,99 €.
4. **Am echten iPhone ist nichts durchgespielt:** Kauf, Abbrechen, Wiederherstellen, Foto bis Ergebnis, größte Schrift,
   Vorlesen, Flugmodus. Das geht nur mit deinem iPhone und der Testversion.
5. **Die Zustimmungsseite sagt „Gesendet wird dein Foto“**, es gehen aber auch Bundesland, Zielfische und eine getippte
   Notiz mit. Und die Begrüßung sagt „nur Foto, Bundesland und Zielfische“ ohne den Pflichtsatz „nicht gespeichert, nicht
   zum Training“. Das muss vor dem Einreichen stimmen.

Dazu fehlt der Vergleich mit der stärksten Alternative (Broschüre plus Maßband, Angel App) und der Vergleich mit ChatGPT
(Nr. 24). Die letzte geprüfte Punktzahl (86,9 am 30.11.) gilt für einen alten Stand vor dem kompletten Umbau; für den heutigen
Stand gibt es keine gültige Zahl.

---

## 1. Freigaberegel Nr. 11: jede Bedingung einzeln

| Bedingung (Nr. 11) | Stand | Beleg |
| --- | --- | --- |
| mindestens 85 Punkte | **offen**: 86,9 gilt für Sammelzweig `5b4caebd` (30.11.). Seitdem Leitbild-Umbau, neues Menü, neues Aussehen, neuer Name, Obergrenze. Kein unabhängig geprüfter Wert für `db7021a15` | `SOLL.md:68-75`, `UEBERGABE.md:9-14` |
| alle Pflichtpunkte des Solls | **nicht erfüllt**: P1, P4, P6, P7 nur teilweise | `SOLL.md:108-114`, Abschnitt 3 unten |
| kein offener Sperrpunkt | **nicht erfüllt**: A1, A3, A4, A12, A19, A20, A21 nicht voll belegt | Abschnitt 2 unten |
| kein Sperrfehler im Freigabetest, Mindestleistung | **nicht geprüft**: kein Lauf, kein Rezept `fishing` in `docs/qualitaet/ki-freigabe.md` (cznay1) und kein Fall in `qa/testfotos/faelle.json` | `git show …cznay1:docs/qualitaet/ki-freigabe.md`; `faelle.json` (21 Apps, ohne `fishing`) |
| Technik-Rundgang am selben Stand | **nicht geprüft**: alle Kennzahlen „noch nicht gemessen“; Fotos älter als der Code | `docs/qualitaet/Fangbuch/kennzahlen.md:3-24` |
| Datenblatt-Prüfung am selben Stand | **teilweise**: Abfang-Test im Code, Mitschnitt am iPhone fehlt | `Tests/DataSheetTests.swift:85-103` |
| Vergleich mit stärkster Alternative (oder Ausnahme Nr. 12) | **offen**: „Vorsprung ungeprüft“; kein Marktversuch-Beschluss in `PORTFOLIO.md` (dort: Fangbuch „wartet“, Vorschlag „verkleinern“) | `SOLL.md:251-255`; `PORTFOLIO.md:36,105` (cznay1) |
| Ja des Inhabers | **offen** | – |

**Urteil: nicht einreichbar.** „Nicht geprüft“ ist nicht „bestanden“ (Nr. 11).

## 2. Teil A

Status: erfüllt / teilweise / offen / nicht prüfbar ohne iPhone. Fotos: `docs/screenshots/Fangbuch-*.jpg`
(Stand 15.12., also **älter** als der Code vom 16.12.).

| Nr. | Status | Beleg | Was fehlt |
| --- | --- | --- | --- |
| A1 ⛔ | teilweise | `Recipe.swift:28,45` (`planThenMain`, `freeScans: 3`); Fotos `2-plan`, `4-fangkarte` (Beispiel-Ergebnis) | echter Durchlauf am iPhone: Foto bis echtes Ergebnis ohne Kauf, Bezahlseite erst danach (iPhone) |
| A2 | offen | Fotos `1-begruessung`, `2-plan`: kein Preis | Preis spätestens am Ende des Fragebogens (Kern-Baustein; Claude prüfen, ob der Kern eine Einstellung hat) |
| A3 ⛔ | teilweise | Foto `8-bezahlseite`: Preis, Zeitraum, 7 Tage, „Erste Abbuchung am 22. Dezember 2026“, X oben, „Käufe wiederherstellen“ | Foto zeigt noch „Unbegrenzt Fische bestimmen“ (vor `FairCap`), neue Bezahlseite nicht fotografiert; Kauf/Abbruch/Wiederherstellen nie durchgespielt (Nr. 10; iPhone) |
| A4 ⛔ | nicht prüfbar ohne iPhone | `Recipe.swift:47-51` (kein Wochenabo) | abgebuchter = angezeigter Preis, kein zweites Angebot nach „Nein“ nur mit Testkauf (iPhone, Sandbox) |
| A5 | erfüllt | `Recipe.swift:46-52`: zwei Abos, keine Zusatzkäufe; `FairCap.swift` ohne Wartezeit | – |
| A6 | teilweise | Foto `7-profil` endet vor dem Abo-Block; `ProfileScreen.swift:67` (Abo-Block des Kerns) | Foto vom Profil mit „Abo verwalten oder kündigen“ (Claude: Fotolauf) |
| A7 | erfüllt | Foto `4-fangkarte`: „61–67 cm geschätzt“, „Gut erkennbar“ | – |
| A8 | erfüllt | Foto `4-fangkarte`: Merkmale „Entenschnabel-Maul, …“; `rules.stricter` `CatchResultView.swift:309` | – |
| A9 | teilweise | Fang wird gespeichert, nicht neu ausgewertet (`Models.swift:192-226`) | Wiederholbarkeit nie gemessen (`kennzahlen.md:11`) |
| A10 | teilweise | `CatchResultView.swift:63-69` („Kein Fisch erkannt“ mit Tipp); Rezept `fishing.ts:51-52` | kein Testfoto (unscharf, kein Fisch, halber Fisch) je gelaufen |
| A11 | erfüllt | Foto `10-messwert-bestaetigen` (Länge ändern mit Bestätigung, „Andere Art wählen“), `10-vereinsregel` | – |
| A12 ⛔ | teilweise | Ampel nur aus Tabelle, Grün nur mit bestätigter Art und gemessener Länge (`SOLL.md:241-244`, Tests `testBavariaPike`, `testUncertainSpeciesNeverGreen`, `testUncertainCatchNeverLooksSureDownstream`); Rezept ohne Regelfeld `fishing.ts:48` | keine Fallen-Fotos, kein Freigabetest (A12 bleibt nach Nr. 37/38 sonst „teilweise“) |
| A13 | teilweise | Quelle und Stand: Fotos `2-plan`, `7-profil`, `3-am-wasser` („Stand 28.11.2026 · ohne Gewähr“); im Ergebnis `CatchResultView.swift:526-527` | ganzes Ergebnis bis zum Ende als Foto fehlt (Quelle liegt unter dem sichtbaren Teil) |
| A14 | erfüllt | Foto `4-fangkarte`: ein Hauptknopf „Messwert eintragen“ | – |
| A15 | erfüllt | Fotos `5-fangbuch`, `6-rekorde`, `2-plan` (Schonzeit-Erinnerungen) | – |
| A16 | teilweise | Tabelle, Ampel, Statistik, Fangliste ohne KI | gilt nach Nr. 24 erst mit bestandenem Direktvergleich |
| A17 | teilweise | Kamera-Tipp mit vollem Satz `de…Localizable.strings:68`; Abfang-Test `DataSheetTests.swift:85-97` | Begrüßung (Foto `1-begruessung`, `…strings:365`) sagt „nur Foto, Bundesland und Zielfische“ ohne „nicht gespeichert / nicht zum Training“ und ohne Notiz; Mitschnitt am iPhone fehlt; „ohne Ortsangaben“ laut `APP.md:73` „noch zu prüfen“ |
| A18 | erfüllt | Fotos `1-*`: 3 Seiten (Begrüßung, Region, Zielfische), beide Antworten steuern Regel und Erinnerung | – |
| A19 ⛔ | teilweise | dunkel gut lesbar (Fotos `9-*`); Einzahl/Mehrzahl über `.stringsdict`; DE/EN je 488 Zeilen | Foto `11-en-fangkarte`: englische Fangkarte zeigt „Hecht“ und deutsche Merkmale; größte Schrift nur für die Bezahlseite fotografiert, dort Untertitel vom Knopf verdeckt (Foto `bezahlseite-groesste-schrift`); kein Technik-Rundgang gemessen; VoiceOver ungeprüft (iPhone) |
| A20 ⛔ | teilweise | eigene Aufgabe (Ampel mit Landesregel), eigenes Menü nach Leitbild, eigener Name im Bau (`project.yml:32`) | Bildvergleich mit Schwester-Apps nicht gemessen (`kennzahlen.md:21`); Name/Marke ungeprüft; Datenschutz-, Hilfe- und Abo-Gruppen-Texte heißen noch „Fangbuch“ |
| A21 ⛔ | teilweise | Foto `3-zustimmung`: Zustimmung vor der Kamera, OpenAI genannt, „Nicht jetzt“; Datenschutzseite nennt OpenAI (`privacy.html:9`) | Text des Kerns, kein eigener Wortlaut; sagt „Gesendet wird dein Foto“, Bundesland, Zielfische und Notiz fehlen (Widerspruch zu `APP.md:71-77`) |

## 3. Eigenes Soll: Pflichtpunkte (Nr. 11 verlangt alle)

| Nr. | Status | Beleg | Was fehlt |
| --- | --- | --- | --- |
| P1 | teilweise | 5 Länder geprüft mit Quelle, Fassung, Prüfdatum, Ablauf 31.12.2027 (`Rules.swift:105,149,188,223,252`) | 11 Bundesländer, AT, CH „nicht geprüft“; Neuprüfung der Tabellen vor dem Einreichen (`STORE.md` Offen 11) |
| P2 | erfüllt | `CatchResultView.swift:309` `rules.stricter`, Foto `3-am-wasser` „ohne Gewähr“ | – |
| P3 | teilweise | Verwechslungsarten mit Merkmal, Art wählbar (Foto `10-messwert-bestaetigen`) | Testfotos Döbel/Aland, Rotauge/Rotfeder nie gelaufen |
| P4 | teilweise | Eintrag ohne Foto mit Ampel (`manual.footer`) | Foto-Erkennung wird nicht nachgeholt; Flugmodus am iPhone ungeprüft |
| P5 | erfüllt | Foto `6-rekorde` | – |
| P6 | teilweise | Gewässer frei, „Am Wasser“ merkt Gewässer (Foto `3-am-wasser`) | Rundgang „anlegen und wiederverwenden“ nicht belegt |
| P7 | teilweise | Fangbuch frei, 3 Gratis-Fotos | tägliche Gratis-Auswertung fehlt (auch B6.4) |

## 4. Teil B

| Punkt | Status | Beleg | Was fehlt |
| --- | --- | --- | --- |
| Genauigkeit: Zielwert im Soll | erfüllt | `SOLL.md:245-247` (Art ≥ 90 %, Länge mit Bezug ≥ 80 %) | – |
| Genauigkeit: ≥ 20 Testfotos mit Fallen | **offen** | `qa/testfotos/faelle.json`: kein Abschnitt `fishing` | 20+ Fälle anlegen (Claude) |
| Genauigkeit: verdeckter Freigabesatz, Lauf | **offen** | `ki-freigabe.md` ohne `fishing` | Satz vom Test-Strang, Lauf mit Modell der Veröffentlichung |
| B6.1 Foto + Fachwissen + Schriftstück | teilweise | Fangliste als Text teilen | kein PDF/Tabelle (`SOLL.md:123`) |
| B6.2 Regeln aus Tabellen mit Stand | erfüllt | `SOLL.md:281-289`, Test `testExpiredTableGivesNoAnswer` | – |
| B6.3 auf dem Gerät rechnen | erfüllt | Ampel in `RuleCheck`, Grenzfälle getestet (58 Tests gesamt) | – |
| B6.4 tägliche Gratis-Auswertung | teilweise | 3 Gratis gesamt (`Recipe.swift:45`) | täglich frei fehlt (Kern) |

## 5. Weitere Regeln der Fassung 3.1/3.2

| Nr. | Status | Beleg / was fehlt |
| --- | --- | --- |
| 23 Kaufart | teilweise | 7 Tage gratis, Preis und Abbuchungstag sichtbar (Foto `8-bezahlseite`); Endpreis nicht entschieden (`STORE.md:582`) |
| 24 Direktvergleich (Sperrpunkt) | offen | ruht nach Nr. 36 bis vor dem Einreichen; dann 10 Fotos gegen ChatGPT/Claude |
| 35 Sperrfehler-Zählung | teilweise | Liste vorab im Soll (`SOLL.md:238-240`); Gegenzeichnung durch Prüfer und Messlatte-Strang nicht gefunden |
| 37 Offener Zustand bleibt offen | erfüllt | Test `testUncertainCatchNeverLooksSureDownstream`; Foto `6-rekorde` („ca. 24“ schraffiert, zählt nicht als Rekord) |
| 38 Keine Scheinzahlen | teilweise | Gewicht wird nicht angezeigt (nur in `Models.swift` gespeichert); Länge als „cm geschätzt“ mit Spanne. Breite der Spanne nie gemessen |
| 39 Anmutung Marktführer | teilweise | Blindbewertung der Entwürfe (`entwuerfe/v4/abstimmung.md`); Urteil nach den 10 Punkten am Bild und Urteil des Inhabers am iPhone fehlen |
| 40 Bedienung, 30 Fragen | offen | Abnahme mit den 30 Fragen des Leitfadens nicht gefunden |
| 41 Kaskade | teilweise | Menü Heute · Gewässer · Fang · Beißzeit · Ich; Navigationskarte mit Ebene je Funktion nicht gefunden |
| 16 Abschalten durchspielen | offen | vor der ersten Einreichung einmal üben (Rezept `fishing` abschalten) |

## 6. Belegfotos (Pflicht, müssen neuer als der Code sein, Ablage `docs/qualitaet/Fangbuch/`)

| Foto | Stand |
| --- | --- |
| 1 Zustimmung | vorhanden (`3-zustimmung`), älter als Code |
| 2 Kamera mit Datenschutz-Satz | **fehlt** |
| 3 ganzes Ergebnis bis zum Ende | **fehlt** (nur oberer Teil `4-fangkarte`) |
| 4 Ergebnis korrigieren | vorhanden (`10-messwert-bestaetigen`) |
| 5 Profil mit „Abo kündigen“ | **fehlt** (Foto endet davor) |
| 6 Bezahlseite mit Preis | vorhanden, aber vor `FairCap` (alter Text „Unbegrenzt“) |
| 7 dunkel | vorhanden (`9-*`) |
| 8 größte Schrift | nur Bezahlseite |

Alle Fotos liegen in `docs/screenshots/`, nicht in `docs/qualitaet/Fangbuch/`, und sind älter als `db7021a15`. Nach den
Regeln zählt jeder darauf gestützte Punkt höchstens als „teilweise“, bis ein neuer Fotolauf vorliegt.

## 7. Fehlerliste (gilt für alle)

| Fehler | Stand |
| --- | --- |
| Verbesserung wortgleich kopiert | kein Befund (eigene Texte, `kennzahlen.md`: 0 % gleiche Sätze, alter Stand) |
| Bezahlschranke direkt nach Fragebogen | kein Befund (Code `planThenMain`) |
| Wochenabo, verstecktes Schließen | kein Befund |
| scheingenaue Einzelzahl | kein Befund (Spanne, Gewicht ausgeblendet) |
| erfundene Datenquellen | kein Befund (amtliche Verordnungen mit Fundstelle) |
| Allgemeinplätze | kein Befund |
| Daten einsperren | kein Befund (Fangbuch ohne Abo, Fangliste teilen frei) |

## 8. Weitere Befunde

- **Name uneinheitlich:** App heißt Finmetra (`project.yml:32`, `Recipe.swift:43`), Datenschutzseite, Hilfeseite und
  Abo-Gruppe („Fangbuch Premium“, `STORE.md`) heißen „Fangbuch“.
- **Platzhalter:** `docs/fangbuch/privacy.html:5` „[Vor- und Nachname, Anschrift, E-Mail-Adresse eintragen]“;
  `docs/fangbuch/support.html:3` und alle Sprachen „[Support-E-Mail eintragen]“.
- **Datenblatt:** `APP.md:71-77` nennt die zufällige Gerätekennung nicht (die Datenschutzseite schon, `privacy.html:13`);
  `privacy.html:9` sagt „ohne Standort- und Kameradaten“, `APP.md:73` sagt „laut Kern, noch zu prüfen“.
- **APP.md veraltet:** Farben (Seeblau/Signalorange) und Anzeigename „Fangbuch“ passen nicht mehr zum Code (Petrol, Finmetra).
- **Sprache:** KI-Antwort kommt in der iPhone-Sprache, nicht in der in der App gewählten; Beispiel-Antwort nur deutsch
  (`UEBERGABE.md:85`). Für Store-Bilder in anderen Sprachen sichtbar (Foto `11-en-fangkarte`).
- **Rechtlich offen:** Hinweis „ohne Gewähr“ und Haftung bei falscher Regel (`SOLL.md:52`).

## 9. Sperren in Reihenfolge, mit nächstem Schritt

| # | Sperre | Nächster Schritt | Wer |
| --- | --- | --- | --- |
| 1 | Kein Freigabetest, kein Testfall für `fishing` (A12, A10, A9, Nr. 11) | 20+ Entwicklungsfälle in `faelle.json` (Arten, Verwechslungspaare, ohne Maßband, unscharf, kein Fisch, Wiederholung); verdeckten Satz vom Test-Strang anlegen lassen; Gegenzeichnung der Sperrfehler-Liste holen | Claude in der Cloud; Lauf: Guthaben und Modellwahl durch Niels (Nr. 25, 36 d) |
| 2 | Platzhalter Name/Anschrift/E-Mail, Name „Fangbuch“ auf Datenschutz- und Hilfeseite | Niels liefert Vor- und Nachname, Anschrift, Support-E-Mail; Claude trägt ein und benennt Seiten auf Finmetra um | Niels (Angaben), dann Claude |
| 3 | Name und Preis | Markenprüfung Finmetra (DPMA/EUIPO, App Store Connect), Endpreis festlegen, Obergrenze bestätigen | Entscheidung Niels |
| 4 | Zustimmung und Begrüßung nicht deckungsgleich mit dem Datenblatt (A21, A17) | Begrüßungssatz um „nicht gespeichert, nicht zum Training“ und die Notiz ergänzen; prüfen, ob der Kern eigenen Zustimmungstext je App erlaubt, sonst Wunsch an den Kern | Claude in der Cloud (App-Texte); Kern-Wunsch an Kern-Strang |
| 5 | Nichts am Gerät durchgespielt (A1, A3, A4, A19, P4) | Testversion 6: Testkauf, Abbruch, Wiederherstellen, drei Gratis-Fänge bis zur Bezahlseite, Flugmodus-Eintrag, größte Schrift, VoiceOver, Datenblatt-Mitschnitt | braucht Niels' iPhone |
| 6 | Belegfotos fehlen oder sind veraltet | neuer Fotolauf nach `db7021a15`: Kamera mit Datenschutz-Satz, ganzes Ergebnis, Profil mit Abo-Block, neue Bezahlseite, größte Schrift auf Fangkarte; Ablage `docs/qualitaet/Fangbuch/` | Claude in der Cloud |
| 7 | Englische Fangkarte mit deutschen Namen (A19) | Artname immer über `speciesName`/Kennung anzeigen; Beispiel-Antwort je Sprache | Claude in der Cloud |
| 8 | Keine geprüfte Punktzahl am heutigen Stand | unabhängige Gegenprüfung nach Fassung 3.2 durch den Prüf-Strang | Prüf-Strang (Claude) |
| 9 | Vergleich mit stärkster Alternative und Direktvergleich Nr. 24 | Aufgabe „darf ich den mitnehmen?“ gegen Broschüre + Maßband und Angel App; 10 Fotos gegen ChatGPT mit dem Modell der Veröffentlichung; oder Marktversuch nach Nr. 12 | Messung Claude; Ausnahme nur Niels |
| 10 | Pflichtpunkte P1, P4, P6, P7 teilweise | entscheiden, ob mit 5 Bundesländern gestartet wird (Store-Text sagt es ehrlich) oder weitere belegt werden; tägliche Gratis-Auswertung | Entscheidung Niels; Bau Claude |
| 11 | Rechtsfrage „ohne Gewähr“, Haftung | Rechtsprüfung vorlegen | Niels |
| 12 | Einreichen | erst wenn 1–11 erledigt sind, mit Ja von Niels, für genau den geprüften Code-Stand | Niels |
