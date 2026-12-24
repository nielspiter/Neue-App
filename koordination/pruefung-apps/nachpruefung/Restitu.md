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
