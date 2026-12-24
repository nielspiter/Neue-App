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
