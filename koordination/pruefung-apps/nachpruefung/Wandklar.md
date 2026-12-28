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
