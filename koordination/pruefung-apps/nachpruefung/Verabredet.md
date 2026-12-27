# Verabredet (PlanDuo) – unabhängige Nachprüfung der Funktion
Zweig claude/partnersuche-leitbild, Commit 211e62f5, geprüft 24.12.2026. Nur Quelltext gelesen, zwei Regeln in Python nachgerechnet.
**Urteil: NICHT BESTANDEN** – 0 schwere, 6 mittlere, 10 kleine Mängel.
Kurz: Die App ist eine ehrliche Vorschau. Andere Nutzer und einen Server gibt es nicht; das steht auf Begrüßung, Wochenblatt, Plan, Treffen, Gespräch, Melden, Bezahlseite und in den Einstellungen.
Nachweislage: CI 51003904769 zum Commit grün. Alle sechs Fotoläufe seit 22.12. gescheitert oder abgebrochen (zuletzt 51182601042); die Bilder in docs/screenshots zeigen den alten Stand. „geht“ heißt unten: Quelltext schlüssig (teils mit Test), nicht am Gerät gesehen. Nach der strengen Regel (Beleg per Test oder Bild) zählt alles ohne Test höchstens als „halb“.
Pfade ohne Vorsatz: Apps/Verabredet/Sources/. „Kern“ = Packages/PhotoCore/Sources/PhotoCore/.

| Funktion | Stufe | Beleg |
|---|---|---|
| Andere Nutzer, Server | fehlt (ehrlich gesagt) | DatingService.swift:65, 139–145; SampleContent.swift:15; Texte sample.note, sample.settings |
| Wochenblatt nach Tagen | halb (veraltet nach Mitternacht, A4) | Views/WeekView.swift:21–25; VerabredetApp.swift:44–48 |
| Filter wen/Alter/Absicht/Stadtteil | geht | Models.swift:63–69; Views/FilterView.swift:31–69; Test testFilterConditionsWorkTogether |
| Plan vorschlagen, Grenze 1/3 | geht (nur auf dem iPhone) | DatingService.swift:265–277; Views/ProposeView.swift:259 |
| Bewerben mit einem Satz, Grenze 2/5 je Woche | geht (nur auf dem iPhone) | DatingService.swift:296–308; Rules.swift:25–38 |
| Bewerbung oder Plan zurückziehen | geht | DatingService.swift:279–294; Views/MyPlansView.swift:63–73 |
| Annehmen, Ablehnen | geht mit Beispiel-Bewerbungen | DatingService.swift:311–336 |
| Zusage und Antwort anderer | Schein, als Beispiel gekennzeichnet | DatingService.swift:444–479; Views/PlanDetailView.swift:184 |
| Vergangene Pläne und Bewerbungen | halb (A5) | Views/RootView.swift:80; DatingService.swift:87–97, 124 |
| Treffen absagen | geht (ohne Satz, A10) | DatingService.swift:357–371; Views/MeetingsView.swift:147 |
| Gespräch nur mit Zusage, 48 Std., verlängern | geht (Texte A9) | Rules.swift:54–76 |
| Melden | halb: blendet aus, liest niemand (ehrlich gesagt) | DatingService.swift:374; safety.message |
| Blockieren, Aufheben | geht | DatingService.swift:379–390; Views/SettingsView.swift:64 |
| Treffen-Begleiter: Teilen, Erinnerung | geht; Zustellung nur am Gerät prüfbar | VerabredetApp.swift:161–199; Views/MeetingsView.swift:165 |
| Alter ab 18 | halb (A1) | Kern Safety/Safety.swift:10; Rules.swift:91–95; Views/ProfileView.swift:632–638 |
| Echtheits-Prüfung | halb: ohne KI-Verbindung nur Beispiel (ehrlich gesagt); mit KI ungeprüft, A6 | Views/ProfileView.swift:116; Models.swift:176–195 |
| Foto-Rat, 1× im Monat gratis | halb: KI ungeprüft; Zählung geht | DatingService.swift:408–414; Rules.swift:45 |
| Steckbrief, Fotos, Vorschau | geht (Randfall A13) | Views/ProfileView.swift:502–537, 686 |
| Pausieren, Hausregeln, Textfilter | geht (Lücke A11) | DatingService.swift:258; Rules.swift:134–174 |
| Speichern, Neustart, beschädigte Datei | geht | DatingService.swift:200–242; Test testStorageSurvivesRestartAndDamage |
| Alle Daten löschen | halb (A3) | Views/SettingsView.swift:48; Kern Shell/CoreServices.swift:127, 164 |
| Plus kaufen, wiederherstellen | halb: Code schlüssig, ohne Apple-Eintrag ungeprüft; keine erfundenen Preise | Kern Access/Purchases.swift:109–137; Kern Paywall/PaywallView.swift:90–100 |
| 8 Sprachen, Wechsel sofort | geht (405 Texte je Sprache, Platzhalter gleich) | L10n.swift:14–81; VerabredetApp.swift:42 |
| Hell, dunkel | geht; neue Bilder fehlen | Views/RootView.swift:32; Recipe.swift:164 |

## Mängel (mittel)
**A1 Altersgrenze trägt einem 17-Jährigen ein erwachsenes Geburtsdatum ein.** Der Einstieg rechnet nur Jahr minus Jahr. Das Rad im Steckbrief endet bei „heute vor 18 Jahren“ und schlägt genau diesen Tag vor.
Beispiel: geboren 31.12.2008, heute 24.12.2026 (17 Jahre). Einstieg lässt durch; „Geburtsdatum wählen“ zeigt 24.12.2008, das echte Datum ist nicht wählbar. „Sichern“ macht ihn 18. Der Hinweis `edit.birth.minor` ist über das Rad nicht erreichbar.
Änderung: ProfileView.swift:633 Bereich bis heute. Rules.swift:91 bei Jahr = laufendes Jahr minus 18 nichts Erwachsenes vorschlagen, sondern 1.7. des genannten Jahres; ohne Jahr kein Vorschlag im Grenzbereich. ProfileEditView.save: Jahr mit dem Einstieg vergleichen, Abweichung nachfragen. Test testBirthDateIsOnlySuggestedWithinTheAgeLimit (Zeile 582) schreibt das falsche Verhalten fest: ersetzen.
Abnahme: Test mit 31.12.2008 am 24.12.2026: Datum wählbar, Sichern abgelehnt, kein Plan und keine Bewerbung möglich.
**A2 Datenschutz-Aussagen zur Selfie-Prüfung stimmen nicht.** Text: „Mitgeschickt werden nur die Art der Prüfung, die Zahl der Fotos und die Sprache der Antwort.“ Gesendet werden an den Vermittlungs-Dienst auch Geräte-Kennung, iPhone-Sprache und Land (Kern AI/AnalysisClient.swift:136–141). Die Kennung liegt im Schlüsselbund und übersteht „Alle Daten löschen“ und Neuinstallation (Kern Access/Keychain.swift:4, 43); docs/verabredet/privacy.html sagt, beides entferne alles. Dazu sagen Kamera-Hinweis (InfoPlist.strings) und verify.intro.sent ohne Einschränkung „wird nicht gespeichert“, das Datenblatt sheet.ai.3 sagt „kann kurz vorhalten“. STORE.md behauptet in 7 Sprachen, der KI-Dienst speichere nicht (z. B. Zeile 96), nur Deutsch ist richtig.
Änderung: core.consent.details.text, sheet.ai.*, privacy.html um Kennung, Land und iPhone-Sprache ergänzen; Kennung beim Löschen entfernen (Kern) oder klar sagen, dass sie bleibt. Hinweise: „Die App speichert das Selfie nicht.“ Alle 8 Sprachen, STORE.md angleichen.
Abnahme: Liste der gesendeten Felder gleich Text; Suche nach pauschalem „nicht gespeichert“ findet nichts.
**A3 „Alle Daten löschen“ lässt den Fragebogen stehen und schreibt ihn wieder zurück.** CoreRoot hält `answers` im Speicher (Kern Shell/CoreServices.swift:127) und gibt sie nach dem Löschen als `initial` weiter (164). Das erste „Weiter“ sichert sie erneut (Kern Onboarding/OnboardingFlow.swift:219).
Beispiel: nach dem Löschen stehen Geburtsjahr 1989, Wien, „Frauen“ und Absicht wieder ausgewählt da.
Änderung: im Kern `answers = OnboardingStore.load()` setzen, sobald `stageRaw` auf `.questions` wechselt.
Abnahme: Test oder Bild: nach dem Löschen „Bitte wählen“ und keine Vorauswahl, ohne Neustart.
**A4 Über Mitternacht offen: alte Woche bleibt stehen.** Bei der Rückkehr ändert `refresh` nur etwas, wenn eine Stadt gar keinen offenen Plan mehr hat. WeekView, MyPlansView, RootView und MeetingsView beobachten weder Tag noch Rückkehr (scenePhase nur in VerabredetApp.swift:12 und MeetingDetail, MeetingsView.swift:92).
Beispiel: Sonntag 0 Bewerbungen frei, App im Hintergrund, Montag zurück: weiter „Freie Bewerbungen diese Woche: 0“, altes Datum, vorbeigegangene Samstag-Pläne in der Liste. Aus dem Quelltext geschlossen, am Gerät noch zu bestätigen.
Änderung: beobachtbares `today` in AppNav oder im Dienst, gesetzt bei `.active`, `NSCalendarDayChanged` und `significantTimeChangeNotification`; die vier Ansichten rechnen damit statt mit `.now`.
Abnahme: Test mit gestellter Uhr So 23:59 → Mo 00:01 ohne Neustart: Grenze frei, Datum neu, alte Pläne weg.
**A5 Vergangene eigene Pläne bleiben hängen.** Die Zahl am Reiter zählt offene Bewerbungen auch vergangener Pläne (RootView.swift:80–84), dort sind Annehmen, Ablehnen und Zurückziehen aber ausgeblendet (MyPlansView.swift:94, 104).
Beispiel: eigener Plan Freitag mit 2 unbeantworteten Beispiel-Bewerbungen, ab Freitagabend dauerhaft „2“ am Reiter; weg nur durch Blockieren oder „Alle Daten löschen“. Dazu: Stand „Platz frei“ neben „vorbei“ (DatingService.swift:92), unter „Treffen“ weiter „wartet“ (MeetingsView.swift:51), alte Pläne stehen für immer über den neuen (DatingService.swift:96).
Änderung: Zahl nur bei `start > now`; `state(of:now:)` liefert nach dem Termin `.closed`; vergangene Bewerbungen als „vorbei“; kommende Pläne zuerst, vergangene unten mit „Entfernen“.
Abnahme: Test Plan gestern mit 2 offenen Bewerbungen: Zahl 0, Stand „nicht mehr offen“, Plan entfernbar.
**A6 Echtheits-Prüfung sagt „Echt geprüft“, der Steckbrief sagt „bitte neu prüfen“.** Die Ergebnisseite zeigt Erfolg, sobald die KI „confirmed“ meldet (CheckViews.swift:149, 245); dafür reicht ein passendes Foto (proxy/src/recipes/verabredet.ts, status). Das Zeichen gibt es aber nur, wenn das erste Foto bestätigt ist (Models.swift:178).
Beispiel: Foto 1 Gruppenbild, Foto 2 passt: „Echt geprüft, gültig bis …“, danach kein Zeichen und der falsche Satz „Ihre Fotos haben sich geändert oder die Prüfung ist abgelaufen“ (ProfileView.swift:368). Wiederholen hilft nie. Tritt auf, sobald die Foto-KI verbunden ist.
Änderung: Ergebnisseite und Speicherung nutzen dieselbe Regel (`Verification.make(...).isValid`); eigener Satz „Ihr erstes Foto ließ sich nicht vergleichen. Stellen Sie Foto 2 nach vorn.“ in 8 Sprachen.
Abnahme: Test mit [not_compared, same_person]: kein „Echt geprüft“, passender Rat.

## Mängel (klein)
- **A7** Ein unbrauchbares Selfie (`usable: false`) ersetzt eine noch gültige Bestätigung (DatingService.swift:406). Bei unbrauchbar alten Stand behalten.
- **A8** „Begrüßung neu starten“ schreibt Stadt, Absicht und Filter auf die alten Einstiegs-Antworten zurück (DatingService.swift:432), z. B. Berlin wieder auf Wien. Aktuelle Werte vorbelegen.
- **A9** Nach dem Verlängern gelten 96 Stunden, die Texte chat.note und chat.closed.body sagen weiter 48.
- **A10** Hausregel 2 sagt „Absagen … mit einem Satz“, beim Absagen gibt es kein Feld dafür. VORSTELLUNG.md verspricht „automatisch eine freundliche Absage“; die gibt es nicht. Texte anpassen oder Satz anbieten.
- **A11** Textfilter verspricht „ohne Internetadresse“, lässt „planduo.com“, „t.me/mara“ und „Insta: @mara_k“ durch (Rules.swift:147, nachgerechnet). In den drei Sätzen warnt er nur und speichert trotzdem (ProfileView.swift:318).
- **A12** „Beispiel-Bewerbungen ansehen“ tut nichts, wenn die zwei passenden Beispiel-Personen blockiert sind (DatingService.swift:447; Berlin, „Frauen“: Lena und Paula). Erst filtern, dann zwei nehmen, sonst Hinweis.
- **A13** Fotos laden noch, „Bearbeiten“ wird geöffnet und danach gesichert: der alte Stand überschreibt die neuen Fotos (ProfileView.swift:94–97, 502). Beim Sichern nur die vier Felder übernehmen.
- **A14** „Käufe laden“ in den Einstellungen gibt keine Rückmeldung (Kern Profile/CoreSettingsView.swift:147); auf der Bezahlseite schon.
- **A15** Geplante Erinnerungen bleiben nach einem Sprachwechsel in der alten Sprache (VerabredetApp.swift:168). Beim Wechsel neu planen.
- **A16** `PrivacyInfo.xcprivacy` nennt keine Fotos, obwohl der KI-Dienst sie vorhalten kann. Mit den App-Store-Angaben abgleichen.

## Ohne eigenen Server unmöglich – Entscheidung des Inhabers
1. Echte Mitglieder, fremde Pläne, Bewerbungen, Zusagen, Nachrichten und Mitteilungen dazu; Konto mit Apple-Anmeldung und Konto-Löschung.
2. Meldungen, die jemand liest, Sperren von Nutzern, verlässliche Altersprüfung. Braucht Personal, Kosten, Anbieter und Rechtsprüfung.
3. Fälschungssicheres Zeichen „echt“ und Grenzen je Woche: heute liegen beide nur auf dem iPhone, „Alle Daten löschen“ setzt die Grenze zurück.
4. Verkauf von Plus: Solange Bewerbungen niemanden erreichen, kauft man nur mehr Beispiele. Die Bezahlseite sagt das; vor dem Server besser keinen Kauf anbieten. Nicht öffentlich einreichen, höchstens TestFlight.
5. Name, Anschrift und E-Mail in docs/verabredet/privacy.html und support.html sind Platzhalter. Foto-KI: Rezept mit `answer_language` muss veröffentlicht sein (laut UEBERGABE.md offen, nicht prüfbar).


---

# 27.12., Funktion nach Umbau

Frischer Prüfer, nichts gebaut. Nur Funktion, keine Design-Noten. Geprüft am Quelltext, nicht am Gerät.

| Stand | Commit | Beleg |
|---|---|---|
| Heute | `7963165761` (Zweig `claude/partnersuche-leitbild`, 26.12., 15:40 UTC, am 27.12. noch der jüngste) | eigener Arbeitsbaum |
| Vorher | `211e62f5` (22.12.), Bericht oben | Vergleich mit `git diff` |
| Prüflauf | **Zu diesem Stand gibt es keinen.** Letzter grüner Lauf: CI 51003904769 auf `211e62f5`. Alle späteren Commits tragen „[skip ci]“ | `gh run list` |

Der Commit `c9f398d23` (25.12.) nennt sich „gebaut, getestet“, ein Lauf dazu ist auf GitHub nicht zu finden. Danach änderten sich noch 16 Dateien der App; drei der fünf Commits heißen „ungetestet“.
Pfade ohne Ordner liegen in `Apps/Verabredet/Sources` oder `Sources/Views`.

**Urteil: NICHT BESTANDEN, knapp.** Nichts Schweres, ein mittlerer Punkt (N1, eine Datei), zwölf kleine. Alle 16 alten Mängel sind im Quelltext behoben, durch den Umbau ging keine zugesagte Funktion verloren. Vor der Freigabe fehlt außerdem ein grüner Prüflauf auf dem heutigen Stand.
Die App ist weiterhin eine Vorschau: Es gibt keine echten Mitglieder. Das sagt sie überall ehrlich. Öffentlich einreichen kann man sie so nicht.

## 1. Was heute echt ist und was Beispiel

| Bereich | Heute | Beleg |
|---|---|---|
| Echt auf diesem iPhone | Steckbrief, Fotos, eigener Plan, Filter, Pause, Grenzen je Woche, Blockieren, Absagen, Rückmelde-Erinnerung, Teilen an eine Vertrauensperson, alles löschen | `DatingService.swift:297-466` |
| Beispiel | alle anderen Personen und Pläne, Anfragen an mich, Zusagen, Antworten im Gespräch. Zusage, Anfragen und Antwort kommen nur nach Tipp auf einen Knopf, der „Beispiel“ nennt | `sample.*`; `PlanDetailView.swift:287`, `RequestsView.swift:224` |
| Foto-KI | ohne Adresse des Vermittlungs-Dienstes ein gekennzeichnetes Beispiel-Ergebnis. Es wird nichts gesendet und nichts gespeichert | `VerabredetApp.swift:318-333`, `Models.swift:239-241` |
| Plus | nicht zu kaufen, geplante Preise sind als geplant bezeichnet | `testPlusIsNotForSaleYet` |

## 2. Funktionen vorher und heute

| Funktion | Ergebnis | Beleg |
|---|---|---|
| Keine erfundenen Personen als echt | bestanden | Hinweise in Woche, Plan, Treffen („Bitte nicht hingehen“), Gespräch, Plus-Seite und geteiltem Text, in allen 8 Sprachen vorhanden. Kein Zeichen „echt“ bei Beispiel-Personen |
| Ab 18 | bestanden, Lücke N5 | Geburtsjahr am Anfang, genaues Datum vor Plan und Anfrage (`DatingService.swift:308-312`, `Rules.swift:98-124`); `testSeventeenCannotProposeOrApply` |
| Melden, Blockieren, Aufheben | bestanden, Wege N4 | 5 Gründe, Person verschwindet überall, Treffen enden, Erinnerungen fallen weg (`DatingService.swift:436-452`). Die App sagt, dass die Meldung niemand liest |
| Textfilter und Hausregeln | bestanden | `Rules.swift:160`, `testAddressesAndUserNamesAreStopped`, `testSentenceWithContactDataIsNotSaved` |
| Konto löschen | heute nicht nötig | Es gibt kein Konto. „Alle Daten löschen“ räumt alles bis auf die zufällige Geräte-Kennung weg und sagt das |
| Standort und Angaben | bestanden | Der Standort wird nie abgefragt, nur Stadt und Stadtteil gewählt. Fotos werden neu gespeichert, ohne Ortsdaten. Die Mitteilung nennt keinen Namen. Nachname: N3 |
| Sicherheit vor Treffen | bestanden | `safety.first` auf Zusage und Treffen (`AgreedView.swift:93`, `MeetingsView.swift:248`), Bescheid geben, Erinnerung 2 Stunden nach Beginn |
| Zeitumstellung | bestanden | Woche und Vorschläge rechnen mit dem Kalender, nicht mit 24 Stunden (`Rules.swift:26-35`) |
| Zeitzonen | nicht bestanden, klein | N2 |
| Absagen | bestanden | Rückfrage, Gespräch schließt, Erinnerung weg, eigener Platz wieder frei (`DatingService.swift:419-433`) |
| Gleichzeitige Änderungen | bestanden, soweit ohne Server möglich | Zusage prüft Stand und Uhrzeit neu (`:376-377`); wer eine Absage bekommt, steht vorher da; Fotos und Bearbeiten überschreiben sich nicht (`testEditingKeepsPhotosThatArrivedMeanwhile`) |
| Datenblatt | bestanden | Selfie und bis 3 Fotos oder bis 4 Fotos, dazu Kennung, Sprache, Land; `testPrivacyTextsNameWhatIsSent` |
| Netz oder Dienst fällt aus | bestanden, Rand N8 | eigene Meldungen, „Dieser Versuch zählt nicht“, noch einmal versuchen. Alles andere braucht kein Netz |
| Gratis-Grenzen | bestanden | 1 Plan, 2 Anfragen je Woche ab Montag, 1 Foto-Rat im Monat; `testMidnightFreesTheWeekWithoutRestart`, `testPlusTextsMatchTheQuota` |
| Kauf und „Käufe laden“ | absichtlich ausgeblendet, bis Plus verkauft wird | `SettingsView.swift:93-94`, `PlusView.swift:284`. Nicht verloren, nur gesperrt |

**Alte Mängel A1 bis A16:** im Quelltext alle behoben, die meisten mit eigenem Test. Zu A10: Auch `VORSTELLUNG.md` nennt weiter Altes, siehe N11.

**Verloren gegangen:** keine zugesagte Funktion.

## 3. Mängel

### N1, mittel: Datenschutz-Datei unvollständig
- **Ablauf:** Beim Hochladen zu Apple droht eine Beanstandung oder Ablehnung. Betrifft jedes Hochladen, nicht den Alltag.
- **Ursache:** Der Kern liest das Änderungsdatum gespeicherter Ergebnisse (`Packages/PhotoCore/Sources/PhotoCore/AI/ResultCache.swift:40-41, 62-65`). `Resources/PrivacyInfo.xcprivacy` nennt nur die Einstellungen (CA92.1), nicht die Datei-Zeitstempel. Derselbe Fund wie bei JagdKarte (dort ebenfalls mittel).
- **Lösung:** `NSPrivacyAccessedAPICategoryFileTimestamp` mit Grund `C617.1` ergänzen.
- **Test:** beide Gründe aus der gebauten App lesen, wie `testPrivacyFileNamesBothReasons` bei JagdKarte.

### Kleine Mängel

| ID | Befund, Häufigkeit und Beleg | Lösung | Test |
|---|---|---|---|
| N2 | **Uhrzeiten gelten in der Zeitzone des iPhones, nicht der Stadt.** Nur auf Reisen. Nachgerechnet: In London „15:00“ für Wien vorgeschlagen heißt in Wien 16:00. In Wien für 17:00 geplant, kommt die Erinnerung in London erst um 18:00 Wiener Zeit, eine Stunde zu spät (`L10n.swift:117-122`; Kern `Shell/Reminders.swift:72-74` ohne Zeitzone). Vor dem Server Pflicht | Zeitzone je Stadt, Anzeige und Auswahl damit; Zeitzone in die Erinnerung | Wien/London und beide Tage der Zeitumstellung. Einen solchen Test gibt es nicht |
| N3 | **„Sichtbar ist nur der Vorname, nie ein Nachname“** wird nicht geprüft: „Anna Müller“ wird gespeichert und so gezeigt (`ProfileView.swift:607`). Heute sieht es niemand. Vor dem Server Pflicht | Hinweis bei zwei Wörtern (Doppelnamen erlauben) oder Satz ändern | „Anna Müller“, „Anna Maria“, „Anne-Marie“ |
| N4 | **Melden braucht drei Tipps, zugesagt sind zwei:** Menü, „melden oder blockieren“, Grund (`PlanDetailView.swift:40-41, 357-367`). Absagen ebenso über das Menü. War vorher schon so. `SOLL.md:51` und die Store-Texte versprechen zwei | Versprechen ändern oder Melden ohne Menü zeigen | Tipps im Bedientest zählen |
| N5 | **Wer im laufenden Jahr erst 18 wird, kann die Foto-Prüfung mit 17 starten,** denn sie fragt nicht nach dem genauen Datum (`ProfileView.swift:206-257`). Heute wird nichts gesendet. **Vor dem Verbinden der Foto-KI Pflicht, dann mittel** | vor Prüfung und Foto-Rat dieselbe Bedingung wie beim Plan (`isReady`) | 17 Jahre und ohne Datum: kein Auftrag |
| N6 | **Zurückgezogene Anfrage: Der Plan heißt „vergeben“,** obwohl er noch frei ist (`DuoCircles.swift:33`, `WeekView.swift:426`). Nach jedem Zurückziehen, bis der Termin vorbei ist. Auf der Plan-Seite steht es richtig | eigener Stand „zurückgezogen“ | Anfrage zurückziehen, Wort in der Woche prüfen |
| N7 | **Das Zeichen „echt“ gilt auch für nicht verglichene Fotos:** Verglichen werden höchstens 3, bis zu 6 sind erlaubt (`ProfileView.swift:236-241`, `Models.swift:229-231`). Erst mit verbundener Foto-KI | sagen, welche Fotos geprüft sind, oder alle prüfen | 5 Fotos, 3 geprüft |
| N8 | **„Neues Foto“ nach einem Fehler führt in eine Sackgasse:** Die Kern-Kamera macht ein einzelnes Bild, das nicht zum Auftrag passt, dann „bitte neu starten“ (Kern `Capture/ScanFlow.swift:459-460`, `CheckViews.swift:20-24`). Selten, es wird nichts Falsches gespeichert, aber ein Bild unnötig gesendet. In `APP.md:39` bekannt | Knopf schließt und startet die eigene Prüfung | Fehler, „Neues Foto“ |
| N9 | **Foto-Rat ohne Foto-KI** kündigt das Beispiel nicht vor dem Tipp an. Die Seite sagt dann etwa „Foto 2: Gruppenbild“ neben eigenen Fotos, auch wenn es kein Foto 2 gibt. „Beispiel“ steht dabei | vorher ansagen, Musterfotos statt eigener zeigen | Beispielbetrieb mit einem Foto |
| N10 | **„Nur auf diesem iPhone“ verschweigt die iCloud-Sicherung.** Der Ordner ist nicht davon ausgenommen (`DatingService.swift:283-292`) | ausnehmen oder in Datenblatt und Datenschutz nennen | Merkmal der Datei prüfen |
| N11 | **Texte außerhalb der App sind veraltet:** In `docs/verabredet/*.html` fehlen Name, Anschrift und E-Mail, dort steht noch „Bewerbungen“. `VORSTELLUNG.md` nennt „Genauer Ort erst nach der Zusage“, ein solches Feld gibt es nicht. Store-Texte duzen auf Französisch und Portugiesisch, die App siezt | Texte angleichen; Name und Anschrift kommen vom Inhaber | Durchsicht vor dem Einreichen |
| N12 | **Speichern scheitert stumm,** etwa bei vollem Speicher (`DatingService.swift:290-291`). Sehr selten | Hinweis zeigen | nicht beschreibbarer Ordner |
| N13 | **Zwei zugesagte Treffen zur gleichen Zeit** werden ohne Hinweis angenommen (`DatingService.swift:373-391`). Heute nur mit Beispielen | Hinweis vor der Zusage | zwei Pläne, gleiche Zeit |

## 4. Tests, Sprachen, Datenschutz
- **Tests nicht abgeschwächt:** vorher 49, heute 109 Tests; 192 zu 407 Prüfungen. Entfernt ist nur `testBirthDateIsOnlySuggestedWithinTheAgeLimit`, ersetzt durch drei strengere Tests zur Altersgrenze. Kein gebliebener Test hat weniger Prüfungen. **Auf GitHub liefen die neuen Tests noch nie.**
- **Sprachen:** `scripts/check_strings.py` in Ordnung, 8 Sprachen vollständig. Die wichtigen Hinweise sind in allen Sprachen inhaltlich gleich.
- **Vermittlungs-Dienst:** Rezept seit `211e62f5` unverändert, dort grün; heute nicht neu gestartet.

## 5. Ohne eigenen Server nicht möglich
Unverändert wie oben: echte Mitglieder, Anfragen und Mitteilungen, Konto und Konto-Löschung, Meldungen, die jemand liest, verlässliche Altersprüfung, fälschungssichere Grenzen und Zeichen, Verkauf von Plus. Mit dem Server werden Konto-Löschung in der App und bearbeitete Meldungen für Apple Pflicht.

## 6. Nicht prüfbar
- Ob der heutige Stand baut und die Tests besteht (kein Prüflauf, kein Mac-Lauf gestartet).
- Mitteilungen, Kamera, Mediathek, Teilen, VoiceOver und Uhrzeitwechsel am Gerät; die echte Foto-KI; Kauf und Wiederherstellen.
- **Wartet auf Fotos:** Lesbarkeit der Beispiel-Hinweise über den neuen Bildern, größte Schrift, lange Texte auf Französisch und Polnisch. Die letzten Foto-Läufe betreffen den alten Stand und sind gescheitert oder abgebrochen.

---

# 27.12., Funktion nach Lauf 1

Frischer Prüfer, nichts gebaut. Nur Funktion, keine Design-Noten. Geprüft am Quelltext und mit eigener Rechnung unter Linux, nicht am Gerät.

| Stand | Commit | Beleg |
|---|---|---|
| Heute | `ee1e0619a` (Zweig `claude/partnersuche-leitbild`, jüngster Stand) | eigener Arbeitsbaum |
| Vorher | `7963165761` (Abschnitt oben) | ein Commit dazwischen, 38 Dateien, `git diff` |
| Prüflauf | **Auf GitHub keiner fertig:** Testlauf 52180526310 abgebrochen, Fotolauf 52183833702 wartet (beide auf `900c2752b`: gleiche App und gleicher Kern, nur Prüf-Einstellungen anders) | `gh run view` |

Laut Koordination liefen alle Tests auf dem Mac des Inhabers grün. Das Protokoll lag mir nicht vor.
Eigene Rechnung unter Linux mit den echten Dateien der App (Regeln, Speicherung, Texte): 23 von 24 neuen Tests grün. Nur der Test zur iCloud-Sicherung scheitert dort, weil Linux dieses Merkmal nicht kennt.

**Urteil: BESTANDEN, gilt erst mit grünem GitHub-Prüflauf.** Nichts Schweres, nichts Mittleres, acht kleine Punkte. N1 bis N13 sind im Kern behoben, bei N2, N3, N5, N8 und N10 bleiben kleine Reste. Keine Funktion ging verloren.
**R1 und R2 sind neu durch diesen Lauf entstanden und sollten im nächsten zuerst drankommen.** R3, R4 und R7 sind vor dem Server oder der Foto-KI Pflicht.

## 1. N1 bis N13

| Punkt | Ergebnis | Beleg |
|---|---|---|
| N1 Datenschutz-Datei | bestanden | CA92.1 und C617.1, `testPrivacyFileNamesBothReasons` |
| N2 Zeitzone der Stadt | bestanden, Rest R6 | Anzeige, Auswahl, Rad, Teilen und Erinnerung rechnen mit `City.calendar`. Nachgerechnet: 15:00 in Wien bleibt in London, New York und Tokio 15:00, in London auch am 27./28.3. und 30./31.10.2027. Die Rückmeldung steht auf 17:00 Wiener Zeit |
| N3 Nachname, Nummer, Adresse | bestanden mit R1 bis R3 | Rückfrage bei „Anna Müller“, der Satz „nie ein Nachname“ ist weg |
| N4 Melden | bestanden | Drei Tipps im Soll, in Vorstellung und Store-Texten; an Plan, Anfrage, Treffen und Gespräch erreichbar |
| N5 Alterssperre | bestanden, Rest R4 | siehe Abschnitt 2 |
| N6 „zurückgezogen“ | bestanden | `DuoCircles.swift:39-40`, 8 Sprachen |
| N7 nicht verglichene Fotos | bestanden | steht bei „Ich“, im Ergebnis und in der Vorschau. Ist auf einem Foto eine andere Person, gibt es kein Zeichen (`Models.swift:262-264`) |
| N8 „Neues Foto“ | bestanden, Rest R7 | eigene Fehlerseite (`CheckViews.swift:41-112`); Kern meldet jeden Auswertungs-Fehler an sie |
| N9 Foto-Rat ohne KI | bestanden | vorher angesagt, nur gezeichnete Musterfotos, nichts wird gespeichert |
| N10 iCloud-Sicherung | bestanden, Rest R7 | Merkmal nach jedem Schreiben neu; auch der Bestand bekommt es beim ersten Start nach dem Update (`DatingService.swift:295`) |
| N11 Texte außerhalb | bestanden bis auf Inhaber-Angaben | FR und PT siezen im Store-Text. Name, Anschrift und E-Mail fehlen weiter |
| N12 Speichern scheitert | bestanden | Hinweis in Woche, Anfragen, Treffen und „Ich“, „Noch einmal“ geht |
| N13 gleiche Zeit | bestanden | Hinweis vor Anfrage, Beispiel-Zusage und eigener Zusage. Direkt danach oder nach Absage kein Hinweis. Beim Vorschlagen selbst keiner, bewusst so |

## 2. Schwerpunkte

| Frage | Ergebnis |
|---|---|
| Geburtstag heute / morgen | offen ab 0:00 Uhr / zu, auch um 23:59 Uhr |
| 29. Februar 2008 | am 28.2.2026 noch zu, am 1.3.2026 offen |
| Jeder Weg in den Hauptbereich | Es gibt nur einen (`VerabredetApp.swift:48`), die Sperre steht davor. „Begrüßung neu starten“ und ein anderes Jahr umgehen ein gesichertes Datum nicht |
| Jeder Weg zur Foto-Prüfung | Prüfung und Foto-Rat verlangen Datum, 18 und Vornamen, vor dem Öffnen und noch einmal vor dem Senden (`ProfileView.swift:226, 264, 284`). Ein Ergebnis für unter 18 wird verworfen |
| Bestehende Nutzer nach dem Update | Wer im Grenzjahr ist und kein Datum hat, wird gefragt. Wer eines hat, merkt nichts |
| Uhr des iPhones vorgestellt | Die Sperre öffnet sich. Ohne Server nicht zu verhindern, kein Mangel; gehört zur Altersprüfung mit dem Server |
| „echt“ ohne Beleg | keine Stelle gefunden. Beispiel-Personen tragen „Beispiel“ und nie „echt“; das Muster-Ergebnis ist als Beispiel bezeichnet |
| Datenblatt | stimmt mit dem Verhalten überein, Ausnahme R7 |

## 3. Mängel (alle klein)

| ID | Befund, Häufigkeit und Beleg | Lösung | Test |
|---|---|---|---|
| R1 | **Fehlalarm der Adress-Erkennung bei normalen Plänen (neu).** „Stadtwanderweg 7“, „Hauptallee 10 Kilometer“, „Karlsplatz 10 bis 12 Uhr“, „Karlsplatz 14-16 Uhr“, „Karlsplatz 7 pm“, „Museumplein 18 uur“, „Plaza Mayor 18 horas“ gelten als „genaue Adresse“, „Frühstück 09.30 - 11.30“ als Kontakt. Der Plan geht so nicht hinaus. Trifft eigene Texte, nicht die Vorschläge der App. Der Text bleibt stehen, Umformulieren hilft (`Rules.swift`, `noHouseNumber`, `streetPatterns`, `hasContact`) | „bis“, „-“, „pm/am“, „uur“, „horas“, „ore“, „Kilometer“, „Runden“, „Stationen“ nach der Zahl erlauben; „Wanderweg“, „Radweg“, „Kreuzweg“, „durchweg“, „Umweg“ ausnehmen; Uhrzeiten mit Punkt vor der Nummernsuche entfernen | diese Sätze als erlaubt in `testStreetAddressesAreStoppedBeforeAnAgreementOnly` |
| R2 | **Ein schon gespeicherter Satz verschwindet still (neu).** Steht im Steckbrief von früher „Sonntags die Hauptallee 10 Kilometer“, löscht ihn das nächste Foto-Hinzufügen, -Löschen oder -Umstellen ohne Hinweis. Nachgerechnet: zwei von drei Sätzen weg (`DatingService.saveProfile`). Nur nach dem Update und nur bei solchen Sätzen; die App ist noch nicht öffentlich | unveränderte Sätze nie anfassen, nur geänderte prüfen | alter Stand mit solchem Satz, Foto dazu, Satz bleibt |
| R3 | **Häufige Adressformen gehen durch:** „Neubaugasse 12/3/7“ (in Wien üblich, mit Tür also die genaueste), „Neubaugasse Nr. 12“, „Neubaugasse, 12“, „mariahilfer straße 45“, „Mariahilferstr 45“, „Graben 21“. Die App verspricht keine vollständige Erkennung, heute sieht es niemand. Vor dem Server Pflicht | Schrägstrich mit Tür, „Nr.“, Komma, Kleinschreibung und „str“ ohne Punkt aufnehmen | dieselben Beispiele als angehalten |
| R4 | **Alterssperre, zwei Ränder.** (a) Wer am Anfang ein älteres Jahr nennt und im Steckbrief sein echtes Datum unter 18 einträgt, liest „erst ab 18“, die App bleibt aber offen und nimmt gleich danach ein erwachsenes Datum an (`ProfileView.swift`, `birthAllowsSaving`). (b) Wer sich auf der neuen Seite vertippt und bestätigt, ist ausgesperrt; nur Löschen der App hilft, dabei geht alles verloren, und die Seite nennt keinen Kontakt. Beides selten | (a) nach Rückfrage sichern, dann greift die Sperre; (b) Link zur Hilfe | Datum unter 18 im Steckbrief bestätigt: Sperre zu |
| R5 | **Alte Geburtsdaten stehen auf 0:00 Uhr.** Nur neue Daten bekommen 12 Uhr. Reist jemand westwärts, gilt der Geburtstag einen Tag früher (nachgerechnet: Wien nach London, 18 schon am Vortag). Mit dem Kalender „Japanisch“ gilt jeder als minderjährig. Beides sehr selten | Bestand einmal auf 12 Uhr setzen; Alter immer im gregorianischen Kalender rechnen | 0:00-Datum, London; japanischer Kalender |
| R6 | **Reste der Zeitzone, nur auf Reisen:** Die freien Anfragen je Woche und der Tageswechsel folgen der Uhr des iPhones, die Tagesleiste der Stadt. Sonntag 20 Uhr in New York zeigt die Leiste schon die neue Woche, der Zähler noch die alte. Erinnerungen von vor dem Update behalten die alte Zeitzone | `Quota` mit `cityCalendar`; geplante Erinnerungen einmal neu schreiben | Montag 2 Uhr Wien von New York aus |
| R7 | **Reste rund um die Foto-KI, erst wenn sie verbunden ist:** „Abbrechen“ während der Auswertung öffnet weiter die Kamera des Kerns; ein Bild dort wird umsonst gesendet, das Ergebnis verworfen (vom Bauer gemeldet, Kern). Nach „Alle Daten löschen“ legt der Kern den Ordner der Ergebnisse neu an; bis zur nächsten Rückkehr in die App fehlt die Ausnahme von der Sicherung (`CoreServices.resetOnboarding`) | Kern: Abbrechen ruft die App; `excludeResults()` nach dem Löschen und nach jeder Prüfung | Abbrechen; löschen, prüfen, Merkmal lesen |
| R8 | **Falscher Rat bei fehlendem Steckbrief:** Scheitert eine Zusage oder Nachricht am Alter oder am fehlenden Vornamen, steht nur der allgemeine Fehlertext da, nicht was fehlt (`RequestsView.swift:294`, `MeetingsView.swift:507`). Kaum erreichbar, etwa wenn der Vorname nachträglich geleert wurde | wie beim Plan „Bearbeiten“ öffnen | Vorname leeren, zusagen |

## 4. Tests, Sprachen, Datenschutz
- **Alte Tests nicht angefasst:** `VerabredetTests.swift` unverändert (109), dazu 24 neue in `FunktionTests.swift`. Nichts abgeschwächt oder entfernt.
- **Schwach belegt:** N8 prüft nur die Regel, nicht die Bedienung; N4 und N11 haben keinen Test. In den Beispielsätzen zu N3 fehlen die Fälle aus R1 und R3.
- **Sprachen:** `scripts/check_strings.py` in Ordnung, 8 Sprachen vollständig, die neuen Texte sind inhaltlich gleich.
- **Was das iPhone verlässt:** durch diesen Lauf nichts Neues. Kern und Vermittlungs-Dienst unverändert.

## 5. Nicht prüfbar
- Mitteilung in fremder Zeitzone, iCloud-Sicherung, Kamera und Rad am Gerät; echte Foto-KI; Kauf.
- **Wartet auf Fotos** (52183833702): neue Seite `01c-geburtsdatum`, „Ortszeit in …“, Hinweise bei großer Schrift, lange Texte auf Französisch und Polnisch.
