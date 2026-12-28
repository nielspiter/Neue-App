# Nachprüfung Wandklar (Anzeigename Murento)

## 27.12., Funktion nach Umbau

Frischer Prüfer, nichts gebaut. Nur Funktion, keine Design-Noten. Pfade ohne Zusatz liegen unter `Apps/Wandklar/Sources`.

| Stand | Commit | Beleg |
|---|---|---|
| geprüft | `f82da6519`, Zweig `claude/wandklar-leitbild` | `git ls-remote`; Arbeitsbaum auf genau diesem Commit |
| Vergleich (letzter grüner Prüflauf der App) | `467024f66`, 22.12. | Lauf 51016611839 |
| Mac-Lauf zum geprüften Stand | **keiner** | Lauf vom 23.12. (`d3fd67e8`) beim App-Bau abgebrochen. „73 Tests grün“ steht nur im Commit-Text von `da2d2ae11` (26.12.); danach kamen noch Änderungen an Code und Tests |

**Wie geprüft:** App-Code, Tests, deutsche Texte und die Anweisung an die KI gelesen, die Sicherheits- und Brieftexte in allen 8 Sprachen. Den Ursachen-Check habe ich als Nachbau in Python durchgerechnet (alle 19.683 Antwort-Kombinationen, drei Ausgangslagen). Die App selbst lief nicht.

**Urteil: noch nicht bestanden.** Die Schutzregeln am Foto-Ergebnis sind gut. Aber der Ursachen-Check ändert sie nicht (N2): Die App nennt ein Leck als Ursache, rät „Fachleute holen“ und zeigt an derselben Stelle weiter die Anleitung zum Selbst-Entfernen. In Bauten ohne Dienst-Adresse bekommt jedes eigene Foto ein erfundenes Ergebnis (N1).

## 1. Schwerpunkte

| Punkt | Ergebnis | Beleg |
|---|---|---|
| Keine Diagnose als Tatsache | bestanden | Schimmel nur als Verdacht, Grenzen des Fotos genannt, Vorbehalt im Brief; 8 Sprachen; `testStatementNamesFindingAndUrgency` |
| Keine falsche Entwarnung am Foto-Ergebnis | bestanden | Fläche, Tiefe, unsicheres Foto, empfindliche Personen, unbeantworteter Haushalt und früheres Foto sperren die Anleitung (Rules:38-68); `testEitherMoldSignalCounts`, `testEarlierPhotoKeepsProfessionals`, `testCrackIsNeverAnAllClear`, `testActSoonNeverAdvisesRemoval` |
| Keine falsche Entwarnung danach | **nicht bestanden** | N2, N3, N4 |
| Fragen führen immer zu sinnvollem Ergebnis | **teilweise** | Mit KI-Ursachen in keiner Kombination leer. Die Folge fehlt aber (N2) |
| Haushaltsfrage | bestanden | Antwort nötig, „Nichts davon“ schließt andere aus; `testNoneExcludesOtherHouseholdAnswers` |
| Fotoreihe, gleiche Stelle | bestanden | Vorlage des letzten Fotos in der Kamera; Umrisse nur bei gleichem Bildformat verglichen; die alte Fläche geht nicht an die KI |
| Vergleich, richtige Daten | **nicht bestanden** | N3 (langsames Wachstum), N5 (Datum alter Fotos) |
| Mängelanzeige: nichts Erfundenes | bestanden bis auf N5 | keine Paragrafen, „Muster, keine Rechtsberatung“, keine Aussage über Lüften oder Schuld, Wachstum nur aus Messung oder Umriss; `testLetterSubjectAndPhotoCount` |
| Rechtslage je Land | bestanden mit Einschränkung | Keine Landesregeln behauptet, das Umweltbundesamt überall als deutsche Behörde benannt. Rechtsprüfung laut SOLL.md:36 noch offen |
| Entfernen-Anleitung ungefährlich | bestanden mit K1 | Sätze zu Brandgefahr, Personen, Mischen und Material stehen immer darüber (Rules:71) |
| Erinnerungen | bestanden im Code | 18 Uhr und drei Tage später, nur mit Erlaubnis, gelöscht bei erledigt oder gelöscht, Antippen öffnet die Stelle; `ReminderTests` |
| Gratis-Grenzen | **teilweise** | Nachkontrollen frei, unbrauchbare Fotos zählen nicht. Nachgefordertes Foto zählt (N7) |
| Ohne Netz | **nicht bestanden** | Klare Meldung, zählt nicht, aber das Foto ist weg (N6) |
| Ohne KI-Adresse | **nicht bestanden** | N1 |
| Ohne Zustimmung | bestanden | kein Versand |
| 8 Sprachen | bestanden | `check_strings.py`: „Übersetzungen OK“, je 547 Zeilen |
| C617.1 | **nicht bestanden** | N10 |
| Datenblatt | bestanden bis auf K2 | |

## 2. Funktionen vorher und heute

| Funktion | Heute |
|---|---|
| Foto, Befund, Stelle speichern, Nachkontrolle, Vergleich, Umriss, Maß eingeben | da |
| Ursachen-Check, Mängelanzeige als Text und PDF, Rückfragen | da |
| Lüften, Messwerte, Erinnerungen, Sprache wählen, Daten löschen | da |
| Stelle wieder öffnen, einzelnes Foto löschen, gesicherter Entwurf | neu dazu |
| Knopf „Ohne Raum fotografieren“ | entfällt; der Raum wird beim Speichern gewählt |

**Verlorene Funktionen: keine mit Folgen gefunden** (gelesen, nicht bedient).

## 3. Neue Mängel

### N1, schwer: Erfundenes Ergebnis auf dem eigenen Foto, wenn die Dienst-Adresse fehlt
- **Häufigkeit:** nur in Bauten ohne Adresse (`Config/Base.xcconfig:4` ist leer, `testflight.yml:59` trägt sie ein), dort bei jedem Foto. Mit Adresse nie.
- **Ablauf:** eigenes Foto → „Graugrüne Flecken hinter dem Kleiderschrank“, bei „Nichts davon“ sogar „Klein genug zum Selbst-Entfernen“. Einziger Hinweis ist „Beispiel-Ergebnis“ (FindingResultView:216). Speichern und Mängelanzeige gehen trotzdem, und eine Gratis-Auswertung wird verbraucht. Der Beispielinhalt ist nur deutsch.
- **Ursache:** WandklarApp:24 gibt dem Kern immer ein Beispiel mit; AnalysisClient:111-116 liefert es dann. Bekannter Fund (ABLAUF.md, „Schon gefunden“), hier nicht umgesetzt.
- **Lösung:** Beispiel nur für Bildschirmfotos mitgeben, sonst „Zurzeit nicht möglich, nichts verschickt, nicht gezählt“.
- **Test:** ohne Adresse kommt der Fehler, nichts ist gespeichert, der Zähler bleibt gleich.

### N2, schwer: Der Ursachen-Check ändert die Sicherheitsregel nicht
- **Häufigkeit:** im Alltag gut möglich, etwa Fleck unter Bad oder Dach.
- **Ablauf:** kleine Stelle, Ergebnis „Klein genug zum Selbst-Entfernen“. Im Ursachen-Check Ja bei „nach Regen“, „Bad oder Dach darüber“ und „auch im Sommer“. Gerechnet mit den Beispiel-Ursachen (Lüften 50, Kältebrücke 35, Leck 15): Leck vorn mit 50 %. Die Ursachen-Seite sagt „Fachleute holen“, Stelle und Fahrplan sagen weiter „Klein genug zum Selbst-Entfernen“, der Schritt „Fachleute“ fehlt.
- **Umfang:** Bei dieser Ausgangslage steht in 3.215 von 19.683 Kombinationen Leck oder aufsteigende Feuchte vorn, in 1.577 davon mit mindestens 40 %, der eigenen Grenze der App.
- **Ursache:** Rules:49-50 sieht nur die Ursachen der KI, nicht `spot.rankedCauses` (Models:287, SpotDetailView:10-15). APP.md:53-54 verspricht das Selbst-Entfernen nur „ohne Hinweis auf Leck oder aufsteigende Feuchte“.
- **Lösung:** die Ursachen nach den Antworten in die Regel geben, für Stelle, Fahrplan und Befund.
- **Test:** genau diese drei Antworten → Fachleute nötig, keine Anleitung; ebenso „unten an der Wand, weißer Rand“ mit genug Gewicht.

### N3, mittel: Langsames Wachstum fällt nie auf
- **Häufigkeit:** der Normalfall bei Schimmel, sobald jemand regelmäßig fotografiert.
- **Ablauf:** Umriss-Radius 0,100 → 0,115 → 0,130 → 0,150. Jeder Schritt ist nur 1,3-fach, zusammen 2,25-fach. Start, Verlauf und Fahrplan bleiben ruhig und bieten „Stelle abschließen“ an, während der Brief „wirkt größer“ schreibt.
- **Ursache:** `trend` und `trendLine` (Models:233, 249) vergleichen nur mit dem vorletzten Foto, gemeldet wird ab 1,5-fach (Rules, `outlineFactor`). Nur der Brief nutzt `trendSinceFirst` (Models:256).
- **Lösung:** zusätzlich mit dem ersten Foto vergleichen, das strengere Ergebnis gilt.
- **Test:** diese Reihe → „wächst“, Abschließen wird nicht angeboten.

### N4, mittel: Wiederkehrender Schimmel wird wie neuer behandelt
- **Häufigkeit:** häufig, weil Schimmel ohne behobene Ursache oft wiederkommt.
- **Ablauf:** Die App sagt selbst „Kommt die Stelle wieder, hol eine Fachfirma“. Nach „erledigt“ und „Wieder öffnen“ steht erneut „Klein genug zum Selbst-Entfernen“. Von „weg“ auf 500 cm² heißt es „Noch kein Vergleich möglich“.
- **Ursache:** `reopen()` (Models:267) merkt sich nichts; Vorwert 0 ergibt `.unknown` (Rules, `compare`).
- **Lösung:** Wiederkehr merken, „Wieder da“ anzeigen, Fachleute nötig.
- **Test:** 0 → 500 cm² und erledigt → wieder offen mit neuem Foto.

### N5, mittel: Alte Fotos aus der Mediathek bekommen das heutige Datum
- **Häufigkeit:** gelegentlich, aber gerade dann, wenn jemand Beweise sammelt.
- **Ablauf:** Foto vom Oktober auswählen → Verlauf, Brief („Mein Foto der Stelle ist vom …“) und PDF nennen den heutigen Tag. Als Beweis falsch, und das alte Foto gilt als das neueste.
- **Ursache:** FindingResultView:444 setzt kein Aufnahmedatum; HomeView:50 liest es beim Laden nicht aus.
- **Lösung:** Aufnahmedatum auf dem Gerät lesen, zeigen und ändern lassen; fehlt es, danach fragen. Verlauf danach ordnen.
- **Test:** Bild mit Datum → Verlauf und Brief nennen es; Bild ohne Datum → Frage.

### N6, mittel: Ohne Netz oder bei pausiertem Dienst ist das Kontrollfoto verloren
- **Häufigkeit:** im Keller häufig; zurzeit immer, solange der Dienst pausiert.
- **Ablauf:** Nachkontrolle fotografieren, keine Verbindung → nur „Noch einmal“ oder schließen. Beim Schließen ist das Foto weg, die Reihe hat eine Lücke.
- **Ursache:** RootView:73-91 nutzt die Auffangwege des Kerns (`onFailure`, `fallback`) nicht.
- **Lösung:** „Foto ohne Auswertung zur Stelle legen“, Auswertung später nachholen.
- **Test:** Netzfehler bei Nachkontrolle → Foto mit Datum in der Stelle, Zähler gleich.

### N7, mittel: Das nachgeforderte Foto kostet eine weitere Gratis-Auswertung
- **Häufigkeit:** immer, wenn die KI ein weiteres Foto erbittet und jemand ohne Abo folgt.
- **Ablauf:** „Neu fotografieren mit diesem Foto“ zählt voll. Nach der dritten Auswertung führt derselbe Knopf auf die Bezahlseite; wer sie schließt, verliert den ungespeicherten Befund ohne Rückfrage.
- **Ursache:** FindingResultView:288 startet eine normale neue Auswertung. LEITBILD.md:75 verspricht „dieser Versuch zählt nicht“, die Bezahlseite „3 neue Stellen“.
- **Lösung:** ein Folgefoto je Befund frei, Befund bis zum neuen Ergebnis behalten.
- **Test:** Folgefoto lässt den Zähler gleich; bei 3 von 3 keine Bezahlseite.

### N8, mittel: Antwort auf Rückfragen kann der App widersprechen
- **Häufigkeit:** gelegentlich; die Frage „Kann ich das gefahrlos selbst entfernen, und womit?“ ist der erste Vorschlag.
- **Ablauf:** Die App sagt „Nicht selbst entfernen“ wegen eigener Regeln: geschätzte Fläche ab 3.600 cm², selbst gemessene Größe, früheres Foto, unbeantworteter Haushalt. Die KI erfährt das nicht und kann darunter das Entfernen beschreiben. Nicht mit echter KI geprüft.
- **Lösung:** bei gesperrter Anleitung den Vorschlag ausblenden und die Entscheidung mitsenden (Datenblatt ergänzen).
- **Test:** gesperrter Befund → Vorschlag fehlt, Anfrage enthält die Entscheidung.

### N9, mittel: Das PDF staucht Hochkant-Fotos
- **Häufigkeit:** bei fast jedem Hochkant-Foto.
- **Ablauf:** Breite 233,6, Höhe höchstens 260 Punkte. Ein 3:4-Foto wird auf 83 % der Höhe gestaucht, 2:3 auf 74 %. Als Beweisfoto ist es damit verzerrt. Bei gemischten Formaten kann sich die nächste Zeile überlappen, weil nur das letzte Foto der Zeile die Höhe bestimmt.
- **Ursache:** DefectPDF:63-70. **Lösung:** Breite mitverkleinern, höchstes Foto der Zeile zählt.
- **Test:** Seitenverhältnis im PDF gleich dem Foto; Reihe aus hoch und quer ohne Überlappung.

### N10, mittel, vor dem Hochladen Pflicht: C617.1 fehlt
- `Resources/PrivacyInfo.xcprivacy` nennt nur CA92.1. Der Kern liest Dateizeiten (`AI/ResultCache.swift:40-41, 62-65`). Nutzer merken nichts, Apple kann das Hochladen ablehnen.
- **Lösung:** Gruppe Datei-Zeitstempel mit C617.1 ergänzen. **Test:** Datei auf beide Angaben prüfen.

### N11, mittel, vor der Veröffentlichung: Sichere KI-Anweisung liegt nur auf dem App-Zweig
- Der Sammelzweig (`870de4ef4`) hat noch die alte `proxy/src/recipes/mold.ts`. Dort fehlen die Regel „bei Fachleuten nie Entfernen beschreiben“ und das Verbot der Gesundheits-Entwarnung. Außerdem rät die alte Fassung, die Stelle zur Unterscheidung zu berühren und daran zu riechen.
- **Folge:** Würde der Dienst vom Sammelzweig veröffentlicht, kämen diese Sätze in die App; die Schutzregeln fangen „Heute tun“ und „Woran erkennst du es“ nicht ab. Welche Fassung heute läuft, war nicht feststellbar.
- **Lösung:** Anweisung vor der Freigabe übernehmen und veröffentlichen. **Test:** Proxy-Test, der diese Sätze verlangt.

### Kleine Mängel

| Nr. | Häufigkeit | Was | Lösung und Test |
|---|---|---|---|
| K1 | bei jeder Anleitung | FFP2-Maske, Handschuhe und Brille stehen nicht in den festen Sicherheitssätzen, nur im Text der KI | festen Satz ergänzen; `removalSafetyNotes` prüfen |
| K2 | immer | Datenblatt nennt das mitgeschickte Feld `services` nicht; `DataSheetTests` sieht es nicht | Zeile ergänzen, Test mit echtem Client-Aufbau |
| K3 | gelegentlich | „Beobachten“ neben „Fachfirma holen“ (Tiefe im Material oder 3.600 bis 4.999 cm²); „Jetzt handeln“ neben „weiter beobachten“ bei Feuchtefleck | Dringlichkeit bei Fachleuten mindestens „Bald handeln“; Test je Fall |
| K4 | selten, dann wichtig | Wasserschaden in der Mietwohnung: nur „schriftlich informieren“, kein Rat zu sofortigem Anruf, Notdienst oder Strom; kürzeste Frist 7 Tage, Vorgabe 14 | „Sofort anrufen, dann schreiben“; Test bei Wasserschaden |
| K5 | gelegentlich | Brief nur in der App-Sprache; nach Sprachwechsel bleibt die KI-Beschreibung in der alten Sprache | Briefsprache wählbar, Hinweis bei Mischung |
| K6 | gelegentlich | PDF lässt sich mit Platzhaltern wie „[Straße …]“ ohne Warnung teilen; kein Feld für den Empfänger | vor dem Teilen warnen, Feld ergänzen |
| K7 | gelegentlich | Beim Speichern ist „Schlafzimmer“ vorgewählt und steht dann im Brief | ohne Vorauswahl |
| K8 | gelegentlich | Gesicherter Briefentwurf behält die alte Foto-Anzahl | Anzahl beim Öffnen neu setzen |
| K9 | gelegentlich | Warnung „Fachleute“ bleibt nach erledigtem Schritt; „Wieder öffnen“ behält das alte Datum der Meldung an die Vermietung | beides nachziehen |
| K10 | sehr selten | Ohne KI-Ursachen zählt eine einzige Ja-Antwort als „wahrscheinlich“; 744 von 19.683 Kombinationen ergeben eine leere Liste | Satz „Noch keine Ursache erkennbar“ |
| K11 | selten | „Fachfirma verlangen“ gegenüber der Vermietung klingt nach festem Anspruch | mit der Rechtsprüfung klären |

## 4. Tests

- **Abgeschwächt oder entfernt? Nein.** Seit `467024f66` kam eine größere Zahl neuer Tests dazu, heute sind es 77. `testGermanIsFormal` heißt jetzt `testGermanIsInformal`, passend zum Wechsel auf „du“; die übrigen Änderungen sind Umbenennungen und ergänzte Prüfungen.
- **Lücke:** Kein Test deckt N1 bis N11 ab.

## 5. Nicht prüfbar, wartet auf Mac, iPhone oder Fotos

- **Mac:** ob der geprüfte Stand übersetzt und alle 77 Tests grün sind.
- **KI:** echte Antworten, weil der Dienst pausiert (OpenAI-Guthaben leer). Vor allem N8 und die Sicherheitssätze in 8 Sprachen.
- **iPhone:** Kamera mit Vorlage des letzten Fotos, Mitteilungen, Kauf mit Apple-Testkonto.
- **Wartet auf Fotos:** Befund, Stelle mit Vergleich, Mängelanzeige und PDF mit Hoch- und Querfotos, große Schrift.

## 28.12., Funktion nach Lauf 1

Frischer Prüfer, nichts gebaut. Geprüft: `f8dd318ea3ea71677d7f6238894ab81275e055d8` (Zweig `claude/wandklar-leitbild`) gegen `f82da6519`. Pfade liegen unter `Apps/Wandklar/Sources`.

**Wie geprüft:** Unterschied zum alten Stand gelesen, dazu Oberfläche, Tests, Ablauf des Kerns und KI-Anweisung. Die Regeln habe ich unter Linux übersetzt und mit eigenen Fällen gerechnet. Die 62 Tests des Bauers, die ohne iPhone-Teile laufen, sind auch hier grün. Die App selbst lief nicht.

**Urteil: noch nicht bestanden.** Von N1 bis N10 sind neun Punkte behoben. N2 ist es nur teilweise: Es bleiben zwei mittlere Mängel in `RemovalDecision` (P1, P2). Schwere Mängel habe ich nicht gefunden.

**Xcode: noch kein Ergebnis.** Lauf 52193826574 stand am 28.12. um 00:47 UTC nach rund 30 Minuten noch beim Schritt „XcodeGen installieren“, also vor dem Übersetzen. Beim Lesen der Oberfläche fielen mir keine Typ- oder Übersetzungsfehler auf; das ersetzt den Bau nicht. Die Tests, die ein iPhone brauchen (N1, N7, Datum aus dem Foto, Datenblatt), sind damit nirgends belegt gelaufen.

### Mängel vom 27.12.

| Nr. | Ergebnis | Beleg |
|---|---|---|
| N1 Beispiel als eigener Befund | behoben | Beispiel nur im Debug-Bau mit zwei Startargumenten (DemoData:58-64). Sonst wirft der Kern „nicht eingerichtet“, bevor etwas gezählt wird (AnalysisClient, ScanFlow `analyze`) |
| N2 Entscheidung zum Selbst-Entfernen | **teilweise** | Antworten wirken jetzt auf Befund, Stelle und Fahrplan. Lücken: P1, P2 |
| N3 Langsames Wachstum | behoben | Vergleich auch mit dem ersten Foto, kein Abschließen bei Wachstum; `testSlowGrowthIsNoticed` |
| N4 Wiederkehr | behoben, mit P3 und P4 | 0 → 500 und „erledigt“ → neues Foto ergeben „Fachleute“ |
| N5 Datum alter Fotos | behoben | aus dem Foto gelesen oder erfragt; der Verlauf ordnet danach; ein nachgereichtes großes altes Foto sperrt die Anleitung (gerechnet) |
| N6 Foto ohne Netz | behoben, Rest siehe unten | Schließen der Fehlerseite führt zu „Foto behalten“; Nachholen trägt in dasselbe Foto ein |
| N7 Folgefoto | behoben | frei, ohne Bezahlseite; der alte Befund bleibt darunter offen |
| N8 Rückfrage | behoben im Code | Vorschlag fehlt, die Entscheidung geht mit (188 Zeichen), der Satz der App steht vor der Antwort. Echte KI-Antworten nicht prüfbar |
| N9 PDF | behoben | Seitenverhältnis bleibt, das höchste Foto der Zeile zählt |
| N10 C617.1 | behoben | in `Resources/PrivacyInfo.xcprivacy` |
| N11 KI-Anweisung | offen, bekannt | vor der Veröffentlichung übernehmen |
| K1 bis K11 | behoben; K3, K4 und K9 mit Lücke | siehe P1 und P5 |

### Eigene Rechenfälle zu `RemovalDecision`

Ausgangslage ohne weitere Angabe: Beispiel-Befund, niemand empfindlich.

| Fall | Ergebnis |
|---|---|
| 50 bis 3.500 cm² geschätzt | selbst entfernen möglich |
| ab 3.560 cm² geschätzt, ab 5.000 cm² gemessen | Fachleute |
| 4.999 cm² gemessen | selbst entfernen möglich |
| empfindliche Menschen | Fachleute |
| Haushaltsfrage offen | keine Anleitung |
| nur „nach Regen“ oder nur „unten, weißer Rand“ | Fachleute |
| jede andere einzelne Ja-Antwort, auch „Bad darüber“ | selbst entfernen möglich |
| Schrank an der Außenwand, nasse Fenster, Wäsche, Bad darüber, auch im Sommer | kein Wasser-Hinweis, also nicht übervorsichtig |
| Keller: Lüften 45, Leck 25, Feuchte von unten 20 | Fachleute |
| **danach Rückfrage, Folgefoto oder Kontrollfoto mit 50/20/15** | **selbst entfernen (P2)** |
| **Fachleute abgehakt, dann Wasserschaden mit „Jetzt handeln“** | **„Fachleute waren da“ (P1)** |

### Neue Mängel

**P1, mittel: Nach dem Haken bei „Fachleute“ geht ein neuer, schlimmerer Befund unter**
- **Häufigkeit:** gelegentlich. Weiter fotografieren nach dem Besuch ist genau das, was die App rät.
- **Ablauf:** Haken gesetzt, neues Foto zeigt Wasserschaden mit „Jetzt handeln“ (gerechnet: 400 → 450 cm² und 3.800 → 6.500 cm²). Der nächste Schritt lautet „Fachleute waren da. Beobachte weiter“, ohne rote Fläche. In „Heute tun“ fehlen Wasser abdrehen, Strom, Notdienst und der Anruf bei der Vermietung; der Knopf zur Mängelanzeige unter der Warnung fehlt auch. Eine Anleitung zum Entfernen erscheint nicht.
- **Ursache:** Der Haken fällt nur bei Wachstum oder Wiederkehr (SpotStore:38-43, Models `growsAgain`). RemovalDecision:46 fragt nicht, ob der neue Befund einen neuen Grund nennt.
- **Lösung:** Der Haken gilt nur für den Stand beim Abhaken. Kommt danach ein neuer Grund dazu (Wasserschaden, „Jetzt handeln“, tief im Material, über der Grenze, Antwort mit Wasser-Hinweis), stehen Fachleute neu an.
- **Test:** 400 cm², Haken, dann Wasserschaden 450 cm² mit „Jetzt handeln“ → Warnung, „Heute tun“ beginnt mit Wasser und Strom. Gegenprobe: gleicher Befund wie beim Haken → „Fachleute waren da“ bleibt.

**P2, mittel: Ein Wasser-Hinweis aus dem Foto geht mit der nächsten Auswertung verloren**
- **Häufigkeit:** gelegentlich, vor allem im Keller oder Erdgeschoss, wenn die KI mehrere Ursachen nennt.
- **Ablauf:** Befund „Fachleute, mögliches Leck oder Feuchte von unten“. Rückfrage zu denselben Fotos, die KI gewichtet etwas anders → „Klein genug zum Selbst-Entfernen“ samt Anleitung. Ebenso beim Folgefoto und beim nächsten Kontrollfoto. Der Bericht sagt „Eine Rückfrage macht den Befund nie milder“; das ist damit widerlegt.
- **Ursache:** RemovalDecision:38 prüft Wasser nur am neuesten Befund. `earlierNeedsProfessional` und `stricter` nutzen die alte Regel (eine Ursache allein ab 40).
- **Nebenbei:** Auch „Nein“ bei „nach Regen“ hebt den Hinweis des Fotos auf (gerechnet mit dem Keller-Fall und mit Leck 38). Das widerspricht dem Satz „keine lockert sie“ (RemovalDecision:4).
- **Lösung:** Wasser-Hinweis jedes Fotos zuerst ohne Antworten prüfen, für alle früheren Befunde und in `stricter`. Antworten dürfen nur verschärfen.
- **Test:** 45/25/20, danach 50/20/15 als Rückfrage, Folgefoto und Kontrollfoto → immer Fachleute; dazu „Nein“ bei „nach Regen“.

| Nr. | Schwere, Häufigkeit | Was | Lösung und Test |
|---|---|---|---|
| P3 | klein, selten | „Wieder öffnen“ allein gilt als Wiederkehr, etwa nach versehentlichem Abschließen. Schritte und Meldedatum sind weg, der Brief schreibt „ist wieder aufgetreten“, zurücknehmen geht nicht. Dasselbe behauptet der Brief, wenn schon das erste Foto die Fläche 0 hatte | Beim Öffnen fragen „Ist die Stelle wieder da?“; Wiederkehr nur, wenn vorher etwas zu sehen war. Test für beide Fälle |
| P4 | klein, selten | 400 → 0 → 900 cm² zählt als Wachstum, nicht als Wiederkehr. Fachleute stehen an, aber Meldung und erledigte Schritte bleiben abgehakt | Wiederkehr vor Wachstum prüfen; Test mit dieser Reihe |
| P5 | klein, gelegentlich | Nach Wachstum fällt der Haken „Fachleute“ bei jedem neuen Foto ohne Kringel, auch wenn die Fläche gleich blieb (300 → 900, Haken, 900) | bei Schätzungen mit dem Foto beim Haken vergleichen; Test mit dieser Reihe |
| P6 | klein, selten | Beim Nachholen einer Auswertung ein Folgefoto gespeichert: Das erste Foto bleibt „noch nicht ausgewertet“ | ersten Befund mit eintragen; Test |
| P7 | klein, gelegentlich | „An einem anderen Tag“ trägt heute ein und lässt sich sofort bestätigen | erst nach Wahl eines Tages freigeben; Test |

### Die beiden Lücken des Bauers

| Lücke | Schwere | Begründung |
|---|---|---|
| Foto weg, wenn die App vor „Foto speichern“ endet | klein | Nur wenn iOS die App in diesen Minuten beendet. Normales Schließen fragt nach. Ein neues Foto ist meist möglich, die Stelle bleibt. Trotzdem günstig zu schließen: beim Scheitern sofort als Entwurf ablegen |
| Folgefoto ohne Netz nicht behalten | klein | Der erste Befund bleibt offen, „Noch einmal“ geht, und das freie Foto gilt erst mit einem brauchbaren Ergebnis als verbraucht |

### Tests und Umstieg alter Daten

- **Geänderte alte Tests: berechtigt, nicht abgeschwächt.** Fünf statt vier Sicherheitssätze folgt aus K1 und bleibt ein genauer Vergleich. Die zwei neuen Felder in `DataSheetTests` stehen im Datenblatt und in der Datenschutzseite; der Aufbau entspricht jetzt der App. Kein alter Test wurde entfernt.
- **Lücken der neuen Tests:** `testEveryCombinationOfAnswersGivesOneDecision` rechnet dieselbe Formel wie die App und deckt nur einen einzelnen Befund ab. `testSecondOpinionNeverLoosens` prüft nur Fläche und Tiefe, nicht die Ursachen. Darum blieb P2 unbemerkt.
- **Alte Daten: in Ordnung, gelesen und teils gerechnet.** Neue Felder sind freiwillig oder haben einen Startwert, ein alter Befund ohne sie wird gelesen. Alte Fotos gelten als „Datum nicht bestätigt“. Mit einer echten alten Datenbank nicht geprüft.
- `check_strings.py`: „Übersetzungen OK“.

### Nicht prüfbar

- echte KI-Antworten, Kamera, Datum aus echten iPhone-Fotos, Mitteilungen, Kauf
- Güte der neuen Übersetzungen
- **Wartet auf Fotos:** Der Fotolauf 52193953875 ist abgebrochen, weil der Rechner GitHub nicht erreichte (kein Fehler der App). Er muss neu gestartet werden.

## 28.12., Funktion nach Lauf 2

Geprüft: `0622c2d85fcbf6b150e45a3ce86ac0b9a195f549` gegen `f8dd318ea3ea71677d7f6238894ab81275e055d8`, nur die Änderungen.
Grundlage: Code gelesen, Logik unter Linux übersetzt (77 vorhandene Tests, 0 Fehler), dazu eigene Fälle und 1.500 eigene Zufallsverläufe mit 18.000 Schritten. Die Oberfläche ist nur gelesen.

**Urteil: P1 und P2 sind im Kern behoben. Kein schwerer Mangel, ein neuer mittlerer (W1): Eine falsche Antwort lässt sich nicht berichtigen, ohne etwas Unwahres zu bestätigen.**

### Je Punkt

| Punkt | Ergebnis | Beleg |
|---|---|---|
| P1 Haken „Fachleute“ | bestanden, eine kleine Lücke (W2) | Neuer Grund, erneuter Wasserschaden im einzelnen Foto und Wachstum bringen die Warnung zurück (Models `visitHolds`) |
| P2 Wasser-Hinweis | bestanden | In 18.000 Schritten verschwand kein Grund ohne „Ursache ist behoben“, und nie kam „selbst entfernen“ nach einem ernsten Grund. Gemischt waren Fotos, Rückfragen, Folgefotos, alte und nachgeholte Fotos, Antworten, Haken und Öffnen aus Versehen. Einzige Abweichung in einem Gegenlauf: Gleichstand der Ursachen unter 40 %, den die App nicht als Wasser wertet |
| P3 Wieder öffnen | bestanden | „Nein, versehentlich abgeschlossen“ ändert keinen Grund (Zufallsverläufe) |
| P4, P5 | bestanden | 400 → 0 → 300 ist „wieder da“; der Haken wird ab dem Foto beim Besuch verglichen |
| P6, P7 | bestanden, gelesen | SpotStore:23-28; PhotoDateViews:32. Bedienung nicht geprüft |
| Lücke a, Foto als Datei | bestanden, gelesen | Ablage beim Scheitern, Angebot beim Start (RootView:89-99), das Blatt lässt sich nicht wegwischen, „Alle Daten löschen“ entfernt die Datei |
| Lücke b, Folgefoto ohne Netz | bestanden, gelesen | FindingResultView:491 |

### Neue Mängel

**W1, mittel: Ein versehentliches „Ja“ lässt sich nicht berichtigen**
- **Häufigkeit:** gelegentlich. Neun Fragen am Stück; „nach Regen“ und „unten an der Wand“ genügen je allein.
- **Ablauf (gerechnet):** Stelle mit „selbst entfernen“, „Ja“ bei „nach Regen“ gespeichert → Fachleute. Danach auf „Nein“ geändert, Antwort gelöscht oder neues Foto → weiter Fachleute mit „Foto oder Antworten deuten auf ein mögliches Leck“, obwohl weder Foto noch Antworten das noch tun.
- **Finden:** Vor dem Speichern lässt sich jede Antwort frei ändern. Danach steht der Knopf direkt unter „Antworten ändern“ und ist auffindbar.
- **Wortlaut:** passt nicht zum Versehen. Die Rückfrage verlangt „nur, wenn das Leck oder die Feuchte gefunden und behoben ist“. Wer ehrlich ist, bricht ab und bleibt bei der Fachfirma. Wer bestätigt, liest danach „Ursache behoben, von dir angegeben am …“. Das ist falsch, und es hebt auch echte Hinweise aus Fotos auf.
- **Lösung:** Zweite Wahl in der Rückfrage, zum Beispiel „Meine Antwort war falsch“, nur wenn der Hinweis aus Antworten stammt. Sie löscht nur den gemerkten Hinweis (`waterNoted`) und die Wasser-Antworten, setzt kein Datum und lässt Hinweise aus Fotos stehen. Der Schutz bleibt, denn es ist eine ausdrückliche Angabe.
- **Test:** 60/8/7, „Ja“, „Antwort war falsch“ → wieder „selbst entfernen“, `causeFixedAt` leer. Gegenprobe 45/25/20 mit denselben Schritten → Fachleute bleiben.

| Nr. | Schwere, Häufigkeit | Was | Lösung und Test |
|---|---|---|---|
| W2 | klein, selten | Nach dem Haken zeigt eine neue Prüfung wieder „Jetzt handeln“ oder Wasserschaden, aber nur im ersten Bild, das Folgefoto ist milder: Der Haken bleibt. Nur wenn es denselben Grund schon vor dem Haken gab (12 von 18.000 Schritten) | In `visitHolds` die akuten Gründe aus `earlierInScan` mitzählen. Test: Wasserschaden, Haken, ruhiges Foto, Prüfung mit Wasserschaden und ruhigem Folgefoto → Warnung |
| W3 | klein, selten | „Ursache ist behoben“ lässt sich nicht zurücknehmen | Rückgängig anbieten oder Hinweis in der Rückfrage |
| W4 | klein, gelegentlich | Nach Wasserschaden und „behoben“ beginnt „Heute tun“ weiter mit „Läuft noch Wasser: Hahn zudrehen“, auch bei ruhigem neuem Foto, bis der Haken „Fachleute“ gesetzt ist | Satz nach „behoben“ weglassen, solange kein neuer Schaden kommt; Test dafür |
| W5 | klein, selten | War die Fläche auf dem ersten Foto 0, bleibt langsames Wachstum unerwähnt: 0, 300, 500, 900 → „unklar“; ohne die 0 → „größer“. Die Empfehlung ist in beiden Fällen gleich | Ersten Vergleich mit dem ersten Foto über 0 beginnen; Test mit dieser Reihe |

### „Ursache ist behoben“
- **Aus Versehen antippen:** unwahrscheinlich, es braucht Knopf und Rückfrage.
- **Neuer Hinweis danach (gerechnet):** Ein neues Foto mit 45/25/20 bringt die Warnung zurück, auch wenn der Haken „Fachleute“ schon gesetzt war. 50/20/15 bringt sie nicht zurück; das liegt unter der Schwelle und ist richtig.
- Andere Gründe wie der Rat der KI bleiben bestehen.

### Tests
- **Geänderter Wiederkehr-Test (400, 0, 500 statt 0, 500): berechtigt.** Ohne frühere Sichtung ist nichts „wieder da“; genau das war P3. Die alte Reihe deckt `testReturnNeedsAnEarlierSighting` ab. Sonst wurde kein alter Test geändert oder entfernt.
- `check_strings.py`: „Übersetzungen OK“.

### Nicht prüfbar
- Ob die App baut: siehe Lauf unten. Bedienung, echte KI-Antworten, Kamera und eine echte alte Datenbank.
- **Wartet auf Fotos:** Lauf 52199566832.

### Lauf
- 52199419259 (Prüfzweig `f08895a30ea23adf55361525c82061551f4b1838`, App-Code gleich, nur Lauf-Einstellungen anders), Stand 28.12., 01:11 UTC: Übersetzungen und Vermittler grün, „App bauen (Wandklar)“ wartet noch auf einen Rechner. **Bau und iPhone-Tests sind damit nicht belegt.**

## 28.12., Nachbesserung W1–W5

Geprüft: `824bd7b508b2184d3f2e89eb86eb0367f8e3f88e` gegen `0622c2d85fcbf6b150e45a3ce86ac0b9a195f549`, nur die Änderungen.
Grundlage: Code gelesen, Logik unter Linux übersetzt (83 vorhandene Tests, 0 Fehler), eigene Fälle und 3.000 eigene Zufallsverläufe mit 42.000 Schritten. Sie bilden das Antippen im Ursachen-Check nach: 3.315 Rückfragen, davon 795 weggewischt, 1.676 Berichtigungen, 839 Zurücknahmen. Die Oberfläche ist nur gelesen.

**Urteil: W1 bis W5 sind behoben. Kein schwerer oder mittlerer Mangel offen, drei kleine (X1 bis X3).**

| Punkt | Ergebnis | Beleg |
|---|---|---|
| W1 Antwort berichtigen | bestanden | 60/8/7 mit „Ja“ → Fachleute, „Meine Antwort war falsch“ → „selbst entfernen“, kein Datum „behoben“. 45/25/20 mit denselben Schritten → Fachleute bleiben |
| W2 erstes Bild einer Prüfung | bestanden | Models `visitHolds` zählt `earlierInScan` mit; `testVisitSeesTheFirstPhotoOfACheck` |
| W3 Angabe zurücknehmen | bestanden | Hinweise aus Fotos und Antworten kamen in den Zufallsverläufen immer zurück |
| W4 „Läuft noch Wasser“ | bestanden | Nach „behoben“ weg, bei neuem Wasserschaden wieder da; `testNoTapAdviceAfterTheCauseIsFixed` |
| W5 erste Fläche 0 | bestanden | 0, 300, 500, 900 → „größer“; `testAZeroAtTheStartDoesNotHideGrowth` |

### Die Fragen dazu
- **Verschwindet ein Foto-Hinweis oder ein anderer ernster Grund durch eine berichtigte Antwort?** Nein, in keinem Schritt. Auch ein zweites „Ja“ bleibt, bis es selbst berichtigt ist.
- **Kommt die mildere Empfehlung zurück?** Ja. In den Verläufen mit eindeutigen Fotos blieb der Wasser-Hinweis nie zu Unrecht stehen, und ohne ernsten Grund gab es immer die Anleitung (6.303 Schritte).
- **Ist die Frage verständlich?** Ja. „Warum änderst du diese Antwort?“ nennt beide Gründe und ihre Folgen. Der Text ist lang, die Unterscheidung aber klar.
- **VoiceOver, nur gelesen:** Es ist die übliche Rückfrage von iOS mit Titel, Text und beschrifteten Knöpfen; die gewählte Antwort ist als ausgewählt gekennzeichnet. Am Gerät nicht geprüft.
- **Wegwischen:** strenge Seite. Die alte Antwort und die Warnung bleiben, ebenso bei „Abbrechen“ im Ursachen-Check. Gilt auch in allen 795 nachgebildeten Fällen.

### Kleine Mängel

| Nr. | Schwere, Häufigkeit | Was | Lösung und Test |
|---|---|---|---|
| X1 | klein, sehr selten | Der Wasser-Hinweis verschwindet ohne Rückfrage, wenn er nur aus dem ersten Bild einer Prüfung mit Folgefoto stammt, dieses knapp unter der Schwelle liegt (50/20/15) und erst „Nein“ bei Wäsche und Fenstern ihn auslöst. Ändert man eine davon, steht „selbst entfernen“ da (6 von 42.000 Schritten). Kein Foto und kein „Ja“ zu Wasser geht dabei verloren | `pointToWater` in Models auch über `earlierInScan` rechnen lassen, wie es `RemovalDecision` tut. Test mit genau dieser Reihe |
| X2 | klein, selten | „Ja“, „behoben“, später „Nein“, dann „Angabe zurücknehmen“: Fachleute stehen an, im Check steht aber „Nein“. Berichtigen geht nur, wenn man das „Nein“ noch einmal antippt; darauf weist nichts hin | Beim Zurücknehmen die alte Antwort wieder zeigen oder dort auf sie hinweisen |
| X3 | klein, gelegentlich | Die Rückfrage nennt die Frage nicht, um die es geht, und „Meine Antwort war falsch“ an der Stelle öffnet alle neun Fragen, ohne die betroffene zu zeigen | Frage im Text nennen, betroffene Antwort kennzeichnen |

### Tests
- Kein alter Test entfernt. Im Zufallstest wird „ohne Wasser und Strom“ nur noch geprüft, solange nichts als behoben gilt. Das folgt aus W4 und ist berechtigt; den Fall danach prüft `testNoTapAdviceAfterTheCauseIsFixed`.
- `check_strings.py`: „Übersetzungen OK“.

### Lauf
- 52201304168 (Prüfzweig `9bc95c2301e45ae72a12fab4678b6a4b0857fcb7`, App-Code gleich, nur Lauf-Einstellungen anders), Stand 28.12., 01:25 UTC: Übersetzungen und Vermittler grün, „App bauen (Wandklar)“ wartet noch auf einen Rechner. **Bau und iPhone-Tests sind damit nicht belegt.**
- **Wartet auf Fotos:** Lauf 52201622694.

## 28.12., Nachprüfung Lauf 4 (X1–X3)

Geprüft: `9f728a4f5198257b2cada9341eee8818af596b75` gegen `824bd7b508b2184d3f2e89eb86eb0367f8e3f88e`, nur die Änderungen.
Grundlage: Code gelesen, Logik unter Linux übersetzt (86 vorhandene Tests, 0 Fehler), eigene Fälle und 3.000 eigene Zufallsverläufe mit 42.000 Schritten (3.442 Rückfragen, 1.774 Berichtigungen, 828 Zurücknahmen). Oberfläche nur gelesen.

**Urteil: am Quelltext bestanden. X1 bis X3 sind behoben, kein schwerer oder mittlerer Mangel, ein neuer kleiner (X4). Bau und iPhone-Tests dieses Stands sind noch nicht belegt.**

| Punkt | Ergebnis | Beleg |
|---|---|---|
| X1 Hinweis aus dem ersten Bild | bestanden | Der frühere Fall (50/20/15, mildes Folgefoto, „Nein“ bei Wäsche und Fenstern) fragt jetzt nach, der Hinweis bleibt. In 42.000 Schritten verschwand kein Wasser-Hinweis ohne ausdrückliche Angabe (vorher 6-mal) |
| X2 „Angabe zurücknehmen“ | bestanden | „Ja“, „behoben“, „Nein“, zurückgenommen → im Check steht wieder „Ja“ und lässt sich berichtigen |
| X3 Frage nennen | bestanden, Oberfläche gelesen | Die Rückfrage nennt Frage und Antwort (CauseCheckView `changeMessage`), gezählte Antworten sind gekennzeichnet, „Meine Antwort war falsch“ rollt zur ersten. Jeder Hinweis aus Antworten hatte in den Verläufen eine Kennzeichnung |

### Geht ein Wasser- oder Strom-Hinweis still verloren?
- Nein. In 2.474 Schritten mit offenem Wasserschaden und nötigen Fachleuten stand „Läuft noch Wasser“ samt Strom immer an erster Stelle, und nie ohne offenen Schaden.
- Einzeln gerechnet: Wasserschaden → „behoben“ (Satz weg) → ruhiges Foto → zurückgenommen (Satz wieder da) → neue Prüfung mit Schaden nur im ersten Bild (Satz bleibt).
- Mit Haken „Fachleute“ bleibt der Satz weg, wenn die nächste Prüfung direkt danach denselben Schaden zeigt. Das ist die bekannte Regel, kein stiller Verlust. Lag ein ruhiges Foto dazwischen, kommt die Warnung zurück (W2).

### Neuer kleiner Mangel
- **X4, klein, sehr selten:** Im Grenzfall 50/20/15 kann ein früheres „Nein“ (Wäsche, Fenster) noch zählen, während im Check schon „Ja“ steht, etwa nach „behoben“, neuer Antwort und Zurücknehmen (23 von 42.000 Schritten). Der Hinweis nennt das richtige „Nein“ und sagt „tippe die richtige an“. Die richtige ist aber schon gewählt; Antippen fragt zwar nach, löscht sie danach aber. Die Warnung bleibt bis dahin, also strenge Seite.
  - **Lösung:** Weicht die gezählte Antwort von der angezeigten ab, soll das Antippen der angezeigten sie bestätigen statt löschen. Test mit dieser Reihe.

### Tests
- **`testFixedStatementCanBeTakenBack`: berechtigt, nicht abgeschwächt.** Das alte „Nein“ war genau X2. Der Test vergleicht jetzt alle Antworten statt einer und prüft zusätzlich die Kennzeichnung.
- **`DataSheetTests`: gleich streng.** Nur die Behandlung als „vielleicht nicht vorhanden“ ist weg, alle Vergleiche stehen unverändert da. Die Zustimmung wird weiter gegeben und im zweiten Teil entzogen.
- **Übersetzungsfehler:** beim Lesen keinen weiteren gefunden.
  - Doppelte Namen aus Kern und App: nur `AppLanguage` und `Style`. `Style` kommt in den Tests nicht vor, `AppLanguage` steht jetzt überall mit Modul. In einem kleinen Nachbau unter Linux war der Name auch ohne Modul kein Fehler; die Änderung schadet nicht.
  - Hauptfaden: Alle Tests, die Ansichten oder Hauptfaden-Teile direkt nutzen, sind markiert. `MeasureSheet.centimeters` ist ausdrücklich davon ausgenommen.
  - Nicht optionale Werte: `aiService` war die einzige Stelle.
  - Beleg aus dem inzwischen roten Lauf 52201304168 (Stand davor): einziger gemeldeter Fehler ist `DataSheetTests.swift:50`. Ob die übrigen Testdateien dort zu Ende übersetzt wurden, zeigt das gekürzte Protokoll nicht.
- `check_strings.py`: „Übersetzungen OK“. Verlorene Funktionen: keine gefunden.

### Läufe (Stand 28.12., nur angesehen)
- 52266865498 (Prüfzweig `a247bc86915cb9226d5c255fc2b0f300f603018d`, App-Code gleich): Übersetzungen und Vermittler grün, „App bauen (Wandklar)“ wartet auf einen Rechner.
- 52267068130 (Fotos): wartet auf einen Rechner. **Wartet auf Fotos:** `z1j`, `z1p`, `g12`.
