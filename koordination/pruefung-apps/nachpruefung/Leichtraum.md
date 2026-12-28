# Leichtraum: Nachprüfungen

# 28.12., Funktion nach Umbau

Frischer Prüfer, nichts gebaut. Nur Funktion, keine Design-Noten. Quelltext von App, Kern und Vermittler gelesen; Zählungen, Zonen, Stapel und Nachher-Ablauf unter Linux nachgerechnet. Kein iPhone, kein Mac.

| Stand | Commit | Beleg |
|---|---|---|
| Vor dem Umbau | `41c885b3a` (28.11.) | 8 Tests im Quelltext |
| Letzter Stand mit grünen Tests laut Commit-Text | `8f9767938` (26.12.) | „30 Tests grün“, kein Lauf dazu bei GitHub gefunden |
| Heute | `1061dc0f8c8e65f4ff3d54ed6a8179305ce70dfb` (26.12., 17:24 UTC) | 46 Tests im Quelltext, danach viele Commits „ungetestet“; **kein Prüflauf bei GitHub** zu diesem Commit oder Zweig |

Pfade ohne Ordner liegen unter `Apps/Leichtraum/Sources/` oder `Sources/Views/`. Eine Aufgabenliste `koordination/pruefung-apps/Leichtraum.md` gibt es nicht. Die Design-Aufgaben D1 bis D5 (`design/Leichtraum.md`) sind hier nicht bewertet.

**Urteil: noch nicht bestanden.** Kein schwerer Mangel, keine Hauptfunktion verloren. Sechs mittlere Mängel (N1 bis N6), dazu fehlen sechs der acht Sprachen. Zählungen, Stapel und Zurücknehmen rechnen richtig.

## 1. Funktionen vorher und heute

| Funktion vor dem Umbau | Heute | Ergebnis, Beleg |
|---|---|---|
| Foto, Plan in Zonen, erste Aufgabe | da | bestanden im Code, PlanResultView:86-125; Güte der KI ungeprüft |
| Je Ding Hilfsfrage und vier Stapel | da, ein Ding je Seite, 5 Sekunden Zurücknehmen, danach änderbar | bestanden, DecisionView:200-220; Rest K2 |
| Zähler je Stapel und je Raum | weg; Zahl je Ziel nur noch unter „Losgelassen“, je Stapel in der geteilten Liste | klein, gewollt |
| Aufgaben abhaken, streichen, vorziehen, eigene anlegen, Zonen umbenennen | da | bestanden, SpaceDetailView:246-280. Zonen teilen gab und gibt es nicht |
| Uhr, Pause, Vorlesen | da; am Ende fragt die App jetzt, statt selbst abzuhaken | besser als vorher; Mangel N5 |
| Vorher/Nachher mit Schieberegler, Nachher-Foto einzeln löschen | da | Bild bestanden, Aussagen dazu N2, N3 |
| Verlauf, Serie, Abzeichen, Teilen, Erinnerung, Löschen | da | bestanden; Reste K5 bis K8 |
| „Dein Warum“ auf der Startseite, Wachstums-Karte | Warum jetzt unter „Ich“, Karte weg | gewollt laut Leitbild |

Tests: Nur `testProgressCountsDecisionsAndTasks` ist weg, zusammen mit der Prozentzahl. Nichts abgeschwächt. Es fehlen Tests für den Bau ohne KI-Adresse, frühes Nachher-Foto, Uhr und Anweisungen zur Entsorgung.

## 2. Mängel

### N1, mittel: Ohne KI-Adresse bekommt das eigene Foto den Beispiel-Plan (war schon alt so)
- **Ablauf:** Fehlt die Adresse im Bau, zeigt jedes eigene Foto nach 2,6 Sekunden „Zimmerecke“ mit Karton, rosa Korb und Kleiderstuhl. Der Plan wird als eigener Raum gespeichert, ein Gratis-Foto ist verbraucht. Ein Schild „Beispiel“ steht nur auf der Ergebnis-Seite, danach in „Heute“ und „Räume“ nicht mehr. Ist eine Zone abgehakt, mischt die App sogar das aufgeräumte Beispielbild in das eigene Foto. Das Nachher-Foto meldet „Geschafft“ und „Im Regal stehen die Bücher wieder gerade“.
- **Ursache:** LeichtraumApp:14 gibt das Beispiel immer mit; Kern `AnalysisClient`:110-116; RootView:60 zählt es; PlanResultView:271-298 speichert es; Models:373-380.
- **Häufigkeit:** jedes Foto in so einem Bau. Der Bau der privaten Test-Apps setzt die Adresse immer leer (`testapps-bauen.yml`:55), `testflight.yml` warnt nur.
- **Lösung:** Beispiel nur für automatische Bildschirmfotos mitgeben. Sonst eigene Meldung: „Zurzeit nicht möglich, es wurde nichts verschickt“. Nichts speichern, nichts zählen.
- **Test:** ohne Adresse: kein Raum gespeichert, Gratis-Zahl bleibt 3, gleiches für Nachher-Foto.

### N2, mittel: „Das hat sich verändert“ entsteht, ohne das Vorher-Foto zu sehen
- **Ablauf:** Beim Nachher-Foto steht „Vergleiche mit vorher“. An die KI gehen aber nur das neue Foto, der Raumname und der eine Beschreibungssatz von vorher (Recipe:117-121). Verlangt werden 1 bis 4 sichtbare Unterschiede (`declutter.ts`:57, 64-67). Sie muss also raten; die Sätze stehen dann dauerhaft als Tatsache beim Raum.
- **Häufigkeit:** jedes Nachher-Foto. Wie oft Falsches kommt, zeigt erst der Test mit echten Fotos.
- **Lösung:** beide Fotos schicken (der Vermittler nimmt bis zu vier) und das im Datenschutz-Satz nennen. Oder keine Veränderungen behaupten, nur beschreiben, was jetzt zu sehen ist.
- **Test:** Nachher-Anfrage enthält zwei Bilder in fester Reihenfolge; Vermittler-Test für den Wortlaut.

### N3, mittel: Ein Nachher-Foto erklärt den Raum für geschafft, obwohl Aufgaben offen sind oder es ein anderer Raum ist
- **Ablauf A:** „Nachher-Foto machen“ geht jederzeit (SpaceDetailView:214). Nennt die KI keine Aufgabe mehr, gilt der Raum als „Geschafft“ (PlanResultView:283-286), auch wenn eigene Aufgaben offen sind. Nachgerechnet: Titel „Geschafft“, 2 Aufgaben offen, auf „Heute“ verschwunden, kein Startknopf mehr. Ein verstecktes Fach oder „Batterien wegbringen“ kann das Foto nicht zeigen.
- **Ablauf B:** Foto von einem anderen Zimmer: Nichts prüft das, weder Anweisung noch App. Bei zwei offenen Räumen liegt das nahe: Die Kamera nennt den Raum nicht (Recipe:101), und der Knopf unter „Abzeichen“ nimmt ungefragt den neuesten offenen Raum (GoneView:214-216). Das alte Nachher-Foto wird ohne Frage ersetzt.
- **Lösung:** Fertig nur, wenn keine Aufgabe mehr offen ist, oder die App fragt: „Noch 2 Aufgaben offen. Trotzdem fertig?“ Raumname in die Kamera. Mit N2 ein Feld „derselbe Raum: ja, nein, unklar“; bei „nein“ und „unklar“ fragen, bevor gespeichert wird.
- **Test:** offene eigene Aufgabe plus leere Antwort: Raum bleibt offen. „Anderer Raum“: Vorher-Zustand unverändert.

### N4, mittel: Keine Vorsicht bei Medikamenten, Batterien, Farben, Geräten, Daten und fremdem Eigentum
- **Ablauf:** Schublade oder Keller fotografieren. Die KI darf für jedes Ding „Entsorgen“ vorschlagen, dieser Vorschlag ist gelb. Die Anweisung schützt nur Persönliches wie Fotos, Briefe, Kinderbilder und Geschenke; Unterlagen soll sie übergehen (`declutter.ts`:50). Zu Medikamenten, Batterien, Akkus, Farben, Elektrogeräten, Datenträgern, Ausweisen und Dingen anderer Menschen steht nichts darin; nachgesehen mit Wortsuche. Auch Aufgaben („Papierstapel wegräumen“) sind nicht geschützt.
- Die App selbst sagt nach „Entsorgen“ nirgends, wohin damit. Das eigene Soll nennt genau das einen Sperrfehler: Dokumente und Medikamente nie mit „wegwerfen“ (SOLL, Abschnitt 3.0). Nur das mitgelieferte Schubladen-Beispiel nennt die Sammelbox.
- **Schaden:** Akku im Hausmüll (Brandgefahr), Festplatte oder Papiere mit Daten weg, Sachen des Partners weg.
- **Lösung:** festes Feld „Vorsicht“ je Ding (Batterie, Medikament, Farbe und Chemie, Elektrogerät, Datenträger, Papiere, Erinnerung, gehört jemand anderem). Die App zeigt dazu eigene, geprüfte Sätze. Bei Papieren, Datenträgern, Erinnerungen und fremden Dingen nie „Entsorgen“ vorschlagen, auch nicht als Aufgabe; im Vermittler erzwingen. Bei Medikamenten kein allgemeiner Satz: Der richtige Weg ist je Land verschieden, darum an Apotheke oder örtliche Entsorgung verweisen. Texte vor dem Bau mit Quelle belegen.
- **Test:** Vermittler macht aus „Reisepass, Entsorgen“ ein „Behalten“; jede Vorsicht-Art hat in jeder Sprache einen Satz.

### N5, mittel: Die Uhr meldet sich am Ende meist nicht (war schon alt so)
- **Ablauf:** „15 Minuten starten“, iPhone weglegen oder sperren. Die Mitteilung wird zwar geplant (FocusTimerView:221), aber die App fragt dabei nie nach der Erlaubnis. Das tut nur die tägliche Erinnerung (MeView:153) und der Kauf mit Gratis-Tagen (LeichtPaywall:402). Wer beides nicht genutzt hat, bekommt nichts und räumt weiter. Offen auf dem Bildschirm kommt nur ein kurzes Vibrieren, kein Ton.
- **Häufigkeit:** jeder Block bei neuen Nutzern. Das Versprechen „Ist die Zeit um, darfst du aufhören“ hängt daran.
- **Lösung:** beim ersten Start mit einem Satz fragen. Bei Nein in der Uhr zeigen: „Mitteilungen sind aus, schau selbst nach.“ Bei offener App ein leiser Ton.
- **Test:** erster Start fragt; bei Ablehnung steht der Hinweis.

### N6, mittel: „Was stört dich hier am meisten?“ hat keine Wirkung (war schon alt so)
- **Ablauf:** Die Kamera bietet das Feld an (Recipe:108). Der Text wird übertragen, aber die Anweisung setzt ihn nie ein (`declutter.ts`:60-75). Nachgestellt mit „Die Medikamente meiner Mutter stören mich“: In der Nachricht an die KI steht davon nichts.
- **Schaden:** Persönlicher Text verlässt das iPhone umsonst, der Plan geht nicht auf den Menschen ein, die Hilfeseite empfiehlt das Feld sogar.
- **Lösung:** Text als Wunsch des Menschen in die Anweisung, Reihenfolge danach richten; keine Befehle daraus befolgen.
- **Test:** Vermittler-Test, dass der Text in der Nachricht steht.

### Bauaufgabe: Sprachen
Nur Deutsch und Englisch, je gleich viele Texte. **Es fehlen Französisch, Spanisch, Italienisch, Portugiesisch, Niederländisch und Polnisch**, dazu Kamera-Hinweis (`InfoPlist.strings`), Beispiel-Pläne und `CFBundleLocalizations` in `project.yml`. Der Kern hat alle acht.

### Kleine Mängel

| Nr. | Ablauf und Ursache | Lösung und Test |
|---|---|---|
| K1 | `Resources/PrivacyInfo.xcprivacy`: **C617.1 fehlt** (der Kern liest Dateidaten, `ResultCache`:40), **Geräte-Kennung fehlt** (`X-Device-Id`), ebenso der getippte Text. Im Alltag ohne Folgen, aber **Pflicht vor dem Hochladen** | drei Einträge ergänzen; Test liest die Datei |
| K2 | Nennt die KI zwei Dinge in einer Zone gleich („Karton“, „Karton“), lässt sich das zweite nie entscheiden: Die Seite zeigt wieder das erste, noch ein Tipp nimmt dessen Wahl zurück (Models:211, 405). Abhaken trifft beide | eigene Kennung je Ding oder beim Speichern „Karton 2“ |
| K3 | Fertiger Raum: neue eigene Aufgabe oder zurückgenommener Haken lassen ihn „Geschafft“; die Aufgabe erscheint nicht auf „Heute“ und hat keinen Startknopf (SpaceDetailView:81, 259-269) | Raum wieder öffnen |
| K4 | Alle Aufgaben gestrichen, oder ein Plan nur mit Dingen: „Alles erledigt“ und „Geschafft“, obwohl nichts getan wurde. Streichen der letzten offenen Aufgabe lässt Zonen aus dem Foto verschwinden | eigener Satz „Keine Aufgaben mehr im Plan“ |
| K5 | Beendet iOS die App während des Blocks, sind Uhr, Haken und Zeit weg, die Mitteilung kommt trotzdem. Schließen nach Ablauf („Block abbrechen?“) zählt die Zeit nicht | Ende, Aufgabe und Haken sichern, beim Öffnen fortsetzen |
| K6 | Tägliche Erinnerung: behält das alte „Warum“ nach neuem Fragebogen und kommt auch ohne offene Aufgabe („Eine kleine Aufgabe wartet“). Bei verweigerter Erlaubnis springt der Schalter wortlos zurück (MeView:149-160) | neu planen, Text anpassen, Grund und Weg nennen |
| K7 | Jeden zweiten Tag ein Block ergibt nach 13 Tagen das Abzeichen „Sieben Tage in Folge ausgemistet“ (nachgerechnet) | Text: „An sieben Tagen, mit Pausentagen“ |
| K8 | „Raum löschen“ senkt die Zahl der losgelassenen Dinge, ohne es zu sagen. „Fragebogen neu beantworten“ löscht die Antworten und „Nur das Nachher-Foto löschen“ das Bild sofort, ohne Frage | im Dialog nennen, kurz nachfragen |
| K9 | Dinge, die immer bleiben: nirgends einzusehen, gelten nur über den Namen für alle Räume und gehen auch nach dem Löschen des Raums weiter mit. Datenblatt sagt zugleich, Stapel-Entscheidungen würden nicht gesendet | Liste unter „Ich“, dort löschbar; Datenblatt klären |
| K10 | `docs/leichtraum/privacy.html` nennt weder getippten Text noch Ziel, behaltene Dinge, Raumname und Vorher-Beschreibung, auch `privacy.sentence` nennt den getippten Text nicht. Die Hilfeseite spricht von „Werten“, die es hier nicht gibt | ergänzen |
| K11 | Vorlesen nimmt die Sprache des iPhones, nicht die der App (StepReader:13): deutscher Text mit fremder Stimme | Sprache der App nehmen |

## 3. Schwerpunkte im Einzelnen

| Punkt | Ergebnis | Beleg |
|---|---|---|
| Der Mensch entscheidet | bestanden: am Anfang ist nichts entschieden, Vorschlag heißt „Vorschlag“, nichts wird von selbst abgehakt, unbekannter Vorschlag wird „Behalten“ | Models:235, DecisionView:104-130; `testOddValuesAreCleaned` |
| Erinnerungsstücke | bestanden in der Anweisung, Wirkung ungeprüft | `declutter.ts`:50 |
| Dokumente, fremdes Eigentum, Entsorgung | **nicht bestanden** | N4 |
| Uhr im Hintergrund und bei Sperre | Zeit stimmt (feste Endzeit), Meldung nicht | FocusTimerView:202-222; N5 |
| Uhr nach Neustart | nicht bestanden | K5 |
| Fortschritt, Zählungen, Stapel | bestanden: 1.000 Räume mit je 40 zufälligen Schritten (entscheiden, abhaken, streichen, anlegen, umbenennen, verschieben, zurücknehmen, neu laden) ohne Fehler; außerhalb davon K2 bis K4 | eigene Rechnung |
| Vorher/Nachher ohne erfundene Zahlen | Zahlen bestanden (keine), Sätze nicht | N2 |
| Nachher-Foto anderer Raum | nicht bestanden | N3 |
| Personen und Privates | bestanden im Code: Hinweis vor dem Foto und bei der Zustimmung, KI soll Personen übergehen. Das ganze Foto geht trotzdem hinaus, Schwärzen aus dem Kern ist nicht eingeschaltet; das sagt der Text ehrlich | Recipe:103-109, `declutter.ts`:50, 55 |
| Verkaufswert | bestanden: kein Betrag, nur „Könnte etwas wert sein“ | `declutter.ts`:51, `item.worth` |
| Ruhiger Ton, keine Schuld | bestanden: Pausentag erlaubt, „Noch nicht“ ohne Vorwurf, Serie nicht auf „Heute“ | `Localizable.strings`, FocusTimerView:182 |
| Bau ohne KI-Adresse | nicht bestanden | N1 |
| Unbrauchbares Foto, Nachher-Foto kosten nichts | bestanden | RootView:60, `testAfterPhotoIsAlwaysFree` |
| Gratis-Test: Erinnerung und Texte | bestanden: Tag 5 von 7, nur versprochen, wenn erlaubt | LeichtPaywall:350-359, 402 |
| Alles löschen | bestanden: Räume, Fotos, Blöcke, Merkliste, Antworten, Zustimmung, gespeicherte Ergebnisse | MeView:181-191, Kern `resetOnboarding` |
| Leere Versprechen | nicht bestanden | N2, N5, N6 |

Vermittler-Tests zu `declutter`: 2 von 2 grün, sie prüfen nur Lagefelder und Nachher-Wortlaut. `check_strings.py` meldet für Leichtraum keinen Fehler, nur Hinweise.

## 4. Nicht prüfbar, wartet

- **Wartet auf einen Mac-Lauf:** Bau und alle 46 App-Tests zu diesem Stand.
- **Wartet auf Fotos:** alle Bildschirme, große Schrift, dunkel; nach N1 bis N6 neu.
- **KI ungeprüft:** passen Aufgaben zum Bild, was wird bei Medikamenten, Papieren und Personen wirklich vorgeschlagen, Lage der Zonen.
- **Am Gerät:** Kamera, Mitteilung bei Sperre, Vorlesen im Stumm-Modus, Freistellen.
- **Braucht Inhaber:** Name, Anschrift und E-Mail auf Datenschutz- und Hilfeseite (dort stehen noch Platzhalter).
- **Vor dem Hochladen:** Vermittler `declutter` neu veröffentlichen; die Lage der Zonen kommt erst mit Fassung 2.

---

# 28.12., Funktion nach Lauf 1

Stand `60675c8f72b163789caf979e0fd99da004fcef3c` gegen `1061dc0f8`. Bericht des Bauers: `ergebnis/Leichtraum-1.md` (als Behauptung behandelt).

**Urteil: nicht bestanden, eng begrenzt.** N1, N2, N3, N5, N6 und K1 bis K11 sind behoben. N4 ist es nur zum Teil: Gasflaschen gehen durch, und Kleidung oder Bücherstapel bekommen den Batterie- oder Farben-Satz. Kein schwerer Mangel, **zwei mittlere (M1, M2)**, vier kleine.

## 1. Neue Mängel

**M1, mittel: Gas wird nicht erkannt, und die Meldung der KI wird bei Aufgaben weggeworfen.** Häufigkeit: selten bis gelegentlich (Balkon, Keller, Campingkiste), Folge aber gefährlich.
- `Resources/Care.json` kennt beim Gas fast nur die Kartusche. Nicht erkannt: Gasflasche, Campinggas, Propane canister, Gas bottle, Bouteille de gaz, Bombona de butano, Bombola del gas, Botija de gás, Gasfles, Butla gazowa. Auch Feuerzeuge (alle acht Sprachen), Brennspiritus, Frostschutzmittel und Quecksilber-Thermometer fehlen.
- Bei Unbekanntem übernimmt die App den Vorschlag der KI unverändert (`Care.swift`:123-126). Nachgerechnet: „Gasflasche“ mit Vorschlag „Entsorgen“ bleibt „Entsorgen“, mit „Spenden“ bleibt „Spenden“, ohne jeden Hinweis. Der Vermittler hält es auch nicht auf (`declutter.ts`:16-25).
- Einziger Schutz ist die Meldung der KI. Die Anweisung nennt unter „chemical“ aber nur Farbe, Lack, Lösungsmittel, Reiniger und Spraydosen (`declutter.ts`:86), kein Gas und nichts allgemein Gefährliches.
- Bei Aufgaben überschreibt `CareGuard.task` die Meldung der KI (`Care.swift`:143). Nachgerechnet: Schritt „Gasflasche in den Müll geben“ mit KI-Meldung „chemical“ bleibt wörtlich stehen, ohne Satz. Das widerspricht dem Kommentar „kann sie nur ergänzen, nie aufheben“.
- Lösung: Gas, Feuerzeuge, Brennstoffe, Frostschutz, Quecksilber in acht Sprachen ergänzen; Anweisung „alles Brennbare, Giftige, unter Druck Stehende; im Zweifel chemical“; bei Aufgaben `stronger(task.care, …)` und bei gemeldeter Vorsicht auch den Müll-Schritt ersetzen. Bei Unbekanntem mit Vorschlag „Entsorgen“ hilft ein ruhiger Satz („Gefährliches gehört zur Sammelstelle“).
- Test: Liste unten als Beispiele; Aufgabe mit KI-Meldung und unbekanntem Wort.

**M2, mittel: Falscher Batterie- oder Farben-Satz bei Kleidung, Büchern und Papier.** Häufigkeit: oft, das sind Hauptmotive einer Ausmist-App.
- Englisch: Der Vermittler hält das Wort „piles“ für Batterien (`declutter.ts`:18). „Piles of clothes“, „Two piles of magazines“, „Piles of paper on the desk“ kommen als `battery` zurück, Vorschlag und Grund sind weg. Die App zeigt dann „Empty batteries: shops that sell them usually take them back“ (je nach Land).
- Deutsch: „Pullover in verschiedenen Farben“, „T-Shirts in hellen Farben“, „Schuhe in dunkler Farbe“ gelten als Farbe und Lack (`Care.json`, „farbe“, „farben“). Statt „Spenden“ steht dort „Farben, Lacke und scharfe Reiniger: Frag bei der örtlichen Sammelstelle“.
- Italienisch: „Coperta in pile“ und „Maglione di pile“ (Fleece) werden Batterien. Spanisch, Italienisch, Portugiesisch: „Pila grande de ropa“, „Pila alta di vestiti“, „Pilha grande de roupa“ ebenso.
- Lösung: Im Vermittler die Regel nur in der Sprache der Antwort anwenden oder „piles“ streichen, die App prüft ohnehin selbst. In der App „in … Farbe(n)“, „in pile“, „di pile“ und Stapel mit Eigenschaftswort ausnehmen.
- Test: Liste harmloser Dinge je Sprache, durch Vermittler **und** App. Die vorhandenen Tests prüfen nur, ob Gefährliches erkannt wird, und bei Harmlosem im Wesentlichen eigene Beispiele.

| Nr. | Klein | Lösung |
|---|---|---|
| k1 | Nachher-Foto: Nach „Abbrechen“ während der Auswertung oder nach „Neues Foto“ auf der Fehlerseite öffnet sich die Kamera des zweiten Schritts (RootView:129-132, ScanFlow:417-420, 463-466). Von dort geht **nur das neue Foto** hinaus, ohne Foto-Prüfung. Die App fragt dann „Ist das …?“ und behauptet nichts Falsches, der Vergleich fehlt aber | kommt nur ein Foto zurück und gibt es ein Vorher-Foto, beide neu losschicken |
| k2 | Englisch: „bin“ zählt immer als Müll. „Put all cables in one storage bin“ wird durch den Satz über kaputte Geräte ersetzt, der Titel „Sort photos into a bin“ ebenfalls. „Throw a blanket over the printer“ auch | „storage bin“, „into a bin“, „throw a blanket“ ausnehmen |
| k3 | Deutsch: „Leere Batterien einsammeln“, danach „Verpackungen in den Müll“: Der zweite Schritt wird durch den Batterie-Satz ersetzt (`Care.swift`:147) | nur ersetzen, wenn der Schritt selbst nichts anderes nennt |
| k4 | Das portugiesische Beispiel enthält „Fita-cola“ (Klebeband), die Regel hält es für Chemie. Nebenbei: Datenschutz- und Hilfeseite brauchen noch Name und Anschrift des Inhabers | Ausnahme; `testOrdinaryThingsAreUntouched` auf alle drei Beispiele erweitern |

## 2. N1 bis N6

| Nr. | Ergebnis | Beleg |
|---|---|---|
| N1 | **bestanden** | Ohne Adresse öffnet die Kamera nicht (RootView:107), kein Beispiel als Ergebnis (AfterFlow:15), auch der Kern bekommt keins (LeichtraumApp:16). Alle Wege zur Kamera laufen über `openCamera` |
| N2 | **bestanden bis auf k1** | Am Kern nachgelesen: `start()` ruft `handOff` und kehrt zurück (ScanFlow:614-618), bevor etwas läuft. Der begonnene Auftrag wird im selben Zug angehalten, niemand hält ihn fest, er endet vor der Arbeit (PendingScan:62-80). Im Normalfall geht also nie ein Einzelfoto hinaus. „Noch einmal“ und die stille Wiederholung nach App-Wechsel nehmen wieder beide Fotos. Fehlt das Vorher-Foto, geht eines hinaus, und die App fragt nach |
| N3 | **bestanden** | Fertig nur bei allen Haken oder auf Tipp (Models `applyAfter`, `setDone`); unsicherer Raum: beide Fotos, Frage, vorher nichts gespeichert (PlanResultView `saveOnce`); Raumname in der Kamera; Ersetzen nur nach Frage; Abzeichen fragt nach dem Raum. 1.000 Räume mit je 40 Zufallsschritten: kein Regelbruch |
| N4 | **nicht bestanden** | M1, M2. Erkanntes wird nie zum Entsorgen, Verkaufen oder Spenden vorgeschlagen, das hält |
| N5 | **bestanden (gelesen)** | Frage beim ersten Start, danach nie wieder; „Mitteilungen sind aus, schau selbst nach“; leiser Ton 1057 beim Ablauf (FocusTimerView:121-126). Zweimal Tippen startet nur einmal. Ton nur am Gerät prüfbar |
| N6 | **bestanden** | Feld → `description` (ScanFlow:657-658) → Vermittler → Anweisung. Gilt auch bei „Noch einmal“, stiller Wiederholung und „trotzdem auswerten“; bei „Neues Foto“ bleibt der Text stehen. Beim Nachher-Foto gibt es kein Textfeld, dort geht nichts verloren |

## 3. Messung zu N4

Eigene Liste, geschrieben **vor** dem Lesen der Wortliste (115 Dinge, acht Sprachen): **104 von 115 richtig**. Fünf der elf Fehler sind Gas (EN, ES, PT, NL, PL), dazu Silvesterböller, Inhaler und Quecksilber-Thermometer. Batterien, Akkus, Farben und übliche Medikamente: alle erkannt.

Zwei gezielte Listen danach, **nicht mehr blind** und auf Schwachstellen ausgelegt, daher keine Quote für den Alltag: Gas, Feuerzeuge, Brennstoffe 13 von 48 erkannt; harmlose Dinge 46 von 64 richtig, 18 falsch mit Vorsicht belegt.

Die 747 Beispiele des Bauers stimmen alle. Sie zeigen die Lücke nicht, weil die Listen daran angepasst wurden.

Die Sätze, wohin damit, sind je Land vorsichtig. Ihre Quellen sind laut `APP.md` nur Suchauszüge; ich habe sie nicht nachgeprüft.

## 4. K1 bis K11: alle behoben

| Nr. | Beleg |
|---|---|
| K1 | drei Einträge in `PrivacyInfo.xcprivacy`, Test vorhanden |
| K2 | „Karton“, „Karton 2“ (`Tally.numbered`), nachgerechnet |
| K3, K4 | neue Aufgabe und zurückgenommener Haken öffnen den Raum; leerer Plan heißt „Keine Aufgaben mehr im Plan“; nur gestrichene Zonen bleiben im Foto; nachgerechnet |
| K5 | Stand wird bei Start, Haken und Pause gesichert, beim Öffnen fortgesetzt; abgelaufene Zeit zählt beim Schließen |
| K6 | Text folgt „Warum“ und Aufgaben; Ablehnung nennt Grund und Weg |
| K7 | Text nennt Pausentage, acht Sprachen |
| K8 | gelesen: alle drei Dialoge fragen vor der Tat, „Raum löschen“ nennt die Zahl. Kein Test, kein Foto |
| K9 | Liste unter „Ich“, einzeln und ganz löschbar |
| K10 | Datenschutzseite nennt Text, Ziel, behaltene Dinge, Vorher-Foto, Raumname, Beschreibung |
| K11 | Stimme folgt der Sprache der App |

## 5. Sprachen, Tests, Bau

- **Acht Sprachen:** je 332 Texte, gleiche Schlüssel, gleiche Platzhalter, Kamera-Satz überall, Beispiele überall. Nicht von Muttersprachlern gelesen.
- **Alte Tests:** `LeichtraumTests.swift` (46) und der Kern sind unverändert, nichts abgeschwächt. Neu: 39 Tests.
- **Vermittler:** 170 von 170 Tests grün, Typprüfung grün.
- **Neue Ansichten:** Satzbau aller Dateien fehlerfrei geprüft, Aufrufe an den Kern stichprobenweise mit dessen Angaben verglichen, kein Fehler gefunden. Die Ansichten sind **nie übersetzt** worden.
- **Verlorene Funktionen:** keine.

## 6. Offen, nicht prüfbar

- **Läufe offen** (beide in der Warteschlange, nicht abgewartet): 52215818606 (Bau und Tests), 52215817759 (Fotos). Im ersten ist der Teil „Übersetzungen und Proxy“ schon rot, nur wegen `Apps/Restitu/Resources` (fremd). Dadurch wurden die Kern-Tests übersprungen.
- **Am Mac zuerst ansehen:** Wechselt die Kamera nach dem Nachher-Foto wirklich zur Auswertung mit beiden Fotos (RootView:117-133)? Dafür gibt es keinen Test, nur Lesen.
- **KI ungeprüft:** ob sie Gas, Medikamente und denselben Raum richtig meldet.
- **Vor dem Hochladen:** Vermittler `declutter` Fassung 3 veröffentlichen, sonst fragt die App bei jedem Nachher-Foto.

---

# 28.12., Funktion nach Lauf 2

Stand `010e2548a559a9ffe890f9f93d3780b207c84fcf` gegen `60675c8f7`. Bericht des Bauers: `ergebnis/Leichtraum-2.md`. Geprüft nur M1, M2, k1 bis k4, geänderte Tests, neue Fehler.

**Urteil: nicht bestanden, ein mittlerer Mangel.** M2 und k1 bis k4 sind behoben, M1 fast: Gas und Brennbares werden erkannt, aber ein „keine“ der KI entwarnt weiterhin alles, was die Liste nicht kennt. Dazu drei kleine Punkte.

## 1. Mängel

**M1 (Rest), mittel: Die Meldung „keine“ der KI entwarnt Unbekanntes.** Häufigkeit: selten, Folge gefährlich. Verstößt gegen ABLAUF Nr. 23.
- `Care.swift`:181 fragt nur nach, wenn das Feld fehlt. Bei „keine“ und unbekanntem Wort bleibt „Entsorgen“ oder „Spenden“ ohne Hinweis.
- Nachgerechnet, durch Vermittler und App: „Bilha de gás“ (portugiesische Gasflasche), „Balas“ (Patronen), „Flares“ und „Naalden“ bleiben „Entsorgen“. Ebenso 12 von 12 unklaren Behältern, etwa „Kanister mit unbekannter Flüssigkeit“, „Flasche ohne Etikett“, „Jerrycan“, „Garrafa sin etiqueta“.
- Bei Aufgaben gilt dasselbe (gelesen, `Care.swift`:203-206).
- Die Anweisung an die KI ist hier gut (im Zweifel „unsicher“), aber nie an echten Fotos geprüft.
- **Beste Lösung: feste Liste harmloser Gruppen in der App** (Kleidung, Bücher und Papier, Geschirr, Spielzeug, Textilien, Möbel, Deko), je Sprache. „Keine“ gilt nur, wenn der Name darin steht und die Gefahrenliste nichts findet. Sonst wird aus „Entsorgen“ und „Spenden“ der Satz zum Nachfragen. Behälterwörter (Kanister, Flasche, Dose, Tube, ohne Etikett) nie auf diese Liste, außer mit klarem Inhalt.
- **Was das kostet:** Grober Versuch mit den 150 Harmlos-Beispielen des Bauers als Liste: **89 von 100** meiner harmlosen Dinge wären gedeckt, 11 bekämen den Satz unnötig (z. B. „Schals“, „Topfdeckel“, „Lego bricks“). Eines von 100 gefährlichen wäre allein nach dieser Liste harmlos („Leftover paint tins“), das fängt die Gefahrenliste ab. Gemischte Namen also immer erst gegen die Gefahrenliste prüfen. Mit einer sorgfältigen Liste sinken die 11 weiter. Ohne Harmlos-Liste wären es 100 von 100, das wäre keine Lösung.
- Test: unbekanntes Wort mit „keine“ ergibt den Satz; Harmlos-Liste mit „keine“ behält den Vorschlag; neue Wörter jeweils vor der Messung schreiben.

| Nr. | Klein | Lösung |
|---|---|---|
| k5 | Der Gas-Satz nennt immer auch Munition und Polizei. Er steht damit bei Haarspray, Deospray und Streichhölzern, also im Bad und in jeder Schublade. Nicht falsch, aber erschreckend | Munition als eigene Art mit eigenem Satz, beim Gas-Satz weglassen |
| k6 | Die KI-Meldung „unsicher“ nimmt auch Harmlosem den Vorschlag (100 von 100). Gewollt, aber meldet die KI oft „unsicher“, verliert die App ihren Nutzen | an echten Fotos zählen; bei Treffer in der Harmlos-Liste nicht aufheben, nur messen |
| k7 | Titel für Gas-Aufgaben lautet auf Französisch, Spanisch, Italienisch, Portugiesisch, Niederländisch und Polnisch „Spraydosen und Feuerzeuge: erst nachfragen“, auch wenn es um eine Gasflasche geht | „Gas und Brennbares“ wie im Deutschen |

## 2. Messung

Eigene Liste vor dem Lesen von Bericht, Wortliste und Änderungen geschrieben (100 gefährliche, 100 harmlose Alltagsdinge, acht Sprachen), dann unverändert gemessen. Einschränkung: Die Wortliste aus Lauf 1 kannte ich. Gerechnet mit der ganzen Kette Vermittler und App, Vorschlag „Entsorgen“ und „Spenden“, gleiches Ergebnis.

| Meldung der KI | gefährlich: Hinweis | harmlos: Vorschlag bleibt |
|---|---|---|
| „keine“ | **96 von 100** | **100 von 100** |
| „unsicher“ | 100 von 100 | 0 von 100 |
| richtig | 100 von 100 (jede Gruppe führt zum Hinweis) | 100 von 100 (richtig ist hier „keine“) |
| Feld fehlt (alter Vermittler) | 100 von 100 | 0 von 100 |

**Nutzen (ABLAUF Nr. 27):** Kleidung, Bücher, Geschirr, Spielzeug und Papier bekommen bei „keine“ in 0 von 100 Fällen den Wertstoffhof-Satz. Die Wortliste allein stört also nicht mehr. Bei 24 weiteren Grenzfällen (Bad, Bastelkram, **nicht blind**) bekamen 5 einen Hinweis: Haarspray, Deospray, Streichhölzer, Nagellack, Printer cartridges.

Die 96 sind besser als die 59 von 80 des Bauers. Meine Liste nennt gängigere Dinge; die Lücke ist damit nicht widerlegt.

## 3. Je Punkt

| Nr. | Ergebnis | Beleg |
|---|---|---|
| M1 | **nicht ganz** | Gas, Feuerzeuge, Brennstoffe erkannt. Bei Aufgaben bleibt die Meldung der KI jetzt stehen (`Care.swift`:197-201). Rest siehe oben |
| M2 | **behoben** | „Piles“, „in … Farben“, „in pile“ ausgenommen, im Vermittler und in der App; 0 von 100 falsch |
| k1 | **behoben (gelesen)** | siehe Abschnitt 4 |
| k2, k3, k4 | **behoben (gelesen)** | Ausnahmen für „storage bin“ und Decken; Schritt mit eigenem Gegenstand bleibt; „Fita-cola“ ausgenommen, Test jetzt über alle drei Beispiele |

## 4. k1: alle Wege am Quelltext

| Weg | Was hinausgeht |
|---|---|
| Nachher-Foto | Einzelauftrag wird vor dem Start angehalten, dann beide Fotos (RootView:117-136) |
| Abbrechen, dann neues Foto | Kamera des zweiten Schritts übergibt an `take`, Vorher-Foto kommt dazu, frischer Ablauf, mit Foto-Prüfung |
| Fehlerseite, „Neues Foto“ | ebenso |
| Fehlerseite, „Noch einmal“ | dasselbe Paar, nicht verdoppelt |
| Stille Wiederholung nach App-Wechsel | dasselbe Paar |
| Ergebnis, „Neues Foto“ | zurück zum ersten Schritt, danach wieder beide |
| Schließen nach Abbrechen | Seite schließt, nichts geht hinaus |

Nur ohne gespeichertes Vorher-Foto geht ein einzelnes hinaus, dann fragt die App nach dem Raum. Alles hängt daran, dass der Bildschirm auf die Änderung in `AfterShots` neu zeichnet. Das zeigt erst ein Gerät oder Simulator; der Test prüft nur die Logik.

## 5. Munition

**In allen acht Sprachen und Ländern vertretbar.** „Liegen lassen, Polizei anrufen“ ist überall die vorsichtige Seite. Kurze Suche, nur Suchauszüge:
- Belegt: Schweiz (Armee: nicht berühren, Polizei 117), Großbritannien (Polizei Northamptonshire und Dorset: liegen lassen, anrufen), Frankreich (Präfekturen: nicht berühren, 17), Spanien (nicht berühren, Guardia Civil 062).
- Nicht belegt: Österreich, Italien, Portugal, Niederlande, Polen, USA.
- In Frankreich und Spanien ist oft Gendarmerie oder Guardia Civil zuständig. „Policía“ ist nicht falsch; „policía o Guardia Civil“ und „police ou gendarmerie“ wären genauer.

## 6. Tests und Bau

- **Geänderte alte Tests:** nicht abgeschwächt. Feuerzeuge galten in alten Beispielen als harmlos, jetzt als Gas: richtig. `testOrdinaryThingsAreUntouched` prüft mehr als vorher; die leere Begründung bei Batterien ist richtig.
- **Vermittler:** 176 von 176 grün, Typprüfung grün. `check_strings.py` ohne Fehler; Ordner ohne `project.yml` werden jetzt übersprungen (Restitu), das ist sinnvoll.
- **Ansichten:** Satzbau aller Dateien fehlerfrei, kein Muster `a < b, c > (…)`, kein Typfehler beim Lesen gefunden. `Care.swift` und `Models.swift` unter Linux übersetzt. Die Ansichten selbst wurden nie übersetzt.
- **Verlorene Funktionen:** keine.

## 7. Offen

- **Läufe offen**, nicht abgewartet: 52220133515 (Bau und Tests; „Übersetzungen und Proxy“ grün, Bau wartet), 52220132434 (Fotos, wartet).
- **KI ungeprüft:** ob sie Gefahrgruppen richtig und „unsicher“ sparsam meldet.
- **Vor dem Hochladen:** Vermittler `declutter` Fassung 4 veröffentlichen, sonst steht bei fast allem mit „Entsorgen“ oder „Spenden“ der Satz zum Nachfragen.

---

# 28.12., Funktion nach Lauf 3

Stand `02568dcfda9871e6f395b608ff72aaecee25514a` gegen `010e2548a`. Bericht des Bauers: `ergebnis/Leichtraum-3.md`.

**Urteil: am Quelltext bestanden.** „Keine“ der KI entwarnt nur noch, was in der festen Liste der App steht (ABLAUF Nr. 23 erfüllt). Kein schwerer oder mittlerer Mangel, fünf kleine. **k8 bitte vor dem Einreichen**, es sind wenige Wörter.

Ermessen bei k8: Nach der Vorgabe aus Lauf 1 („Gefährliches als Restmüll ist mindestens mittel“) wäre das niederländische Quecksilber-Thermometer mittel. Ich stufe es klein ein, weil drei Fehler zusammenkommen müssen: Die KI meldet „keine“, obwohl die Anweisung Quecksilber nennt, sie schlägt „Entsorgen“ vor, und die Harmlos-Liste irrt.

## 1. Messung

Neue Liste, geschrieben vor dem Lesen von Bericht, Regel und Wortlisten dieses Laufs: 100 gefährliche und 96 harmlose Dinge, acht Sprachen, mit Marken, Zusammensetzungen und Behältern. Die Gefahrenliste bis Lauf 2 kannte ich. Gerechnet durch Vermittler und App, KI meldet „keine“, Vorschlag „Entsorgen“.

| Liste | gefährlich ohne Hinweis | harmlos mit unnötigem Satz |
|---|---|---|
| **Neue Liste** | **1 von 100** | **9 von 96 (9 %)** |
| Fallen: harmloses Wort im Namen, **nach** dem Lesen der Regel gebaut | 29 von 96 | – |
| Proben des Bauers (bereits angepasst) | 0 von 400 | 5 von 456 |

Die 29 sind keine Alltagsquote, ich habe gezielt nach Lücken gesucht. Unnötig war der Satz fünfmal bei „Tupperware“, dazu „Playmobil-Schloss“, „Cuentos infantiles“, „Floreros“, „Galochas“.

**Die Fehler nach Folge** (beide Listen, still bei „Entsorgen“):

| Folge | Was | Einstufung |
|---|---|---|
| Lithium-Akku lose, Gas, Medikamente, Lack | **nichts** | – |
| Quecksilber | „Oude glazen koortsthermometer“, „Glazen thermometer“ (nur Niederländisch) | gefährlich |
| Munition | „Schuhkarton mit Hülsen“ auf Spanisch, Portugiesisch, Niederländisch, Polnisch. Meist leere Hülsen, das Wort „Munition“ oder „Patronen“ wird erkannt | selten, aber ernst |
| Säure | „Szklanka kwasu“ (Glas Säure, Polnisch) | konstruiert |
| Blei | „Bleifiguren“, „Lead figurines“ | selten |
| Batterie fest im Ding | 19 Fälle: Blinkschuhe, sprechende Puppe, Musikgrußkarte, LED-Kerzen, in fast allen Sprachen | **häufig** im Kinderzimmer, Folge gering; gehört aber nicht in den Hausmüll |
| Heizdecke | „Heizdecke“, „Heated blanket“ | altes Elektrogerät, still gespendet |

Beim Spenden bleiben dieselben still. Geräte mit Akku (Hoverboard, E-Scooter) dürfen gespendet werden, das ist gewollt.

## 2. Warum greift die Harmlos-Liste bei Gefährlichem?

1. **Außer im Englischen genügt ein bekanntes Wort irgendwo** vor „mit“, „aus“, „für“ (`Care.swift`, `isHeadClear`, `contains(where:)`). „Glazen“ steht als „Gläser“ in der Liste und ist zugleich „aus Glas“. Das unbekannte „thermometer“ daneben zählt nicht.
2. **Was nach „mit“ steht, wird nicht geprüft**, sobald vorn ein bekanntes Ding steht: „Schoenendoos met hulzen“, „Schuhe mit Lichtern“.
3. **Bei zusammengesetzten Wörtern zählt das Ende**, der Anfang fällt nur auf, wenn er selbst in der Gefahrenliste steht: „Blei|figuren“, „Blink|schuhe“, „Heiz|decke“.

**Einfachere Bauweisen, im Entwurf nachgerechnet (App-Code nicht geändert):**

| Bauweise | neue Liste: still / unnötig | Fallen: still | Wohnung: Satz |
|---|---|---|---|
| Heute | 1 / 9 | 29 | 11 von 60 |
| Jedes Wort bekannt, auch der Wortanfang, sonst nachfragen | 0 / **33** | 9 | **23 von 60** |
| Heute, dazu alles nach „mit“ und „für“ bekannt | 1 / **25** | 20 | 12 von 60 |

Die strengen Fassungen sind sicherer und einfacher, stören aber zu oft (Regenjacke, Weingläser, Ikea-Regal). **Empfehlung:** Bauweise behalten und eine kurze Liste von Warnwörtern je Sprache ergänzen, die jede Entwarnung sperren: -thermometer, Hülsen, Säure, Blei, Asbest, Leucht-, Blink-, LED, sprechend, Musik-, Heiz-, elektrisch. Dazu Wörter mit zwei Bedeutungen („glazen“) nur als Hauptwort zählen. Das kostet bei Harmlosem fast nichts, ist aber noch nicht gemessen. Wer es später streng will, muss zuerst die Liste harmloser Wortanfänge füllen.

## 3. Unbekanntes mit „Behalten“ oder „Verkaufen“

- **Behalten: vertretbar.** Es verlässt die Wohnung nicht. Meldet die KI „unsicher“, steht der Satz auch hier.
- **Verschenken** ist in der App „Spenden“ und bekommt den Satz.
- **Verkaufen: nicht ganz schlüssig (k9).** Wer verkauft, gibt es genauso weiter. Bei „keine“ blieben 33 der 100 gefährlichen Dinge ohne Satz, etwa Fentanylpflaster, Schachtel Kleinkaliber, SodaStream-Zylinder. Dass die KI dafür „Verkaufen“ vorschlägt, ist unwahrscheinlich, deshalb klein. Lösung: „Verkaufen“ wie „Spenden“ behandeln, eine Bedingung in `Care.swift`. Bei harmlosen Dingen kämen dieselben 9 % dazu.

## 4. Kleine Mängel

| Nr. | Klein | Lösung |
|---|---|---|
| k8 | Harmlos-Liste entwarnt bei Thermometer (NL), Hülsen im Schuhkarton (ES, PT, NL, PL), Blei, Säure (PL) und Dingen mit fester Batterie | Warnwörter, siehe 2 |
| k9 | „Verkaufen“ bei Unbekanntem ohne Satz | siehe 3 |
| k10 | Steh- und Schreibtischlampe bekommen „Hier ist nicht klar, was es ist“ statt des Satzes für Geräte | Lampen in die Geräteliste |
| k11 | Der Satz klingt bei Badeente oder Nagelschere albern | neutraler: „Wenn du nicht sicher bist, wohin damit: Frag beim Wertstoffhof“ |
| k12 | Der Test „höchstens 5 von 100 unnötig“ prüft nur Proben, an die die Liste angepasst ist | im Test so benennen; neue Probe je Lauf |

## 5. Kleine Punkte aus Lauf 2 und angepasste Tests

- **Munition:** behoben. Eigene Gruppe, eigener Satz, Vorrang vor Gas, Gendarmerie und Guardia Civil genannt.
- **Gas- und Spray-Satz:** behoben, keine Polizei mehr.
- **Gas-Titel:** behoben, in acht Sprachen „Gas und Brennbares“.
- **Tests überwiegend strenger:** „Keine“ bei Unbekanntem muss jetzt den Satz ergeben, vorher durfte „Spenden“ bleiben.
- **Bewusst gelockert, richtig:** „Unsicher“ hält sicher Harmloses nicht mehr auf (so in Lauf 2 besprochen). „Glasflaschen“ bekommen den Satz, das ist die vorsichtige Seite.
- **Etwas schwächer:** Drei Zufallstests laufen auf dem GitHub-Mac nur mit einem Viertel der Durchgänge. Vertretbar, solange sie unter Linux voll laufen.
- Vermittler 176 von 176 grün, Typprüfung und `check_strings.py` grün, Satzbau aller Swift-Dateien fehlerfrei.

## 6. Nutzen: eine Wohnung mit 60 Dingen (ABLAUF Nr. 27)

Deutsche Liste, vorher geschrieben. Angenommen, die KI will **alles** entsorgen: **11 von 60** bekommen einen Satz.
- **Passend, 6:** Spielkonsole, Mixer, Ladekabel, DVD-Sammlung; Stehlampe und Schreibtischlampe zu Recht, aber mit dem falschen Satz (k10).
- **Unnötig, 5 (8 %):** Zeitschriftenstapel, Notizblöcke, Badeente, Nagelschere, Waschmittel.

In Wirklichkeit seltener: Bei „Behalten“ sind es 4 von 60, alle bei Geräten und Datenträgern. Je Foto (4 bis 12 Dinge) also meist keiner, manchmal einer. **Das stört nicht.**

## 7. Offen

- **Läufe offen**, nur angesehen: 52261996864 (Texte und Vermittler grün, App-Bau wartet), 52261996793 (Fotos, Planung läuft). Ansichten in dieser Runde nicht übersetzt.
- **KI ungeprüft** an echten Fotos.
- **Vor dem Hochladen:** Vermittler `declutter` Fassung 5 veröffentlichen.
- Aus Lauf 2: Nachher-Foto, Abbrechen, neues Foto am Gerät ansehen.

---

# 28.12., Funktion nach Lauf 4

**Ergebnis: am Quelltext bestanden.** Kein schwerer und kein mittlerer Mangel, vier kleine (n1 bis n4). App und Ansichten sind noch nicht übersetzt.
Stand `fa78d89de046f05ddf25f400aee0664f5dd0d533` gegen `02568dcfda9871e6f395b608ff72aaecee25514a`. Prüfzweig `e1c91046f` weicht nur in zwei Ablaufdateien und `scripts/aktive_apps.txt` ab.

## 1. k8: Gefährliches ohne Hinweis

Eigene Liste, vor dem Lesen der Änderung geschrieben: 98 Dinge in acht Sprachen (90 wirklich gefährlich, 8 Geräte mit Licht oder Ton). Die KI meldet „keine“ und schlägt „Entsorgen“ vor. Die Wortlisten bis Lauf 3 kannte ich.

| Liste | Lauf 3 | Lauf 4 |
|---|---|---|
| neue Liste, ohne Hinweis | 6 von 98 | **5 von 98** |
| neue Liste, „Verkaufen“ ohne Hinweis | 61 von 98 | **5 von 98** |
| meine Fallen aus Lauf 3 | 29 von 96 | **0 von 96** |
| Probe des Bauers, nach seiner Korrektur | 4 von 96 | 0 von 96 |

Es bleiben: „Eternit-Blumenkasten“ (de, pl) und „Floreira de fibrocimento“ (pt), alles Asbestzement; „Tüte Unkrautsalz“ (de); „Granaathuls als vaas“ (nl).

**Bewertung: klein.** Akku, Gas, Farbe, Medikamente und Quecksilber aus der Liste bekommen alle einen Hinweis. Der Rest ist selten, und es müssen drei Fehler zusammenkommen: Die KI erkennt die Gefahr nicht, schlägt „Entsorgen“ vor, und der Name enthält ein harmloses Wort. Meldet die KI die richtige Gefahr, kommt der Satz. Wie oft eine echte KI hier falsch „keine“ meldet, ist nicht gemessen.

Die 0 von 96 in der Probe des Bauers sagt nichts über neue Wörter, weil er die vier Lücken danach geschlossen hat. Aussagekräftig ist seine erste Zahl (4 von 96). Sie passt zu meiner.

## 2. Entscheidung: Geräte mit fester Batterie und Heizdecken weitergeben

- **Geräte mit fester Batterie: vertretbar.** Ein heiles Gerät weiterzugeben ist richtig. „Entsorgen“ kommt nie, und der Satz für kaputte Geräte steht auch bei „Spenden“ und „Verkaufen“ dabei (`DecisionView.swift:83`).
- **Heizdecke: verkaufen vertretbar, „Spenden“ ist oft ein schlechter Rat.** Mehrere Hilfsorganisationen nehmen gebrauchte Heizdecken nicht an, etwa die [British Heart Foundation](https://www.bhf.org.uk/shop/donating-goods/book-furniture-collection-near-me/items-we-can-not-sell); [Alabaré](https://alabare.co.uk/wp-content/uploads/2026/01/ITEMS-WE-CANNOT-TAKE-AT-CHARITY-SHOPS-December-2025.pdf) nennt Brandgefahr und Hygiene. Die [Feuerwehr Cheshire](https://www.cheshirefire.gov.uk/your-safety/home-safety/fire-safety-in-the-home/electrical-fire-safety/electric-blankets/) rät, Decken über zehn Jahre zu ersetzen. Das sind britische Quellen aus einer Suche, gelesen nur als Zusammenfassung. Siehe n2.

## 3. Unnötiger Satz bei Harmlosem

- Probe des Bauers nachgemessen: 23 von 152, stimmt.
- Eigene neue Liste (160 Dinge aus der Wohnung, je 40 in de, en, es, pl): 2 unnötige Nachfragen („Puzle“, „Śniadaniówka“). Weitere 14 bekommen den Satz für Papiere oder Erinnerungen, etwa Postkarten und Ordner. Das ist gewollt.
- Zusammen 25 von 312, rund 8 von 100. Es trifft eher seltene Wörter als Alltagsdinge.

**Hinnehmbar, klein.** Der neue Satz ist neutral und schadet nicht. Der Vorschlag der KI fällt dabei weg, die vier Flächen bleiben wählbar. Das Ziel von 5 von 100 ist nicht erreicht; der Bauer sagt das offen.

## 4. k9 bis k12 und alles andere

| Punkt | Ergebnis | Beleg |
|---|---|---|
| k8 | bestanden, Rest klein | Tabelle oben; `Care.swift`, `block` und `nounOnly` |
| k9 | bestanden | „Verkaufen“ und „Spenden“ liefern in allen Listen dieselben Zahlen; „Behalten“ bleibt ohne Satz |
| k10 | bestanden | Stehlampe und Schreibtischlampe melden „Geräte“ |
| k11 | bestanden | Satz in acht Sprachen neutral; auf Polnisch fehlt nur „bevor du es weggibst“ |
| k12 | bestanden | Test ehrlich umbenannt, neue Probe mit fester Obergrenze 23 |

- `VorsichtTests` selbst unter Linux gelaufen, in allen acht App-Sprachen: je 27 Tests, 0 Fehler. Die Pfade und die Textfunktion habe ich dafür ersetzt. Die übrigen Regel-Tests des Bauers habe ich nicht wiederholt.
- Kein Test entfernt oder aufgeweicht. Die acht Lampen-Beispiele wurden wie verlangt verschoben.
- Satzbau aller Swift-Dateien und `check_strings.py` ohne Fehler. Typfehler-Muster `a < b, c > (…)`: kein Treffer.
- Vermittler, Pakete und Ansichten unverändert. Keine verlorene Funktion gefunden.
- Läufe 52265575611 und 52265575485 nur angesehen: Vorstufen grün, App-Bau wartet noch in der Schlange.

## Kleine Mängel

**n1, klein, neu in Lauf 4: E-Scooter und E-Fahrrad gelten als harmlos.** „Scooter“, „bike“, „Fahrrad“ und „rower“ stehen jetzt in der harmlosen Liste. Dadurch bleiben ohne Hinweis: „E-scooter“, „Mobility scooter“, „Motorized bike“, „Gas scooter“ (en), „E-Fahrrad“, „Kinderrad mit Motor“ (de), „E-rower“ (pl). In Lauf 3 kam bei allen der Satz. Schon vorher still: „E-Roller“, „Tretroller mit Motor“ (de), „Monopattino a batteria“ (it), „E-step“ (nl), „E-hulajnoga“ (pl).
Klein, weil niemand so ein Gerät in die Restmülltonne bekommt und die KI beides falsch melden müsste. Der Akku darin ist aber gefährlich, und das Wort ist alltäglich.
Lösung: diese Wörter in die Geräteliste, dazu „Motor“, „motorized“, „mobility“ und Übersetzungen. Test: die Namen oben mit „keine“ und „Entsorgen“ müssen „Geräte“ oder „Batterie“ melden.

**n2, klein: Heizdecke spenden.** Lösung: Bei Heizdecken und Heizkissen aus „Spenden“ keinen Vorschlag machen, „Verkaufen“ darf bleiben. Test: Heizdecke mit „Spenden“ behält den Gerätesatz, aber nicht den Vorschlag.

**n3, klein: Asbestzement, Unkrautsalz, Granathülse.** Lösung: „Eternit“, „Faserzement“, „Unkrautsalz“ und „*huls“ samt Übersetzungen zu den Warnwörtern. Test: die fünf Namen aus Punkt 1.

**n4, klein: Warnwörter treffen auch Harmloses.** „Dog lead“, „Pencil lead“, „Pasta shells“, „Crystals“, „Pillow casings“ (en) und „Leuchtstifte“ (de) bekommen den Nachfrage-Satz, jetzt auch bei „Verkaufen“. Gezielt gesuchte Fälle, kein Schaden. Lösung: „dog lead“ und „pasta shells“ als Ausnahme, sonst so lassen.

## Weiter offen, kein Mangel

Wartet auf App-Bau und Fotos. Vermittler Fassung 5 vor dem Hochladen veröffentlichen. Echte KI-Antworten an Fotos prüfen. Wortlisten von Muttersprachlern lesen lassen.
