# Kern-Paket 1 in eine App übernehmen (28.12.2026)

> **Noch nicht übernehmen**, bis hier „freigegeben“ steht: unabhängige Prüfung vom 28.12. sagt JA, es fehlen nur noch die Kern-Tests (Lauf 52277748630).

**Zweig** `claude/pruef-kern-paket1`, **Commit** `e192a9dbcde3c51c50b347997dbdcf55f5aea83c`
**Grundlage** `870de4ef400432dcd8a17221da86944d56ae6c23` (Sammelzweig)

**Erst übernehmen, wenn die Kern-Tests im Lauf 52277748630 grün sind und der Prüfer das Paket freigegeben hat.** Der Lauf steht auf d90a389136ed00ac85dbe236bc57976ccc75e125; der Ordner `Packages/PhotoCore` ist dort derselbe wie im Paket (Baum 22f39cb613c2c6eb5a2c1dd793a5ba1affd7f20f).

## Übernehmen

Im eigenen Arbeitsbaum der App, ohne offene Änderungen:

```
git fetch --no-tags origin claude/pruef-kern-paket1
git rev-parse 870de4ef400432dcd8a17221da86944d56ae6c23^{commit} e192a9dbcde3c51c50b347997dbdcf55f5aea83c^{commit}
git diff --binary 870de4ef400432dcd8a17221da86944d56ae6c23 e192a9dbcde3c51c50b347997dbdcf55f5aea83c -- Packages/PhotoCore | git apply --3way --index
git diff --name-only --diff-filter=U
```

Die zweite Zeile muss beide Kennungen ausgeben, sonst fehlen die Commits im Klon. „Performing three-way merge“ und „with conflicts“ sind normal: Alles Übrige ist trotzdem übernommen, den Befehl nicht noch einmal ausführen. Die letzte Zeile nennt offene Konflikte. Diese erst lösen (nächster Abschnitt), dann `git add Packages/PhotoCore`. Ohne Konflikt geht es direkt weiter; der erste Befehl darf nichts ausgeben:

```
grep -rnE '^(<<<<<<<|=======|>>>>>>>)' Packages/PhotoCore/Sources Packages/PhotoCore/Tests
python3 scripts/check_strings.py
git commit -m "Kern-Paket 1 übernommen (e192a9dbcde3c51c50b347997dbdcf55f5aea83c) [skip ci]"
```

- **Kein `git merge`:** Der gemeinsame Klon ist gekürzt, git findet keine gemeinsame Grundlage.
- **Kein `cherry-pick` der ganzen Reihe:** Sie enthält zwei fremde Commits samt Rücknahme (siehe unten), und Konflikte kämen mehrfach.
- **Nie die ganze Kern-Fassung kopieren:** Fast jede App hat eigene Kern-Änderungen, die dabei verloren gingen.

## Konflikte

Vorab für alle 54 App-Zweige durchgerechnet (Stand 28.12.): 45 ohne Konflikt, 9 mit.

| App | Datei | Lösung |
|---|---|---|
| Briefklar, MedizinWissen, Rotstift | `Redaction.swift`, `ResultCache.swift` | Paketfassung nehmen. Die App hat dort nur frühere Commits des Pakets. |
| Pendelplan | `ResultCache.swift` | Paketfassung nehmen, gleicher Grund |
| Menüwahl | `PendingScan.swift`, `ScanFlow.swift` | In `PendingScan.swift` Paketfassung. In `ScanFlow.swift` in allen vier Blöcken den Teil unter `=======` behalten (`userDescription` vor `capturedAt`). Nicht die ganze Datei ersetzen: Sonst fehlt die eigene Bezahlseite (`paywallPage`). |
| GainPlate | `CaptureView.swift` | Den Teil unter `=======` ganz löschen: GainPlate hat denselben Block weiter oben schon. Dann die Falle unten, zwei Stellen. |
| Grünteller | `CaptureView.swift`, `ScanFlow.swift` | Von Hand: `focusSquare` der App und `capturedAt`, `userDescription` des Pakets behalten |
| Zeilenweise | `CaptureView.swift` | Von Hand: „Drehen“ der App und die Aufnahmezeit behalten, das alte `finish` ohne `date` löschen |
| Formwerk | `Safety.swift`, `HelpResourcesTests.swift`, `Localizable.strings` in acht Sprachen | Formwerk hat eigene Hilfe-Nummern. Paketfassung nehmen (geprüfte Nummern), doppelte Schlüssel entfernen, dann Nutzung und Tests der App nachziehen. |

Paketfassung nehmen, nur für Dateien, bei denen es oben steht (Beispiel für Briefklar, MedizinWissen und Rotstift; sonst nur die eigene Datei nennen):

```
git checkout --theirs -- Packages/PhotoCore/Sources/PhotoCore/Capture/Redaction.swift Packages/PhotoCore/Sources/PhotoCore/AI/ResultCache.swift
git add Packages/PhotoCore
```

**Falle, die git nicht meldet (GainPlate, Grünteller, Zeilenweise):** Neben den Konflikten bleiben eigene Aufrufe ohne Aufnahmezeit stehen, das baut nicht. Suchen mit:

```
grep -nE '(^|[^.a-zA-Z])(finish|add)\(' Packages/PhotoCore/Sources/PhotoCore/Capture/CaptureView.swift | grep -v date
```

Nach dem Lösen darf die Suche nichts mehr ausgeben. In GainPlate trifft sie genau das Foto aus der Mediathek und „Jetzt auswerten“ neben dem Auslöser (`framedRightControl`).

- Foto aus der Mediathek: `add(image, date: ImagePrep.captureDate(data: data))`
- Foto aus der Kamera: `add(image, depth: depth, date: date)`, mit `let date = CoreClock.now` beim Auslösen wie im Paket
- Abschluss: `finish(shots, depth: depths.first ?? nil, date: dates.first ?? nil)`
- Wird ein Foto entfernt, auch den Eintrag in `dates` entfernen.

## App-Tests anpassen

- **Rotstift**, `SchwaerzungTests.testKnownGapsBelowEmptyFields`: „Lindenweg 12“ unter „Anschrift“ wird jetzt schwarz. `XCTExpectFailure` um diese eine Zeile entfernen, die Prüfung bleibt.
- **Briefklar**, `NachpruefungKernTests.testLetterheadBarsLeaveDeadlinesReadable`: „Datum: 20.11.2026“ neben der Versichertennummer bleibt jetzt lesbar. In der zweiten Erwartung `"Datum: 20.11.2026"` streichen und `Redaction.rects(..., year: 2026)` angeben, sonst hängt der Test am Kalenderjahr. Kommentar darüber anpassen.
- MedizinWissen: Die zwei Wortlisten der Schwärzung gerechnet, keine Änderung nötig.

## Was jede App selbst ergänzt

1. **Datenschutzseite, acht Sprachen (jede App mit KI-Auswertung):** Den Text aus „Datenschutzsatz“ unten einsetzen. Eine ältere Aussage zu 14 Tagen oder zur Sicherung ersetzen, nicht danebenstellen. Der Satz stimmt nur, wenn die App über den Kern löscht:
   - „Alle Daten löschen“ läuft über `CoreSettingsView` oder ruft `core.resetOnboarding()` auf.
   - Eigene Knöpfe zum Zurücknehmen rufen `core.withdrawAIConsent()` auf. `AIConsent.withdraw()` allein leert den Speicher nicht.
   - `PrivacyInfo.xcprivacy` nennt die Geräte-Kennung und den Grund `C617.1` für Datei-Zeitstempel (ABLAUF.md, Regeln 4 und 12).
2. **Apps mit Schwärzung:**
   - „Anschrift“ und die Wörter der anderen Sprachen in die eigenen Feldwörter aufnehmen, wenn Adressen vorkommen. Die Vorgabe des Kerns enthält sie nicht. Briefklar hat sie bisher nicht.
   - Im KI-Rezept (`proxy/src/recipes/<app>.ts`) einen Absatz zu den Balken ergänzen. Briefklar (`letter.ts`) und Rotstift (`correction.ts`) haben ihn schon, MedizinWissen und Autolupe nicht. Vorlage, an die App anpassen:
     `Black bars: the user covers personal data (name, address, date of birth, numbers) with solid black bars on the phone before sending. These bars are intentional. Something under a bar is covered, not missing: never call it missing, wrong, unreadable or suspicious, and never guess what is under it.`
   - Danach `version` im Rezept hochzählen und das Rezept auf den Zweig für den KI-Dienst bringen (ABLAUF.md, „KI-Dienst“). Erst nach dem zentralen Veröffentlichen wirkt es, also vor dem Hochladen der App.
   - Beim Testen ein neues Foto nehmen: Für dasselbe Foto mit denselben Angaben zeigt die App bis zu 14 Tage die alte Antwort, auch nach einer neuen Rezeptfassung.
   - Am Foto: Ein falsch liegender Balken lässt sich wegtippen. Die Rückfrage davor (`confirmRemoval`) ist ab Werk aus.
3. **Aufnahmezeit:** `result.capturedAt` nur als änderbaren Vorschlag zeigen. Ohne Zeitzone im Foto gilt die des iPhones, und Bildschirmfotos nennen ihre eigene Zeit. `nil` heißt: keine Angabe oder mehr als fünf Minuten in der Zukunft (etwa Kamera-Uhr noch auf Sommerzeit); dann die jetzige Zeit vorschlagen. Wer Ergebnisse selbst sichert, gibt sie bei `PendingScan.restored(..., capturedAt:)` mit.
4. **Notiz:** Sicherheitsangaben in `result.userDescription` (Allergie, Schwangerschaft) prüft die App selbst.
5. **Preise:** Eigene Behelfe für Spannen durch `Money.range` ersetzen und in acht Sprachen ansehen.
6. **Hilfe-Nummern:** Vor der Einreichung an den Originalseiten nachsehen; belegt sind sie nur über Suchauszüge.

## Datenschutzsatz

Wortlaut aus Menüwahl, ohne den Teil über Besuche. Knopfnamen und Anrede (du/Sie) an die App anpassen.

- **DE:** Damit dasselbe Foto dasselbe Ergebnis bringt, bleiben die Antworten des KI-Dienstes bis zu 14 Tage auf deinem iPhone, auch was darin über deine Angaben steht. Danach löscht die App sie, sobald du sie wieder öffnest. „Alle Daten löschen“ und das Zurücknehmen der Zustimmung entfernen sie sofort. In die Geräte-Sicherung kommen diese Antworten nicht.
- **EN:** So that the same photo gives the same result, the AI service’s answers stay on your iPhone for up to 14 days, including what they say about your details. After that, the app deletes them the next time you open it. “Delete all data” and withdrawing your consent remove them immediately. These answers are not included in the device backup.
- **FR:** Pour que la même photo donne le même résultat, les réponses du service d’IA restent jusqu’à 14 jours sur ton iPhone, y compris ce qu’elles disent de tes indications. Ensuite, l’app les supprime dès que tu l’ouvres de nouveau. « Supprimer toutes les données » et le retrait de ton accord les effacent immédiatement. Ces réponses ne sont pas incluses dans la sauvegarde de l’appareil.
- **ES:** Para que la misma foto dé el mismo resultado, las respuestas del servicio de IA se conservan hasta 14 días en tu iPhone, también lo que digan sobre tus datos. Después, la app las borra en cuanto vuelves a abrirla. «Borrar todos los datos» y retirar el consentimiento las eliminan de inmediato. Estas respuestas no se incluyen en la copia de seguridad del dispositivo.
- **IT:** Perché la stessa foto dia lo stesso risultato, le risposte del servizio di IA restano fino a 14 giorni sul tuo iPhone, compreso ciò che dicono delle tue indicazioni. Poi l’app le elimina appena la riapri. «Elimina tutti i dati» e la revoca del consenso le rimuovono subito. Queste risposte non finiscono nel backup del dispositivo.
- **PT:** Para que a mesma foto dê o mesmo resultado, as respostas do serviço de IA ficam até 14 dias no teu iPhone, incluindo o que dizem sobre os teus dados. Depois, a app apaga-as assim que a voltas a abrir. «Apagar todos os dados» e retirar o consentimento eliminam-nas de imediato. Estas respostas não entram na cópia de segurança do dispositivo.
- **NL:** Zodat dezelfde foto hetzelfde resultaat geeft, blijven de antwoorden van de AI-dienst tot 14 dagen op je iPhone, ook wat daarin over jouw gegevens staat. Daarna verwijdert de app ze zodra je haar weer opent. ‘Alle gegevens verwijderen’ en het intrekken van je toestemming wissen ze meteen. Deze antwoorden komen niet in de reservekopie van het apparaat.
- **PL:** Aby to samo zdjęcie dawało ten sam wynik, odpowiedzi usługi AI pozostają na twoim iPhonie do 14 dni, także to, co mówią o twoich danych. Potem aplikacja usuwa je, gdy tylko ponownie ją otworzysz. „Usuń wszystkie dane” i wycofanie zgody usuwają je od razu. Te odpowiedzi nie trafiają do kopii zapasowej urządzenia.

## Nicht im Paket, einzeln übernehmen

Beides sind keine Kern-Dateien. Für alle 54 Zweige gerechnet: kein Konflikt.

- `git cherry-pick 41a6a9c07784b4f87d5a54464196a9620f6bf9fe`: `scripts/check_strings.py` überspringt Ordner ohne App. 14 Zweige haben es schon.
- Meldet git „The previous cherry-pick is now empty“ oder „nothing to commit“, hat der Zweig den Commit schon: `git cherry-pick --skip`.
- `git cherry-pick c9bbd5ca49a7079cba3223d93be3e58485fc5a8a`: Der Proxy antwortet auch auf Niederländisch und Polnisch. 12 Zweige haben es schon. Wirksam wird es erst, wenn der Proxy zentral veröffentlicht wird; eine App braucht den Commit dafür nicht.
- Die Querformat-Kamera (d2bebb49e, fd3e1f734) ist bewusst nicht dabei.
