# 27.12., Funktion nach Umbau

Frischer Prüfer, nichts gebaut. Nur Funktion, keine Design-Noten. Quelltext der App, der benutzten Kern-Teile und des Proxy-Rezepts gelesen. Lernplan, Zeitumstellung, Reise, Pausen, Serie, Artikelprüfung und doppelte Wörter unter Linux nachgerechnet (Lernlogik und Models mit kleinem Ersatz für den Kern). Kein iPhone, kein Mac, Test-Sammlung nicht ausgeführt.

| Stand | Commit | Beleg |
|---|---|---|
| Letzter grüner Prüflauf auf dem Zweig | `75dc317fe` (18.12.) | Lauf 50353327105 |
| Letztes TestFlight | 20.12. | Lauf 50629633251, erfolgreich |
| Letzte Testangabe im Commit-Text | `4e479c6ba` (26.12.) | „69 Tests grün“, kein Lauf dazu bei GitHub |
| Heute | `6b0a28c45` | elf Commits später, zwei davon „ungetestet“; 83 Tests im Quelltext, **kein Prüflauf** |

Pfade ohne Ordner liegen unter `Apps/Wortfang/Sources/` oder `Sources/Views/`. „alt“ = `112dfe25d` (18.12.).

**Urteil: noch nicht bestanden.** Kein schwerer Mangel, keine Hauptfunktion verloren. Lernplan, Zeitumstellung, Reise, Serie und Sprachwechsel sind in Ordnung. Offen sind zwei mittlere Mängel, beide vor dem Hochladen zu beheben (N1, N2), und ein Prüflauf zum heutigen Stand.

## 1. Funktionen vorher und heute

| Funktion vor dem Umbau | Heute | Ergebnis |
|---|---|---|
| Foto, Wörter, prüfen, sichern, Tagesrunde, Wörterliste, Startpaket | da | bestanden |
| Suche und Filter „Eigene / Startpaket“ in den Szenen | da, „Alle“ entfällt; die Suche geht über alles | bestanden |
| Merktreppe | als Stapel unter „Ich“ | bestanden |
| Vorschau heute, morgen, Woche | nur noch „Morgen fehlen n“ | Wochenzahl weg, klein |
| Reise und Serie auf „Heute“ | nach „Ich“ verschoben | bestanden |
| „n warten auf Prüfung“ auf „Heute“ | Zahl am Reiter „Wörter“ | bestanden |
| Dauer der Runde auf „Heute“ | weg | klein, ohne Folgen |
| Erinnerung, Datenblatt, Abo, Sprachen | da | bestanden |

## 2. Mängel

### N1, mittel, vor dem Hochladen: Ohne KI-Adresse erscheint ein Beispiel als Ergebnis des eigenen Fotos
- **Ablauf:** Fehlt beim Bau die Adresse, liefert jedes eigene Foto das mitgelieferte italienische Frühstück. Die Schilder (Tasse, Serviette ...) sitzen auf dem fremden Foto. Der Hinweis „Beispiel“ steht erst weiter unten in der Liste (CatchResultView:264). Das Foto kostet eines der 3 Gratis-Fotos. Gesichert wird die Szene als Italienisch (CatchResultView:34); wer eine andere Sprache lernt, sieht sie danach nicht.
- **Ursache:** WortfangApp:29-30 gibt das Beispiel immer mit, nicht nur für Bildschirmfotos. `testflight.yml` warnt bei fehlender Adresse nur und baut weiter.
- **Häufigkeit:** nur in einem Bau ohne Adresse, dort bei jedem Foto. Beim TestFlight vom 20.12. wurde die Warnung nicht ausgegeben, die Adresse war also da.
- **Lösung:** Beispiel nur beim Start für Bildschirmfotos mitgeben, sonst `nil`. Dann meldet der Kern „nicht eingerichtet“ und zählt nichts.
- **Test:** ohne Adresse und ohne Bildschirmfoto-Schalter wirft die Auswertung `notConfigured`; der Gratis-Zähler bleibt gleich.

### N2, mittel, vor dem Hochladen: Grund C617.1 fehlt
- **Ort:** `Resources/PrivacyInfo.xcprivacy` nennt nur CA92.1. Der Kern liest aber Dateizeiten (ResultCache:40, 62-65). Apple kann das beim Hochladen beanstanden.
- **Lösung:** Dateizeiten mit C617.1 eintragen. **Test:** beide Gründe stehen in der gebauten App (Muster `testPrivacyFileNamesBothReasons`).

### Kleine Mängel

| Nr. | Ablauf und Ursache | Lösung und Test |
|---|---|---|
| K1 | Artikel von Hand berichtigt („la problema“ zu „el problema“): Dahinter steht weiter „f.“, im Spickzettel „weiblich“. Nachgerechnet. Das alte Geschlecht geht vor (Lernlogik, `geschlecht(…angabe:)`), beide Änderungsblätter leeren es nicht (CatchResultView:374, WordsView:341). Selten, aber lehrt Falsches | Geschlecht leeren, wenn Artikel oder Wort geändert wird. Test: nach der Änderung `gender.m`, kein „f.“ |
| K2 | Falsche Artikel, bei denen sich die KI sicher ist, kommen ungeprüft in die Runde. Nachgerechnet gelten „der Tasse“, „die Mädchen“ (Einzahl), „la problema“, „la agua“, „de huis“ und „Tasse“ ganz ohne Artikel. Die Prüfung erkennt nur Formfehler wie „il zucchero“ oder „le eau“ (Artikelpruefung) | Angegebenes Geschlecht gegen Artikel vergleichen; Hauptwort ohne Artikel in Artikelsprachen „bitte prüfen“; Mehrzahl mit „las“ zu „la agua“. Test je Paar |
| K3 | Verschiedene Wörter mit gleicher Schreibweise ohne Akzent gelten als eins: polnisch kat/kąt und sad/sąd, spanisch papa/papá, dazu „die Bank“ in zwei Bedeutungen. Das zweite wird nie eigens geübt und erbt den Stand (`Eingabe.schluessel`) | Schlüssel mit Akzenten und Übersetzung; Nachsicht nur beim Tippen. Test: kat/kąt sind zwei Wörter in der Runde |
| K4 | Steht dasselbe Wort in zwei Fotos, löscht „Wörter“ nur eine Kopie; die andere erscheint sofort an derselben Stelle (WortSpeicher:235). Löschen fragt nicht nach | alle Kopien löschen oder „nur in diesem Foto“ anbieten. Test mit zwei Szenen |
| K5 | Die Antwort zählt erst bei „Weiter“ (RoundView, `weiter`). Wer auf der Rückmeldung schließt, verliert sie | sofort beim Antworten werten. Test: Schließen nach falscher Antwort, Wort ist morgen dran |
| K6 | Abbruch nach 7 von 8 neuen Wörtern: „Heute“ zeigt wieder 8, nicht 1. Nachgerechnet. Die Serie zählt den Tag nicht | angefangene Runde für heute merken. Test: danach fehlt 1 |
| K7 | Runden zählen über alle Lernsprachen (WortSpeicher, `roundsToday`): Nach einer Runde Italienisch steht bei Spanisch „Für heute geschafft“, obwohl dort nichts geübt wurde. „Noch eine Runde“ geht | Runde mit Sprache merken; Serie weiter gemeinsam. Test mit zwei Sprachen |
| K8 | Tippen: Ein anderes richtiges Wort mit derselben Übersetzung zählt als falsch, ebenso „luovo“ ohne Apostroph (`Eingabe.stimmt`) | Wörter mit gleicher Übersetzung als „auch richtig“ annehmen; Apostroph weglassen erlauben. Test |
| K9 | Der Kern sendet auch App-Sprache und Land; Datenblatt und Datenschutzseite nennen beides nicht | ergänzen, 8 Sprachen |
| K10 | `docs/wortfang/privacy.html` hat noch einen Platzhalter für Name, Anschrift, E-Mail | braucht die Angaben des Inhabers, vor dem Einreichen |

**Reihenfolge beim Veröffentlichen:** Auf dem Sammelzweig `hebc7k` (`870de4ef4`) liegt das Rezept noch in Fassung 2, die App erwartet Fassung 3. Mit Fassung 2 läuft sie, aber ohne zweite Möglichkeit bei unsicheren Wörtern, ohne Geschlecht („l'uovo“ im Italienischen nur über die Mehrzahl, im Französischen gar nicht) und ohne Größe der Dinge. Also zuerst den Proxy, dann die App. Welche Fassung gerade läuft, wurde nicht abgefragt.

## 3. Schwerpunkte, bestanden

- **Zeitplan:** 1, 3, 7, 14, 30 Tage. Zweimal am selben Abend geübt rückt nur eine Stufe vor. Ein Fehler kostet eine Stufe und kommt morgen wieder. Nachgerechnet; Tests `testCorrectAnswersFollow1_3_7_14_30`, `testExtraPracticeDoesNotMoveThePlan`.
- **Zeitumstellung:** Plan über März und Oktober 2027 nachgerechnet, kein Tag verrutscht.
- **Reise:** Termin bleibt in Tokio, New York, Auckland und Honolulu derselbe Kalendertag (`amOrt`). Nur das Abreisedatum springt in Auckland um einen Tag, weil es als Mittag gespeichert ist; sehr selten, ohne Schaden.
- **Ausgelassene Tage:** Nach zwei Monaten Pause mit 40 fälligen Wörtern: 12 in der Runde, keine neuen, der Rest steht als wartend da. Nichts geht verloren.
- **Serie:** ein freier Tag je Kalenderwoche trägt, zwei Lücken in einer Woche reißen sie; ein offener Tag heute zählt nicht als Lücke. Runde um 23:58 zählt für den Anfangstag.
- **Unsichere Erkennung:** mittel, niedrig und unbekannt werden „bitte prüfen“ und kommen erst nach dem OK in die Runde; zweite Möglichkeit zur Wahl (Models, `brauchtPruefung`).
- **Startpaket:** Artikel und Mehrzahl aller 72 Wörter in 8 Sprachen gelesen, kein Fehler gefunden, keine Dopplung.
- **Aussprache:** feste Stimme je Sprache, auf dem Gerät; falsches Verstehen zählt nie als Fehler.
- **Doppelte Wörter:** gemeinsamer Lernstand, einmal in der Runde (Rest K3, K4).
- **Wechsel der Lernsprache:** Szenen und Stand jeder Sprache bleiben (Rest K7).
- **Erinnerungen:** 14 Einzeltermine, heute keine, wenn schon geübt; danach Schluss, und das wird gesagt. Test-Ende zwei Tage vorher.
- **Gratis-Grenze:** 3 Fotos insgesamt und das ganze Startpaket, so steht es auch im Text. Fehler, unbrauchbare und schon ausgewertete Fotos kosten nichts.
- **Ohne Netz:** eigene Meldung mit „Noch einmal“, nichts verbraucht; Üben geht weiter.
- **Alte Daten** der TestFlight-Fassung bleiben lesbar; eine unlesbare Datei wird beiseitegelegt, nicht überschrieben.

## 4. Tests, Sprachen, Datenschutz

- Tests: alt 31, heute 83. Vier alte Namen sind weg, für jeden gibt es einen neuen zum selben Thema; der Vorschau-Test entfiel mit der Wochenvorschau. Geänderte gleichnamige Tests verglichen: an neue Regeln angepasst, keine Abschwächung gefunden.
- Es fehlen Tests zu N1, N2 und K1 bis K8.
- `check_strings.py`: „Übersetzungen OK“ in 8 Sprachen. Die Hinweise „unbenutzt“ zu Wortfang betreffen zumeist zusammengesetzte Schlüssel.
- Lernwörter, Fotos und Stand bleiben auf dem iPhone. Verschickt werden Foto, Sprachen, Niveau und eine zufällige Kennung, dazu K9.

## 5. Nicht prüfbar

- Bau und Test-Sammlung des heutigen Standes (kein Lauf).
- Güte der KI bei echten Fotos, vor allem Artikel und Geschlecht: KI ungeprüft.
- Stimmen, Spracherkennung, Mitteilungen und Kauf (nur auf dem iPhone).
- Wartet auf Fotos: Ergebnis mit unsicherem Wort, „Heute“ nach geschaffter Runde, Fehlerseite ohne Netz.
