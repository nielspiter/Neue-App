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
