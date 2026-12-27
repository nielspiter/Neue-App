# Restitu · Funktionsprüfung · 24.12.2026
Stand: `/home/user/wt/recht`, Commit 09a296b0. Quelltext gelesen, Regeln mit Python nachgerechnet, nichts gebaut, nichts am Gerät geprüft. `Apps/Restitu/SOLL.md` gibt es nicht; Soll = `Apps/Sammelklagen/SOLL.md`, `VORSTELLUNG.md`, `docs/store-texte.md`. Pfade relativ zu `Apps/Restitu/Sources`, „Kern“ = `Packages/PhotoCore/Sources/PhotoCore`.

## Urteil: nicht einreichen
Der Rechenkern für Flug, Bahn und Bus stimmt für die einfachen Fälle. Rundherum gibt es aber falsche Rechtsauskünfte, eine nicht genannte Frist mit nur noch 14 Tagen (HanseWerk, 7.1.2027) und Funktionen, die mehr versprechen, als sie tun. Schwer: 10 Mängel, mittel: 12, leicht: 6. Die meisten sind kleine, klar begrenzte Änderungen.

## Funktionen
| Funktion | Stufe | Beleg |
|---|---|---|
| Bordkarte lesen (Strichcode) | halb | Claims.swift:35-54 liest nur den ersten Abschnitt; nach dem Lesen falsches Ergebnis (M1) |
| Flug: Stufen 250/400/600, 3 Stunden, Hälfte unter 4 Stunden | geht | Rules.swift:169-227; nachgerechnet: FRA–LIS 1874 km = 400 €, FRA–JFK 6189 km = 600 €, BER–BCN 1503 km = 400 € |
| Flug: Annullierung, Nichtbeförderung | halb | Ersatzflug fehlt, Nichtbeförderung bei „Wetter/Streik“ falsch (M4) |
| Flug: Umsteigen | fehlt | nur eine Strecke, kein Hinweis (M5) |
| Flughäfen | halb | 52 Codes; sonst Kilometer und EU-Schalter von Hand (M6) |
| Bahn 25/50 %, Grenze 4 € | geht (Einzelfahrkarte) | Rules.swift:239-271; Zeitkarten falsch (M7) |
| Fernbus 50 % | halb | Rules.swift:284-304; Überbuchung wird nicht erkannt, Brieftext falsch (M8) |
| Eigener Brief | halb | Platzhalter für IBAN, bei Handeingabe auch für den Namen; in der App nicht änderbar (M8) |
| Brief-Frist, Erinnerungs-Frist, Fristband | geht | Rules.swift:326-343, Brand.swift:17-49; Sommerzeit-sicher über Kalendertage |
| Verjährung | halb | nur deutsche Flug-Regel, für alles angezeigt (M3) |
| Schlichtung | halb | 44 Tage nach dem Brief statt mehr als 2 Monate (M9); sonst nur Link |
| Mitteilungen | halb | RestituApp.swift:149-187; M10, M11 |
| Klagen-Liste | halb | verfahren.json: 7 Einträge, alle `verified:false`, mindestens 4 mit abweichender Angabe (M2) |
| Liste nachladen | geht (hier abgerufen, gleich der mitgelieferten) | Claims.swift:403-425; Adresse ist ein Arbeitszweig (M16) |
| Anmeldung vorbereiten, Registerfelder kopieren | geht | Claims.swift:437-463, CaseDetailView.swift:163-254; kein Zahlungstext mehr |
| Anmeldefrist je Klage | fehlt | nur „3 Wochen nach …“ (ProceedingsView.swift:173), kein Datumsfeld im Modell |
| Akten, „Geld ist da“, „abgelehnt“ | halb | Abschließen geht, Wiederöffnen ist versprochen und fehlt (M12) |
| Treppe / zurückgeholt im Jahr | geht | Models.swift:550-571; ältere Jahre sind nach dem 1.1. nicht mehr sichtbar |
| Eine Akte löschen | geht | CaseDetailView.swift:61-66 |
| Alle Daten löschen | halb | geplante Mitteilungen und Einstellungen bleiben (M10) |
| Kauf, Wiederherstellen, Kündigen | geht im Code (nie echt gekauft) | Kern Access/Purchases.swift:109-150 mit Rückmeldung; Abos fehlen in App Store Connect |
| Gratis-Grenze 1 offene Akte | geht | Models.swift:545, CheckView.swift:244, ProceedingsView.swift:217 |
| Erinnerungen als Plus-Vorteil | Schein | keine Abfrage von `hasAccess` in ReminderPlanner; gratis genauso (M14) |
| 8 Sprachen | halb | 291 Schlüssel je Sprache, keiner fehlt, Platzhalter gleich; Kern folgt der Sprachwahl nicht (M13) |
| Foto-Prüfung Beleg gegen Klagen, Beleg-Mappe PDF, Verspätung aus Flugnummer | fehlt | SOLL 6.1, 6.2, P11; im Laden nicht versprochen |

Zählung (25 Zeilen, die letzte steht für drei Funktionen): geht 9 · halb 12 · Schein 1 · fehlt 3.

## Mängel: schwer
**M1 Nach dem Scannen steht sofort „eher nicht“.** `apply(pass)` (Claims.swift:190-199) setzt keine Verspätung, CheckView.swift:50-52 setzt aber `hasInput = true`; gerechnet wird mit 0 Minuten.
Beispiel: Bordkarte FRA–LIS, 3:40 h verspätet → „Eine Entschädigung kommt eher nicht in Frage. Die Ankunft war weniger als 3 Stunden zu spät.“ Der Nutzer gibt auf.
Änderung: `delayMinutes` optional; nach dem Scannen „Was ist passiert, wie viel später?“ fragen, vorher kein Urteil.
Abnahme: Test „nach apply(pass) ist assess() nil“; erst nach Angabe der Verspätung erscheint 400 €.

**M2 Klagen-Liste falsch oder veraltet, eine Frist läuft in 14 Tagen ab.** Abgleich mit Seiten von vzbv und Verbraucherzentrale (abgerufen über das Suchwerkzeug, teils gespeicherte Fassungen):
| Klage | App | Quelle |
|---|---|---|
| HanseWerk | „Stand unklar“ | Anmeldung nur noch **bis einschließlich 7.1.2027**; Verhandlung am 17.12.2026 geschlossen, möglicher Urteilstermin 18.2.2027 |
| Vodafone | „Stand unklar“ | offen seit 23.4.2024; Verhandlung 3.11.2027 |
| Meta/Facebook | „Stand unklar“ | offen seit 5.5.2025; Fragen an den EuGH |
| Neubrandenburg | `remedy:true` (Abhilfeklage) | Musterfeststellungsklage; die App verspricht hier fälschlich einen direkten Ausgleich |
| Avacon | `remedy:true` | Ziel laut Quelle „feststellen“; Klageart im Register prüfen |
| Debeka | offen | als Quelle verlinkte Übersicht nennt Debeka nicht: unbelegt |
| 1&1 | bald | passt (Klage vom 10.12.2026) |
Änderung: Feld `registrationUntil` ergänzen und groß zeigen, Erinnerung 7 Tage und 1 Tag vorher für vorbereitete Akten; Einträge berichtigen, `updated` erhöhen (die Liste erreicht auch vorhandene Testversionen ohne Bau; neue Felder erst nach neuem Bau).
Abnahme: HanseWerk zeigt „bis 7. Januar 2027“, ab 8.1. „beendet“; jede Quelle führt zur Seite genau dieser Klage.

**M3 Falsche Verjährung.** `limitation` (Rules.swift:335) gilt für jede Akte und erscheint als „Spätestens bis … einfordern“ (CaseDetailView.swift:34) und als Mitteilung.
Beispiele: Busfahrt 1.12.2026 → App: 31.12.2029; die Beschwerde beim Beförderer muss binnen **3 Monaten** erfolgen (VO 181/2011 Art. 27). Bahn → App: 31.12.2029; bahn.de nennt 12 Monate, das Europäische Verbraucherzentrum 3 Monate (Widerspruch der Quellen klären). Flug in Polen etwa 1 Jahr, Italien/Niederlande 2, Frankreich/Spanien 5 (Portalangabe), die App nennt in allen Sprachen 3 Jahre.
Zusätzlich: Ein Flug von 2020 wird ohne Hinweis als „kommt in Frage“ bewertet; die Verjährungs-Mitteilung gibt es nur im Entwurf (RestituApp.swift:181), obwohl ein Brief allein die Verjährung nicht anhält.
Änderung: Frist je Verkehrsmittel und Land; bei Bahn/Bus kurze Frist; Land nicht bekannt = „hängt vom Land ab, in Deutschland …“; abgelaufene Fälle markieren; Mitteilung für alle offenen Ansprüche.
Abnahme: Tests für Bus (3 Monate), Bahn, Flug DE, Flug 2020 = „in Deutschland wahrscheinlich verjährt“.

**M4 Falsche Aussagen bei Annullierung und Nichtbeförderung.**
a) Ersatzflug fehlt: 3 Tage vorher informiert, Ersatz mit nur 1 Stunde späterer Ankunft → App: voller Betrag, „Voraussetzungen erfüllt“ (Rules.swift:197-213). Nach Art. 5 Abs. 1 c entfällt der Anspruch bei engem Ersatzflug, nach Art. 7 Abs. 2 kann er halbiert werden.
b) Nicht mitgenommen + Grund „Wetter, Streik Dritter“ → App: „unsicher, 0 bis 400 €“ (Rules.swift:222). Laut EuGH C-22/11 (Finnair) entlasten außergewöhnliche Umstände bei Nichtbeförderung nicht.
Änderung: Fragen „Ersatzflug angeboten? Wie viel früher ab, wie viel später an?“; in b) Ursache ignorieren.
Abnahme: Testfälle weniger als 7 Tage, 7–13 Tage, ab 14 Tagen mit und ohne Ersatz; Nichtbeförderung mit jeder Ursache = `likely`.

**M5 Umsteigeverbindungen werden falsch gerechnet.** Beispiel: FRA–MUC–JFK in einer Buchung, Ankunft 5 Stunden später. Der Parser nimmt nur FRA–MUC (299 km) → 250 € statt 600 €. Kein Hinweis.
Änderung: weitere Abschnitte lesen (Zahl steht an Stelle 2), Feld „Endziel der Buchung“, Verspätung am Endziel erfragen.
Abnahme: Test mit einem Strichcode mit 2 Abschnitten → FRA–JFK, 600 €.

**M6 Stille Vorgaben führen zu falschen Beträgen und falscher Absage.** Fehlt ein Flughafen, stehen beide Schalter „in der EU“ auf an (Claims.swift:135). Beispiel: FRA → Singapur (SIN nicht enthalten), 10.300 km, Schalter übersehen → 400 € statt 600 €. Eine Fluglinie, die nicht in der Liste steht, gilt als „nicht EU“: Smartwings (QS) Hurghada–Prag, 5 Stunden → „fällt nicht unter das EU-Recht“, Sicherheit „hoch“. Umgekehrt stehen JU (Air Serbia) und RK (Ryanair UK) als EU-Linien in Claims.swift:74 (Einordnung beim Berichtigen belegen). Eingetippte Namen wie „Transavia“ oder „Volotea“ werden nicht erkannt.
Änderung: vollständige Flughafenliste mit Land; bei unbekannter Linie fragen „Hat die Gesellschaft ihren Sitz in der EU?“; keine Vorgabe.
Abnahme: SIN, EWR, DTM, FMM, IBZ, KGS gefunden; unbekannte Linie ergibt nie `unlikely/high`.

**M7 Bahn-Zeitkarten.** Beispiel: Deutschlandticket für 63 € eingetragen, 70 Minuten → App: 15,75 €. Für Zeitkarten gelten Pauschalen (Nahverkehr 2. Klasse 1,50 € je Fall, laut Verbraucherzentrum). Bei Hin- und Rückfahrkarten zählt nur die betroffene Fahrt; die App sagt das nicht.
Änderung: Auswahl Einzelfahrt / Hin und zurück / Zeitkarte. Abnahme: Test je Art; Zeitkarte unter 4 € wird mit Sammel-Hinweis erklärt.

**M8 Der „fertige Brief“ ist nicht fertig und teils falsch.** Name und Buchungscode lassen sich in CheckEditor (CheckView.swift:278-363) nicht eingeben: jeder eingetippte Fall endet mit „[Ihr Name]“. „[IBAN eintragen]“ steht immer da, auch beim Teilen; Anschrift und Mitreisende fehlen. Bus: Anspruch entsteht aus verspäteter Abfahrt oder Ausfall, der Brief sagt „Die Ankunft war erheblich verspätet“ (`letter.ground.facts`). Bahnbrief ohne Strecke, Minuten und Fahrpreis. „Brief erstellen“ geht auch ohne Fluglinie und Nummer. Nach „gesendet“ ist der Brief nicht mehr aufrufbar (Models.swift:530) und wird nicht gespeichert.
Änderung: Felder Name, Anschrift, IBAN, Mitreisende; Teilen erst ohne Platzhalter oder mit Warnung; eigener Bus-Text; gesendeten Text mit Datum speichern.
Abnahme: Test: kein „[“ im geteilten Text bei vollständiger Akte; Bus-Ausfall nennt den Ausfall.

**M9 Schlichtung zu früh.** 30 + 14 Tage, dann sagt die Mitteilung „Jetzt kostenlos zur Schlichtung“. § 57b Abs. 2 LuftVG verlangt ohne Antwort mehr als zwei Monate. Beispiel: Brief 24.12.2026 → App 6.2.2027, möglich erst nach dem 24.2.2027. Der Hinweis gilt zudem für alle Länder.
Änderung: frühester Tag = Brief + 2 Monate (bei Absage sofort), nur bei deutscher Zuständigkeit. Abnahme: Test mit diesem Datum.

**M10 „Alle Daten löschen“ lässt Mitteilungen stehen.** `deleteAll` (ProfileView.swift:86-89) löscht nur Akten; danach springt der Kern sofort zur Begrüßung (CoreSettingsView.swift:76, `core.stage` entfernt), RootView mit `replan()` verschwindet. Folge sehr wahrscheinlich: Wochen später erscheint „Lufthansa · LH 1172 – Die Frist ist um“, wenn die Begrüßung nicht noch einmal durchlaufen wurde. Auch Sprache, Aussehen und Erinnerungs-Schalter bleiben, obwohl der Dialog „Einstellungen werden gelöscht“ sagt.
Änderung: in `deleteAll` alle `restitu.`-Mitteilungen (geplant und zugestellt) und die drei Einstellungen entfernen. Abnahme: danach keine geplante `restitu.`-Mitteilung.

## Mängel: mittel
**M11 Tageswechsel und Zeitzone.** Kein Neuzeichnen um Mitternacht oder bei Rückkehr (kein `scenePhase`, kein Tageswechsel-Ereignis): „noch 4 Tage“ kann am nächsten Morgen stehen bleiben. Reisetag ist ein Zeitpunkt: 1.1.2027 aus Berlin wird in New York zu 31.12.2026 – falsches Flugdatum im Brief, Verjährung 2029 statt 2030 (nachgerechnet). Änderung: Tag als Jahr-Monat-Tag speichern, Tageswechsel beobachten. Abnahme: Test mit zwei Zeitzonen.
**M12 Wiederöffnen fehlt.** `paid.note` verspricht in 8 Sprachen „später wieder öffnen“; für `.paid` gibt es keine Aktion (Models.swift:535). „Wurde abgelehnt“, „Als gesendet“ und „angemeldet“ wirken mit einem Tipp, ohne Rücknahme und immer mit dem heutigen Datum. Änderung: Datum wählbar, „Rückgängig“, „Wieder öffnen“. Abnahme: Vertipper in jeder Stufe rücknehmbar.
**M13 Sprachwahl wirkt halb.** Kern-Texte nehmen die iPhone-Sprache (Kern Config/L10n.swift:16, CoreTextsFormal.swift:9). iPhone deutsch, App französisch → Bezahlseite, Abo- und Löschtexte deutsch. Änderung: Kern bekommt die gewählte Sprache. Abnahme: Foto der Bezahlseite in abweichender Sprache.
**M14 Bezahlseite und Laden.** „Erinnerung an jede Frist“ steht als Plus-Vorteil, ist aber gratis; ebenso „keine Provision“. Vergleich „Portal 120 €, Restitu 0 €“ verschweigt den Abopreis; „20–35 %“ und die 30 % (Rules.swift:348) haben keine Quelle. Im Ich-Bereich heißt es „Premium“, sonst „Plus“. Änderung: nur echte Vorteile, Quelle mit Datum. Abnahme: jeder Punkt mit einer Codestelle belegt.
**M15 Falsche Test-Mitteilung.** Der Kern erinnert an Tag 5 von 7; Restitu überschreibt den Text mit „endet morgen … müssen Sie nichts tun“ (CoreTextsFormal.swift:29, 89, 108, 126, 144: DE, ES, IT, NL, PL). Falscher Tag, und der neue Kern-Hinweis zum Kündigen fehlt. Änderung: Kern-Text förmlich übernehmen. Abnahme: Test: kein „morgen“, Kündigungsweg genannt.
**M16 Liste hängt an einem Arbeitszweig** (`claude/project-thread-hebc7k`, Claims.swift:267). Wird er gelöscht, bleibt die Liste stehen; jede Änderung dort geht ungeprüft an alle. Änderung: feste Adresse, Prüfung vor Veröffentlichung.
**M17 KI-Hinweise in einer App ohne KI.** Der Ich-Bereich zeigt immer „Keine Zustimmung zur Auswertung durch OpenAI. Vor dem nächsten Foto werden Sie gefragt.“ und „Datenschutz von OpenAI“ (Kern CoreSettingsView.swift:254-269), direkt unter „keine KI“. Verwirrt Nutzer und Apple-Prüfer. Änderung: Kern-Schalter „ohne KI“. Abnahme: kein „OpenAI“ in Restitu sichtbar.
**M18 Neues Fluggastrecht ab 23.10.2027** (Amtsblatt 2.10.2026, laut ÖAMTC): laut fluege.de Antrag nur noch binnen 9 Monaten und Kürzung um die Hälfte bei bis zu 4 Stunden auf jeder Strecke. Die App hat keine Regeln nach Reisetag. Änderung: Regelstand je Reisetag, am Verordnungstext prüfen. Abnahme: Test 22./23.10.2027.
**M19 Falscher Strichcode** öffnet wortlos die Eingabe (CheckView.swift:54-57). Änderung: Satz „Das war keine Bordkarte“.
**M20 Bus-Überbuchung** („Nicht mitgenommen“) ergibt „Abfahrt nicht mehr als 120 Minuten zu spät“, weil BusCase sie nicht kennt. Änderung: Überbuchung wie Ausfall behandeln.
**M21 Laden-Texte.** „alles bleibt auf dem iPhone“ passt für Nutzerdaten. „fertiger Brief“, „wacht über jede Frist“ und „Stand laut Verband“ stimmen erst nach M2, M3, M8. Auf IT, NL, PL, FR, ES, PT fehlt, dass die Klagen nur Deutschland betreffen. Auch in der App nennt `proc.intro` auf FR, ES, IT, PL und PT nur ein „Bundesamt für Justiz“ ohne Deutschland.
**M22 Tests decken das nicht ab.** `testBundledCatalog…` prüft nur, dass Felder da sind; keine Fälle für Scan ohne Verspätung, Umsteigen, Ersatzflug, Zeitzone, Löschen.

## Mängel: leicht
- **M23** Am Fristtag „hat noch 0 Tage“ (DeadlinesView.swift:37, kein eigener Satz).
- **M24** Annullierung: Feld zeigt „0“ Tage, gespeichert ist „unbekannt“ (CheckView.swift:330).
- **M25** Kein Sichern oder Übertragen der Akten außer über das iPhone-Backup.
- **M26** Zurückgeholtes aus Vorjahren verschwindet am 1.1. aus der Summe, ohne Jahreswahl.
- **M27** Das Bildschirmfoto der Ich-Seite im Repo zeigt noch den alten Kopf (Satz statt Betrag); vor dem Laden neu aufnehmen.
- **M28** Datenschutz- und Hilfeseite tragen den Stand 18.12. mit Platzhaltern für Name, Anschrift und E-Mail.

## Datenschutz gegen Code
Stimmt: einziger Netzabruf der App ist die Liste (ohne Cookies und Kennung), kein Konto, kein Foto gespeichert, PrivacyInfo passt zu „keine Daten erfasst“. GitHub sieht die IP-Adresse; das steht auf der Seite. Falsch: Löschzusage (M10), KI-Zeilen (M17).

## Angaben ohne Beleg
- Klagen: 7 von 7 (100 %) nicht am Register geprüft; 4 von 7 weichen sicher von der Quelle ab, Debeka ist unbelegt, Avacon offen.
- Rechenregeln: jede hat eine Verordnung als Quelle, aber nur allgemein; ohne Beleg in App und Code: 20–35 % Provision, 30 % Annahme, EU-Linien-Liste, „dauert meist ein paar Wochen“, Bahn-/Bus-Verjährung.

## Abstand zu den anderen Apps (Apple 4.3)
Klar eigenständig. Fluggastrechte oder Verbandsklagen kommen in keiner anderen App unter `Apps/` vor (Suche im Code und in den Texten). Am nächsten ist Briefklar: Fristen und Antwortbrief, aber Ausgangspunkt ist fremde Post per Foto und KI. Restitu rechnet Ansprüche ohne KI. Gemeinsam sind nur Bezahlseite und Einstellungen; die KI-Zeilen (M17) verraten den gemeinsamen Kern und sollten weg.

## Reihenfolge
1. M2 sofort (HanseWerk endet am 7.1.). 2. M1, M3, M4, M9, M10. 3. M5–M8. 4. M11–M18. Danach Bau, Bildschirmfotos und Geräteprüfung.

## Braucht den Inhaber
- App-Eintrag und zwei Abos in App Store Connect (7 Tage gratis nur beim Jahresabo).
- Anwaltliche Prüfung: Briefe, Haftung für Fristen, Rechtsdienstleistungsgesetz.
- Name, Anschrift, E-Mail für Datenschutz- und Hilfeseite.
- Netzfreigabe für bundesjustizamt.de; Markenprüfung „Restitu“; Testkauf und Test mit echter Bordkarte und Mitteilungen am iPhone.

## Nicht geprüft
Bau, Tests, Gerät, echter Kauf, Register des Bundesamts für Justiz, Erreichbarkeit der Datenschutz-, Hilfe- und Schlichtungsseite (hier gesperrt), Übersetzungen durch Muttersprachler, Verordnungstext von M18.

## Quellen
- HanseWerk: https://www.verbraucherzentrale.de/verfahren/hansewerk · https://www.vzbv.de/pressemitteilungen/sammelklage-gegen-hansewerk-letzte-chance-zur-anmeldung
- Vodafone: https://www.verbraucherzentrale.de/verfahren/vodafone · Meta: https://www.verbraucherzentrale.de/verfahren/facebook
- Neubrandenburg: https://www.verbraucherzentrale.de/verbandsklagen/sammelklage-gegen-stadtwerke-neubrandenburg-114139 · Avacon: https://www.verbraucherzentrale.de/verfahren/avacon · Übersicht: https://www.vzbv.de/sammelklagen
- Bus: https://gesetze.legal/eu/vo_eu_2011_181/27 · Bahn: https://www.bahn.de/hilfe/fahrgastrechte/faq-digitale-fahrgastrechte · https://www.evz.de/reisen-verkehr/reiserecht/bahnreisen/fahrgastrechte-bahn.html
- Schlichtung: https://www.gesetze-im-internet.de/luftvg/__57b.html · Nichtbeförderung: https://dejure.org/dienste/vernetzung/rechtsprechung?Text=C-22%2F11
- Fristen je Land: https://www.flight-delayed.com/en/statute-of-limitations (Portal, keine amtliche Quelle)
- Neues Recht: https://www.oeamtc.at/mitgliedschaft/leistungen/rechtsberatung/neue-eu-fluggastrechte-ab-23-oktober-2027-87343293 · https://www.fluege.de/travel-insights/information/eu-fluggastrechte-reform-2026/
- M4a (Art. 5 und 7) sowie die Einordnung von QS, JU und RK stammen aus Fachwissen, nicht aus einer hier geöffneten Quelle.

---

# 27.12., Funktion nach Umbau

Frischer Prüfer, nichts gebaut. Nur Funktion, keine Design-Noten. Quelltext der App gelesen; `Rules.swift` (Beträge und Fristen) unverändert unter Linux übersetzt und mit 27 eigenen Fällen gerechnet. Kein iPhone, kein Mac.

| Stand | Commit | Beleg |
|---|---|---|
| Letzter grüner Prüflauf bei GitHub | `221c9642e` (22.12.) | Lauf 51043144215, vor den Korrekturen M1 bis M28 und vor dem Umbau |
| Laut Commit-Text „auf dem Mac geprüft, Tests grün“ | `867a7c88e` | kein Lauf dazu bei GitHub |
| Heute | `08c9223ce` | Commit-Text „ungetestet“, kein Lauf bei GitHub; 149 Tests im Quelltext, hier nicht ausgeführt |

Pfade ohne Ordner liegen unter `Apps/Restitu/Sources/` oder `Sources/Views/`. „Alt“ = `862a6baad`.

**Urteil: noch nicht bestanden.** Kein schwerer Mangel. Beträge und Fristen für Flug, Bahn und Bus stimmen in den gerechneten Fällen, keine Hauptfunktion ist verloren, und fast alle Mängel vom 24.12. sind behoben. Offen sind sechs mittlere Mängel (N1 bis N6), und der heutige Stand ist ungetestet.

## 1. Funktionen vorher und heute

| Funktion vor dem Umbau | Heute | Ergebnis, Beleg |
|---|---|---|
| Bordkarte lesen oder eintippen; Flug, Bahn, Bus | da, jetzt in Schritten | bestanden, CheckView; Rest N1 |
| Ergebnis mit Betrag, Gründen, Quelle, Sicherheit | da, Gründe zusätzlich in Kurzform | bestanden, `testEveryReasonHasAShortForm` vorhanden |
| Brief und Erinnerung, kopieren, teilen, gesendeten Wortlaut ansehen | da, dazu Frage „Haben Sie den Brief gesendet?“ | bestanden, LetterView; Reste N3, N4 |
| Schritte zurücknehmen, Tag wählen | da | bestanden, StepDateSheet, `testEveryStepCanBeUndone` |
| Akten, Jahresauswahl, zurückgeholter Betrag | da | bestanden, FilesView:63-91 |
| Treppenkurve übers Jahr | weg, Summe bleibt | klein, ohne Folgen |
| Frage im Einstieg „Worum geht es Ihnen vor allem?“ | weg | klein, ohne Folgen |
| Sammelklagen, Akte dazu, Weg ins Register | da | bestanden, ProceedingsView; Rest K1 |
| Sicherung, Alles löschen, Sprache, Abo, Datenblatt, Hilfe | da | bestanden, ProfileView; Reste K8, K9 |

**Tests:** 72 beim Lauf 6, heute 149. Entfernt wurden nur Prüfungen für Teile, die es nicht mehr gibt (Treppenkurve, altes Fristband, alte Textzeilen). Keine Rechen- oder Fristprüfung wurde abgeschwächt.

## 2. Versprochenes und Regeln

| Punkt | Ergebnis | Beleg |
|---|---|---|
| Flug: 250/400/600 €, 3 Stunden, 14 Tage, Kürzung bei Ersatzflug, EU-Flüge höchstens 400 € | bestanden | nachgerechnet, 13 Fälle; Rules:219-330 |
| Flug: neues Recht ab 23.10.2027 | Starttag bestanden, Einzelwerte nicht belegt | Starttag und Fundstelle durch Suche bestätigt; „9 Monate“ und „halber Betrag bis 4 Stunden“ nur in Fachpresse, Berichte uneinheitlich, Verordnungstext hier gesperrt |
| Bahn: 25 %/50 %, unter 4 € nichts, Hin- und Rückfahrt halb, Zeitkarten-Pauschalen, höhere Gewalt | bestanden | nachgerechnet, 9 Fälle; 4 € und die Pauschalen 1,50/2,25/5/7,50 € durch Suche bestätigt, 10/15 € (BahnCard 100) nicht; Ausnahme K2 |
| Bus: über 120 Minuten, ab 250 km, 50 % | bestanden | nachgerechnet, 4 Fälle; Brief siehe N4 |
| Schiff | fehlt, wird nirgends versprochen | Suche in Quelltext, Texten und Ladentext ohne Treffer |
| Verjährung, 3 Monate, Schlichtung nach 2 Monaten, Jahreswechsel, Zeitumstellung | bestanden | 27.12.2026 → 31.12.2029; 1.1.2027 → 31.12.2030; Brief 24.12. → ab 25.2.2027; Tage über beide Umstellungen richtig |
| Erinnerungen | teilweise | N5, K3, K4 |
| Sammelklagen echt, mit Aktenzeichen, Frist, Stand | bestanden | `pruefe_verfahren.py`: 7 Klagen, Stand 24.12.2026. Durch Suche bestätigt: HanseWerk bis 7.1.2027, Urteil 18.2.2027; Vodafone I-12 VKl 1/23, Termin 3.11.2027; 1&1 noch ohne Register. Aktenzeichen der übrigen nicht am Register geprüft |
| Abgelaufene Klagen gekennzeichnet | bestanden | geschlossen nach dem letzten Tag, Berliner Zeit; Hinweis bei Stand älter als 30 Tage |
| Keine Rechtsberatung vorgetäuscht | bestanden | Hinweis in App und Ladentext |
| Fälle und Belege gehen nicht verloren | bestanden, soweit lesbar | Akten bleiben nach Abo-Ende offen; Sicherung mit Rückweg (`testBackupRoundTrip`); Belege speichert die App nicht und verspricht es nicht |
| Was das Gerät verlässt | bestanden | keine KI; einziger Abruf ist die Klagen-Liste, ohne Angaben über den Nutzer; steht im Datenblatt, Rest K8 |
| Gratis eine offene Akte, Plus unbegrenzt, 7 Tage nur im Jahresabo | bestanden | Sperre an allen drei Stellen (CheckView:390, ProceedingsView:120 und 315); echter Kauf nicht geprüft |
| 8 Sprachen | bestanden | `check_strings.py` ohne Fehler |
| Datenschutz-Datei | nicht bestanden | N6 |

**Frühere Mängel:** M1 bis M14, M16, M17, M19, M20 und M23 bis M26 behoben, M15 nach Quelltext behoben. M18 (neues Flugrecht) eingebaut, Einzelwerte offen, siehe oben. M28 (Name, Anschrift, E-Mail in `docs/restitu/privacy.html`) offen, Sache des Inhabers. M21, M22 und M27 nicht einzeln nachgeprüft.

## 3. Mängel, mittel

### N1: Vorab abgesagter Flug lässt sich nicht eintragen
- **Ablauf:** Der Flug nächste Woche wird heute gestrichen. Das Datum geht nur bis heute (CheckView:914, CaseDetailView:736). Eine Bordkarte für einen kommenden Tag bekommt still das Datum vom Vorjahr (Claims:27, `BoardingPass.date`).
- **Folge:** falscher Reisetag in Brief und Fristen, oder warten bis zum Flugtag. **Häufigkeit:** gelegentlich, bei jeder Absage im Voraus.
- **Lösung:** bei Ausfall Tage in der Zukunft erlauben; bei der Bordkarte den nächstliegenden Tag nehmen.
- **Test:** Bordkarte Tag 3, heute 27.12.2026 → 3.1.2027; Ausfall in 7 Tagen lässt sich anlegen.

### N2: Bahn und Bus ohne Hinweis auf das Land
- **Ablauf:** Fahrt in Großbritannien oder der Schweiz eingeben. Die App fragt nicht nach dem Land und nennt trotzdem die EU-Regel als erfüllt (RailRules, `check.sentence.rail`). Auch die Ausnahmen einzelner EU-Staaten für Nah- und Regionalzüge fehlen.
- **Folge:** ein Anspruch wird genannt, den es so nicht gibt. **Häufigkeit:** in Deutschland selten, bei Nutzern im Ausland häufig (8 Sprachen).
- **Lösung:** fragen „Fahrt in der EU?“; bei Nein kein Betrag; Hinweis auf Ausnahmen im Nahverkehr.
- **Test:** außerhalb der EU → kein Betrag, kein Brief.

### N3: Angaben in der Akte ändern, Betrag bleibt alt
- **Ablauf:** In der Akte Start, Ziel, Datum oder Unternehmen ändern (CaseDetailView:705-755). Betrag und Gründe werden nicht neu berechnet. Verspätung und Ticketpreis lassen sich dort gar nicht ändern.
- **Folge:** Der Brief kann einen Betrag fordern, der nicht zur Strecke passt. **Häufigkeit:** gelegentlich, nach Tippfehlern.
- **Lösung:** nach einer Änderung neu prüfen und den neuen Betrag zeigen, oder diese Felder nur über „Prüfen“ ändern.
- **Test:** Ziel von 1.200 auf 2.000 km ändern → 400 statt 250 €.

### N4: Bus-Brief behauptet etwas, das der Nutzer nicht gesagt hat
- **Ablauf:** Auf die Frage nach der Wahl zwischen Weiterfahrt und Erstattung „Weiß ich nicht“ antworten. Der Brief schreibt trotzdem „Eine Wahl … wurde mir nicht angeboten“ (`LetterBuilder.groundWhat`); die Antwort wird nicht in der Akte gespeichert.
- **Folge:** möglicherweise falsche Aussage unter dem Namen des Nutzers. **Häufigkeit:** gelegentlich, nur Bus.
- **Lösung:** Antwort speichern; bei „Weiß ich nicht“ den Satz weglassen.
- **Test:** Antwort offen → Satz fehlt, in allen 8 Sprachen.

### N5: Abgelehnte Fälle verlieren die Erinnerung an die Verjährung
- **Ablauf:** Akte auf „Abgelehnt“ setzen. Der Plan nimmt nur offene Akten (RestituApp, `plans`: `where c.isOpen`), „abgelehnt“ zählt nicht dazu (Models, `isOpen`).
- **Folge:** Gerade nach einer Ablehnung fehlt die Warnung, obwohl der Ladentext sie vor der Verjährung verspricht. Trägt der Nutzer danach die Schlichtung ein, kommt sie wieder. **Häufigkeit:** häufig, Ablehnungen sind üblich.
- **Lösung:** beim Flug auch für abgelehnte Akten planen, bis der Nutzer sie abschließt.
- **Test:** abgelehnte Flug-Akte → Erinnerung `restitu.lim.` ist geplant.

### N6: Datenschutz-Datei unvollständig
- **Ablauf:** `Resources/PrivacyInfo.xcprivacy` nennt nur CA92.1. Der gemeinsame Kern liest Dateizeitstempel (`ResultCache.swift:40` und `:65`), C617.1 fehlt. Bei JagdKarte als N3 mittel gewertet.
- **Folge:** Rückfrage oder Ablehnung beim Hochladen möglich. **Häufigkeit:** betrifft jede Einreichung, nicht den Alltag.
- **Lösung:** Dateizeitstempel mit C617.1 ergänzen. **Test:** wie `testPrivacyFileNamesBothReasons` bei JagdKarte.

## 4. Mängel, klein

| Nr. | Mangel | Häufigkeit | Lösung und Test |
|---|---|---|---|
| K1 | Klage zur My BahnCard (vzbv gegen DB Fernverkehr, OLG Frankfurt) fehlt; Register noch nicht offen, keine Frist läuft | einmalig | wie 1&1 als „noch nicht möglich“ aufnehmen; Prüfskript |
| K2 | Zeitkarte unter 4 € mit höherer Gewalt: Brief über 1,50 € möglich, sonst richtig gesperrt (nachgerechnet, Rules, Zweig `season`) | selten | Sammel-Hinweis auch hier; Test `canClaim == false` |
| K3 | Schon gezeigte Mitteilung bleibt stehen, wenn das Geld da ist oder die Akte gelöscht wird (`ReminderPlanner.refresh` entfernt nur geplante) | gelegentlich | gezeigte mit entfernen; Test auf die Kennungen |
| K4 | Liegt der Erinnerungstag schon zurück (Bahn/Bus weniger als 14 Tage vor Ende, Flug Ausland nach 300 Tagen), kommt keine Erinnerung | gelegentlich | dann am nächsten Morgen erinnern; Test Reise vor 80 Tagen |
| K5 | Kamera verboten: Text sagt „Dieses Gerät kann keinen Strichcode lesen“, kein Weg in die Einstellungen | selten | eigener Text mit Knopf; Test je Zustand |
| K6 | Kürzel „LH“ und Nummer „LH1172“ ergeben „LH LH1172“ im Brief (`makeCase`) | gelegentlich | doppeltes Kürzel streichen; Test |
| K7 | Klagen-Liste wird je App-Start nur einmal geladen; ohne Netz gilt der Versuch als erledigt (`didRefresh`) | selten | erst nach Erfolg merken; Test mit Fehlschlag |
| K8 | Datenblatt sagt, die Liste lade beim Öffnen von „Sammelklagen“; bei einer Klagen-Akte lädt sie schon beim Start (RootView:59) | selten | Satz ergänzen |
| K9 | Briefsprache ist immer die App-Sprache, ohne Hinweis bei ausländischen Unternehmen; Empfänger nur mit Namen, ohne Anschrift | gelegentlich | Sprache im Brief wählbar; Hinweis auf Kontaktseite |
| K10 | Wird der Brief an einem späteren Tag als gesendet bestätigt, speichert die App den Wortlaut mit diesem Tag statt mit dem wirklich geteilten Datum | selten | geteilten Wortlaut speichern; Test |
| K11 | Eine angemeldete Klage belegt den einzigen Gratis-Platz oft jahrelang | gelegentlich | angemeldete Klagen nicht mitzählen (Entscheidung nötig) |
| K12 | `VORSTELLUNG.md` und `BEGRUENDUNG.md` beschreiben den alten Aufbau | – | Unterlagen nachziehen |

Nie gebaut, im Ladentext nicht versprochen: Foto-Prüfung, Beleg-Mappe als PDF, automatische Flugdaten.

## 5. Nicht prüfbar
- Bau und Tests der App: kein Prüflauf zu `08c9223ce`, hier kein Mac.
- **Wartet auf Fotos:** alle Bildschirme nach dem Umbau.
- iPhone: echte Bordkarte, Mitteilungen, echter Kauf, Wiederherstellen.
- Verordnungstext 2026/2202, Verbandsklageregister, veröffentlichte Klagen-Liste, Datenschutz- und Hilfeseite (hier gesperrt).
- Übersetzungen durch Muttersprachler.

## 6. Quellen (Suche am 27.12.2026, Seiten selbst nicht geöffnet)
- HanseWerk: https://www.vzbv.de/pressemitteilungen/sammelklage-gegen-hansewerk-letzte-chance-zur-anmeldung · Vodafone: https://www.notebookcheck.com/Vodafone-Sammelklage-Gerichtstermin-steht-endlich-fest-Kunden-koennen-noch-mitmachen.1482711.0.html
- 1&1: https://www.vzbv.de/pressemitteilungen/verbraucherzentrale-startet-sammelklage-gegen-11 · My BahnCard: https://www.verbraucherzentrale.de/node/128069
- Neues Flugrecht: https://www.efta.int/eea-lex/32026R2202 · https://www.fluege.de/travel-insights/information/eu-fluggastrechte-reform-2026/
- Bahn: https://www.verbraucherzentrale.de/en/node/12080 · https://www.bahn.de/faq/entschaedigung-zeitkarten · Ausnahmen der Staaten: https://transport.ec.europa.eu/transport-themes/passenger-rights/rail_en
- Dass die EU-Bahnregel in Großbritannien und der Schweiz nicht gilt (N2), stammt aus Fachwissen, nicht aus einer geöffneten Quelle.

---

# 27.12., Funktion nach Lauf 1

Frischer Prüfer, nichts gebaut. Geprüft: `2f452dda5` gegen `08c9223ce`. Quelltext gelesen; Regeln, Akten, Brief und Mitteilungsplan unverändert unter Linux übersetzt und mit eigenen Fällen gerechnet. Kein iPhone, kein Mac. Pfade ohne Ordner: `Apps/Restitu/Sources/` oder `Sources/Views/`.

**Urteil: noch nicht bestanden.** Die Rechnung selbst stimmt in allen gerechneten Fällen, die Tests wurden nicht abgeschwächt, keine Funktion ist verloren. Offen sind P1 (schwer, falls er sich am Gerät bestätigt; bisher nur aus dem Quelltext erschlossen) und P2 (mittel, belegt). Beide betreffen N3.

**Prüflauf:** Laut Hauptstrang 171 Tests grün auf dem Mac des Inhabers (im Quelltext 171 gezählt, nicht selbst gesehen). Bei GitHub kein Ergebnis: Lauf 52179106277 steht dort weiter auf „wartet“, obwohl der Baubericht ihn als abgebrochen nennt; dazu wartet 52183256215 (Fotos). Hier unter Linux: 19 von 22 neuen Tests, 0 Fehler, auch der zuletzt angepasste `testLetterLanguageAndCompanyAddress`.

## 1. Gemeldete Punkte

| Punkt | Ergebnis | Beleg |
|---|---|---|
| N1 Jahr der Bordkarte, Absage im Voraus | bestanden, Reste S2, S3, S5 | 48.000 Paare aus Scan- und Reisetag (±60 Tage um vier Jahreswechsel): Tag immer richtig, bei anderem Jahr immer nachgefragt |
| N2 Länder | bestanden | alle 1.600 Länderpaare je Bahn und Bus: Bahn nur EU–EU, Bus mit einem Ende in der EU, sonst kein Betrag und kein Brief; Zeitkarte nur DE–DE; Vorbehalt bei jeder Bahnfahrt, die nicht ganz in Deutschland liegt |
| N3 Ändern rechnet neu | Rechnung bestanden, Bedienung **nicht bestanden** (P1, P2) | 864 Änderungen: Betrag, Gründe, Frist und Brief gleich wie bei einer neuen Prüfung; unverändert gesichert ändert nichts |
| N4 Brief nennt nur Angegebenes | bestanden | je 8 Fälle in 8 Sprachen gelesen; „Auf derselben Buchung“ ist gedeckt, denn `details.persons.note` verlangt genau das |
| N5 Verjährung nach Absage (Flug) | bestanden | RestituApp `plans`, Test vorhanden |
| N6 C617.1 | bestanden | `PrivacyInfo.xcprivacy` gelesen, Test vorhanden |
| K1 My BahnCard nicht aufgenommen | vertretbar | Eintrag im Register nicht belegbar, steht in APP.md |
| K2, K3, K4, K5, K7, K8, K9, K11, K12 | bestanden | Quelltext und Tests; K3 und K5 am Gerät offen |
| K6 doppeltes Kürzel | bestanden für zweistellige Kürzel, Rest S4 | „LH“ + „LH1172“ → „LH 1172“ |
| K10 geteilter Wortlaut | bestanden, Rest S6 | Test vorhanden |

## 2. Geänderte Tests

| Test | Bewertung |
|---|---|
| `testLawChangesOnTravelDay` (200 € → 0 €) | **Richtig, keine Abschwächung.** Der 22.10.2027 ergibt weiter 400 €, der 23.10.2027 bewusst keinen Betrag mit Hinweis. Die Suche bestätigt den Geltungstag 23.10.2027 und „mehr als drei Stunden“. Die 9 Monate fanden sich nur in einer Zusammenfassung des Parlaments aus dem Verfahren, die Halbierung gar nicht. **Folge:** Ab dem 23.10.2027 nennt die App für keinen neuen Flug einen Betrag. Vorher muss der Verordnungstext geprüft sein |
| `testLimitsOnTheStartAreAlwaysNamed` („4“ → „2026/2202“) | Richtig und schärfer: „4“ hätte fast jeder Satz erfüllt |
| `testBoardingPassDateIsTheNearestDay` (umbenannt) | Prüfwerte gleich; „nie in der Zukunft“ ist mit N1 gewollt entfallen |
| Drei Bahn- und Bus-Tests | nur Länder ergänzt, Erwartungen gleich |

8 Sprachen: `check_strings.py` ohne Fehler, `pruefe_verfahren.py` 7 Klagen in Ordnung. Datenblatt nennt weiter alles, was das Gerät verlässt. Kern, Dienst und Skripte unverändert.

## 3. Mängel

### P1: „Reise und Vorfall“ öffnet beim ersten Mal sehr wahrscheinlich leer (schwer, falls bestätigt)
- **Ablauf:** Akte → Angaben → „Reise und Vorfall“. Der Knopf setzt `trip` und öffnet dann das Blatt (CaseDetailView:793, 820). `trip` wird im Aufbau der Seite nirgends gelesen, nur im Blatt. SwiftUI baut das Blatt in diesem Muster beim ersten Öffnen mit dem alten Wert, hier dem leeren `CheckInput()`. `CheckEditor` übernimmt den Wert nur einmal beim Öffnen. In CheckView:34 ist dieselbe Falle ausdrücklich umgangen.
- **Folge:** Der Nutzer sieht eine leere Flug-Eingabe, auch bei Bahn und Bus. Er muss alles neu eingeben. Sichert er danach, schreibt `CaseFile.update` Flugdaten in eine Bahn-Akte, denn es prüft das Verkehrsmittel nicht (Models:461-467); Unternehmen und Nummer können leer werden.
- **Häufigkeit:** bei jeder ersten Änderung einer Reise, seit N3 der einzige Weg dafür.
- **Sicherheit:** aus dem Quelltext und dem bekannten Verhalten von SwiftUI erschlossen, **nicht am Gerät gesehen**. Kein Test und kein Foto deckt diesen Weg ab. Zuerst im Simulator nachstellen.
- **Lösung:** Blatt mit `.sheet(item:)` öffnen, das die Eingabe mitbringt. `update` lehnt ein anderes Verkehrsmittel ab.
- **Test:** Bedienungstest: Bahn-Akte, „Reise und Vorfall“ öffnen → Titel Bahn, Start und Ziel ausgefüllt. Rechentest: `update` mit Flug-Eingabe an einer Bahn-Akte ändert nichts.

### P2: Startseite „Fristen“ mahnt überholte Briefe trotzdem an (mittel, neu)
- **Ablauf:** Brief über 400 € verschickt, danach das Ziel berichtigt (250 €), keinen neuen Brief geschickt, Frist um. In der Akte steht richtig „Neuen Brief ansehen“ (`CaseFlow.actions`). „Fristen“ fragt aber nur nach dem Stand und zeigt „Erinnerung schreiben“ (DeadlinesView:77-82). Auch die Mitteilung sagt „Zeit für eine Erinnerung“ (RestituApp `plans`).
- **Folge, nachgerechnet:** Die Erinnerung hat keine Lücke und lässt sich senden. Sie behauptet, die Zahlung sei schon mit Schreiben vom 6.11. gefordert worden, nennt aber 250 € und eine andere Strecke als dieser Brief. Genau das sollte N3 verhindern. Ohne Anspruch bleibt der Brief gesperrt, Knopf und Mitteilung kommen trotzdem.
- **Häufigkeit:** gelegentlich, auf dem ersten Bildschirm der App.
- **Lösung:** Startseite nimmt den Hauptschritt aus `CaseFlow.actions`; bei überholtem Brief „Neuen Brief ansehen“ und ein eigener Mitteilungstext; ohne Anspruch keine Aufforderung.
- **Test:** überholter Brief, Frist um → Hauptschritt der Startseite ist `letterAgain`, Mitteilung nicht `remind.first`.

### Klein

| Nr. | Mangel | Häufigkeit | Lösung und Test |
|---|---|---|---|
| S1 | Akte ohne Anspruch bekommt weiter „Der Anspruch verjährt am …“; nach der zweiten Frist wird sogar die Schlichtung angeboten (`plans`, `CaseFlow.settled`) | selten | bei `hasNoClaim` auslassen; Test auf Plan und Schritte |
| S2 | Bordkarte vom 31.12. eines Schaltjahrs (Tag 366): Liegt keines der drei Jahre auf einem Schaltjahr, setzt die App still den heutigen Tag. Am 27.12.2026 nachgerechnet, betrifft den 31.12.2024 | sehr selten | Jahre bis drei zurück anbieten, ohne Treffer nachfragen; Test |
| S3 | Ein Jahr alte Karte aus derselben Jahreszeit (20.12.2025, gescannt am 27.12.2026) wird ohne Nachfrage zum 20.12.2026; das Datum steht erst im letzten Schritt. Karten, die älter als das Vorjahr sind, stehen nicht zur Wahl | selten | gelesenes Datum im ersten Schritt zeigen |
| S4 | Dreistellige Namen: „SAS“ + „SK1172“ → „SAS 1172“, „LOT“ + „LO381“ → „LOT 381“; die Nummer im Brief stimmt nicht mehr | gelegentlich | Kürzel aus `Carriers.code` einsetzen; Test |
| S5 | Künftiger Ausfall, versehentlich „Verspätung“ und zurück: Der gelesene Reisetag wird zu heute (`choose`) | selten | gelesenen Tag merken; Test |
| S6 | „Gesendet“ zurückgenommen und mit anderem Tag bestätigt: Der geteilte Wortlaut ist weg, der Beleg wird mit neuem Datum neu geschrieben | selten | geteilten Wortlaut beim Zurücknehmen behalten; Test |
| S7 | Zeitkarten-Akte aus einer älteren Fassung: Beim Ändern springt die Kartenart still auf Nahverkehr 2. Klasse (10 € → 1,50 €) | nur Akten aus Testversionen | Art aus dem alten Betrag ableiten; Test |

## 4. Nicht prüfbar
- P1 am Gerät; Kamera-Erlaubnis, Entfernen gezeigter Mitteilungen, echter Kauf.
- **Wartet auf Fotos:** alle Bildschirme dieses Standes, besonders Länderauswahl, Jahreswahl, „Reise und Vorfall“, „überholt“.
- Verordnungstext 2026/2202 (alle Fundstellen hier gesperrt), Ausnahmen der Staaten bei der Bahn, Übersetzungen durch Muttersprachler.

## 5. Quellen (Suche am 27.12.2026, Seiten selbst nicht geöffnet)
- Neues Flugrecht: https://www.efta.int/eea-lex/32026R2202 · https://www.eversheds-sutherland.com/en/spain/insights/pl-legal-alert-reforma-praw-pasazerow-lotniczych · https://oeil.europarl.europa.eu/oeil/en/procedure-document-summary/pdf?id=1908627 · Volltext zum Nachsehen: https://www.boe.es/doue/2026/2202/L00001-00045.pdf
- Fernbus, Artikel 19: https://gesetze.legal/eu/vo_eu_2011_181/19

---

# 27.12., Funktion nach Lauf 2

Frischer Prüfer, nichts gebaut. Geprüft: `fff81acbb` gegen `2f452dda5`, Bericht des Bauers `ergebnis/Restitu-2.md`. Alle Änderungen gelesen; Regeln, Akten, Brief und Mitteilungsplan unverändert unter Linux übersetzt und mit eigenen Fällen gerechnet. Kein iPhone gesehen. Pfade ohne Ordner: `Apps/Restitu/Sources/` oder `Sources/Views/`.

**Urteil: Funktion bestanden.** P1, P2 und S1 bis S7 sind behoben. Kein schwerer und kein mittlerer Mangel, vier kleine Reste. Keine Funktion verloren.

**Prüflauf:** Laut Hauptstrang 182 Tests ohne Fehler auf dem Mac des Inhabers (im Quelltext 182 gezählt, Lauf nicht selbst gesehen). Hier unter Linux: 28 von 33 Tests aus `NachpruefungTests`, 0 Fehler. Die übrigen laufen nur auf dem Mac. Bei GitHub gibt es zu diesem Stand keinen Lauf (Absprache, kein Mangel).

## 1. Gemeldete Punkte

| Punkt | Ergebnis | Beleg |
|---|---|---|
| P1 Reise ändern | bestanden (Quelltext und Rechnung; Ansicht nur durch den Mac-Test belegt) | `.sheet(item: $trip)` bringt die Eingabe mit; jedes Öffnen erzeugt ein neues `TripEdit` mit neuer Kennung, also auch beim zweiten Mal und nach einem Wechsel der Akte (CaseDetailView:758-763, 830). Gerechnet: Flug, Bahn, Bus im Wechsel A-B-A, auch ohne gespeicherte Antworten, 90 Prüfungen ohne Abweichung. `testTripSheetOpensFilledTheFirstTime` öffnet das echte Blatt, aber nur beim ersten Mal und nur mit einer Bahn-Akte |
| P1 kein Flug in Bahn oder Bus | bestanden | alle 6 Kreuzungen abgelehnt, Akte unverändert. Das Blatt hat keinen Umschalter für das Verkehrsmittel; `update` ist der einzige Weg, der eine bestehende Akte neu rechnet |
| P2 derselbe Schritt | bestanden | 150 Fälle (3 Verkehrsmittel, 1. und 2. Frist, unverändert, Zeit, Buchungscode, ohne Anspruch, hin und zurück geändert, 0 bis 90 Tage nach Fälligkeit): Mitteilung und Hauptschritt immer gleich. Akte und „Fristen“ lesen dieselbe Stelle `CaseFlow.main` |
| P2 schon geplante Mitteilungen | bestanden | RootView:55 beobachtet jetzt auch „überholt“ und „kein Anspruch“; `refresh` entfernt alle geplanten und trägt sie neu ein. Rest: R2 |
| S1 kein Anspruch | bestanden | keine Mitteilung, keine Erinnerung, keine Schlichtung, nie oben auf „Fristen“ |
| S2 Tag 366 | bestanden | Test gelaufen |
| S3 Datum im ersten Schritt | bestanden | CheckView:590, 939; im letzten Schritt steht es dann nicht doppelt |
| S4 Kürzel | bestanden für hinterlegte Namen | SAS, LOT, KLM, Rest R3 |
| S5 gelesener Tag | bestanden | Test gelaufen |
| S6 geteilter Wortlaut | bestanden | auch nach zweimal Zurücknehmen; bei danach geänderten Angaben bleibt der alte Wortlaut der Beleg und gilt richtig als überholt |
| S7 Zeitkarte | bestanden | alle Kartenarten |

**Tests:** nur neue dazu, keine alte Zeile geändert oder entfernt. 8 Sprachen ohne Fehler, C617.1 vorhanden, Klagenliste nicht geändert (Prüfskript nicht noch einmal gelaufen). Kern, Dienst und Datenblatt unverändert; nichts Neues verlässt das Gerät. Neue Felder haben Vorgaben, alte Akten und Sicherungen bleiben lesbar.

## 2. Zusatzfrage: Überholter Brief vor der Schlichtung

- **Sinnvoll, wenn sich der Anspruch ändert** (Betrag, Strecke, Verspätung): Das Unternehmen kennt die neue Forderung noch nicht, und Brief und Schlichtungsantrag würden sich widersprechen.
- **Nicht nötig bei Beiwerk:** siehe R1.
- **Keine Schlichtung versperrt:** Vor dem neuen Brief stehen nach einer Absage und nach der zweiten Frist „Antrag gestellt“ und die Schlichtungsstelle weiter direkt darunter. Eine eigene Ausschlussfrist für den Antrag kennt die App nicht; maßgeblich ist die Verjährung.
- **Verjährung nicht übersehen:** Sie hängt am Reisetag, nicht am Brief. Gerechnet: Die Mitteilung dazu (Flug nach deutschem Recht 60 Tage vorher) bleibt nach Absage, Änderung und neuem Brief unverändert, die Zeile „Bis wann?“ ebenso. Bei Bahn und Bus wahrt der erste Antrag die Frist.
- Bei laufender Schlichtung war der neue Brief schon vor Lauf 2 der Hauptknopf; daran hat sich nichts geändert.

## 3. Mängel (alle klein)

| Nr. | Mangel | Häufigkeit | Lösung und Test |
|---|---|---|---|
| R1 | Nach einer Absage nur Buchungscode oder Namen ergänzt: Hauptknopf wird „Neuen Brief ansehen“. Wer ihn schickt, verliert den Stand „abgelehnt“. Gerechnet: Brief 6.11., Absage 15.1., neuer Brief 20.1.: Die Schlichtung war sofort möglich, danach nennt die App erst den 21.3. Für denselben Anspruch ist das falsch und kostet bis zu zwei Monate. Klein, weil es selten ist, die Schlichtung vorher sichtbar bleibt und „Zurücknehmen“ alles wiederherstellt. Als erster Rest zu beheben | selten | Nach Erinnerung, Absage und in der Schlichtung geht der neue Brief nur vor, wenn sich Betrag, Strecke, Tag, Vorfall oder Reisende geändert haben. Bei gleichem Anspruch zählen erster Brief und Absage für die Schlichtung weiter. Test: Absage, Buchungscode ergänzt → Hauptschritt bleibt die Schlichtung |
| R2 | Eine schon **gezeigte** Mitteilung „Zeit für eine Erinnerung“ bleibt nach einer Änderung in der Mitteilungszentrale stehen (`settled` vergleicht nur die Kennung). Ebenso kann „Restitu erinnert Sie am …“ auf „Fristen“ den alten Tag zeigen, bis man den Reiter wechselt (nur 2. Frist, DeadlinesView:270). Die App selbst zeigt den richtigen Schritt | selten | gezeigte Mitteilung bei geändertem Text entfernen; „überholt“ in die Kennung der Zeile aufnehmen |
| R3 | Kürzel ohne hinterlegten Namen: „TAP“ + „TP1234“ → „TAP TP1234“ (ebenso SWR, TUI, ITA); „SAS“ + „SAS1172“ → „SK SAS1172“. Die richtige Flugnummer bleibt im ersten Fall lesbar, der Betrag stimmt. Ab Orten außerhalb der EU fragt die App bei „TAP“ zusätzlich nach dem Sitz, statt ihn zu kennen | gelegentlich, ohne Schaden | kleine Liste von Zweitnamen in `Carriers.code`; Test |
| R4 | Zeitkarten-Akte ohne Betrag: Kartenart nicht erkennbar | praktisch nie: Ohne Betrag lässt sich keine Akte anlegen, und Akten seit Lauf 1 speichern die Kartenart mit (gerechnet: nach Änderung auf 30 Minuten bleibt sie erhalten) | keine Arbeit nötig |

## 4. Nicht prüfbar
- „Reise und Vorfall“ mit eigenen Augen, besonders das zweite Öffnen und der Wechsel zwischen zwei Akten; echte Zustellung von Mitteilungen; Kamera; Kauf.
- **Wartet auf Fotos:** alle Bildschirme dieses Standes, besonders `12e-akte-bahn-aendern`, „überholt“, „Kein Betrag zu fordern“ und das Datum im ersten Schritt nach dem Scan.
- Unverändert offen: Verordnungstext 2026/2202, Name und Anschrift des Anbieters.
