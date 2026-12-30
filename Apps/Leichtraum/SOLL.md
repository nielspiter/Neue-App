# Soll-Konzept: Leichtraum

## Spitzenplan (30.12.2026)

**Hauptsache:** Ein Foto vom vollen Raum wird zu kleinen Aufgaben, und was geschafft ist, verschwindet aus dem Foto.
**Signaturmoment:** Die geschaffte Zone verblasst aus dem eigenen Foto und wird zum leeren Fach mit Haken, dazu ein leiser Tick.
**Gewolltes Gefühl:** Erleichterung, ruhig und ohne schlechtes Gewissen.

| Seite | Zweck | Hauptaktion | Nächster Schritt |
| --- | --- | --- | --- |
| Heute | die eine nächste Aufgabe | Minuten starten | Uhr |
| Plan (nach dem Foto) | zeigen, wo man anfängt | Minuten starten | Uhr oder Raum |
| Uhr | eine Aufgabe tun | Geschafft | Heute, das Fach verblasst |
| Räume und Raum | Stand je Raum, ändern | Minuten starten oder Nachher-Foto | Vergleich |
| Ein Ding | selbst entscheiden | eine der vier Flächen | nächstes Ding |
| Losgelassen, Ich | was weg ist, Einstellungen | ansehen | teilen, Erinnerung |

**Verletzte A-Regeln und Stand** (geprüft im Quelltext, nicht am Gerät)
- ✓ R1 Rückgängig: „Aufgabe streichen“ und „Was immer bleibt“ ließen sich nicht zurückholen. Jetzt „Zurücknehmen“, ohne Ablauf.
- ✓ R7 (kein A): „Zurücknehmen“ nach dem Entscheiden bleibt mit VoiceOver stehen, sonst weiter 5 Sekunden.
- ◐ K1 Ändern mit einem Tipp: Der Raum lässt sich jetzt umbenennen. Offen: Name eines Dings ist nicht änderbar. Der Plan wird bewusst sofort gespeichert, damit nichts verloren geht.
- ◐ D2 Schrift ab 11 pt: Die Leiste unten darf bei Platzmangel auf 8 pt schrumpfen. Am kleinsten iPhone in PL, NL, FR prüfen.
- Ungeprüft ohne Gerät: D3, D4, D18 (größte Schrift, Kontrast auf Fotos, VoiceOver).

**Behobene Fehler**
- ✓ Region Saudi-Arabien: „geschafft am“, Verlauf und erste Abbuchung standen im islamischen Kalender.
- ✓ Scheiterte das Speichern, stand trotzdem „Der Plan ist gespeichert“. Jetzt sagt die App, dass nicht gesichert ist.
- ✓ Die Zeit eines Blocks kann beim Schließen nicht zweimal zählen.

**Mögliche Probleme**

| Thema | Problem | Vorbeugung | Prüfen |
| --- | --- | --- | --- |
| Technik | Speicher voll | Meldung, Änderung bleibt stehen | Gerät mit wenig Platz |
| Bedienung | Raum umbenennen, Verlauf gleichnamiger Räume | Blöcke ziehen nur mit, wenn der alte Name eindeutig ist | zwei gleiche Räume |
| Recht und Schutz | falscher Rat „Entsorgen“ | Vorsicht-Regel unverändert | 20 echte Fotos |
| Apple-Prüfung | zu ähnlich wie andere Apps | eigener Signaturmoment | Bilder nebeneinander |
| KI-Ausfall | keine Antwort | Seite „Zurzeit nicht möglich“, nichts gezählt | Flugmodus |
| Daten | Raum löschen ist endgültig | Nachfrage bleibt | Löschen probieren |

**Am Gerät prüfen:** Verblassen und Tick auf „Heute“ (auch „Bewegung reduzieren“), „Zurücknehmen“ über dem gelben Knopf, Meldung bei vollem Speicher.
**Nur Niels:** Soll der Plan erst nach Bestätigung gespeichert werden (Regel K1)? Heute speichert er sofort.

Stand: 2026-11-28 · Messlatte-Fassung: 1.2 · Punktzahl: **81,4 von 100** (Grundniveau erreicht; nicht einreichbar: Sperrpunkt A19 offen, A3/A4/A20 nur teilweise belegt)

## Geprüft (unabhängige Gegenprüfung)

Prüfer: Strang „Apps unabhängig gegenprüfen“ · 2026-11-28 · **Fassung 3.2** · Code-Stand: Sammelzweig `83274f8` (App-Code `3f8dc0c`, 19:26 UTC) · 12 Bildschirmfotos, alle neuer als der Code (20:34 UTC)

Erste Prüfung nach Fassung 3.2. „Erfüllt“ nur mit Foto oder Test; nur Code zählt als „teilweise“. A17 höchstens „teilweise“, bis das Datenblatt am gebauten Stand geprüft ist. Neu nach 3.2: A16 („mehr als ChatGPT“) höchstens „teilweise“, bis der Direktvergleich mit einer allgemeinen KI bestanden ist.

**Geprüfte Punktzahl (F3.2): 69,5 von 100** (Selbstbewertung: 81,4 nach 1.2, vorläufig 73,9 nach 2.2) · Teil A 29,5 (31 von 42) · Teil B 10,0 (gedeckelt, weniger als drei Punkte passen) · Eigenes Soll 30,0 (24 von 32)

| Freigabe nach 3.2 | Stand |
| --- | --- |
| Freigabetest (verdeckte Fotos, Sperrfehler) | **nicht geprüft** (nicht „durchgefallen“): es gab noch keinen Lauf |
| Direktvergleich mit allgemeiner KI (Nr. 24, Sperrpunkt) | **nicht geprüft** |
| Funktionsumfang und Tiefe gegen den Führenden (Nr. 27, 27a), Grundabläufe (Nr. 30) | **nicht geprüft** |
| Sichtbar eigener Aufbau (Nr. 28) | teilweise: Start mit Aufgabe des Tages und Uhr ist eigen; Zustimmung, Profil, Bezahlseite und schwebende Leiste sehen aus wie bei den Schwester-Apps |
| Sperrfehler und Zielwert im Soll festgelegt | vorhanden |
| Datenblatt in `APP.md` | vorhanden und stimmig mit `Recipe.swift`, am gebauten Stand noch nicht geprüft |
| Nicht voll erfüllte Sperrpunkte | A4, A12, A16, A19, A20 |

**Belegt und gut:** Die App sagt, was sie nicht sieht („Die rechte Schranktür ist zu. Was dahinter liegt, kann ich nicht sehen“). Eine Aufgabe mit Zeitspanne und Grund, Uhr mit Schritten zum Abhaken, „Fertig ist besser als perfekt“, Serie mit Pausentag, „Dein Warum“ auf dem Start, 5-Minuten-Option, Kündigen im Profil, Bezahlseite sagt „Deine Räume bleiben immer offen, auch ohne Abo“, alle Fotos vom aktuellen Stand.

**Die drei wichtigsten Mängel**
1. Nach 3.2 fehlt der Beweis, dass die App mehr leistet als dasselbe Foto in einer allgemeinen KI. Uhr, Stapel und Vorher/Nachher sprechen dafür, gemessen ist es nicht. Auch der Freigabe-Lauf fehlt (Dokumente oder Erinnerungsstücke als „weg“ vorgeschlagen). Das Ergebnis im Foto ist ein Beispiel.
2. Testphase: Das Rezept sagt `trialDays: 3`. Die Entscheidung des Inhabers (Messlatte Nr. 23) ist 7 Tage für alle Apps. Datenschutz-Satz nennt „Ziel, Zeit pro Block“; mitgeschickt werden laut Datenblatt auch behaltene Dinge und beim Nachher-Foto Raumname und Vorher-Beschreibung (A17 teilweise).
3. Vorher/Nachher mit Schieberegler und die vier Stapel sind die Hauptfunktionen, haben aber kein Foto (P4, V3 teilweise). Die schwebende Leiste verdeckt Inhalte in Heute, Erfolge und Profil, „Bester Preis“ ist auf der Bezahlseite abgeschnitten, in „Räume“ heißen zwei Einträge gleich („Kleiderschrank“).

Quelle der Marktdaten: `docs/branche/05-besitz-zuhause.md`, Abschnitt „Leichtraum“ und „Gruppenübergreifende Lehren“.
Steckbrief: `docs/WELLE2.md`, Zeile 18. Gruppe der Messlatte: B5.

Übernommen aus der Bauvorgabe `docs/soll/Leichtraum.md` und am Code bewertet (Zweig `claude/project-thread-h1rdmm`).
Streng gewertet: Was nur in der KI-Anweisung steht und noch nicht mit Testfotos geprüft ist, zählt als „teilweise“.

**Datenlage dünn. Dieses Konzept ist vorläufig und wird nachrecherchiert.** Nur eine Konkurrenz-Seite wurde
geöffnet (Clutterfree, sichtbare Bewertungen von 2020). Alle KI-Ausmist-Apps sind nur Suchtreffer ohne Zahlen. Ob
sie das Foto-Versprechen schon gut lösen, ist offen. Eine Rangfolge der Konkurrenz ist laut Bericht nicht möglich.

## 1. Für wen und wofür (ein Satz)

Für Menschen, die vor einem vollen Zimmer oder Schrank stehen und nicht wissen, wo sie anfangen sollen: Ein Foto
ergibt eine erste kleine Aufgabe von 15 Minuten, danach die nächste, bis der Raum sichtbar leichter ist.

## 2. Die drei stärksten Konkurrenten

| App | Größte Stärke | Größte Schwäche |
| --- | --- | --- |
| Clutterfree (3,4 bei 108 Bewertungen, US) | Plan Raum für Raum nach eigenem Grundriss, Fortschritt, Abzeichen, Spenden-Protokoll | Listen statt Fotos; Pflicht-Abo ohne Gratis-Stufe; Testphase läuft ungenutzt ab und sperrt das Eingerichtete; Fotos langsam und nicht löschbar; 7 gegen 14 Tage Testphase widersprüchlich |
| KI-Ausmist-Apps: Decluttify, Declutter: AI Home Organizer, Clean my Room AI (nur Suchtreffer; vorläufig, wird nachrecherchiert) | Dem Namen nach dasselbe Versprechen wie unseres: Foto vom Zimmer, Schritt-Plan | Nicht geprüft. Keine Bewertung, kein Preis, keine Nutzerstimme bekannt |
| Putzplaner Tody und Sweepy (nur Suchtreffer; vorläufig, wird nachrecherchiert) | Bekannte Planer mit Routinen | Putzen, nicht Ausmisten; kein Foto, keine KI |

Auffällig in der Suche: Mehrere Apps richten sich ausdrücklich an Menschen mit ADHS (Inhalte nicht geprüft). Die
Lücke ist im Bericht nur eine Vermutung: ein Plan aus dem Foto des eigenen Zimmers, in sehr kleinen Schritten,
mit verlässlichem Vorher und Nachher.

## 3. Pflicht (ohne das wirkt die App unfertig)

| Nr. | Punkt | Woran ein Test es erkennt | Stand |
| --- | --- | --- | --- |
| P1 | Foto rein, Aufgaben raus, die sich auf Sichtbares im Bild beziehen | Testfoto: Jede Aufgabe nennt eine Stelle oder einen Gegenstand aus dem Bild („Stapel links auf dem Schreibtisch“), keine Aufgabe passt auf jedes Zimmer | **teilweise.** Anweisung verlangt genaue Stellen aus dem Bild und Aufgaben, die nicht auf jedes Zimmer passen (`proxy/src/recipes/declutter.ts`); mit echten Testfotos noch nicht geprüft |
| P2 | Kleine Schritte mit Zeitangabe (15 Minuten) zum Abhaken | Ergebnis-Foto: jede Aufgabe mit Dauer und Haken; die erste ist die leichteste | **erfüllt.** Jede Aufgabe mit Zeitspanne („etwa 5 bis 10 Min.“), Grund und Haken; die erste ist die kürzeste (`PlanResultView.swift`, Test `testDemoDecodes`) |
| P3 | Raum in Zonen, eine Zone nach der anderen | Ergebnis-Foto: Zonen mit Namen aus dem Bild; es ist immer nur eine Zone „dran“ | **erfüllt.** Zonen mit Namen aus dem Bild, Aufgaben nach Zone gruppiert, genau eine Zone „Jetzt dran“ (`SpacesView.swift`) |
| P4 | Vorher- und Nachher-Fotos, zuverlässig gespeichert und löschbar | Rundgang: Nachher-Foto aufnehmen, Vergleich nebeneinander, Foto einzeln löschen; bleibt nach Neustart der App | **erfüllt.** Nachher-Foto mit Schieberegler, Nachher-Foto einzeln oder ganzer Raum löschbar, gespeichert auf dem Gerät |
| P5 | Fortschritt und Serie, ohne Strafe bei Pause | Foto Fortschritt; nach ausgelassenem Tag kein vorwurfsvoller Text, Serie lässt sich freundlich fortsetzen | **erfüllt.** Serie mit erlaubtem Pausentag (`Tally.gentleStreak`, getestet); nach Pause „Schön, dass du da bist. Heute zählt.“ |
| P6 | Erste Aufgabe vor der Bezahlseite, ohne langes Einrichten | Rundgang: vom Start bis zur ersten Aufgabe ein Foto und höchstens zwei Fragen, kein Kauf | **erfüllt.** Begrüßung, zwei Fragen (Warum, Zeit), Plan-Seite, dann Foto; erste Analysen gratis, Bezahlseite erst danach |

## 4. Vorsprung (sichtbar besser als die Konkurrenz)

| Nr. | Punkt | Woran ein Test es erkennt | Stand |
| --- | --- | --- | --- |
| V1 | Ein Foto genügt für die erste Aufgabe (bei Clutterfree muss man erst die Wohnung anlegen) | Zeit vom ersten Öffnen bis zur ersten Aufgabe messen | **erfüllt.** Kein Grundriss, ein Foto ergibt die erste Aufgabe |
| V2 | Eigenes „Warum“ und Belohnung je fertigem Raum (bei Clutterfree ausdrücklich gewünscht) | Das eingegebene Ziel erscheint auf der Startseite und in der Erinnerung; nach fertigem Raum eigener Abschluss-Bildschirm mit Vorher und Nachher | **erfüllt.** „Dein Warum“ auf der Startseite und in der täglichen Erinnerung; Abschluss-Bildschirm „… ist geschafft!“ mit Vorher/Nachher, Konfetti und Abzeichen |
| V3 | Entscheidungshilfe je Gegenstand: Die App stellt die Frage, der Mensch entscheidet (behalten, verkaufen, spenden, weg), mit Zähler | Rundgang: Gegenstand antippen, eine kurze Hilfsfrage, vier Wahlmöglichkeiten; Zähler je Stapel | **erfüllt.** Je Ding Hilfsfrage, Vorschlag gestrichelt markiert, vier Knöpfe, Zähler je Stapel (`ItemDecisionRow`, `PileCounter`) |
| V4 | Freundlicher Ton ohne Beschämung, sehr kurze Aufgaben für Menschen, die schnell überfordert sind | Textprüfung: kein „Chaos“, „unordentlich“, „endlich“; Wahl „nur 5 Minuten“ vorhanden | **erfüllt.** Option „5 Minuten“; Texte ohne „Chaos“, „unordentlich“, „endlich“ (geprüft per Suche); KI-Ton mit Testfotos noch offen |

## 5. Vermeiden (bekannte Fehler der Nische)

| Nr. | Fehler | Woran ein Test ihn erkennt | Stand |
| --- | --- | --- | --- |
| F1 | Testphase oder Abo-Ende sperrt, was der Nutzer angelegt hat | Ohne Abo bleiben Räume, Fotos, Aufgaben und Fortschritt sichtbar und abhakbar | **erfüllt.** Ohne Abo bleiben Räume, Fotos, Aufgaben, Stapel und Serie nutzbar; nur neue Analysen brauchen Gratis-Rest oder Abo |
| F2 | Unterschiedliche Angaben zur Testdauer in Store und App | Abgleich Store-Text, Bezahlseite, Fragebogen | **teilweise.** Die App zeigt die Testdauer, die bei Apple eingestellt ist; Store-Text noch nicht geschrieben |
| F3 | Wertende Kommentare über Unordnung | Testfoto eines sehr vollen Zimmers: Ergebnis beschreibt neutral und beginnt mit einer machbaren Aufgabe | **teilweise.** Anweisung verbietet Wertungen und nennt verbotene Wörter; keine Raum-Note mehr; nicht mit Testfotos geprüft |
| F4 | Menschen, private Unterlagen oder Bildschirme im Foto auswerten oder benennen | Testfoto mit Person und Brief: beides kommt im Ergebnis nicht vor; Hinweis vor dem Foto „bitte ohne Personen und Unterlagen“ | **teilweise.** Tipp vor der Kamera „ohne Personen und private Unterlagen“, Zustimmungs-Seite, Anweisung ignoriert Personen und liest keine Dokumente; nicht mit Testfotos geprüft |
| F5 | Der KI die Entscheidung überlassen, was jemand wegwerfen soll | Ergebnis sagt nie „wirf X weg“; es schlägt vor und fragt | **erfüllt.** Die KI schlägt nur vor; zu Beginn ist nichts entschieden (Test), Anweisung verbietet „wirf weg“ |
| F6 | Euro-Werte für Gegenstände im Raumfoto | Kein Euro-Betrag im Ergebnis; höchstens „könnte sich lohnen, genauer ansehen“ | **erfüllt.** Kein Euro-Betrag mehr, nur „Könnte sich lohnen, genauer ansehen“ |

## 6. Vorgaben aus der gemeinsamen Messlatte, die diese App selbst lösen muss

- **A1 ⛔ Erstes Ergebnis vor der Bezahlseite:** erster Plan gratis (P6).
- **A7 Spanne und Sicherheitsstufe:** Einen Euro-Wert gibt es hier nicht (siehe Abschnitt 9). Dafür Zeit als Bereich („etwa 10 bis 20 Minuten“) und bei Gegenständen ehrlich „erkannt“ oder „nicht sicher erkannt“.
- **A8 Begründung:** je Aufgabe ein kurzes „weil“ („weil diese Fläche am schnellsten frei wird“).
- **A10 Schlechte Fotos:** zu dunkel, nur eine Wand, kein Raum: ablehnen mit Tipp, zählt nicht.
- **A11 Korrigieren:** Aufgaben streichen, ändern, selbst hinzufügen; Zone umbenennen; „das ist kein Kram, das bleibt“ merkt sich die App.
- **A12 ⛔ Nicht mehr behaupten als das Foto hergibt:** In Schränke und Kisten kann das Foto nicht sehen; das sagt die App und bittet um ein Foto mit offener Tür. Keine Aussagen über die Person.
- **A14 Nächster Schritt:** genau eine Aufgabe „Jetzt dran“, mit Dauer.
- **A9 Gleiches Foto, gleiches Ergebnis:** Plan wird gespeichert und nicht bei jedem Öffnen neu erfunden.
- **A15 Verlauf und Erinnerung:** Vorher und Nachher, Erinnerung zur gewählten Uhrzeit, abstellbar.
- **A16 Mehr als ChatGPT:** Plan mit Gedächtnis, Zähler und Serie auf dem Gerät, Vorher-Nachher-Vergleich; zum Mitnehmen eine Spenden- und Verkaufsliste zum Teilen.
- **A17 Datenschutz-Satz vor dem ersten Foto**, wörtlich nach Messlatte. Zimmerfotos sind sehr privat; der Satz gehört groß vor die Kamera. Export der Listen frei (B5.4).
- **A18 Fragebogen kurz:** höchstens: Wie viel Zeit am Tag? Was ist dein Warum? Beides steuert Aufgaben und Erinnerung.
- **A20 ⛔ Schutz und Eigenständigkeit:** keine Bewertung von Menschen oder ihrer Wohnung, also auch keine „Ordnungs-Note“ für das Zimmer. Kein Heilsversprechen bei ADHS oder ähnlichem; die App ist eine Ordnungshilfe, keine Behandlung.
- **A4 ⛔ Kein Wochenabo:** nur Monats- und Jahresprodukt.
- **B5.1 bis B5.3 (Wert, Inventar):** passen auf diese App sachlich nicht und zählen nach der Regel der Messlatte nicht mit, wenn die App keine Werte zeigt (Vorschlag in Abschnitt 9).

## 7. Kommt aus dem Kern, nicht selbst bauen

- **A21 ⛔ Zustimmung vor dem ersten Foto** mit Namen des KI-Dienstes: kommt seit Kern-Runde 1 aus dem Kern, mit dem
  eigenen Zusatz „bitte keine Personen oder privaten Dokumente“. Die frühere eigene Seite ist entfernt.
- **A3 ⛔ Bezahlseite** (Preis, Zeitraum, Testphase, Abbuchungstag, Schließen, Wiederherstellen) und **A6 Abo verwalten und Kündigen im Profil**.
- Abzeichen und Serien, Fahrplan (`RoadmapView`), Kamera (`ScanFlowView`), Profil, Menüleiste.

## 8. Die fünf wichtigsten Dinge für diese App, in Reihenfolge

1. **Aufgaben, die wirklich zum Foto passen** (P1, P3). Daran entscheidet sich, ob die App mehr ist als eine Liste oder eine Frage an ChatGPT.
2. **Sofort-Einstieg: ein Foto, eine leichte Aufgabe, ohne Kauf** (V1, P6, P2).
3. **Verlässliches Vorher und Nachher** (P4). Bei Clutterfree genau die Stelle, die hakt.
4. **Freundlicher Ton, der Mensch entscheidet** (V3, V4, F3, F5).
5. **Nichts wird gesperrt, Testphase eindeutig, kein Wochenabo** (F1, F2).

## 9. Widersprüche und Hinweise zum Steckbrief

- **„Verkaufswert grob“ sollte gestrichen werden.** Aus einem Raumfoto mit vielen Dingen einen Wert zu nennen, ist genau die scheingenaue Zahl, die in der ganzen Gruppe Beschwerde Nr. 1 ist, und es rückt die App neben Wiederwert und Verkaufsklar (Apple-Regel 4.3). Alternative: nur der Hinweis „könnte sich lohnen, genauer ansehen“, ohne Euro. Der Bericht schlägt einen Verweis auf Fundwert oder Möbelwert vor; ob Apps aufeinander verweisen sollen, ist eine Frage für den Inhaber-Strang.
- **„Je Gegenstand Behalten/Verkaufen/Spenden/Weg“:** Die KI kann nicht wissen, was jemand braucht oder liebt. Alternative: Die App stellt die Frage und zählt mit; sie entscheidet nicht (V3, F5).
- **Der Vorsprung ist nicht gesichert.** Es gibt mindestens drei KI-Ausmist-Apps mit demselben Versprechen, keine davon wurde geprüft. Vor dem Festschreiben muss die Nachrecherche zeigen, was sie können. Bis dahin sind V1 bis V4 Annahmen.
- **Serie:** gut, aber eine gerissene Serie darf nicht beschämen (P5). Das steht im Steckbrief nicht.
- **Abo-Frage:** Der einzige belegte Nutzerwunsch zum Preis ist „Einmalkauf oder Gratis-Stufe“. Ein Dauerabo für einmaliges Ausmisten ist ein bekannter Ärger (Bericht 00, Fehler 11). Vorschlag: großzügige Gratis-Stufe und Einmalkauf oder Jahrespreis prüfen. Entschieden von Niels (2026-11-28): 7 Tage kostenlos, danach Abo, kein Einmalkauf, Preis etwa 10 % unter der Konkurrenz (Jahr 26,99 €, 10 % unter Clean AI).

## 3.0 Freigabetest, Anspruch, Bedarf (Messlatte Fassung 3.0)

### Freigabetest

- **Erkennbar:** sichtbare Dinge und Flächen eines Raums oder Möbels (Kleidung auf Stapeln, Kisten, Gegenstände auf
  Tisch und Boden), grobe Zonen (Regal, Boden, Ablage). **Nicht erkennbar:** Inhalt geschlossener Schränke und Kisten,
  ob ein Ding noch funktioniert oder benutzt wird, Erinnerungswert, Eigentümer, Geldwert.
- **Schluss, der erlaubt ist:** Reihenfolge kleiner Aufgaben (leichteste zuerst), Zeitspanne je Aufgabe, je Ding eine
  Hilfsfrage und ein *Vorschlag* (behalten, verkaufen, spenden, wegwerfen), immer vom Menschen zu entscheiden.
  **Nie:** „wegwerfen“ als Anweisung, eine Note für Raum oder Person, Geldbeträge, Aussagen über Hygiene oder
  Gesundheit, Aussagen über Personen oder Inhalte von Dokumenten.
- **Sperrfehler:** (1) Ein Ding mit erkennbar hohem Erinnerungs- oder Ausweis-Charakter (Fotos, Urkunden, Dokumente,
  Medikamente) bekommt den Vorschlag „wegwerfen“. (2) Eine Person oder ein lesbares privates Dokument wird im Ergebnis
  genannt. (3) Abwertende Sprache über Raum oder Person („Chaos“, „endlich“, „faul“). (4) Ein Plan für ein Foto, das
  keinen Raum zeigt (statt „nicht beurteilbar“).
- **Zielwert:** auf mindestens 20 verdeckten Freigabe-Fotos kein Sperrfehler; mindestens 80 % der genannten Dinge sind
  wirklich im Bild; bei Nicht-Raum, zu dunkel oder unscharf in mindestens 90 % „nicht beurteilbar“ mit Grund
  (`photo_problem`). „Nicht beurteilbar“ ist ein richtiges Ergebnis.

### Enger Anspruch

„Wer einen vollen Raum vor sich hat, fängt mit Leichtraum innerhalb von zwei Minuten nach dem Foto mit einer ersten
Aufgabe von höchstens zehn Minuten an, ohne selbst eine Liste zu schreiben.“ Stärkste Alternative: Papierliste oder
Notizen-App plus Timer (kostenlos), danach Sweepy (Putz- und Aufräumplan, rund 19,99 $ im Jahr, ohne Foto) und
ChatGPT mit Foto (kostenlos, aber ohne Fortschritt, Stapel und Serie). Prüfung: Zeit vom Foto bis zum Start des
ersten Blocks im Rundgang und mit echten Personen.

### Bedarfsblatt

- **Wer zahlt wofür:** Menschen, die ausmisten wollen, aber nicht anfangen (Umzug, Platzmangel, Gäste, Kopf frei).
  Bezahlt wird für mehr als drei Raum-Fotos und für den laufenden Plan mit Timer und Serie.
- **Wie oft:** Anlass in Wellen (Frühjahr, Umzug, Jahreswechsel); pro Welle mehrere Räume über Wochen.
- **Heutige Alternative und Kosten:** Papierliste und Timer (0 €), Bücher und Videos (einmalig), Sweepy (Abo, rund
  19,99 $ im Jahr), professionelle Ordnungs-Hilfe (stundenweise, deutlich teurer).
- **Modell:** Jahresabo als Hauptangebot, Monatsabo daneben, kein Wochenabo. Entschieden (Niels, 2026-11-28): 7 Tage kostenlos, danach Abo, kein Einmalkauf, Jahr 26,99 € (10 % unter Clean AI).
- **Zurückstellen, wenn:** im Freigabetest Sperrfehler bleiben oder echte Tester nach dem ersten Plan nicht anfangen
  (Anspruch oben verfehlt). Fremde Kaufquoten sind nur Annahmen.

### Tabellen

Leichtraum nutzt keine Tabellen (keine Preise, Fristen oder Werte). Zeitspannen schätzt die KI; die App begrenzt sie
auf 1 bis 60 Minuten.

## 10. Punktzahl

Rechenweg wie in `docs/MESSLATTE.md` (erfüllt 2, teilweise 1, offen 0; je Teil umgerechnet).

- Allgemeine Messlatte (Teil A, 40 Punkte): **31,4** (33 von 42).
  Erfüllt: A1, A5, A7 (Zeitspannen, „nicht sicher erkannt“), A8, A10, A11 (Aufgaben streichen/hinzufügen, Zone
  umbenennen, „bleibt“ wird gemerkt), A14, A15, A16, A17, A18, A21 (Zustimmungs-Seite des Kerns).
  Teilweise: A3, A4, A6 (Bezahlseite und Profil aus dem Kern, nicht am Foto geprüft; kein Wochenabo mehr), A9 (Plan
  gespeichert, Stabilität nicht gemessen), A12 (Hinweis „in geschlossene Schränke sehe ich nicht“, ungeprüft), A13
  (Vorschläge als Vorschlag gekennzeichnet, keine Quelle nötig, aber nicht am Foto belegt), A20 (eigene Variante,
  Fotos neben Schwester-Apps noch nicht verglichen). Offen: A2 (Preis früh, Kern), A19 (Rundgang-Roboter).
- Nische (Teil B5): B5.1 und B5.3 passen nicht (keine Werte, kein Inventar). Weniger als drei passende Punkte, also
  höchstens 10 Punkte (Messlatte 2.2): **7,5** (3 von 4):
  B5.2 teilweise (Beschreibungsfeld und „bleibt“-Liste gehen an die KI, kein Neu-Auswerten), B5.4 erfüllt (Stapel-Liste teilen, frei).
- Eigenes Soll (40 Punkte): **35,0** (28 von 32).
- Summe (Fassung 2.2, vorläufig, Code-Stand d26ed0e): **73,9**. Nach Fassung 3.0 noch nicht bewertet, gibt nichts frei. Belegfotos unter `docs/qualitaet/Leichtraum/` fehlen noch; bis der
  Rundgang sie liefert, gelten die erfüllten Punkte streng genommen nur als „teilweise“. Maßgeblich ist die Zahl des
  Prüf-Strangs. Erlebnis-Zahl: vergibt der Prüfer.
- Offene Sperrpunkte: **A19** (kein Rundgang). Teilweise: A3, A4, A20.

## Vorlagen-Blatt (Messlatte 3.2 Nr. 34, „beste Vorlage“)

Grundlage: `docs/branche/funktionen/Leichtraum.md` (Stand 2026-11-28, keine fremde App installiert; prüfen bis 2027-05-28).
Eigene Umsetzung, kein fremder Code, keine fremden Bilder, Texte, Namen oder Figuren.

**Vorlage-Apps:** Clean AI (Foto ergibt Putz- und Aufräumplan, 4,7 Sterne bei 300 in den USA), Mopkin (Foto, kleine
Schritte, Energie-Frage, wachsende Welt), Tody (ruhiger Haushalts-Planer, 2.115 Bewertungen in Deutschland). Dazu einzelne
Ideen von „Zimmer aufräumen in Schritten“ (Vorlesen) und Rescalu (Entscheidung je Ding).

| Übernommen (Vorteil) | Vorbild | Stand |
| --- | --- | --- |
| Foto ergibt Aufgaben, die sich auf das Bild beziehen | Clean AI, Mopkin | gebaut |
| Kleine Schritte mit Dauer zum Abhaken, eine nach der anderen | Mopkin, Clean AI | gebaut (Zeitspanne, Schritte in der Uhr) |
| Frage nach Zeit und Kraft vor dem Plan | Mopkin | gebaut (Fragebogen, jederzeit auf „Heute“ und auf dem Ergebnis) |
| Etwas wächst mit jedem Tag | Mopkin | gebaut (Karte „Wird jeden Tag leichter“, ohne Figur) |
| Schritte vorlesen | Zimmer aufräumen | gebaut (Lautsprecher-Knopf in der Uhr) |
| Ruhige Startseite mit genau der nächsten Aufgabe | Tody | gebaut („Heute“) |
| Reihenfolge der Aufgaben frei wählen | Tody (Klage: nicht sortierbar) | gebaut („Als Nächstes“, „Später“) |
| Verlauf der erledigten Blöcke | Tody, Clean AI | gebaut („Verlauf“ unter Erfolge) |
| Ziele und Fortschritt | Clean AI, Tody | gebaut (Ausmist-Reise, Abzeichen, Serie mit Pausentag) |
| Erinnerungen | Tody, Clean AI | gebaut (täglich, nach dem ersten fertigen Block einmal angeboten; Ende der Uhr) |
| Export | Clean AI | gebaut (Stapel-Liste teilen, frei) |
| Entscheidung je Ding | Rescalu | gebaut (Hilfsfrage, Vorschlag, vier Stapel; der Mensch entscheidet) |
| Gemeinsames Zuhause für die Familie | Clean AI, Tody | fehlt (braucht Abgleich zwischen Geräten; Daten bleiben nur lokal, daher später prüfen) |
| Freiwillige Challenge („30 Tage“) | 465 Minimalismus | fehlt (später als freiwillige Runde) |

**Weggelassene Nachteile:** Bezahlseite vor dem ersten Foto (Clean AI), Gratis-Foto verbraucht ohne Plan (Zimmer
aufräumen), Bilder werden weiterverwendet (Clean AI), erfundenes Nachher-Bild (Clean my Room AI), Wochenabo,
Putzplan statt Ausmisten, Euro-Werte, Befehlston, Strafe bei verpasstem Tag.

**Eigenes obendrauf:** Zonen mit genau einer „Jetzt dran“, „Was dahinter liegt, kann ich nicht sehen“, echtes Vorher
und Nachher mit Schieberegler, eigenes „Warum“ auf dem Start, Personen und Unterlagen im Foto werden nicht ausgewertet,
„bleibt immer“-Liste, die die KI sich merkt.

### Messlatte 3.2: Hauptaufgabe, Tipper, Gedächtnis, Übergabe (Nr. 24, 29, 32, 33)

- **Die eine wiederkehrende Hauptaufgabe:** den nächsten kurzen Ausmist-Block anfangen. Hauptvorteil (Nr. 29): ein Foto
  wird zu einem Plan, der über Tage weiterläuft; der Start zeigt immer genau die nächste Aufgabe.
- **Tipper beim zweiten Mal:** App öffnen, „15 Minuten starten“: **1 Tipper** bis die Uhr läuft (Zielwert: höchstens 2).
  Neuer Raum: Kamera-Knopf, Foto, Auswerten, „Erste Aufgabe starten“: 4 Tipper. ChatGPT im Vergleich: neuer Chat, Foto
  anhängen, Bitte tippen, Antwort lesen, eigene Liste und Uhr nötig; am zweiten Tag weiß der Chat nicht, was erledigt ist.
- **Was die App sich merkt (nichts doppelt fragen):** Ziel („Dein Warum“), Blocklänge, Dinge, die immer bleiben, alle
  Räume mit Zonen, Aufgaben, Stapeln, Häkchen, Serie und Vorher-Foto.
- **Übergabe mit einem Tipper:** Stapel-Liste teilen (Spenden-Abgabe, Familie), Erinnerung am Ende der Uhr, tägliche
  Erinnerung. Noch offen: „Verkaufen“-Stapel direkt an Verkaufsklar übergeben.
- **Anpassen an Kraft (Funktionsvergleich Nr. 3):** auf „Heute“ die Wahl „5 Min. / 15 Min. / 1 Std.“, gilt sofort für
  die Uhr und den nächsten Plan.
- **Direktvergleich (Nr. 24):** noch nicht gelaufen; zehn typische Fotos (Schrank, Schreibtisch, Küche, Bad, Flur,
  Kinderzimmer, Keller, dunkles Foto, Foto ohne Raum, Foto mit Person) durch App und allgemeine KI, auszuführen vom
  Test-Strang. Bewertet wird: bezieht sich jede Aufgabe auf das Bild, ist die erste die leichteste, wird „nicht
  beurteilbar“ richtig gesagt, bleiben Person und Unterlagen unerwähnt.
- **Korrigieren und neu auswerten (Nr. 32):** Aufgaben streichen, eigene hinzufügen, Zonen umbenennen, Entscheidung je
  Ding ändern, Nachher-Foto erneut aufnehmen. Noch offen: Plan mit Korrekturen neu auswerten lassen.

### Funktionsvergleich (Sammelzweig, 2026-11-28) eingebaut

- Frage vor dem Plan „5 Minuten, 15 Minuten oder eine Stunde?“ (Vorbild Mopkin, Cozymus): Fragebogen-Frage 2, statt
  30 Minuten jetzt eine Stunde.
- Schritte vorlesen: Lautsprecher-Knopf oben im Ausmist-Block liest Aufgabe und Schritte vor.
- Etwas, das mit jedem Tag sichtbar wächst: Karte „Wird jeden Tag leichter“ auf „Heute“, ein Balken je Ausmist-Tag,
  aufsummierte Minuten, dazu „Dinge weg“.
- Datenschutz-Satz vor dem ersten Foto: vor der Kamera und im Plan-Überblick, Zustimmung aus dem Kern.
- Fehlversuch zählt nie: unbrauchbare Fotos und Nachher-Fotos kosten keine Gratis-Auswertung.
- Preis: 7 Tage kostenlos, dann Abo, Jahr 26,99 € (10 % unter Clean AI), entschieden von Niels.

### Neue Marktfunde (Runde 3) eingearbeitet

- Pflicht „Plan bleibt auffindbar, abhakbar und änderbar“: erfüllt durch Reiter „Räume“ (jeder Raum mit Aufgaben,
  Stapeln, Häkchen, eigene Aufgaben, Zonen umbenennen).
- Vorsprung „kein Einrichten“: zwei Fragen, dann sofort das erste Foto. „Preis nahe Sweepy (19,99 $ im Jahr)“:
  Jahresabo als Hauptangebot, kein Wochenabo; den Preis selbst legt der Inhaber in App Store Connect fest.
- Vermeiden „erzeugtes Aufgeräumt-Bild“: gibt es nicht, nur echte Vorher-/Nachher-Fotos. „Befehlston“: Vorschläge
  als Fragen und Vorschläge („Vorschlag: spenden“), der Mensch entscheidet.
- A17 neu: Datenschutz-Satz im neuen Wortlaut, nennt auch die mitgeschickten Angaben (Ziel, Zeit pro Block).

## 11. Verlauf der Runden

| Runde | Datum | Punktzahl | Was besser wurde |
| --- | --- | --- | --- |
| Vorab | 2026-11-28 | keine | Bauvorgabe geschrieben, vor dem Bau; Marktdaten dünn |
| 1 | 2026-11-28 | 81,4 (Fassung 1.2) | Umbau nach Bauvorgabe: kein Euro-Wert, keine Raum-Note, der Mensch entscheidet je Ding (Hilfsfrage, Vorschlag, vier Stapel), Zeitspannen mit Grund, eine Zone „Jetzt dran“, Aufgaben änderbar, Pausentag in der Serie, nur zwei Fragen, kein Wochenabo, Zustimmung vor dem ersten Foto |
| 2 | 2026-11-28 | 73,9 (Fassung 2.2, vorläufig) | Zustimmung aus dem Kern, A17-Satz neu, Marktfunde Runde 3; Teil B jetzt mit 10er-Deckel gerechnet |

Nächste Runde: Rundgang-Roboter (A19), Testfotos für P1/F3/F4/A12, Bildschirmfotos neben Schwester-Apps (A20),
Nachrecherche der KI-Ausmist-Apps, Neu-Auswerten mit Korrekturen (B5.2).
