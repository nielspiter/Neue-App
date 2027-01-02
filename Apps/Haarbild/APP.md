# Haarbild (Arbeitsname)

**Zweck:** Haar und Kopfhaut fotografieren und über Monate ehrlich vergleichen: Haardichte je Zone,
Norwood-/Ludwig-Stufe als Schätzung, Kopfhaut-Zustand und eine Pflege-Routine zum Abhaken.

**Zielgruppe:** Erwachsene (18+) in Deutschland und Österreich, die lichter werdendes Haar beobachten oder ihre Kopfhaut
pflegen wollen, ohne jeden Tag im Spiegel zu suchen.

| Was | Wert |
|---|---|
| Bundle-ID | `com.nielspiter.haarbild` |
| Proxy-ID | `hair` (`proxy/src/recipes/hair.ts`) |
| Abos | `haarbild.premium.yearly` (Vorschlag 34,99 €, 7 Tage gratis), `haarbild.premium.monthly` (7,99 €). Bewusst kein Wochen-Abo (Haar ändert sich über Monate) |
| Gratis | 3 Haar-Checks; Verlauf, Vergleich und Bericht bleiben immer frei |
| Aufbau | flache Leiste mit drei Wörtern (Heute, Vergleich, Ich), Einstieg mit der Naht, eigener Fragebogen (`HairQuestions`) mit Fotostreifen zum Antippen, Plan auf einer Seite, eigene Bezahlseite `HairPaywall`, Kamera ohne Rahmen mit dem halben alten Foto, eine Schrift ohne Serifen, keine Karten, kein Verlauf als Schmuck |
| Farben | Seite `#FFFFFF` (dunkel `#0F1013`), Schrift und Knopf `#17181C` (dunkel `#F2F3F5`), Hellblau `#00A3E0` (dunkel `#3DBCEF`) nur für „hier beginnt das neueste Foto“. Regeln in `LEITBILD.md` |
| Sprachen | DE, EN, FR, ES, IT, PT, NL, PL, Umschalter unter „Ich“. Texte nur in `tools/texte_a.py` und `tools/texte_b.py` ändern, dann `python3 tools/texte.py` |

## Eigener Nutzen
- **Die Naht:** dieselbe Stelle des Kopfes aus zwei Zeiten, links das alte, rechts das neue Foto, dazwischen eine hellblaue Kante zum
  Ziehen. Einstieg, Kamera, Ergebnis, Vergleich und Detailseite (`Sources/Views/Naht.swift`). Aus vielen Fotos wird ein Streifen je Check:
  groß auf Heute, klein bei den Terminen und auf der Bezahlseite. Naht und Streifen gibt es nur für Checks, die für den Verlauf zählen; sonst stehen zwei Fotos mit
  Abstand da und der Satz „Nicht vergleichbar“.
- **Eine Zählweise:** Ein Check füllt einen Platz im halben Jahr („3 von 7“). Mehrere Checks zum selben Termin zählen einmal
  (`HairMath.perPlace`, gleich mit `HalfYear`); Gratis-Checks stehen in derselben Form da („3 von 3“).
- **Nutzen zwischen den Terminen:** Mit nur einem Startbild bietet „Heute“ an, ein älteres Foto aus der Mediathek danebenzulegen (gratis,
  ohne Auswertung). Mit Abo, auch in den Gratis-Tagen, dazu eine Gegenprobe: Sie zeigt, ob Licht und Winkel gleich sind.
- **Pflege von Foto zu Foto:** Unter „Ich“, Pflege stehen je Foto die seit dem vorigen abgehakten Schritte, ohne Aussage zur Wirkung.
- **Gleiche Aufnahme:** Vor der Kamera stehen die Fotos vom letzten Mal, vier Regeln und die kurze Frage nach nassem, deutlich anders geschnittenem, gefärbtem oder rasiertem Haar. In der Kamera steht links die Hälfte des
  letzten Fotos, rechts läuft das Kamerabild (`SeamTemplate`); beim ersten Mal hilft ein gezeichneter Umriss (`HeadOutline`). Die
  Wasserwaage sagt, wohin man drehen soll.
- **Ehrliches Urteil in einem Satz:** „Kein Unterschied erkennbar“, „Noch kein sicherer Unterschied“, „Ansatz etwas lichter“ (ab drei Punkten, auch seit dem Startbild, und bei „sehr licht“
  „deutlich lichter“), „Etwas dichter“ oder „Nicht vergleichbar“. Stufen in Worten mit einer Skala aus drei Feldern (licht, mittel, dicht; „sehr licht“ füllt keines), keine Zahl.
  Gemeldet wird eine Veränderung frühestens ab dem vierten sicheren Check (Abstand ab 14 Kalendertagen): die ersten zwei gegen die letzten
  zwei, im Mittel ab 3 Punkten und jedes Paar ab 2,5. Ab dem sechsten Check die ersten drei gegen die letzten drei, im Mittel ab 2 Punkten,
  mindestens sechs der neun Paare ab 1,5 und keines in die andere Richtung. Ein Sprung gleich nach dem Startbild zählt nur, wenn die letzten drei
  Checks im Mittel 5,5 Punkte vom Startbild abweichen. Weicht es vom Mittel aller Checks danach ab 2 Punkten ab, steht offen da, dass das erste
  Foto anders aussieht, dazu der Rat zur Hautarztpraxis bei plötzlichem Ausfall und der Ausweg, dieses Foto aus dem Vergleich zu nehmen.
  Jeder Bereich zählt für sich. Urteil, Stufe, Abzeichen und PDF lesen dieselbe Quelle (`HairMath.states`, `Sources/HairTrend.swift`).
  Fotos mit niedriger Sicherheit, nassem Haar oder ungleichem Licht bestätigen nie etwas, und der Grund steht überall dabei.
  Gerechnet (Zufallsreihen, sieben Checks, drei Bereiche, ganze Zahlen), falsche Meldungen je Halbjahr bei Streuung je Bereich / gemeinsam:
  0,4/0,3 0 %, 0,6/0,4 1,6 %, 0,75/0,5 6,3 %, 0,9/0,6 14 %; 0,6/0,4 mit 10 % Ausreißer-Fotos (3 Punkte) 9,3 %, mit Ausreißern einzeln je Bereich 12 %.
  Ein Rückgang um 3 Punkte wird dabei zu 87 bis 97 % erkannt, ein langsamer (8 auf 5 in einem halben Jahr) nur zu 50 bis 56 %, drei Checks
  später zu 80 bis 88 %. Über ein ganzes Jahr fallen mehr Falschmeldungen an (0,6/0,4: 4 %, mit Ausreißer-Fotos 22 %).
  Die Streuung der echten KI ist noch nicht gemessen; danach die Schwellen prüfen.
- **Rat zur Hautarztpraxis bei „lichter“:** Ist weniger Haar bestätigt, steht an Ergebnis, Heute, Vergleich, Einzelansicht und bei zwei Checks im Großen
  immer der Satz, die Ursache in einer Hautarztpraxis klären zu lassen (`StoryNotes.advice`), unabhängig von der KI.
- **Starker oder plötzlicher Ausfall wird angetippt, nie aus Text gelesen:** Ein freiwilliger Schalter beim Nachfragen. Nur er löst den Hinweis und die Zeile
  „Selbst angegeben“ im PDF aus (`HairCheck.hasLoss`, eine Stelle). Klingt eine Notiz nach Ausfall oder rät die KI erst seit der Notiz zur Praxis, fragt die
  App danach und nennt dabei immer den allgemeinen Rat (`loss.ask`). Die offene Frage wird am Check gemerkt (`Symptom.lossAsked`) und steht am Ergebnis, auch bei
  unbrauchbarem Foto, auf „Heute“ und in der Einzelansicht, nie im PDF oder im geteilten Text. Andere Beschwerden aus dem Text und Hinweise aus älteren Checks
  stehen ebenso als Frage da. „Trifft nicht zu“ schließt die Fragen (`HairCheck.declined`); die Notiz bleibt. Wird der Schalter wieder ausgeschaltet, kommt die Frage zurück.
- **Eigener Eindruck neben dem Urteil:** Bei jedem Vergleich kann man antippen „Lichter“, „Gleich“ oder „Dichter“ (nur auf dem iPhone,
  geht nicht an die KI). Sagt das Urteil aus den Fotos etwas anderes (auch bei eingeschaltetem Schalter für starken Ausfall), stehen
  beide nebeneinander, mit möglichem Grund und Rat zum nächsten Foto (`FeelingSection`). `tools/texte.py` würde derzeit vier direkt in
  den Textdateien geänderte Texte zurücksetzen (`care.hair`, `care.open`, `care.wash.why`, `q.care.sub`).
- **Offen gesagt:** Unter „Kein Unterschied“ (erste sechs Checks) und „Noch kein sicherer Unterschied“ steht, dass ein langsamer Rückgang oft erst
  nach einem halben Jahr oder später sichtbar wird und man bei Sorgen nicht auf die App warten soll. Bei „nicht sicher“ steht, was das
  heißt und was das nächste Foto besser macht. Die Planseite vor dem ersten Check und die Bezahlseite vor dem Kauf sagen, dass ein sicherer
  Vergleich frühestens ab dem vierten Check möglich ist. „Gleich geblieben“ gibt es erst nach sechs sicheren Checks ohne offene Abweichung, auch nicht vom Startbild.
- **Immer wieder neu begonnen:** Gefragt ist der Unterschied zum letzten Foto (andere Haarfarbe, viel kürzer oder länger, frisch rasiert). Kommen nach zwei
  Unterbrechungen keine vier passenden Checks zusammen, steht da „Kein Vergleich: Haar zu oft verändert“, daneben das allererste Startbild mit den Stufen
  von damals und jetzt. Auch nach einem einzelnen Neubeginn wird genannt, wenn es jetzt um mindestens drei Punkte lichter aussieht als auf dem ersten Startbild.
- **Immer unsicher:** Ab dem zweiten unsicheren Foto in Folge sagt die App, dass damit kein Vergleich gelingt.
- **Startbild:** wird so streng geprüft wie jeder Vergleich. Ist die Aufnahme unsicher, bittet die App um ein neues Foto, ohne Gratis-Check. Wer das Ergebnis trotzdem ansieht, verbraucht einen. Nach
  Schneiden, Färben oder Rasieren wird der Check auf Wunsch neues Startbild.
- **Stufe als Schätzung:** ähnelt Norwood 1–7 oder Ludwig I–III, als Spanne; sonst „kein typisches Muster“.
- **Vergleich:** drei Bereiche mal drei Checks, auf Wunsch zwei beliebige Checks im Großen mit Naht oder nebeneinander, darunter alle
  Checks, die Termine des Halbjahres (alle 4, 6 oder 8 Wochen, danach beginnt das nächste) und was sich geändert hat (neues Shampoo, Behandlung).
- **Pflege zum Abhaken** aus den eigenen Angaben (Haartyp, Wäschen, bisherige Pflege auf der Pflege-Seite) und aus dem letzten Check, Bericht für die Praxis als PDF (A4, mehrere Seiten).

- **Hauptaktion immer als Knopf:** „Heute“ (neue Gestaltung) hat in jedem Zustand unten einen festen Knopf: „Fotos vergleichen“, „Check starten“, „Neues Foto machen“ oder „Älteres Foto danebenlegen“.
- **Kein Widerspruch am Knopf:** Ist gerade kein Vergleich möglich (Haar zu oft verändert oder das neueste Foto zählt nicht), heißt der Hauptknopf auf „Heute“
  „Neues Foto machen“; „Fotos nebeneinander ansehen“ ist der zweite Weg. Im Text stehen nur die Bereiche, deren Stufe sich geändert hat.

## Neue Gestaltung zum Testen
„Heute“ gibt es zusätzlich als Montage „Übereinander“ (`Sources/Montage.swift` Regeln, Maße und Worte, `Sources/Views/MontageView.swift`, Seite in `TodayView.montagePage`): zwei Fotos randlos bis unter die Uhr (weiße Uhr auf dunklem Verlauf, `ClockTone`; das obere Foto zeigt dafür einen zusätzlichen Streifen, `Montage.lead`),
derselben Stelle im gleichen Ausschnitt (`HairZone.pair`, randbreit: Ansatz und ein Streifen Stirn), oben das Startbild, unten das neueste („…, neu“), dazwischen eine schmale Fuge in Seitenfarbe (kein Hellblau: eine blaue Linie im Foto las sich wie der Haaransatz), der Tag auf jedem Foto. Der Ausschnitt ist bei beiden deckungsgleich; eine automatische Ausrichtung am Haaransatz gibt es bewusst nicht, sie würde eine Veränderung verdecken. Das Urteil steht groß unter den Fotos („Kein Unterschied / seit 5. November“) und nennt den Bezug („seit …“, „als am …“).
Weiße Ecken gibt es hier nicht, weil der Ausschnitt den Bereich schon zeigt. Die Höhe der Fotos ergibt sich aus dem Platz, den Rat und Pflichthinweis übrig lassen (`PageFlex`).
Direkt unter den Fotos, noch vor dem Urteil, eine Reihe mit Ansatz, Oberkopf und Wirbel (sie steuert die Fotos; nur in den größten Schriften steht sie unter dem Knopf), als ruhige Kapseln (`ZoneStatus`), der gezeigte gefüllt. Sagt die Überschrift das Ergebnis schon für alle drei, steht dort nur der Name; weicht einer ab, trägt jeder sein Wort („deutlich lichter“, „gleich“, `Montage.shownWords`), VoiceOver nennt es immer; Antippen zeigt diesen Bereich in den großen Fotos, die Überschrift bleibt beim Urteil. Nach dem Urteil EINE Aussage in drei kurzen Sätzen (`CalmAdvice`): wie spät ein langsamer Rückgang zu sehen ist, darunter klein der Rat zur Hautarztpraxis und leise der Pflichthinweis, jeder in eigener Zeile, immer ganz zu lesen, ohne Pfeil, alles im ersten Bild; den vollen Wortlaut zeigt „Mehr“ weiter unten. Hat sich der Ansatz verändert, liegt der Ausschnitt beider Fotos etwas höher (`Montage.crop`); eine Markierung gibt es nicht, weil die App nur den Bereich kennt, nicht die Stelle im Foto. „Neuer Check in … Tagen“ steht als ruhige Zeile fest über dem Knopf (auf dem SE mit Hinweis auf die Praxis und bei „immer unsicher“ weiter unten). Die Dichte-Stufe steht nicht auf dieser Seite: Ein Tipp auf die Fotos öffnet die Einzelansicht, dort steht sie (auch unter „Vergleich“).
Ziehbare Kante und dritter Check: im Vergleich. Zählt das neueste Foto nicht oder liegt ein neues Startbild dazwischen, bleibt eine breite Lücke (`HairMath.hasGap`).
Hinweis auf die Praxis, Rat zur Hautarztpraxis bei „lichter“ und „Behandlung nicht wegen dieser Fotos beenden“ stehen in einem gemeinsamen grauen Block mit fester Rangfolge (`MontageAdvice`, `AdviceBlock`), jeder mit fettem Anfang und durch eine feine Linie getrennt; der Schalter für starken Ausfall und der Satz zum langsamen Rückgang folgen dann darunter; steht „lichter“ nicht in der Überschrift, bleibt der ganze Absatz.
Zählt das neueste Foto nicht, stehen der Grund in höchstens zwei Stichworten, der letzte gültige Stand in einem Satz, der Schutzhinweis und die passenden Regeln für das nächste Foto da,
der Rest hinter „Mehr“ (`OutWords`); ein Rat wegen weniger Haar bleibt immer offen. Der Pflichthinweis steht in zwei Rängen: nennt der Rat die Praxis schon, steht darunter leise „keine ärztliche Beratung“, sonst der ganze Hinweis in zwei Zeilen (`CareNote`): zuerst die Anlässe für die Hautarztpraxis in voller Schriftfarbe, darunter leise „keine ärztliche Beratung“. „Langsamer Rückgang …“ steht unter dem Urteil, der ganze Satz einen Tipp entfernt; bei „noch nicht sicher“, Neubeginn oder weniger Haar immer ganz.
Ausnahme „immer unsicher“ (`UnsureWords`, ab dem zweiten unsicheren Foto in Folge): EIN Rat zum nächsten Foto, darunter immer offen die zwei Schutzaussagen (bei Sorgen, plötzlichem Ausfall, Rötung oder Schmerzen Hautarztpraxis; Behandlung nicht wegen der Fotos beenden), alle ganzen Sätze hinter dem Pfeil am Rat. Der Knopf heißt dann „Neues Foto machen“, solange ein Check frei ist. Bei bestätigt weniger Haar oder abweichendem Startbild bleibt alles offen.
Startbild allein und leerer Stand: gleicher Aufbau, darunter gleich hoch ein gestrichelter leerer Rahmen mit Kopfform (`EmptyPhotoPlace`): „Hier kommt dein erstes Foto hin“ (Antippen wie der Hauptknopf) oder der Tag des nächsten Checks. „Beispiele, mit KI erzeugt“ steht auf dem Foto unten rechts, in den größten Schriften darunter. „Pflege heute“ beginnt unter dem ersten Bild, wenn nicht mindestens zwei Zeilen hineinpassen. In den größten Schriften rollen die Knöpfe mit. Umschalten: „Ich“, Zeile „Gestaltung zum Testen“, nur in Testversionen (`LookVariant.swift`,
voreingestellt „Bisher“, `-lookVariant bold`). Vor dem Einreichen `LookVariant.inThisBuild` auf `false`.

## Abstand zu den Geschwistern (Apple 4.3)
- **Stilfaden** bewertet Kleidung und baut einen Kleiderschrank, **Farbsaison** bestimmt einmal den Farbtyp und zeigt Paletten.
  Haarbild bewertet kein Aussehen und gibt keine Stil-Tipps: Es misst denselben Kopf über Monate an drei festen Stellen und lebt vom
  Vergleich zweier gleicher Fotos. Eigene Daten (Checks mit Zonen, Termine, Behandlungen), eigene Kamera-Vorlage, eigener Bericht,
  eigenes Bild (Naht und Streifen aus eigenen Fotos statt Fäden oder Farbflächen), andere Leiste, andere Farben und andere Schrift.

## Datenblatt (was das Gerät verlässt)

Gespeichert wird nur auf dem iPhone. Zur Auswertung gehen erst nach der Zustimmung im Kern, je Check einmal, über den
Vermittler (Cloudflare Worker, speichert nichts) an den KI-Dienst (derzeit OpenAI):

| Feld | Woher | Warum |
| --- | --- | --- |
| 1 bis 3 Fotos (Ansatz, Oberkopf, Wirbel), verkleinert, ohne Ort und Kameradaten | Kamera | Auswertung |
| `sex`, `age` | Fragebogen | Skala (Norwood/Ludwig), 18+-Prüfung |
| `concern`, `onset` | Fragebogen | Zonen-Fokus, Hautarzt-Hinweis bei plötzlichem Ausfall |
| `hair_type`, `washes_per_week` | Pflege-Seite, nur wenn dort angegeben | Pflege-Vorschläge mit Grund |
| `has_previous` (nur „yes“) | Gerät | Vergleichbarkeit der Aufnahme beurteilen |
| `photos` (fester Satz zur Reihenfolge) | App | Zuordnung der Fotos |
| `services` (Name des KI-Dienstes, dem zugestimmt wurde) | Kern | Der Vermittler sendet nur an diesen Dienst |
| `user_correction` (freiwillig) | „Nachfragen“ im Ergebnis | Frage zum Ergebnis oder Ergänzung; dieselben Fotos werden neu ausgewertet |
| Sprache, Region, App-Kennung | App | Antwortsprache, Rezept |
| zufällige Gerätekennung (Kopfzeile) | App | Grenze der Anfragen je Minute |

Nicht gesendet: frühere Werte und Stufen, Behandlungen, Pflege-Protokoll, Korrekturen, Name, Kontaktdaten. Behandlungen
würden das Urteil färben (Messlatte 3.0). Prüfung am gebauten Stand: `Tests/DataSheetTests.swift` fängt eine echte Anfrage ab
und vergleicht Felder und Kopfzeilen mit dieser Liste (A17). Offen: kein Aufruf vor Zustimmung, keine Fotos in Protokollen
des Vermittlers (Kern und Vermittler).

## Schutz
- Ab 18 über das Geburtsjahr. Wird jemand in diesem Kalenderjahr erst 18, fragt die App nach. Die KI wertet keine Fotos aus, auf denen jemand minderjährig wirken könnte.
- Keine Medikamente, Wirkstoffe, Präparate, Transplantationen oder Kliniken (in der KI-Anweisung verboten).
  Wer schon eine ärztliche Behandlung hat, kann sie nur abhaken.
- Hautarzt-Hinweis bei Angabe „plötzlich“ im Fragebogen und wenn die KI kreisrunde Stellen, Rötung, Schuppung,
  Wunden oder büschelweisen Ausfall sieht. Der Schalter „Haare fallen plötzlich oder stark aus“ zeigt ihn sofort;
  eingetippte Schmerzen, Brennen, Narben, Wunden oder kreisrunde Stellen stehen als Frage da, auf dem iPhone, in acht Sprachen (`Sources/Symptoms.swift`), auch bei unbrauchbarem Foto. Gespeichert wird nur die Art, nicht der Text. Keine Diagnose.
- Bei „lichter“ oder „noch kein sicherer Unterschied“ und laufender Behandlung: Rat, nichts ohne Rückfrage in der Praxis zu beenden.
- Check früher als zwei Wochen nach dem letzten: freundlicher Hinweis, dass man noch kaum etwas sieht.
- Hinweis „keine ärztliche Beratung“ auf jeder Seite mit Werten.
- Keine Zusage zu Haarwuchs: Beim Schritt Massage steht ausdrücklich, dass Haarwuchs dadurch nicht belegt ist.
- Das Beispiel-Ergebnis gibt es nur in Test-Builds. In der echten App kommt ohne eingerichteten Dienst eine Fehlermeldung, nie eine erfundene Einschätzung.
- Beispielbilder sind mit KI erzeugt (OpenAI), Dezember 2026; die Menschen gibt es nicht (Herkunft: `BILDNACHWEISE.md`). Eigener Kopf braun, in den Fragen grau, schwarz, blond. Rechts unter dem Bild steht überall derselbe Satz: „Beispiele, mit KI erzeugt“.

## Fotos vor dem Store
Alle Beispielbilder sind mit KI erzeugt. Echte Fotos wären vor dem Start besser, von einer erwachsenen Person mit schriftlicher Einwilligung, ohne erkennbares
Gesicht, 3:4 hochkant, mindestens 1200 × 1600, Tageslicht von vorn, trockenes Haar:
1. Ansatz von vorn, Haare zurückgestrichen, beide Schläfen im Bild, unten bis knapp über die Brauen: 3 Aufnahmen im Abstand von Tagen
   (ersetzen `demo-ansatz-frueher` und `demo-scan`).
2. Oberkopf von oben, gerade Scheitellinie in der Mitte: 2 Aufnahmen (`demo-oberkopf-…`).
3. Wirbel von hinten oben, Wirbel in der Bildmitte: 2 Aufnahmen (`demo-wirbel-…`).
4. Ansatz einer zweiten Person mit deutlich höherem Ansatz, nur für „etwas lichter“ in Werbung und Test (ersetzt `demo-ansatz-lichter`).

## Offene Punkte
- Preise: Die App zeigt immer die Preise von Apple. Vorschlag oben 34,99 € und 7,99 €; auf Bildschirmfotos ohne Apple-Antwort stehen
  die Beispielpreise des Kerns (29,99 € und 4,99 €). Der Inhaber legt sie in App Store Connect fest.
- 7 Gratis-Tage enthalten beim Takt von 4 Wochen oft keinen fälligen Check. Aufgefangen durch älteres Foto und Gegenprobe; ob Länge und
  Preis so bleiben, entscheidet der Inhaber.
- Name „Haarbild“ ist ein Arbeitsname (Markenrecherche vor dem Start).
- App-Store-Einstufung 18+ und Fragebogen „Medizinische Informationen“ in App Store Connect.
- Datenschutzseite: Name und Anschrift eintragen (`docs/haarbild/privacy.html`). Kopffotos können Gesundheitsdaten
  sein (DSGVO Art. 9): Einwilligungstext vor dem Start rechtlich prüfen.
- App-ID und App in App Store Connect anlegen (macht der Apple-Thread).

## Widget

Startbildschirm- und Sperrbildschirm-Widget „Nächster Haar-Check“: liest aus der App-Gruppe `group.com.nielspiter.haarbild` nur den Termin des nächsten Checks und die Zahl der heute abgehakten Routine-Schritte. Keine Fotos, keine Einschätzung, nichts davon wird verschickt. Zeigt die Tage bis zum nächsten Check als große Zahl, am Tag selbst das Zeichen in Hellblau, und spricht die in der App gewählte Sprache. Für TestFlight müssen App-Gruppe und die Kennung `com.nielspiter.haarbild.widget` bei Apple angelegt sein (wie bei GainPlate).
