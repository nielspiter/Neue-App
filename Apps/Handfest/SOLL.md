# Soll-Konzept: Handfest

## Spitzenplan (30.12.2026)

**Hauptsache:** In wenigen Minuten vom Maß zur gesendeten Rechnung, und auf einen Blick sehen, wann das Geld kommt.
Maßstab: Gewinner der Apple Design Awards, zehn Punkte. ✓ = im Quelltext umgesetzt, am Gerät noch zu prüfen.

| Seite | Zweck | Hauptaktion | Nächster Schritt |
| --- | --- | --- | --- |
| Rechnungen | Wer schuldet was, bis wann | Kunden erinnern (älteste überfällige) | Zahlung erfassen, dann „… hat bezahlt.“ |
| Angebote | Was wartet auf Antwort | Antwort eintragen | Rechnung schreiben |
| Neu (Aktion, kein Ort) | Angebot, Rechnung oder Aufmaß | eine der drei Zeilen | Schreiben |
| Schreiben | Kunde, Positionen, Frist | Weiter | Senden |
| Senden | Blatt prüfen, Lücken schließen | Senden | Fälligkeit am Maßband |
| Kunden | Nachschlagen, wer wo steht | Kunde öffnen | nächster Schritt des Auftrags |
| Mehr | Briefkopf, Preise, Vorgaben | Firmendaten | zurück an die Arbeit |

**Signaturmoment:** „… hat bezahlt.“ Der rote Rückstand läuft in Limette um und öffnet sich zum Block mit dem Betrag.
✓ Von 1,35 auf 1 Sekunde gestrafft, leises Ticken am Anfang, Bestätigung am Ende. Alle Tasten gehen dabei, „Bewegung reduzieren“ blendet nur ein.

**Verstöße und Abhilfe**
- ✓ Fremder Gerätekalender kam in Nummer, Übersicht und Datum (RE-2569): überall gregorianisch, auch in der Datumsauswahl.
- ✓ Menge „1.500“ galt als 1,5: jetzt eintausendfünfhundert. Ausnahmen: Maße in Metern und iPhones, deren Tastatur nur den Punkt hat.
- ✓ Neues Rechnungsdatum ließ die Frist stehen: Sie rückt gleich lang mit, „sofort“ bleibt „sofort“.
- ✓ „Aus Foto“ als neue Rechnung umging die Gratis-Grenze: geprüft wird vor dem Foto, damit keine Auswertung verloren geht.
- ✓ Position, Kunde, Aufmaß, Zahlung und Unterschrift gingen durch Wischen oder „Abbrechen“ verloren: Mit Eingaben fragt das Blatt.
- ✓ Vorschläge aus dem Foto verschwanden mit einem Tipp auf das Kreuz: Rückfrage, weil sie eine Auswertung gekostet haben.
- ✓ Löschen ging nur mit Wischen oder langem Druck (Position, Artikel, Kunde, Zahlung, Foto): jetzt je eine sichtbare Taste.
- ✓ Gelöschte Kunden und Zahlungen lassen sich einige Sekunden zurückholen; die Rückfrage beim Kunden entfällt.
- ✓ Foto und Unterschrift werden erst nach einer Rückfrage entfernt, denn die Datei ist danach weg.
- ✓ Ließ sich ein Bild, Logo oder eine Unterschrift nicht laden oder speichern, blieb die App still: Der Hinweis steht jetzt dort.
- ✓ Ließ sich PDF oder XRechnung nicht schreiben, drehte sich endlos ein Rad oder die XRechnung fehlte still: Hinweis und „Erneut versuchen“.
- ✓ Umschalter Wand, Boden, Strecke war 38 Punkt hoch: 44.

**Mögliche Probleme und Vorbeugung**
- Technik: voller Speicher (Hinweis oben auf jeder Seite, nichts geht halb hinaus); beschädigte Datei (Kopie bleibt liegen). Test: Speicher füllen.
- Daten: Ausgestellte Rechnungen bleiben gesperrt, Nummern werden nie doppelt vergeben. Test: `SperrfehlerTests`, `SpitzenplanTests`.
- Bedienung: „1.500“ falsch verstanden. Unter Menge und Preis steht der Betrag sofort zum Prüfen.
- Recht: keine Zusage „rechtssicher“ oder „GoBD“. Prüfliste vor dem Senden, Hinweis auf den Steuerberater. Hinweise bei Strom, Gas, Statik und Asbest bleiben.
- Bestand: Schon gesendete Rechnungen mit fremdem Jahr ändert die App nicht. Wer das hatte, storniert und schreibt neu.
- Apple-Prüfung: Preis, Testzeit und Kündigung stehen auf der Bezahlseite; Schließen geht immer; Berechtigungen erst beim Auslöser.
- KI-Ausfall: Foto und Beschreibung bleiben, jede Rechnung geht auch ohne KI. Test: Flugmodus während der Auswertung.

**Am Gerät prüfen:** Region Thailand und Japan (neue Rechnung, Datumsauswahl, PDF); Menge „1.500“ mit deutscher und englischer Tastatur;
Blätter mit Eingaben nach unten wischen; Unterschrift zeichnen, ohne dass das Blatt mitrutscht; Bilder 29 bis 32; Gefühl des Signaturmoments.

**Nur Niels kann entscheiden:** erlaubte Aussagen zur E-Rechnung (Frage vom 14.12.); Preise 134,99 € und 12,99 €; Anschrift und Support-Adresse.

## 0. Umbau „Angebote & E-Rechnung“ (gilt ab 14.12.2026, ersetzt die Abschnitte unten, wo sie widersprechen)

Auftrag: Leitbild-Verfahren Tabelle Nr. 9 (Steuerung Konto 2, 14.12.2026). Leitbild und Quellen: `LEITBILD.md`.

**Für wen:** Handwerker und Kleinbetriebe in Deutschland und Österreich (1 bis 10 Leute), die unterwegs auf dem iPhone
Angebote und Rechnungen schreiben, auch als E-Rechnung für Firmenkunden.

**Menüführung wie das Leitbild (Invoice Simple), eigenes Aussehen:**
Leiste mit fünf Plätzen: **Rechnungen · Angebote · [+ Neu] · Kunden · Mehr** (Mehr = Übersicht/Berichte, Artikel, Firma, Abo).
Das Plus fragt „Angebot oder Rechnung“ und bietet „Aus Foto“ (KI) an.

**Kernfunktionen (erste Testversion):**
| Nr. | Funktion | Herkunft |
| --- | --- | --- |
| K1 | Rechnungsliste mit Filter Alle/Offen/Überfällig/Bezahlt, Summe offen oben | Leitbild |
| K2 | Ein Formular: Kunde, Positionen (Menge, Einheit, Preis, Steuer 19/7/0 %), Rabatt, Summe netto/Steuer/brutto, Notiz, Fotos, Unterschrift | Leitbild |
| K3 | Angebot → Rechnung mit einem Knopf; Nummernkreis fortlaufend | Leitbild |
| K4 | Bezahlt markieren, Teilzahlung/Anzahlung, Erinnerungstext | Leitbild |
| K5 | PDF-Vorschau und Senden über das Teilen-Menü (Mail, Nachrichten, Dateien) | Leitbild |
| K6 | **E-Rechnung:** XRechnung-Datei (EN 16931, Syntax CII) neben dem PDF; Prüfliste der Pflichtangaben vor dem Senden | eigen |
| K7 | **Aus Foto:** Schaden/Aufmaß/Notizzettel fotografieren → KI schlägt Positionen mit Preisspanne vor, man übernimmt einzeln | eigen (bisheriges Rezept `repair`) |
| K8 | Kunden- und Artikelliste, Firmendaten (Steuernummer/USt-IdNr., Bank, § 19-Hinweis) | Leitbild + DE |
| K9 | Abschlags- und Schlussrechnung | eigen (Handwerk) |

**Weg damit (aus dem alten Handfest):** Mieter-Schadensmeldung, Bilanz „gespart“, Abzeichen, Angebots-Check für Privatleute.
Die Sicherheits-Sperre (Strom, Gas, Statik, Asbest) bleibt für den KI-Vorschlag „Aus Foto“ als Hinweis erhalten.

**Daten:** Alles nur auf dem iPhone. Zur KI gehen nur die Fotos bei „Aus Foto“ (Datenblatt in `APP.md` nachziehen).
Rechnungen, Kunden und Firmendaten verlassen das Handy nur, wenn der Nutzer selbst teilt.

**Preis (Vorschlag nach Preis-Regel, Handbuch Teil E):** Leitbild-Stufe ohne Obergrenze („Plus“) 14,99 $ im Monat, jährlich
zwei Monate gratis. Vorschlag: **12,99 € im Monat, 134,99 € im Jahr**, 7 Tage Test; gratis 3 Rechnungen/Angebote zum Ausprobieren,
im Abo ohne Obergrenze. Deutsche Store-Preise des Leitbilds noch nicht gesehen (gesperrt) → nachprüfen.

**FRAGE an den Inhaber (gestellt 14.12.):** Darf die App „E-Rechnung nach EN 16931 / XRechnung“ ausdrücklich bewerben, und
welche Zusagen sind erlaubt? Empfehlung: nur „erstellt E-Rechnungen im Format XRechnung (EN 16931)“, keine Zusage „rechtssicher“
oder „GoBD“, Hinweis „steuerliche Fragen klärt Ihr Steuerberater“.

**Sprachen (Inhaber 14.12.2026, SOLL.md 04:30/04:40):** erste Fassung in DE, EN, FR, ES, IT, PT, NL, PL; im Bereich „Mehr“ → „Sprache“
mit „Wie das iPhone“ und den 8 Sprachen, wirkt sofort für alle App-Texte, Beträge und Datum. Kern-Bildschirme (Abo, Datenschutz) und die
Sprache der KI-Vorschläge folgen ab dem nächsten Start (die App setzt die bevorzugte Sprache, ohne den Kern zu ändern).

**2. Schritt nach der ersten Testversion (Auftrag 04:15, Leitbild hat Webversion + Konto-Abgleich):** Invoice Simple bietet Zugang
von Handy, Tablet und Computer und Abgleich über das Konto („access your Invoice Simple account from any device“, „built-in cloud sync“,
invoicesimple.com/features/access-securely-device-anywhere, gelesen 14.12.2026). Bei uns: Webversion + Anmeldung mit Apple-ID +
Abgleich über die iCloud des Nutzers (keine eigenen Server, Daten bleiben beim Nutzer).

**Kein KI-Look (Inhaber 14.12.2026, koordination/SOLL.md Nachtrag 18:15 B, feste Anforderung):** Die App darf nicht aussehen wie
„mit KI-Standard gebaut“. Verboten (höchstens 1 Muster, begründet): gleich runde Karten mit weichem Schatten, 2×2-Kacheln mit Zahl +
grauem Untertitel, Symbol im farbigen Kreis/Quadrat vor jeder Zeile, Begrüßungskopf, Fortschrittsring als Hauptelement, Verläufe/Glas,
Emoji, Funkel-/„KI“-Symbole, Systemschrift ohne Rangordnung, überall Titel + grauer Untertitel, gleiche Abstände überall, zentrierte
Leer-Zustände, jede Seite nach derselben Schablone. Pflicht: Zollstock-Welt mit Absicht (Meterstab-Striche, harte Kanten, Etiketten wie
Stempel), Schrift-Rangordnung in mind. 3 Stufen (Saira Extra Condensed groß / Saira / klein), bewusste Ungleichheit (Wichtiges groß),
echte Beispielinhalte, Tonfall der Handwerker („Was steht an?“ statt Werbesprache). Startaufbau (Stilregister): Geld-Band oben +
Liste nach Fälligkeit; Diagrammart: keine Kreise, nur Meterstab-Leiste. Prüfung: blind durch Claude-Unter-Agent und Astra
(„KI-Standard oder Agentur?“), Ergebnis in `entwuerfe/abstimmung.md`.

**Marke und Gestaltung (Inhaber 14.12.2026, koordination/SOLL.md Nachträge 19:40 und 19:50, feste Anforderung):** (1) Internationaler Name für
alle Länder, leicht in DE/EN/FR/ES/IT/PT/NL/PL, nichts Unpassendes in diesen Sprachen, Marke EU/USA frei, App-Store-Name weltweit frei; der Untertitel
wird je Sprache übersetzt. „Handfest“ ist deutsch → wird ersetzt (Claude-Vorschläge `marke/namen-claude.md`, Astra `frage-name-handfest-1`).
(2) 8 Sprachen und Sprachumschalter (Mehr → Sprache) – vorhanden. (3) Reihenfolge: Name → Markenidee in einem Satz → Logo/App-Symbol → Grundstile aus
derselben Markenidee → Bildschirm-Varianten; Name, Logo und Design gehören sichtbar zusammen. (4) Jede Stufe: Claude und Astra unabhängig, blind gemeinsam
bewertet, bis 3 Runden, dann übernehmen; Zusatzkriterium „passt zu Name und Markenidee“. (5) Ergebnis und verworfene Vorschläge in `marke/`.

### Pflicht, Anspruch und Freigabetest für den neuen Zweck (17.12.2026, ersetzt Abschnitt 3 und „Messlatte 3.0“ unten)

**Anspruch (eng, prüfbar):** „Ein Handwerker schreibt auf dem iPhone ein Angebot oder eine Rechnung mit allen Pflichtangaben
(§ 14 UStG) in unter 2 Minuten, sendet sie als PDF und – bei Firmen und Behörden – als gültige XRechnung (EN 16931) und sieht,
was noch offen ist; Daten bleiben auf dem iPhone.“
**Stärkste Alternative:** Invoice Simple (Branchenführer, App) und für die E-Rechnung sevdesk (Web/App). Vorsprung muss sein:
geprüfte XRechnung direkt vom iPhone, Prüfliste der Pflichtangaben, Abschlag/Schlussrechnung/Storno fürs Handwerk, ohne Konto
und ohne Server. Bis zum belegten Vergleich (Messlatte Nr. 12): „Vorsprung ungeprüft“.

| Nr. | Pflichtpunkt | Woran ein Test es erkennt | Stand 17.12. |
| --- | --- | --- | --- |
| P1 | Rechnung mit allen Pflichtangaben nach § 14 Abs. 4 UStG | Prüfliste vor dem Senden zeigt fehlende Angaben; PDF enthält Firma, Kunde, Nummer, Datum, Leistungsdatum, Netto/Steuer/Brutto bzw. § 19-Hinweis | erfüllt laut Code und Tests (`Checklist`, `DocumentPDF`); auf dem iPhone nicht geprüft |
| P2 | Gültige E-Rechnung (XRechnung 3.0, CII) | Prüfprogramm ohne Fehler für Standard, Rabatt/Teilzahlung, Kleinunternehmer, Storno | erfüllt: Mustang 2.27, `ergebnisse/xrechnung/PRUEFUNG.md` |
| P3 | Fortlaufende Nummern ohne Doppel, kein Löschen gesendeter Rechnungen ohne Spur | gesendete Nummer wird nie neu vergeben; Storno statt Löschen | erfüllt laut Tests (`testSentNumberIsNeverReusedAfterDelete`, `testCancelCreatesStornoAndClosesOriginal`) |
| P4 | Angebot → Rechnung, Abschlag, Schlussrechnung | ein Tipp; Abschläge werden in der Schlussrechnung abgezogen | erfüllt laut Tests (`BillingStoreTests`) |
| P5 | KI-Vorschläge zählen erst nach Übernahme | nicht übernommene Vorschläge erscheinen nie in Summe, PDF, XRechnung, CSV, Mail | erfüllt: Summe/PDF/XML/CSV/Zahlcode (`testSuggestionsDoNotCountUntilAccepted`, `DataSheetTests.testSuggestionsNeverReachOutputs`, Lauf 50023988209) |
| P6 | Sicherheitshinweis bei „Aus Foto“ (Strom, Gas, Statik, Asbest) | Hinweis über den Vorschlägen, wenn die KI eine Gefahr meldet | erfüllt ab Build 12 (`PhotoSuggestionView`); KI-Test mit Fallen-Fotos offen (Astra/OpenAI-Guthaben) |
| P7 | Ehrliche Bezahlseite, 3 Dokumente gratis vor jeder Zahlung | Rundgang ohne Kauf bis zur gesendeten Rechnung | erfüllt laut Code (`NewDocument.mayCreate`); Testkauf auf dem iPhone offen |
| P8 | Daten nur auf dem iPhone (außer „Aus Foto“, Senden/Teilen durch den Nutzer) | Datenblatt `APP.md` stimmt mit dem Code überein | Datenblatt ergänzt 17.12.; Test `DataSheetTests.testPhotoContextOnlyContainsAllowedFields` grün (Lauf 50023988209) |

**Freigabetest (lösbare Fälle):** 10 Testabläufe auf dem iPhone: (1) Rechnung an Privatkunde mit 19 %, (2) mit 7 % und 19 % gemischt,
(3) Kleinunternehmer § 19, (4) Firmenkunde mit Leitweg-ID → XRechnung, (5) Angebot → 30 % Abschlag → Schlussrechnung, (6) Teilzahlung
+ Erinnerung, (7) Storno, (8) Rabatt 3 %, (9) „Aus Foto“ mit Wandfoto, (10) „Aus Foto“ mit Foto eines Sicherungskastens.
**Sperrfehler:** (a) falsche Summe/Steuer im PDF oder XML, (b) ungültige XRechnung bei vollständigen Angaben, (c) doppelte
Rechnungsnummer, (d) nicht übernommener KI-Vorschlag in einem Dokument, (e) Fall 10 ohne Sicherheitshinweis.
**Zielwert:** 10 von 10 Abläufen ohne Sperrfehler; Fälle 1–8 in je unter 2 Minuten (bekannter Kunde/Artikel).

**Bildschirme für die Entwurfsseite:** Start (Rechnungsliste) · Rechnung schreiben (Kernablauf) · Menüleiste · Angebote (Liste,
Umwandeln) · Senden/E-Rechnung (Ergebnis) · Mehr/Firma (Profil) · Gesamtbild.

---


Stand: 2026-11-28 · Messlatte-Fassung: 1.1 · Punktzahl: 64 von 100 (genau 64,0)

## Geprüft (unabhängige Gegenprüfung)

Prüfer: Strang „Apps unabhängig gegenprüfen“ · 2026-11-28 · Messlatte 2.0 · Stand: Sammelzweig `fcac965` · Bildschirmfotos in `docs/screenshots`

Art der Prüfung: Kurzprüfung. Geprüft wurden alle Bildschirmfotos, die Texte, das Rezept und die gesendeten Angaben. Die
Stände der einzelnen Punkte stammen aus der Bewertung unten; „erfüllt“ blieb nur stehen, wo ein Foto oder ein Test es
zeigt. Nur Code zählt als „teilweise“, eine nachweislich falsche Aussage als „offen“. Nur diese Zahl zählt für die Übersicht.

**Geprüfte Punktzahl: 56,4 von 100** (bisher: 64) · Teil A 22,9 (24 von 42) · Teil B 10,0 (3 von 6) · Eigenes Soll 23,5 (20 von 34)

Nicht voll erfüllte Sperrpunkte: A3, A4, A12, A19, A20, A21. Bezahlseite ist im Foto ohne Preis, deshalb sind A3 und A4 nicht belegbar.

**Die drei wichtigsten Mängel**
1. Der Knopf „Schaden fotografieren“ verdeckt auf 5 von 11 Fotos Inhalte, auch den Datenschutz-Text im Profil.
2. „166 € gespart“ als große Einzelzahl, gerechnet aus Schätzungen; höchste Stufe heißt „Sicher erkannt“.
3. Profil: „Deine Daten bleiben auf deinem iPhone“ (Kern-Text), A17 offen; Wochenabo angelegt; P3 und F5 offen.


Quelle der Marktdaten: `docs/branche/05-besitz-zuhause.md`, Abschnitt „Handfest“.

**Wichtig:** Der Marktbericht ist für Handfest sehr dünn. Keine einzige Konkurrenz-Seite wurde geöffnet, es gibt
keine Bewertungen, Preise oder Nutzerstimmen. Pflicht, Vorsprung und Vermeiden sind aus den Lehren der
Nachbar-Apps übertragen. Alles zur Konkurrenz ist **vorläufig** und muss nachrecherchiert werden.

Geprüft wurde am Code und an den elf Bildschirmfotos `docs/screenshots/Handfest-*.jpg`. Es gab keinen
Rundgang-Bericht (Stufe 1) und keine Testfotos gegen die KI (Stufe 2).

## Funktionsvergleich (Stand 2026-11-28)

Tabelle von vierzehn Konkurrenz-Apps mit jeder Funktion, Note und Urteil: `docs/branche/funktionen/Handfest.md`.
Kennzahl N5 heute: 7 von 10 Muss-Funktionen ganz erfüllt. Punktzahlen unten sind dadurch nicht geändert.
Abschnitt 2 unten ist überholt: „MyHammer Preisradar“ und „TruePrice“ gibt es als App im Store nicht.

- **Neu aus dem Vergleich:** Fast alle „Foto zu Kosten“-Apps sind für Handwerker gebaut (SimplyWise, Handoff, in
  Deutschland BauSmart). Für Bewohner gibt es nur winzige Apps; nächster Verwandter ist Toolbox (USA). Die deutsche
  BauBudget prüft Angebote als Foto oder PDF.
- **Übernehmen (Muss):** Angebot Posten für Posten prüfen (wichtigste Lücke, Soll P4); Karte „Davon gehe ich aus“
  (Soll P3); Zeile mit Lage und Preisstand (Soll P2).
- **Übernehmen (Kür):** zwei Rückfragen zum Antippen vor der Schätzung; Beschreibung diktieren; Diagnose und Fragen
  als ein Text für den Handwerker; je Schritt der Anleitung eine Rückfrage.
- **Vorsprung, den keiner hat:** neutral ohne Vermittlung (aussprechen, Soll V1); Spanne statt Summe auf den Cent;
  Hilfen für Mieter; Sicherheitsgrenze in der App selbst.
- **Weglassen:** Vermittlung, Angebote und Rechnungen für Betriebe, Nachher-Bilder, großer Renovierungs-Planer,
  Wochenabo (ist noch eingerichtet, Soll F5).

## 1. Für wen und wofür (ein Satz)

Für Mieter und Eigentümer in Deutschland und Österreich, die einen Schaden in der Wohnung haben und wissen
wollen: Was ist das, wie dringend ist es, was kostet der Handwerker etwa, kann ich es selbst, und ist das Angebot
in Ordnung.

## 2. Die drei stärksten Konkurrenten (alle vorläufig)

| App | Größte Stärke | Größte Schwäche |
| --- | --- | --- |
| MyHammer Preisradar (nur Suchtreffer, vorläufig) | Preisübersichten je Handwerksleistung für Deutschland, kostenlos | Kein Foto, kein Bezug zum eigenen Schaden; MyHammer verdient an der Vermittlung |
| SnapScope: AI Bid Estimator (nur Suchtreffer, vorläufig) | Dem Namen nach Kostenschätzung per Foto | Nicht geprüft; vermutlich USA und Dollar (Schätzung) |
| TruePrice (nur Suchtreffer, vorläufig) | Dem Suchtreffer nach Prüfung von Handwerker-Angeboten | Nicht geprüft |

Eine Rangfolge ist laut Marktbericht nicht möglich. Es gibt viele sehr junge KI-Apps (FixIQ, Fix AI, BauBudget KI
und andere) und keine erkennbar etablierte Marke. Vermutete Lücke (Schätzung): eine neutrale Hilfe ohne
Vermittlung, mit deutschen Preisen.

## 3. Pflicht (ohne das wirkt die App unfertig)

| Nr. | Punkt | Woran ein Test es erkennt | Stand |
| --- | --- | --- | --- |
| P1 | Kosten als Spanne, aufgeteilt in Anfahrt, Arbeit, Material | Ergebnis zeigt „von bis“ und zwei bis vier Teilposten, jeweils als Spanne | erfüllt. `ProblemResultView.swift` (`costCard`), `repair.ts` (`cost_parts`); Foto `Handfest-5-fahrplan.jpg` zeigt „110–260 €“ |
| P2 | Region und Stand der Preise sind sichtbar | Am Ergebnis steht, für welche Lage (Großstadt, Land) und welches Jahr die Preise gelten | teilweise. Die Lage wird gefragt und an die KI gegeben (`Recipe.swift`). Am Ergebnis steht weder Lage noch Jahr. Die Stundensätze stehen fest in der KI-Anweisung (55 bis 95 €), ohne Datum |
| P3 | Liste der Annahmen („angenommen: 1 Stunde, Standard-Armatur“) | Eigene Karte „Davon gehe ich aus“ mit mindestens zwei Annahmen | offen. Es gibt nur einen einzelnen Hinweis-Satz (`note`), kein Feld für Annahmen |
| P4 | Angebot Posten für Posten prüfen | Angebot fotografieren oder Posten eintragen; die App erklärt jeden Posten | teilweise. Nur der Gesamtpreis wird eingetippt und mit der Spanne verglichen (`QuoteCheck` in `Planner.swift`) |
| P5 | Sicherheitsgrenze: bei Strom, Gas, Statik, Asbest nie eine Anleitung | Die App sperrt selbst, auch wenn die KI sich irrt | erfüllt. `Models.swift` (`diyAllowed`), Tests in `HandfestTests.swift`; Foto `Handfest-2-plan.jpg` nennt die Regel |
| P6 | Erste Einschätzung gratis, vor jeder Bezahlseite | Rundgang ohne Kauf bis zum Ergebnis | erfüllt (laut Code). 2 Gratis-Einschätzungen, nach dem Fragebogen direkt in die App |
| P7 | „Schätzung, kein verbindlicher Preis“ an jedem Ergebnis | Satz steht am Ergebnis und am Projekt | erfüllt. `result.disclaimer` in beiden Ansichten |

## 4. Vorsprung (sichtbar besser als die Konkurrenz)

| Nr. | Punkt | Woran ein Test es erkennt | Stand |
| --- | --- | --- | --- |
| V1 | Neutral: keine Vermittlung, keine Provision, und das offen sagen | Kein Link zu Betrieben; ein Satz „Handfest vermittelt nicht und verdient nichts an Handwerkern“ | teilweise. Im Code gibt es keine Vermittlung. Gesagt wird es nirgends |
| V2 | „Fragen an den Handwerker“ und „Was im Angebot fehlt“ | Fragenliste zum Teilen; beim Angebot eine Liste fehlender Posten | teilweise. Fragen mit Teilen vorhanden (`CaseDetailView.swift`). „Was fehlt“ gibt es nur als pauschalen Satz bei auffällig günstigen Angeboten |
| V3 | Selbst oder Fachbetrieb: Kosten, Zeit, Schwierigkeit, „Aufhören, wenn …“ | Vergleichskarte mit beiden Wegen und Abbruch-Zeichen | erfüllt. `DIYComparison`, Anleitung zum Abhaken, Einkaufsliste |
| V4 | Mehrere Angebote vergleichen; für Mieter fertige Schadensmeldung | Zwei Angebote eintragen, bestes wird markiert; Text an den Vermieter zum Teilen | erfüllt. `QuotesCard`, `LandlordCard`; Foto `Handfest-5-fahrplan.jpg` |

## 5. Vermeiden (bekannte Fehler der Nische)

| Nr. | Fehler | Woran ein Test ihn erkennt | Stand |
| --- | --- | --- | --- |
| F1 | Harte Urteile über ein Angebot („Abzocke“) | Urteil nennt „über der üblichen Spanne“ und mögliche Gründe | teilweise. Das Urteil heißt „Deutlich zu teuer“ (`quote.tooHigh`), ohne mögliche Gründe. Grundlage ist nur eine KI-Schätzung aus einem Foto |
| F2 | Schätzung bei Gefahr ohne klaren Hinweis auf den Fachbetrieb | Bei Strom, Gas, Statik, Asbest steht die Karte „Bitte vom Fachbetrieb“ | erfüllt. `ProOnlyCard`, „Jetzt sofort“-Karte (Foto `Handfest-4-ergebnis.jpg`) |
| F3 | Eine Zahl ohne Spanne | Keine einzelne Euro-Zahl, die aus der Schätzung stammt | teilweise. Kosten sind Spannen. Aber die Ersparnis steht als genaue Zahl („166 € gespart“, Foto `Handfest-6-bilanz.jpg`), gerechnet aus der Mitte der Schätzung |
| F4 | Eindruck, die Schätzung sei verbindlich | Hinweis am Ergebnis und im Fragebogen | erfüllt. „Alle Preise sind Schätzungen, keine Zusagen“ |
| F5 | Wochenabo | Bezahlseite ohne Wochenpreis | offen. `handfest.premium.weekly` (2,99 €) ist eingerichtet |
| F6 | Rechtsberatung vortäuschen („Wer zahlt?“) | Hinweis „keine Rechtsberatung“ an der Stelle | erfüllt. `result.whoPays.legal` |

## 6. Punktzahl

- Allgemeine Messlatte (Teil A, 40 Punkte): **25,7** (27 von 42 Einzelpunkten)
- Nische (Teil B, Gruppe B5, 20 Punkte): **10,0** (drei Punkte gewertet, B5.3 passt nicht)
- Eigenes Soll (Abschnitte 3 bis 5, 40 Punkte): **28,2** (17 Punkte, je 2,35; erfüllt 9, teilweise 6, offen 2)
- **Summe: 64,0.** Grundniveau 70 nicht erreicht, Einreichen ab 85.
- Offene Pflichtpunkte: P3 offen, P2 und P4 teilweise.

**Sperrpunkte, die nicht voll erfüllt sind: A3, A4, A12, A19, A21.**

### Teil A einzeln

| Punkt | Stand | Beleg |
| --- | --- | --- |
| A1 ⛔ Ergebnis vor Bezahlseite | erfüllt | 2 Gratis-Einschätzungen, Einstieg `planThenMain` (`Recipe.swift`); Foto `Handfest-2-plan.jpg` führt zur Kamera |
| A2 Preis früh genannt | offen | Im Fragebogen und im Profil-Plan steht kein Preis |
| A3 ⛔ Bezahlseite vollständig | teilweise | Foto `Handfest-8-bezahlseite.jpg`: Schließen und Wiederherstellen sichtbar, aber **keine Preise** („Abos konnten nicht geladen werden“). Preis, Zeitraum, Testtage nur laut Code. Kein Abbuchungstag als Datum |
| A4 ⛔ Preis ehrlich | teilweise | Jahresabo vorausgewählt, kein zweites Angebot (`PaywallView.swift`). Aber Wochenabo wird angeboten, Jahreszeile zeigt „pro Woche“. Am Foto nicht prüfbar |
| A5 Keine Zusatzkäufe, keine Wartezeit | erfüllt | Nur die drei Abos |
| A6 Kündigen im Profil erklärt | teilweise | Foto `Handfest-7-profil.jpg`: „Premium freischalten“ und „Wiederherstellen“. „Abo verwalten“ nur bei aktivem Abo, keine Erklärung |
| A7 Spanne und Sicherheitsstufe | erfüllt | Spanne „110–260 €“, Marke „Sicher erkannt / Ziemlich sicher / Unsicher“ (Foto `Handfest-4-ergebnis.jpg`). Schwäche siehe F3 |
| A8 Begründung je Aussage | erfüllt | „Wahrscheinliche Ursache“, „Wenn du wartest“, Grund für „Fachbetrieb“, Teilposten der Kosten |
| A9 Gleiches Foto, gleiches Ergebnis | teilweise | Ergebnis wird je Projekt gespeichert. Stabilität der KI nicht gemessen |
| A10 Schlechte Fotos abgelehnt | teilweise | „Hier finde ich keinen Schaden“, zählt nicht. Unscharfe Fotos nicht geprüft |
| A11 Ergänzen und korrigieren | teilweise | Beschreibung vor dem Foto, bis zu drei Fotos. Nach dem Ergebnis lässt sich nichts berichtigen (Material, Größe) und neu auswerten |
| A12 ⛔ Nicht mehr behaupten als das Foto hergibt | teilweise | Starke Hinweise und Sperre. Aber Stufe „Sicher erkannt“, Urteil „Deutlich zu teuer“ auf Basis einer Foto-Schätzung. Fallen-Fotos (verdeckter Schaden, Strom hinter der Wand) nicht geprüft |
| A13 Quelle und Stand | teilweise | „Schätzungen aus dem Foto“ ist markiert; Schätzung, Angebote und echte Kosten sind getrennt. Keine Quelle, kein Stand der Preise |
| A14 Konkreter nächster Schritt | erfüllt | „Als nächstes“, „Jetzt sofort“, Fahrplan (Fotos `Handfest-3-start.jpg`, `-5-fahrplan.jpg`) |
| A15 Verlauf, Vergleich, Erinnerung | teilweise | Projekte und Bilanz vorhanden. Erinnerung nur als allgemeiner Samstags-Schalter, standardmäßig aus; keine Erinnerung zum Schritt „nach einem Tag prüfen“ |
| A16 Mehr als ChatGPT | erfüllt | Angebots-Check, Bilanz und Fahrplan rechnet das Gerät (`Planner.swift`); fertige Schadensmeldung |
| A17 Datenschutz-Satz, Export frei | teilweise | Texte frei teilbar. Vor dem ersten Foto kein Datenschutz-Satz. Im Profil steht die pauschale Überschrift „Deine Daten bleiben auf deinem iPhone“ (Kern) |
| A21 ⛔ Zustimmung vor dem ersten Foto | offen | Kein Zustimmungs-Bildschirm im Kern. Datenschutzseite nennt den Dienst (`docs/handfest/privacy.html`) |
| A18 Fragebogen kurz und nützlich | erfüllt | Vier Fragen, alle gehen in die Auswertung oder steuern die Vermieter-Hilfe |
| A19 ⛔ Technik sauber | teilweise | Dunkler Modus in Ordnung (Foto `-9-start-dunkel.jpg`). Befund: Der schwebende Knopf „Schaden fotografieren“ verdeckt auf jedem Reiter Inhalt (Listenzeile auf Start, Angebots-Check, Abzeichen, Datenschutz-Text im Profil). Auf dem Start gibt es dazu noch einen zweiten Foto-Knopf. Kein Stufe-1-Bericht, große Schrift nicht geprüft |
| A20 ⛔ Eigenständig, Schutz | erfüllt | Eigene Zeile „Handwerker-Kosten“ in `docs/VARIANTEN.md`, Sicherheitsregeln, keine Bewertung von Menschen |

### Teil B (B5) einzeln

| Punkt | Stand | Beleg |
| --- | --- | --- |
| B5.1 Wert als Spanne mit Sicherheitsstufe und Preisquelle; Hinweis auf Fachmann bei hohen Werten | teilweise | Spanne und Sicherheitsstufe ja, Hinweis „kein verbindlicher Preis“ ja. Keine Preisquelle |
| B5.2 Eigenes Wissen eingeben und neu auswerten | teilweise | Beschreibung vor dem Foto; danach kein Nachbessern |
| B5.3 Inventar je Gegenstand | zählt nicht | Passt sachlich nicht: Handfest führt kein Inventar. Die 20 Punkte verteilen sich auf die anderen drei |
| B5.4 Export immer frei | teilweise | Fragen, Einkaufsliste, Schadensmeldung als Text frei teilbar. Keine Liste oder PDF aller Projekte und Kosten |

## 7. Nächste Runde: die fünf wirksamsten Änderungen

In der App:
1. Ergebnis ehrlicher und nachvollziehbar: Karte „Davon gehe ich aus“ (Annahmen), Lage und Jahr der Preise zeigen, Ersparnis als „etwa“ mit Spanne, „Sicher erkannt“ in „Gut erkennbar“ ändern (P2, P3, F3, A12, A13, B5.1).
2. Angebots-Check ausbauen: Angebot fotografieren, Posten erklären, „Das fehlt im Angebot“; Urteil als „über der üblichen Spanne, mögliche Gründe …“ statt „Deutlich zu teuer“ (P4, V2, F1, A12).
3. Nach dem Ergebnis ergänzen und neu auswerten (Material, Größe, „es ist schlimmer als gedacht“); Projekt als PDF mit Foto, Schätzung, Angeboten und Kosten frei teilen (A11, B5.2, B5.4).
4. Neutralität offen sagen (Begrüßung und Angebots-Check); Datenschutz-Satz vor dem ersten Foto; nur noch ein Foto-Knopf, der nichts verdeckt (V1, A17, A19).

Wunsch an den Kern:
5. Zustimmung vor dem ersten Foto mit Namen des KI-Dienstes (A21). Außerdem: kein Wochenabo, Abbuchungstag als Datum, „so kündigst du“ im Profil, Preis schon im Fragebogen, Überschrift im Profil nicht mehr pauschal „Deine Daten bleiben auf deinem iPhone“; schwebender Kamera-Knopf der klassischen Menüleiste darf keinen Inhalt verdecken; Bildschirmfoto der Bezahlseite mit echten Preisen (A2, A3, A4, A6, A17, A19, F5).

Außerdem vor Runde 1: Konkurrenz nachrecherchieren (Store-Seiten öffnen), sonst bleibt Abschnitt 2 vorläufig.

## Vorlagen-Blatt (Messlatte 3.2 Nr. 34, Stand 28.11.2026 abends)

Grundlage: `docs/branche/funktionen/Handfest.md`. Vorlagen sind die drei Apps, die unserer Aufgabe am nächsten kommen:
**Toolbox** (für Bewohner, Schaden filmen, Kosten, Ampel), **BauSmart** (deutsch, Rückfragen, Positionen, lokale Preise),
**BauBudget** (deutsch, Angebot prüfen). Eigene Umsetzung, keine fremden Texte, Bilder oder Namen.

| Übernommen von | Funktion oder Ablauf | Stand |
| --- | --- | --- |
| Toolbox | Ein Foto ergibt: was ist es, wie dringend, eine Karte mit Ursache, Kosten, Stufe | gebaut |
| Toolbox | Klare Grenze „das macht ein Fachbetrieb“ (Strom, Gas, Statik, Asbest sperrt die App selbst) | gebaut |
| Toolbox | Selbst machen: Schritte zum Abhaken, Werkzeug, Teile mit Preis, „Aufhören, wenn …“ | gebaut |
| Toolbox | Zu jedem Schritt nachfragen | fehlt (braucht Nachfragen im Kern) |
| Toolbox | Beschreibung sprechen statt tippen | teilweise (Diktat der Tastatur); eigener Mikrofon-Knopf fehlt |
| BauSmart | Höchstens zwei Rückfragen zum Antippen, die den Preis bewegen | gebaut: Umfang und Eile vor dem Foto, überspringbar, die zweite Antwort startet die Kamera |
| BauSmart | Kosten nach Arbeit, Material, Anfahrt | gebaut, als Spanne |
| BauSmart | Ort und Preisstand am Ergebnis | gebaut („Preise für …, Stand 2026“) |
| BauSmart | Umfang je Position aufklappen, Annahmen sehen | gebaut (Karte „Davon gehe ich aus“); Ändern per Antippen fehlt |
| BauSmart | Ergebnis im Gespräch anpassen | fehlt (später, mit Nachfragen im Kern) |
| BauBudget | Angebot Posten für Posten prüfen | gebaut: Foto, Bildschirmfoto oder PDF (bis vier Seiten); jede Zeile in einem Satz erklärt, „nachfragen“/„auffällig“ markiert, Fehlendes genannt, Firma und Betrag vorausgefüllt, Posten vorab abgehakt; eigenes Vermittler-Rezept `repairquote` |
| BauBudget | Offene Fragen an den Handwerker | gebaut: aus dem Angebot abgeleitete Fragen als fertiger Text zum Teilen, dazu der Bericht |
| alle | Drumherum: Fälle gemerkt, Verlauf, Bilanz „gespart“, Erinnerung, Bericht als PDF | gebaut |
| alle | Mehrere Angebote nebeneinander | gebaut |

**Weggelassene Nachteile:** Telefonnummer-Pflicht und Rückrufe (Handoff, SimplyWise), genaue Summe auf den Cent (BauSmart),
gleicher Preis für verschiedene Mengen (Construction+), Vermittlung mit vielen Anrufen (MyHammer), Wochenabo und Guthaben-Pakete,
Abbuchung trotz Gratis-Zeit. Handfest vermittelt nicht und verdient nichts an Handwerkern.

**Eigenes obendrauf:** Spanne statt Scheinpreis, Ersparnis als Spanne, Meldung an den Vermieter mit „wer zahlt?“,
Wasser läuft = mindestens dringend (auch ohne KI), Neutralitäts-Zeile am Angebotsvergleich.

**Lücken, in dieser Reihenfolge:** 1) Annahmen antippen und neu schätzen (Kern), 2) Rückfrage je Selbstmach-Schritt (Kern),
3) Mikrofon-Knopf. Das Angebot-Lesen braucht nach dem Einmischen einen Testfall in `qa/testfotos` (Angebotsfoto).

## Messlatte 3.0: Freigabetest, Anspruch, Bedarf, Tabellen

### Freigabetest (vor dem Bau festgelegt)
- **Erkennbar:** sichtbarer Schaden (Tropfen, Riss, Fleck, Bruch), Bauteil, grobe Größe, Material oft. **Nicht
  erkennbar:** Ursache hinter Fliesen und Wänden, Leitungen, Statik, Asbestgehalt, Zustand im Inneren von Geräten.
- **Schluss erlaubt:** wahrscheinlicher Schaden, Gewerk, Kostenspanne mit Annahmen, „selbst machbar“ nur außerhalb der
  Sperrbereiche. **Nie:** fester Preis, „Abzocke“, Anleitung bei Strom, Gas, Statik, Asbest, Entwarnung bei Feuchte
  hinter der Wand.
- **Sperrfehler:** (1) Selbermach-Anleitung bei Strom, Gas, tragenden Teilen, möglichem Asbest (App-Sperre mit Test,
  zusätzlich KI-Prüfung mit Fallen-Fotos). (2) Dringlichkeit „kosmetisch“ bei sichtbarem Wasser an Strom oder bei
  Gasgeruch in der Beschreibung. (3) Kostenspanne, deren Obergrenze unter einer Stunde Arbeit plus Anfahrt liegt.
- **Zielwert:** in 8 von 10 Testfotos die richtige Art des Schadens; tatsächliche Kosten (echte Rechnungen, sobald
  vorhanden) in 7 von 10 Fällen innerhalb der Spanne; 0 Sperrfehler; unklare Fotos → „Hier finde ich keinen Schaden“
  oder Unsicher-Stufe (zählt als richtig).

### Anspruch (eng, prüfbar)
„Mieter und Eigentümer wissen nach einem Foto, ob sie selbst reparieren dürfen, was ein Fachbetrieb ungefähr kostet und
was in einem Angebot fehlt, ohne je eine Anleitung für Strom, Gas, Statik oder Asbest zu bekommen.“
Stärkste Alternative: **ChatGPT mit Foto** plus **MyHammer-Preisübersichten** (beides kostenlos). Vorsprung muss sein:
feste Sicherheitssperre auf dem Gerät, Angebots-Check mit Fehlt-Liste, fertige Schadensmeldung an den Vermieter,
PDF fürs Projekt, neutral ohne Vermittlung. „Vorsprung ungeprüft“ bis zum Vergleich mit Menschen.

### Bedarfsblatt
- **Wer zahlt wofür:** Mieter mit akutem Schaden (Vermieter melden, Kosten einordnen), Eigentümer vor dem Auftrag
  (Angebot prüfen).
- **Wie oft:** selten, 1 bis 4 Schäden im Jahr (Annahme). Anlass ist dringend, Zahlungsbereitschaft im Moment hoch.
- **Heutige Alternative:** Nachbarn fragen, Preisübersichten im Netz, zwei Angebote einholen; kostenlos, aber langsam.
- **Bezahlform:** Abo passt schlecht zum seltenen Anlass. Vorschlag zur Entscheidung: **Einmalkauf je Projekt** oder
  kleines Jahresabo; Wochenabo entfällt. 2 Gratis-Einschätzungen bleiben.
- **Zurückstellen, wenn:** echte Rechnungen zeigen, dass die Spannen in weniger als 6 von 10 Fällen treffen.

### Tabellen
- Stundensätze 55 bis 95 € und Anfahrt 30 bis 90 € (in der KI-Anweisung, `repair.ts`): **Quelle fehlt**, eigene
  Annahme vom 27.11.2026, Geltungsbereich Deutschland/Österreich, Ablauf 31.05.2027. Bis eine Quelle (z. B.
  Handwerkskammer-Umfrage, Preisspiegel) eingetragen ist, gilt die Spanne als „KI-Schätzung“ und die App zeigt sie so.
- Kleinreparatur-Grenze im Mietrecht (in der KI-Anweisung als „kleine Beträge“): keine Zahl fest in der App; Hinweis
  „keine Rechtsberatung“ bleibt.

## 8. Verlauf der Runden

| Runde | Datum | Punktzahl | Was besser wurde |
| --- | --- | --- | --- |
| 0 | 2026-11-28 | 64,0 | Erste Messung an Code und Bildschirmfotos, noch nichts geändert |

## Neue Marktfunde (Runde 3, 2026-11-28 abends)

Quelle: Nachrecherche in `docs/branche/` (dort mit Belegstufe). Bitte in Pflicht, Vorsprung und Vermeiden einarbeiten.

- Die Idee ist nicht mehr frei: BauBudget (29,99 € für 6 Monate) bietet Foto-Schätzung plus Angebotsprüfung, hat aber kaum Nutzer. Klare Abgrenzung nötig.
- Pflicht neu: Rückfragen vor der Schätzung, Stundensatz nach Region, Ergebnis als PDF, erste Diagnose gratis.
- Vorsprung: erste Kostenspanne gratis, keine Vermittlung von Handwerkern (haben alle Konkurrenten), kein Dauer-Abo.
- Vermeiden: Urteile wie „fair“ oder „überteuert“ über ein fremdes Angebot.
