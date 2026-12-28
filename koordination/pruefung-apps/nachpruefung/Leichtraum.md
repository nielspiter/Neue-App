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
