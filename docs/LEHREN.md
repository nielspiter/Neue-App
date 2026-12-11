# Lehren aus GainPlate für alle weiteren Apps

Stand 2.12.2026. Diese Datei sammelt laufend, was sich bei GainPlate bewährt hat oder schiefging, damit jede weitere
App es von Anfang an übernimmt. Sie wird in jeder Schleifen-Runde fortgeschrieben. Verbindlich bleibt die Messlatte
(`docs/MESSLATTE.md`); hier steht die Kurzfassung mit dem Warum und dem Ort, an dem die Lehre umgesetzt ist.
Kennzeichnung: **fest** (entschieden und erprobt), **vorläufig** (entschieden, aber noch nicht an GainPlate bestanden).

## 1. Vorgehen
- **fest** Erst eine App bis zur Marktreife, dann zwei, dann die übrigen. Bauen weiterer Apps erst, wenn Foto-Messung,
  Menü-Aufbau und Design an der ersten App bestanden sind. Vorarbeit (Markt, Soll, Videos) läuft vorher.
- **fest** Ein vollständiges Video der führenden Konkurrenz-App bringt mehr als jede Textrecherche. Vor dem Soll-Konzept
  einer App: Video des Marktführers und eines kleinen Mitbewerbers lückenlos auswerten (Funktionen, Wege, Bewegung).
- **fest** Maßstab ist der volle Funktionsumfang des Marktführers plus die besten Einzelideen der Nische plus eine eigene
  Alleinstellung. Nichts wegen Aufwand kürzen. Darstellung, Namen und Abläufe eigenständig.
- **fest** Entscheidungen des Inhabers laufen über eine Liste mit Empfehlung, Alternativen, Folgen und Frist, nie als
  Zwischenfrage. Laufende Kosten werden je Nutzer und Monat gegen den Abopreis gezeigt.
- **fest** Unabhängiger Prüfer legt Kriterien vor der Messung fest und friert sie ein. Nur sein Urteil zählt für die
  Freigabe. Ein zweites KI-Modell liest Konzepte und Bildschirmfotos gegen.

## 2. Foto-Schätzung
- **fest** Ein Foto allein trägt bei Mengen etwa ±30 %. Ein teureres Modell ändert das nicht (gemessen). Deshalb kein
  Genauigkeitsversprechen, in keiner App.
- **vorläufig** Darstellung: eine gerundete Zahl mit „ca.“, Hinweis mit Größenordnung direkt am Ergebnis; „ca.“ bleibt auch
  nach dem Eintragen überall (Tagebuch, Summen, Export, Widget), fest sind nur selbst eingegebene Werte, Packung und
  Listen-Einträge (Messlatte 38a, G-15 Fassung d). Für andere Apps (Preis, Maße) dieselbe Logik: Schätzung sichtbar als
  Schätzung; das Eintragen macht sie nicht zur Messung.
- **fest** Messen nur an Fällen mit bekannter Wahrheit. Drei Sätze: Einstellen, Wertung (frisch), verdeckt. An Wertung
  und verdeckt wird nie nachgestellt. Mindestens dreifach wiederholen, weil dasselbe Foto streut.
- **fest** Schwachstellen liegen an den Rändern (bei GainPlate kleine Portionen). Jede App braucht eine eigene Prüfung
  ihrer Randfälle und eine gezielte Rückfrage dafür.
- **fest** Messen kostet wenig, aber nur nach einer Änderung. Kostenaufteilung je Aufruf mitschreiben.

## 3. Kosten und Bezahlmodell
- **fest** Wer nicht zahlt, darf nach dem Test keine KI-Kosten verursachen. Gratis bleibt nur, was nichts kostet.
- **fest** Tagesgrenze so, dass auch ein Vielnutzer im Jahresabo kein Minus macht (GainPlate: Test 5, Abo 8 Fotos).
  Rechnung: Kosten je Foto mal Grenze mal 30 gegen den Netto-Erlös des Jahresabos je Monat.
- **fest** Gleichbleibenden Teil der KI-Anweisung wortgleich nach vorne, alles Wechselnde hinter das Bild; Kennung für
  den Zwischenspeicher je Rezept und Sprache (Kern, vw10q6 b671b7c8).
- **vorläufig** Günstigere Anbieter werden an denselben Fällen verglichen; Wechsel nur bei gleicher Güte.
- **fest** Wege ohne KI (Strichcode, Suche, Verlauf, „noch einmal dasselbe“) sind der größte Kostenhebel und zugleich
  der schnellste Weg für den Nutzer. Jede App braucht ihre Entsprechung.

## 4. Aufbau und Bedienung
- **fest** Kaskaden-Prinzip (Messlatte 41): drei Ebenen, jede Funktion genau ein Stammplatz, Tiefe wird mit Inhalt
  angekündigt, Voreinstellungen machen Ebene 3 unnötig.
- **fest** Eine Navigationskarte auf Papier reicht nicht als Nachweis. Abgenommen wird an lückenlosen Bildfolgen echter
  Aufgaben mit demselben Datenbestand, vom Einstieg bis zum Rücksprung (Urteil frage-aufgaben-1).
- **fest** Jede Aktion nennt ihr Ziel, bestätigt mit dem konkreten Ergebnis und bietet den nächsten Schritt an
  (Muster: „Gespeichert für …“, „Im Wochen-Abgleich ansehen“).
- **fest** Texte dürfen nichts versprechen, was der Tipp nicht tut („trägt ein“ gegen „öffnet“).
- **fest** Schutz-Ansichten müssen auch Vorschauzeilen, Widgets, Export und Sicherung filtern, nicht nur die Zielseite.
  Schutz und zahlenarm sind zwei sichtbar verschiedene Zustände.

## 5. Design
- **fest** Premium-Leitfaden (`docs/design/PREMIUM_LEITFADEN.md`): ruhig, Systemschrift, Farbe nur mit Bedeutung, ein
  Signatur-Moment je App, Bewegungsregeln B-1 bis B-10. Wirkt wie ein großer Anbieter, ohne erfundene Zahlen.
- **fest** Blätter über Inhalt deckend, Titel nie abgeschnitten, Entscheidendes vor der Haupttaste sichtbar.

## 6. Technik und Ablauf
- **fest** Nutzerdaten nur lokal; übertragen wird nur, was im Datenblatt steht. Konto-Funktionen des Marktführers als
  gleichwertige lokale Lösung (Sicherung mit Schlüssel statt Cloud-Konto).
- **fest** Während eine App im Mittelpunkt steht, baut die CI nur Kern und diese App. Danach einmal alle Apps gegen den
  neuen Kern bauen und Brüche beheben, bevor weitergebaut wird.
- **fest** Was nur am echten Gerät prüfbar ist (Kauf, Widget, Tiefensensor), früh als Schritt für den Inhaber einplanen.
- **fest** Schalter, die per Startargument gesetzt werden (z. B. `-newSurface YES`), nie mit `object(forKey:) as? Bool` lesen: Das Argument kommt als Text „YES“ an, der Ab-Werk-Wert greift, und kein Test wird rot. Immer `bool(forKey:)` plus Test mit Text „YES“. Nach jedem Fotolauf ein Bild prüfen, ob die erwartete Fassung zu sehen ist. (GainPlate 5.12.2026: alle Fotoläufe seit 259454da zeigten trotz Argument die alte Oberfläche; Fix 95728c34.)

- **Zeitfresser messen, bevor man optimiert, und zwar von Anfang an.** Bei GainPlate liefen Bau und Bildschirmfotos wochenlang in einem Lauf (40 bis 55 Minuten, davon 30 bis 45 nur Fotos). Aufgefallen ist es erst, als jemand die Dauer je Schritt angesehen hat. Jede neue App startet mit getrennten Läufen (bauen und testen schnell, Fotos auf Abruf) und jede Runde prüft zuerst die Laufzeiten.
- **Bezahlte Tests nur nach Gesamtplan.** Zweck, Anzahl, Summe bis zur Marktreife und ein festes Ende, dazu Kosten je Test-Nutzer und je Abonnent gegen den erwarteten Umsatz (etwa 5 $ je Nutzer und Monat). *Überholt 4.12.:* „GainPlate 15 € fest, jede weitere App 3 bis 5 €“. Es gilt Handbuch Teil E (kein Monatsbetrag, Zweck und Kosten je Lauf vorher in `docs/RUNDEN.md`).
- **Fragen an den Inhaber als Fragebogen zum Ankreuzen** mit vorausgewählter Empfehlung und eigenem Textfeld, höchstens ein Durchlauf am Tag, keine langen Listen.

- **Modellwahl einmal messen, dann Schluss.** Sieben Modelle auf denselben 20 Tellern kosteten zusammen etwa 0,20 €, der Bestätigungslauf 0,40 €. Ergebnis: Kein Modell schafft kleine Portionen sauber; ein günstiges Google-Modell ist bei Kalorien gleich gut, bei Eiweiß schlechter. Erst klein vergleichen, dann nur den Besten bestätigen, und eine Anpassung vorab an gespeicherten Antworten prüfen, bevor ein Lauf bezahlt wird.
- **Grenzen des Fotos ehrlich kennzeichnen statt wegrechnen.** Was kein Modell kann (kleine Portionen), bekommt in der App einen klaren Hinweis und einen schnellen Weg zur eigenen Eingabe. Rechen-Korrekturen, die nur an den Einstell-Fotos bestehen, sind auswendig gelernt.

## Noch offen (wird nachgetragen)
Ergebnis der Wertung nach Fassung d, Abnahme G-44 an Bildfolgen, Modell-Vergleich günstiger Anbieter, Erfahrungen aus
Apples Prüfung und aus den ersten echten Nutzern.

- (2.12.) Fragen, die nach einer Abgabe entstehen, nie in den abgegebenen Durchlauf nachschieben. Sie kommen in einen neuen, kurzen Durchlauf, sonst sieht der Inhaber sie nicht.
- (2.12.) Eine Messung zählt nur über den Weg, den die App später nimmt. Ein Modell über einen Vermittler zu messen und dann direkt beim Anbieter zu nutzen, braucht einen eigenen Lauf.
- (2.12.) Vor jedem Modell-Test erst EIN Aufruf je Modell und die Kosten daraus hochrechnen; Nachdenk-Token begrenzen. Ein Modell, das je Foto mehr als 1 Cent kostet, fliegt sofort raus, statt den ganzen Satz zu laufen.
- (3.12.) Eine leere Antwort eines Modells kostet trotzdem, wenn es die Ausgabe fürs Nachdenken verbraucht. Leere Antworten nie wiederholen, Grund und abgerechnete Kosten protokollieren, und Kosten nie als „nahe 0“ melden, solange sie nicht abgelesen sind.

## Lehre vom 3.12.2026: Parallele Agenten und Zahlen aus dem Gedächtnis

- Wenn viele Agenten gleichzeitig Funktionen bauen, füllen sie Datentabellen gern „von Hand“ (Nährwerte, Gramm je
  Löffel, Kalorien je Sportart). Das sind Scheinzahlen nach Messlatte Nr. 38, auch wenn sie plausibel sind.
- Regel für jede App: Jede Tabelle mit Zahlen wird von einem Werkzeug aus einer benannten Quelldatei erzeugt
  (Quelle, Kennnummer und Datenstand je Zeile), nie getippt. Ist die Quelle im Arbeitsraum gesperrt, läuft das
  Werkzeug auf einem Linux-Rechner bei GitHub. Bis dahin bleibt die Funktion hinter einem Schalter aus.
- Der Bau-Strang fragt jeden Agenten bei der Rückgabe ausdrücklich: „Welche Zahlen stammen nicht aus einer Datei?“
- Schutz-Regeln hängen an der Wirkung, nicht am Namen einer Funktion: Ein von Hand gesetztes Ziel unter dem Verbrauch
  ist Abnehmen, egal wie das Ziel heißt.
- Fragen an den Inhaber werden je Strang gesammelt und höchstens einmal am Tag in den Fragebogen gegeben; wächst der
  Bogen an einem Abend mehrfach, verliert er den Überblick.
- Ein Sammelzweig mit Paketen gilt erst als „baut“, wenn er übersetzt wurde (CI-Bau oder TestFlight-Archiv). Pausierte Apps baut die CI nicht (`aktive_apps.txt`), dann sind Pakete ungeprüft. Das Archiv ersetzt die Tests nicht: Tests der neuen Teile eigens laufen lassen (Wiederwert 6.12.: WW-0004 bis WW-0006 waren nie übersetzt, Build 116 grün, Tests offen).

## 6.12.2026: Schalter mit Ab-Werk-Wert nie roh lesen (GainPlate Stufe 2)
Sechs Stufe-2-Stellen lasen den Schlüssel `surfaceStage2` direkt aus den Einstellungen. Der Ab-Werk-Wert „an“ galt dort nicht, darum waren sie in TestFlight aus, obwohl alle Tests grün waren (gefunden beim Leitbild-Abgleich, abgleich-z2.md Befund B). Regel: Jeder Schalter bekommt genau eine Abfrage-Funktion, die den Ab-Werk-Wert kennt (GainPlate: `SurfaceStyle.isStage2(defaults:)`), plus einen Test für „Schlüssel nicht gesetzt“. Gilt für `NewSurface` in allen Apps.

## 6.12.2026: Leistungstests mit Abstand zur Schwankung (GainPlate GP-0071)
Ein Leistungstest mit gemeinsamer Grenze 50 ms für die ganze Heute-Seite war auf rszyxa rot: die CI-Macs maßen 42–61 ms für denselben Code. Regel: Grenzen deutlich über der gemessenen Spitze setzen; Gesamtsumme mit eigener Grenze (GainPlate: 100 ms), Einzelmessungen getrennt. Ein Leistungstest soll echte Verschlechterungen fangen, nicht die Tagesform des Prüf-Macs.

## 2026-12-06 · Datei-übergreifende Prüftests und parallele Pakete (GainPlate, Zugang 2)
- Befund: rszyxa wurde zweimal rot (18:46 und 19:45 UTC), weil Prüftests, die alle Z2*/New*-Dateien durchsuchen (D283 Animationen nur über `Z2Motion`, D276 Werte nur aus `SurfaceStyle`), mit gleichzeitig gebauten PRs zusammentrafen; jeder PR war für sich grün.
- Regel: Pakete nennen die Datei-übergreifenden Prüftests in den Abnahmekriterien; wer einen solchen Test neu einführt, nennt ihn im PR-Text. Vor dem PR auf dem aktuellen Kopf testen. Nach Übernahme mehrerer PRs zuerst den Kopf-Lauf abwarten.

## 2026-12-06 · Release-Bau kann abstürzen, wo Debug grün ist (Wiederwert, Build 124)
- Befund: Gemeinsamer Lauf WW-0061 auf f8b5b8a0 grün (392 Tests), TestFlight-Bau trotzdem gescheitert: Swift 6.3.3 „verification error … OwnershipModelEliminator“ nur im optimierten Bau, in `SellPlanView.stepBack` (Abschluss von `WWMotion.change` mit Änderungen am SwiftData-Teil).
- Umgehung: Rumpf in eigene Funktion (e4wcma 6ea55883) reichte **nicht**. Gelöst (Build 126, e4wcma c2f306b9): `WWMotion.change` mit `@MainActor @inline(never)`, `stepBack` direkt mit `withAnimation(WWMotion.animation(...))`.
- Regel zusätzlich: Hilfsfunktionen, die einen Abschluss mit Änderungen an SwiftData-Teilen in `withAnimation` geben, mit `@inline(never)` markieren.
- Regel: Gemeinsame Läufe vor TestFlight bauen zusätzlich `-configuration Release` (Simulator reicht). Handbuch Teil C, Schritt 5.

## 2026-12-07 · Tests mit echter Uhrzeit kippen um Mitternacht (GainPlate)
- Befund: `Z2Gp0132ProfileTests` nahm `Date()` und legte Mahlzeiten auf „heute 12:00“; Lauf um 00:03 UTC → in der Zukunft → rot (rszyxa dd3a09ca).
- Regel: Tests immer mit festem Zeitpunkt und fester Zeitzone; steht in jedem GP-Paket (gp_pakete.py) und im Handbuch Teil C, Schritt 5.

## 2026-12-07 · Grenze des Weges vorlegen, bevor ein Bau-Block startet (Wiederwert)
Die Recherche zeigte: Auf dem iPhone füllt kein Anbieter die Börsen vor; alle lösen es mit Kopieren je Feld. Danach wurde der Einstell-Assistent als Kopier-Assistent gebaut (WW-0070–0076, ca. 4 Std. Zugang 2). Niels' Test-Video: reines Kopieren sei „kompletter Müll … dann können wir diese App komplett sein lassen“; er erwartet ein fertiges Inserat nach dem Foto und eine automatische oder halbautomatische Weitergabe. Regel: Ist der machbare Weg erkennbar schwächer als die ausdrückliche Erwartung des Inhabers oder als der Mehrwert, auf dem die App beruht, zuerst die Grenze mit Alternativen als Fragebogen-Karte vorlegen und parallel nur den sicheren Teil bauen. Der Kopier-Weg bleibt als Rückfall.

## 2026-12-08 · StoreKit-Testdatei: 1 Woche Gratiszeit (P1W) macht Store-Tests im CI-Simulator rot (GainPlate, vorläufig)
- Befund: Mit `"subscriptionPeriod": "P1W"` als Gratiszeit in `Config/Store.storekit` waren in zwei CI-Läufen genau 2 Tests rot (vermutlich `qa/StoreTests/StoreFlowTests`, Gratis-Tage Monat und Jahr); mit `P2W` grün, sonst unverändert. Quelle: PR 390 (Kommentar dort), GainPlate-Dauerlauf 8.12.
- Vorläufige Regel: Testzeit in Rezept/Texten/Tests ändern, die lokale Store-Testdatei erst nach Prüfung von `SKTestSession` mit P1W umstellen. Die echte Testzeit kommt aus App Store Connect. Gilt für jede App mit 7 Tagen Testzeit.

## Halber Fotolauf ersetzte die verschlüsselten Belegfotos (8.12.2026)
- Lauf 48032125034 (Wiederwert): Teil 2 bekam 15 Min keinen Mac („cancelled“). „Fotos ins Repo legen“ löschte trotzdem
  `qa/privat/Wiederwert.enc` und legte nur Teil 1 ab; der automatische zweite Versuch sprang nicht an, weil das
  Matrix-Ergebnis „failure“ statt „cancelled“ lautete.
- Regel (PR 427 e4wcma, 428 rszyxa): Verschlüsselte Fotos und Bild-Löschung nur bei vollständigem Satz. Der zweite
  Versuch prüft die einzelnen Jobs und holt per `vorlauf` die fertigen Teile des ersten Laufs dazu.
- Während eines Fotolaufs keine Wegwerf-Läufe der Bau-Sitzungen starten: Sie nehmen die Macs weg.

## Einmischen ohne zweiten Mac-Lauf (8.12.2026)
- Jedes Einmischen per Squash ohne „[skip ci]“ startete auf rszyxa/e4wcma einen Push-Lauf, der GainPlate noch einmal
  auf einem Mac baute (9 solche Läufe zwischen 09 und 15 UTC). Macs sind knapp: Wiederwert-Prüfläufe warteten über eine Stunde.
- Regel: Der Koordinator mischt mit „[skip ci]“ im Titel ein. Der PR-Lauf hat den Stand schon geprüft; der nächste PR-Lauf
  prüft das Zusammenspiel mit.
- Nachtrag (GainPlate-Strang, 8.12.): Ein wartender Lauf („queued“, kein Mac) lässt sich mit normalem cancel nicht
  beenden und belegt die Schlange weiter. `gh api -X POST repos/…/actions/runs/<id>/force-cancel` beendet ihn sofort.

- 8.12. (Zugang 1): Belegfotos selbst ansehen geht in der Cloud-Sitzung nicht: Lauf-Downloads (blob.core.windows.net)
  sind gesperrt, und das Entschlüsseln eines CI-Pakets mit eigenem Schlüssel sperrt der Auto-Modus. Nicht umgehen.
  Die Sichtprüfung früh bei Zugang 2 (Leser-Schlüssel) anmelden, sonst bleibt die Punktzahl an Bedingung 1 hängen.

- 8.12. (Zugang 1): Am Abend bekamen wir praktisch nur 2 Macs gleichzeitig; jeder dritte Mac-Job wurde nach 15 Min
  ohne Mac abgebrochen (GP-Fotos 17:19, Kern-Tests 17:54). Regel: höchstens 2 Mac-Jobs zugleich planen, Fotolauf mit
  Auswahl braucht 2 nacheinander (Bauen, dann 1 Foto-Teil).

- 8.12. (Zugang 1): Der Job „Vorrang GainPlate abwarten“ ließ Wiederwert bis zu 180 Min auf GainPlate-Fotoläufe warten,
  gegen Niels' Regel „bei Engpass hat Wiederwert Vorrang“. Seit PR 504 höchstens 10 Min. Ein Fotolauf mit einem Teil
  dauert etwa 35 Min; läuft er deutlich länger (60 Min), hängt vermutlich eine Fotozeile: abbrechen und Ursache suchen.

- 9.12. (Zugang 1): Wird ein PR auf einen Kopf ohne [skip ci] geöffnet, startet das Öffnen einen zweiten CI-Lauf
  (Ereignis pull_request) auf demselben Stand und belegt den einen Mac. Den PR sofort nach dem grünen Lauf öffnen und den
  zweiten Lauf in derselben Minute abbrechen; in der Warteschlange griff nur der erzwungene Abbruch.

- 9.12. (Zugang 1): Test-Seiten nur über den Belegnamen „sandboxReceipt“ zu verstecken reicht nicht als Schutz vor
  Apples Prüfern. Quelle: nur Treffer aus Apples Entwicklerforum (Threads 125471, 800369, 823953), keine amtliche
  Doku; die Berichte widersprechen sich, wie der Beleg in der Prüfumgebung heißt, und Apple hat Apps abgelehnt, die
  Prüfung und Verkauf erkennbar unterscheiden. Regel: Test- und Vorschau-Seiten brauchen zusätzlich eine Konstante im
  Quelltext, die vor einer Einreichung ausgeschaltet wird, und eine Zeile dazu in der Freigabe-Liste der App.

- 9.12. (Zugang 1): Beim Einschalten eines Zielbereichs zuerst prüfen, ob das bisherige Tagesziel überhaupt im Bereich
  liegt. Bei GainPlate lag es beim Zunehmen (Bedarf plus 300 bis 450 kcal) bei kleinem Bedarf über dem Bereich von
  plus 5 bis 15 %; wer sein Ziel traf, hätte „über dem Sollbereich“ gesehen. Vor dem Umlegen gefunden, nie ausgeliefert.

- 9.12. (Zugang 1, eigener Fehler): Ein Zusammenführungs-Commit auf cznay1 ohne „[skip ci]“ im Titel (git merge --no-edit nach
  abgelehntem Push) hat einen CI-Lauf auf cznay1 ausgelöst (48425441564), der rund 3 Minuten den Mac belegte und rot
  endete, weil cznay1 ältere App-Fassungen enthält. Kein Schaden, der Mac war frei. Regel: Auf cznay1 beim Zusammenführen
  immer einen Titel mit [skip ci] setzen (git merge -m "… [skip ci]") oder neu aufsetzen statt zusammenführen.

- 10.12. (Zugang 1, Wiederwert, vier rote Läufe in einer Nacht): Zwei Läufe wurden rot an einer Zeile des eigenen
  UI-Rundgangs („Timed out while evaluating UI query“), nicht an der App. Die Fehlersuche hat zwei weitere Läufe
  gekostet, weil (a) die Protokoll-Beigabe zur Fehlersuche selbst dieselbe Falle enthielt (`isHittable` auf einem Knopf,
  der gerade verschwindet) und (b) eine Anmerkung des unabhängigen Prüfers (verdeckter Knopf hinter der Ergebnisseite)
  vor dem Lauf nicht behoben wurde. Regeln: Auf Elemente, die verschwinden oder verdeckt sein können, nie `isHittable`
  abfragen, sondern Vorhandensein und Rahmen prüfen. Beigaben zur Fehlersuche bekommen dieselbe Fallen-Prüfung wie Code.
  Keine offene Prüfer-Anmerkung geht in einen Lauf, außer mit schriftlichem Grund. Vor dem Lauf die Schleife des
  Rundgangs mit den zuletzt protokollierten Knopflisten auf dem Papier durchspielen. Danach fünf Läufe in Folge grün.
- 10.12. (Zugang 1, Wiederwert): Die Zeit bis zum ersten Knopf im UI-Rundgang schwankte zwischen 1,4 und 89 s, ohne dass
  sich der Code dazwischen entsprechend geändert hätte (Mac-Rechner). Eine einzige Frist ab App-Start macht solche Läufe
  zufällig rot. Regel: zwei Fristen (Start bis erster Knopf großzügig und protokolliert, Ablauf ab dann eng).
- 10.12. (Zugang 1, Wiederwert, eigener Fehler des Strangs): Nach der letzten Gesamtprüfung wurde eine „sicherere“
  Änderung nachgeschoben (`private let` → `private var` mit Startwert in neun Ansichten). Ein privates gespeichertes
  `var` mit Startwert wird Parameter des automatischen Initialisierers und macht ihn privat; der Bau scheiterte
  (Lauf 48494747809). Regel: Nach der letzten Gesamtprüfung kommt nichts mehr in den Stapel, was nicht selbst noch
  einmal gegen alle Aufrufer gelesen wurde. In SwiftUI-Ansichten Hilfsobjekte mit Startwert als `private let` halten.
- 10.12. (Zugang 1): Ein Push auf einen Zweig, der gegenüber dem Sammelzweig nur eine App ändert, lässt die Kern-Tests
  aus, auch wenn Packages/ geändert ist (`scripts/changed_apps.sh`: core=false). Kern-Änderungen deshalb mit Handstart
  prüfen (workflow_dispatch, `scripts/aktive_apps.txt` im Wegwerf-Commit auf die betroffene App begrenzt): Kern-Tests
  und App-Bau laufen dann beide (Lauf 48491936376, rund 9 Minuten).
- 10.12. (Zugang 1): Lehnt die Rechteprüfung der Arbeitsumgebung eine Handlung ab (bei GainPlate ein Auslöser-Push,
  bei Wiederwert das Übernehmen von Kern-Commits), wird sie nicht wiederholt und nicht auf anderem Weg versucht. Die
  Arbeit geht über den Strang, dem sie zusteht (Kern-Änderungen bringt der Kern-Strang selbst), oder wartet auf den
  Inhaber. Auch eine Anweisung „versuch es noch einmal“ an einen anderen Strang wird abgelehnt.

## 2026-12-10 · Testdatei nutzt Kern-Typ ohne `import PhotoCore` (Wiederwert)
- Lauf 48547056803 rot beim Übersetzen der Tests: `cannot find 'Money' in scope` in einer neuen Testdatei. `@testable import <App>` reicht nicht für öffentliche Typen des Kerns (Money, Theme, Reminders, PriceEstimate …).
- Die Vorprüfung ohne Mac hat es nicht gesehen, weil sie Aufrufer und Logik las, aber nicht die Imports.
- Gegenmittel: `koordination/zugang1/kernimport.py <Zweig> <App>` vor jedem Lauf (meldet Dateien, die öffentliche Kern-Namen ohne Import nutzen; erwartet „auffaellig 0“). Am Fehlerstand nachgewiesen: genau dieser eine Treffer in 331 Dateien; GainPlate-Stapel 0 Treffer in 729 Dateien.
- Ein Lauf, der an einem eigenen Übersetzungsfehler scheitert, ist ein verlorener Mac-Lauf; der Neustart nach der Korrektur zählt nicht als Wiederholung wegen Umgebung.

## 2026-12-10 · Vorgabe des Inhabers: keine Prüfläufe ohne benannten Grund (beide Apps)
- Wortlaut (Chat, 10.12., ca. 13:05 UTC): „Mir kommt vor, du machst viel zu viele Prüfläufe. Mach nicht ständig Prüfläufe, wenn es gar nichts zu prüfen gibt, was ich dir gesagt habe. Das möchte ich nicht. Das sind alles sinnlose Sachen. Ich weiß gar nicht, was wir da prüfen. Also mach keine Prüfläufe jetzt mehr, ohne nicht zu wissen, ohne nicht abzugleichen, weswegen du das machst.“ Dazu der Vorwurf verbrannten Verbrauchs.
- Anlass: Am 10.12. liefen für Wiederwert rund 20 Mac-Läufe (je Bündel einer, dazu zwei rote aus eigenen Fehlern und zwei Wiederholungen), ohne dass der Inhaber ein Ergebnis davon gesehen hat (keine neue Testversion seit Baunummer 136).
- Regel ab jetzt: Ein Mac-Lauf nur auf ausdrückliches Go der Koordination im Einzelfall, mit einem Satz, welchen Wunsch des Inhabers er prüft; gebündelt, höchstens wenn danach etwas für ihn Sichtbares entsteht (Testversion). Keine Vorab-Gos, keine Läufe für selbst abgeleitete Pakete.
- Verbrauch: keine selbst abgeleiteten Pakete, Papiere und Mehrfach-Prüfrunden mehr; Angefangenes mit einer Prüfung abschließen, dann auf Entscheidungen des Inhabers warten.

### 10.12.2026: Quelltext-Wächter der App vor dem Lauf ohne Mac nachspielen

- Was geschah: Wiederwert-Lauf 48549091556 (vier Pakete WW-0267 bis 0271, 0274) lief 25 Minuten und war rot wegen genau zwei Tests, die nur den Quelltext lesen: `DataSheetTests.testNoOtherSendPathInSources` (ein Textschlüssel hieß „photos.changed.reanalyze“ und enthielt damit das verbotene „.reanalyze“) und `WW0212PreviewFlowTests.testKeinEmpfohlenerPreis` (Aufruf von `PriceRecommendation.orientationLine(of:recommend:)` in `PreviewFlowViews.swift`).
- Kosten: zusammen mit Lauf 48547056803 (fehlender Import) zwei Mac-Läufe für ein Bündel verloren, beide durch eigene, vorher findbare Fehler. Stand 10.12.: 3 von 17 Wiederwert-Läufen durch eigene Fehler verloren.
- Regel: Tests, die nur Quelltext lesen (`#filePath`, `read("…")`, `contains("…")`), werden vor jedem Lauf ohne Mac nachgespielt (Werkzeug unter `koordination/zugang1/`, neben `kernimport.py`). Ein Lauf startet erst bei 0 Treffern.
- Zweite Regel: Schlägt ein Wächter an, der eine offene Entscheidung des Inhabers schützt (hier: empfohlener Preis), wird zuerst die Sache beurteilt, nie zuerst der Wächter gelockert.
- Nach der Vorgabe des Inhabers vom 10.12. gab es keinen dritten Lauf: Die Korrektur wartet auf den nächsten Sammellauf mit seinem Ja.

## 11.12.2026: Zähl-Annahmen in Tests vor dem Lauf gegen den Quelltext prüfen

Lauf 48730054033 (GainPlate, Video 10) rot an genau einem von 2718 Tests: `PlanDish.all + PlanDish.leanMore` ergab 140 statt 108, weil `PlanDish.all` die leichteren Gerichte schon enthält (`] + leanMore`). Die Daten waren richtig, der Test zählte doppelt; ein Reparaturlauf (48732110942) war nötig. Regel: Wer in einem Test Listen zusammensetzt oder Anzahlen festschreibt, spielt die Zählung vor dem Lauf offline gegen Quelltext und Daten nach (Python genügt). Und: Ein roter Test ist erst Befund, wenn geklärt ist, ob Daten oder Test falsch sind; dem Inhaber erst danach eine Auswirkung nennen (am 11.12. zuerst fälschlich „bis zu 32 Gerichte ohne Nährwerte“ gemeldet, dann berichtigt).
