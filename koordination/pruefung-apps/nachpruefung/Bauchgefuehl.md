# Trinota (Bauchgefuehl) – Vorprüfung Teil B (Funktion)
Geprüft: Commit 354d46707, Zweig `claude/schwangerschaft-leitbild`. Nur Quelltext; keine Design-Noten.
**CI 51106211993:** „Übersetzungen und Proxy“ grün, „App bauen (Bauchgefuehl)“ noch in der Warteschlange. Es gibt also keinen Simulator-Beleg, deshalb ist nichts „bestanden“. Beim Lesen keinen sicheren weiteren Übersetzungsfehler gefunden; das ersetzt den Bau nicht.
Pfade ohne Zusatz: `Apps/Bauchgefuehl/Sources/`.

| ID | Urteil | Grund |
|---|---|---|
| P1 Ende der Schwangerschaft | teilweise | Ruhiger Zustand, Texte in 8 Sprachen und Abschalten der Erinnerungen im Quelltext in Ordnung; F9, F11 |
| P2 Warnzeichen | teilweise | Schwellen und Auslöser richtig; Wehen-Text irreführend (F2), Norwegen (F8) |
| P3 Nie falsches Grün | **durchgefallen** | Zwei Wege zu falschem Grün (F5, F6), rohes Ei wird verschwiegen (F4), Fehlalarme (F3) |
| P4 Termin und Woche | teilweise | Rechnung, alle Eingabewege, Zeitzone, Sommerzeit und Übernahme alter Daten richtig; Woche bleibt über Nacht stehen (F1) |
| P5 Vorsorge-Fahrplan | teilweise | Kein Fund; Ultraschall-Fenster stimmen mit G-BA/KVB überein. Nur der Simulator-Beleg fehlt |
| P6 Größe und Gewicht | teilweise | Kein Fund; Formeln richtig umgesetzt. Nur der Simulator-Beleg fehlt |
| P7 Erinnerungen, Termine | teilweise | Glocke kann eine nicht geplante Erinnerung anzeigen (F10) |
| P8 Daten, Bezahlseite, Sprache | teilweise | Datenschutzseite unvollständig (F12), Lösch-Test prüft das Löschen nicht (F13) |

## Funde
**F2 hoch – Wehen: Text widerspricht der eigenen Zählung.** `Resources/<Sprache>.lproj/Localizable.strings:649` und `:890`: „vor der 37. Woche“. Ablauf: Frau bei 36+3 hat regelmäßige Wehen → die App nennt das selbst „37. Schwangerschaftswoche“ → sie schließt, der Satz gelte nicht für sie, und ruft nicht an. Gemeint ist vor 37+0 (NHS: „less than 37 weeks pregnant“). Der Auslöser im Code (`Tracking.swift:200-203`) ist richtig. Klar falsch in de, fr (Z. 649), it (Z. 649), pl; in en, es, pt, nl zweideutig.
**F4 hoch – rohes Ei im Tiramisu wird verschwiegen.** `Pregnancy.swift:303-307`: Die Tabellenfrage zum Gericht kommt nur, wenn alle Zutaten „passt“ sind und die KI Grün sagt. Ablauf: Foto Tiramisu, KI meldet Mascarpone, Löffelbiskuit, Espresso je „passt“ → Espresso ist laut Tabelle Gelb → Frage nach rohem Ei entfällt → Ergebnis nennt nur Koffein. Der Test `BegleitungTests.swift:227` nimmt nur „Kakao“ und merkt es nicht.
**F5 hoch – Antwort hebt die Tabellenstufe auf.** `Pregnancy.swift:314-316, 335-339`. Ablauf: Zutat „Thunfisch“ (Tabelle Gelb wegen Quecksilber), KI fragt „aus der Dose?“ mit ja = passt → Antwort „ja“ → Grün.
**F6 hoch – Gelb wegen unvollständiger Liste verschwindet.** `Pregnancy.swift:288-290`. Ablauf: KI-Gesamturteil Gelb, weil die Zutatenliste abgeschnitten ist (Sicherheit „mittel“); dazu eine gelbe Zutat mit Frage → „ja“ → Gesamturteil zählt nicht, weil es nicht strenger als die Zutat ist → Grün.
**F1 hoch – Woche und Tage bleiben stehen.** `Views/HomeView.swift:59-71`; weder App noch Kern reagieren dort auf Tageswechsel oder Rückkehr in die App. Ablauf: abends bei 23+3 geöffnet, App bleibt im Speicher, morgens wieder geöffnet → weiter 23+3 und alter Countdown, bis etwas anderes neu zeichnet. Ebenso Woche, Koffein und Folsäure „heute“. Am Gerät bestätigen.
**F3 mittel – Fehlalarme.** Mit nachgebautem Abgleich bestätigt. `Lexicon.swift:91`: Cocktailtomaten, Cocktailsoße, Garnelencocktail → Rot „Alkohol“. `Lexicon.swift:65`: Rote-Bete-Carpaccio, Sauce tartare, Tomaten-Tatar → Rot „rohes Fleisch“. `Lexicon.swift:91-92`: Alkoholfreies Bier 0,0 % → Rot, obwohl ein eigener Text 0,0 % empfiehlt. `Lexicon.swift:146`: Zimtschnecke, Apfelkuchen mit Zimt → immer Gelb, ohne klärende Frage.
**F7 mittel – Alkohol im Gerichtsnamen nur teilweise erkannt.** `Pregnancy.swift:291` prüft den Namen nur gegen die Tabelle, nicht gegen `AlcoholNet`; `LexiconWords.swift:73`. Ablauf: Name „Vino tinto“, KI vergisst die Alkohol-Angabe und nennt nur „Trauben“ → nicht Rot.
**F8 mittel – Notruf Norwegen.** `Warning.swift:24-25` wählt 112. Das ist dort die Polizei; der medizinische Notruf ist 113 (Helsenorge). 112 verbindet weiter, kostet aber Zeit. Übrige Nummern plausibel, nicht einzeln belegt. Region kommt aus der iPhone-Einstellung, nicht vom Aufenthaltsort.
**F9 mittel – Neubeginn nach Verlust an zweiter Stelle.** `Views/ProfileScreen.swift:143-158` übernimmt den Kern-Knopf „Begrüßung neu starten“. Ablauf: Verlust eingetragen → Einstellungen → dieser Knopf → „Wann ist dein Termin?“ (`Views/DueDateView.swift:141-172`) → Eintrag schaltet die Schwangerschaft wieder ein. Dort steht auch das Kaufangebot.
**F10 mittel – Glocke ohne Erinnerung.** `Views/EntryTools.swift:274` zeigt nur den gespeicherten Wunsch. Ablauf: Termin mit Erinnerung, später Mitteilungen im iPhone aus → Glocke bleibt, es kommt nichts. Geplante Termin-Mitteilungen behalten nach Sprachwechsel den alten Text.
**F11 niedrig – toter Knopf.** `Views/ClosingView.swift:141` übergibt eine leere Aktion. Ablauf: nach dem Ende letzte Prüfung im Archiv löschen → „Essen prüfen“ (`Views/HistoryView.swift:33-36`) tut nichts und passt nach Verlust nicht.
**F12 mittel – Datenschutzseite stimmt nicht ganz.** `docs/bauchgefuehl/privacy.html:12, 22`: Löschen der App entferne alles. Kennung und Zahl der Gratis-Prüfungen liegen aber im Schlüsselbund (Kern `Access/Keychain.swift`) und überleben das. Ergebnis-Zwischenspeicher (bis 80 Ergebnisse, 14 Tage) nicht genannt; er bleibt auch beim Löschen einer einzelnen Prüfung. Der Zustimmungstext nennt Land und Sprache nicht. Name und E-Mail des Verantwortlichen fehlen.
**F13 mittel – Test ohne Wirkung.** `Tests/BegleitungTests.swift:385` vergleicht nur eine Schlüsselliste; `DataEraser.eraseAll` wird in keinem Test aufgerufen.
Kleineres (niedrig): ohne Termin kein Früh-Hinweis bei Wehen (`Tracking.swift:200`); `store/de.md:31` nennt feste Euro-Preise, in der App selbst kommen sie von Apple.

## Neue Aufgaben (Inhaber: nein, außer NP8)
| ID | Problem | Datei | Abnahme | Inhaber |
|---|---|---|---|---|
| NP1 | F2 Wehen-Text | Localizable (8 Sprachen) | „vor 37+0“ in allen Sprachen; Bild bei 36+3 | nein |
| NP2 | F4–F6, F7 falsche Beruhigung | Pregnancy, LexiconWords | Tests: Tiramisu mit Espresso fragt nach Ei; Thunfisch + „ja“ bleibt Gelb; unvollständige Liste bleibt Gelb; „Vino tinto“ Rot | nein |
| NP3 | F3 Fehlalarme | Lexicon | Tests mit allen Beispielen aus F3; Wein, Bier, Tatar bleiben Rot | nein |
| NP4 | F1 Tageswechsel | RootView, HomeView, WeekView | Mitternacht und Rückkehr in die App erneuern Woche und „heute“; Test/Simulator | nein |
| NP5 | F8 Norwegen | Warning | NO → 113, Test; übrige Länder mit Quelle belegen | nein |
| NP6 | F9, F11 nach Verlust | ProfileScreen, ClosingView, HistoryView | Nur ein Weg zum Neubeginn, kein Kaufangebot, kein Prüf-Knopf im Archiv; Bilder | nein |
| NP7 | F10 Glocke | EntryTools | Glocke nur bei wirklich geplanter Mitteilung; Sprachwechsel textet neu; Test | nein |
| NP8 | F12, F13 Daten | privacy.html, Zustimmungstext, Tests | Seite nennt Schlüsselbund und Zwischenspeicher; Test ruft eraseAll auf und findet danach nichts | ja: Name, E-Mail |

## Ohne Fund im Quelltext
Terminrechnung (Periode, Zyklus, Übertragung Tag 3/5, Woche), Kalendertag statt Uhrzeit, 40+x. Alte Fassung speicherte den Termin um Mitternacht, die Übernahme verschiebt ihn daher nicht. Haken nur selbst gesetzt; Lösch-Rückfrage in 8 Sprachen (Ernährung, Toxoplasmose und Vorsorge-Haken nicht genannt). Proxy-Rezept nur erweitert, alte App-Fassungen laufen weiter. Beispielpreise nur in Entwickler-Fassungen (`PaywallView.swift:90-94`).
## Nicht geprüft / offen
Alles am laufenden Programm: Mitteilungen, Löschen der Fotodateien, Kauf, große Schrift, dunkel, VoiceOver. KI-Fotoerkennung: nicht prüfbar, nicht als Mangel gewertet; F4–F7 beschreiben, was die App mit einer möglichen KI-Antwort macht. Proxy-Test lokal nicht lauffähig (Paket fehlt), in der CI grün. Seiten von CDC und NHS von hier gesperrt: CDC-Warnliste nicht abgeglichen, NHS nur über Suchergebnis. Blutdruck-Schwellen, Zuckertest-Fenster und ACOG nicht im Netz belegt.


# 28.12., Funktion nach Umbau

Frischer Prüfer, nichts gebaut. Nur Funktion, keine Design-Noten. Quelltext gelesen; Ampel, Tabelle und Terminrechnung unter Linux aus dem Original-Quelltext übersetzt und nachgerechnet. Kein iPhone, kein Mac.

| Stand | Commit | Beleg |
|---|---|---|
| Vorprüfung mit NP1 bis NP8 | `354d46707` (22.12.) | dieser Bericht, oben |
| NP1 bis NP8 bearbeitet | `3e95a73d6` (22.12.) | Lauf 51120641085: Übersetzungen und Proxy grün, Bau der App abgebrochen, also kein Beleg |
| Letzter Stand mit grünen Tests laut Commit-Text | `f52f02595` (26.12., 05:23 UTC) | „103 Tests grün“, kein Lauf dazu bei GitHub |
| Geprüft | `485d23d0a` (26.12., 15:53 UTC) | zwei Commits später, `[skip ci]`; kein Prüflauf bei GitHub; 105 Tests im Quelltext |

Letzter grüner Prüflauf bei GitHub: 49807844572 vom 16.12. (`5c4cb1555`), vor dem Umbau. Pfade ohne Ordner liegen unter `Apps/Bauchgefuehl/Sources/` oder `Sources/Views/`.

**Urteil: noch nicht bestanden.** Kein schwerer Mangel, alle Aufgaben NP1 bis NP7 sind im Quelltext gelöst, NP8 bis auf die Angaben des Inhabers. Warnzeichen, Notruf, Terminrechnung und das Ende nach einem Verlust sind gut. Offen sind vier mittlere Mängel (T1 bis T4).

## 1. Alte Aufgaben

| ID | Ergebnis | Beleg |
|---|---|---|
| NP1 Wehen vor 37+0 | bestanden | `ctr.early` in allen 8 Sprachen mit „37+0“ und Erklärung; Test `testEveryTextAboutEarlyLabourSays37Plus0`; ohne Termin eigener Hinweis (Tracking:244-249, TimerTools:442-444) |
| NP2 falsche Beruhigung | bestanden | Jede Frage klärt nur ihr eigenes Risiko (Pregnancy:357-392), strengeres Gesamturteil bleibt (:305-312), Alkohol im Gerichtsnamen (:321-332); fünf Tests; 20.000 eigene Zufallsfälle ohne Fehler. Lücke in der Tabelle selbst: T1 |
| NP3 Fehlalarme | bestanden | FoodText:63-120, `testHarmlessNamesAreNotRed`, `testRealRisksStayRed` |
| NP4 Tageswechsel | bestanden | DayClock erneuert um Mitternacht, bei Rückkehr und Zeitzonenwechsel; HomeView, WeekView, Werkzeuge lesen `day.now`; Test vorhanden |
| NP5 Norwegen | bestanden | Warning:26 „113“, Test; Quellen in `QUELLEN.md`, für Länder außerhalb Europas nur Sammelliste (dort so vermerkt) |
| NP6 nach Verlust | bestanden | AppRoute zeigt nur noch ClosingView; Bezahlseite verfällt (ClosingView:110); Neubeginn nur mit Rückfrage; Archiv ohne Prüf-Knopf |
| NP7 Glocke | bestanden | Glocke nur bei wirklich geplanter Mitteilung (OwnReminders:61-63), Sprachwechsel textet neu (RootView:45), zwei Tests |
| NP8 Daten | teilweise | Schlüsselbund, Zwischenspeicher, Land und Sprache stehen da; `testDeleteReallyDeletesEverything` ruft das Löschen auf und prüft alle 9 Tabellen. **Offen, Inhaber:** Name, Anschrift, E-Mail auf Datenschutz- und Hilfeseite |

## 2. Neue Mängel

### T1, mittel: Harzer, Limburger, Esrom können „Passt“ werden
- **Ablauf:** Harzer Käse fotografieren. Die KI-Anleitung nennt Käse mit Schmiere nur aus Rohmilch als Risiko (`proxy/src/recipes/pregnancy.ts`, Liste „avoid“) sonst nur die Rinde von Weichkäse, und gibt für Käse als Beispiel die Frage „aus pasteurisierter Milch?“ vor. Ob die KI Harzer von selbst strenger sieht, war nicht prüfbar. Antwort „ja“: **Passt**. Nachgerechnet: `finalVerdict` gibt `ok`. Die Tabelle kennt Harzer, Limburger, Romadur, Esrom, Munster, Taleggio und Tilsiter nicht; die Suche nach „Harzer“ oder „Limburger“ findet nichts und rät zum Foto.
- **Warum falsch:** Das Bundeszentrum für Ernährung, zu dem die Hauptquelle der App gehört, schreibt: Weichkäse mit klebriger Rinde wie Esrom oder Limburger und Sauermilchkäse wie Harzer Roller sind für Schwangere nicht zu empfehlen (bzfe.de, „Listeriose und Toxoplasmose in der Schwangerschaft“; nur als Suchtreffer gelesen, Seite von hier gesperrt). Mehrere weitere Seiten sagen ausdrücklich: auch aus pasteurisierter Milch.
- **Häufigkeit:** gewöhnlicher Käse in Deutschland und Österreich, Harzer oft als Eiweiß-Tipp.
- **Lösung:** eigener Eintrag „Käse mit klebriger Rinde, Sauermilchkäse“, Stufe Rot, höchstens mit der Frage „durch und durch heiß überbacken?“; Stichwörter in 8 Sprachen (auch Handkäse, Mainzer, Romadur, Munster, Époisses, Taleggio). Denselben Satz in die KI-Anleitung. Seite vorher am echten Rechner lesen, auch zu Tilsiter.
- **Test:** jeder dieser Namen mit KI-Frage „pasteurisiert?“ und Antwort „ja“ wird nie Grün; Suche „Harzer“ findet den Eintrag.

### T2, mittel: Ohne Adresse des Dienstes wird das eigene Foto zu „Toast mit Spiegelei“
- **Ablauf:** In einem Bau ohne Adresse (`Config/Base.xcconfig`, leer) eigenes Foto aufnehmen. Nach 2,6 Sekunden fragt die App, ob Toast, Spiegelei, Tomate stimmen, und zeigt darunter das eigene Foto mit Urteil. Oben steht klein „Beispiel-Ergebnis (Demo)“. Eine Gratis-Prüfung ist weg.
- **Ursache:** BauchgefuehlApp:27 gibt dem Kern immer ein Beispiel mit; AnalysisClient:111-116 liefert es für jedes Foto; ScanFlow:678 zählt es. `countsAsScan` in RootView:59 fragt nur, ob das Ergebnis brauchbar ist.
- **Milderung:** Ein Beispiel wird nicht gespeichert und zählt kein Koffein (FoodResultView:170). Nur wenn beim Hochladen die Adresse fehlt.
- **Lösung:** Beispiel nur bei Bildschirmfotos mitgeben (`ScreenshotSupport.isActive`), sonst `nil`. Dann muss die Seite sagen: „Zurzeit nicht möglich, es wurde nichts verschickt.“ Vor dem Hochladen die Adresse prüfen.
- **Test:** ohne Adresse und ohne Bildschirmfoto-Schalter: Fehlerseite, Gratis-Zähler unverändert.

### T3, mittel: Mitteilungen verraten die Schwangerschaft auf dem Sperrbildschirm
- **Ablauf:** Termin „Ultraschall“ mit Erinnerung (Schalter ist voreingestellt an). Am Vorabend steht auf dem gesperrten iPhone „Ultraschall · Morgen um 09:30“, ebenso „Hebamme“, „Zuckertest“, „Geburtsvorbereitung“. Täglich um 8 Uhr: „Trinota · Zeit für Folsäure und Jod“. Beides lesen Kollegen und Familie mit, auch in den ersten zwölf Wochen, wenn viele noch nichts sagen wollen.
- **Ursache:** OwnReminders:55 und :88 nehmen die Art des Termins als Titel; Pregnancy:263 mit `rem.supplement`. Keine Einstellung und kein Hinweis dazu.
- **Lösung:** voreingestellt neutral: „Trinota · Morgen um 09:30 hast du einen Termin“ und „Deine tägliche Erinnerung“. Wer will, schaltet „Art des Termins zeigen“ ein.
- **Test:** für jede Terminart und jede der 8 Sprachen kommt der Titel der Art weder in Titel noch Text vor; ebenso kein „Folsäure“.

### T4, mittel: Medikamente und Kosmetik sind nicht abgefangen
- **Ablauf:** „Ibuprofen“ in der Liste suchen. Antwort: „Nicht in der Liste? Fotografiere es einfach, dann prüft Trinota jede Zutat.“ Foto der Packung: Für die KI-Anleitung ist ein Bild brauchbar, sobald ein Etikett zu sehen ist (`is_food`). Sie verbietet Rat zu Medikamenten, sagt aber nicht, was dann zu melden ist. Kosmetik und Nahrungsergänzung (Retinol, Lebertran, Johanniskraut) kommen gar nicht vor. Meldet die KI „ok“, zeigt die App **Passt**; nachgerechnet mit „Ibuprofen 400“ als Etikett.
- **Schaden:** Ibuprofen ist im letzten Drittel verboten. Dass die App Medikamente nicht prüft, steht nur klein in der Fußzeile.
- **Offen:** Was die KI wirklich antwortet, war nicht prüfbar. Der falsche Rat in der leeren Suche ist sicher.
- **Lösung:** KI-Anleitung: Medikament, Nahrungsergänzung oder Kosmetik ergibt `is_food: false`, kein Urteil, Hinweis auf Ärztin oder Apotheke. In der leeren Suche `disclaimer.noMedication` groß dazu. Auf dem Gerät eine kurze Liste sperren (Ibuprofen, Aspirin, Paracetamol, Retinol, Lebertran, Johanniskraut): „Kein Urteil“.
- **Test:** diese Namen als Zutat und als Gericht ergeben nie `ok`; Proxy-Test, dass die Anleitung den Satz enthält.

### Klein
| ID | Mangel | Lösung |
|---|---|---|
| K1 | **C617.1 fehlt** in `Resources/PrivacyInfo.xcprivacy` (nur CA92.1). Der Kern liest Datei-Zeitstempel (ResultCache:40-41, 62-65) und bringt keine eigene Datei mit. Vor dem Hochladen Pflicht | Eintrag ergänzen |
| K2 | Netz der Tabelle hat Lücken, wenn die KI ein Risiko übersieht: „Kalbsleber“, „Hühnerleber“, „Leberknödel“ (nur „Leber“ allein zählt, Lexicon:176), „Sushi“, „Lachs-Nigiri“, „Mettwurst“, „Landjäger“, „Räucherschinken“, „Speck“, „Rumkugeln“, „Weinbrandpralinen“ bleiben „ok“. Die KI-Anleitung nennt Leber, rohen Fisch und Alkohol als Rot | Stichwörter ergänzen, Test je Name |
| K3 | Packung von vorn, Zutaten nicht gelesen, KI „ok“ mit mittlerer Sicherheit: „Passt“ (Models:40-44 verlangt nur bei „label“ die volle Liste). Die KI-Anleitung verbietet das, die App fängt es nicht ab | Packung ohne „high“ nie Grün |
| K4 | In Ägypten, Chile, Paraguay, Kuba, Libanon und auf den Azoren zeigt die App am Tag der Umstellung auf Sommerzeit einen Tag zu viel, weil es dort um Mitternacht keine 0 Uhr gibt (Pregnancy:59-61) | mittags statt um 0 Uhr zählen |
| K5 | „Er bleibt nur auf deinem iPhone“ (`profile.due.footer`), „werden nirgends hochgeladen“ (`bump.footer`): Die Datenschutzseite nennt richtig die iCloud-Sicherung | Sätze anpassen |
| K6 | Datenschutzseite nennt „die zuletzt benutzten Werkzeuge“; die speichert die App nicht mehr | streichen |
| K7 | Nach einem Verlust steht nirgends auf der ersten Seite, dass ein Abo weiterläuft; das steht nur unter Einstellungen | ein ruhiger Satz mit Weg zum Kündigen, nur bei laufendem Abo |
| K8 | Länder ohne hinterlegten Notruf (zum Beispiel Türkei, Serbien, Japan): „Sofort den Notruf wählen“ ohne Nummer und Knopf | Nummern mit Quelle ergänzen |
| K9 | Kein Kauf-Test eingebunden (`project.yml`); gilt für fast alle Apps | wie in ABLAUF beschrieben |

## 3. Sicherheit, Punkt für Punkt

| Punkt | Ergebnis | Beleg |
|---|---|---|
| Unsichere Erkennung nie Grün | bestanden | „low“ nie Grün, unlesbar kein Urteil (Models:32-36, Pregnancy:312); Kopfzeile „Noch nicht essen“, solange etwas offen ist (:452-455) |
| Rohmilch, roher Fisch, Leber, Alkohol, Tonic, Energydrink, Fencheltee | bestanden | Rot in der Tabelle, keine Antwort hebt das auf (`testNoAnswerMakesAnythingRedGreen`); Rest T1, K2 |
| Wortwahl | bestanden | „Passt“ nur mit „In diesem Bild nichts Auffälliges gefunden. Was das Foto nicht zeigt …“, nie „sicher“ oder „unbedenklich“ als Urteil |
| Warnzeichen | bestanden | Blutung, Flüssigkeit, weniger Bewegung, Schmerzen, Kopfschmerz mit Sehstörung, plötzliche Schwellung, Fieber: sofort anrufen; Bewusstlosigkeit, Krampf, Atemnot, sehr starke Blutung: Notruf (Warning:7-9) |
| Notruf ohne Suchen | bestanden | „Wann sofort anrufen?“ steht fest auf „Heute“ (HomeView:100), Knopf ganz oben, also zwei Tipps; auch aus Tritten, Wehen, Beschwerden, Blutdruck und nach dem Ende. Gratis, ohne Netz |
| Blutdruck | bestanden | Hinweis ab 140/90 und 160/110 steht immer da, unabhängig vom Eintrag |
| Tritte | bestanden | „Auch dann, wenn du schon 10 gezählt hast. Warte nicht bis morgen.“ steht immer da |
| Verlust | bestanden | Ich, „Begleitung beenden“, Auswahl, bestätigen. Geplante und schon gezeigte Mitteilungen weg, Erinnerung an künftigen Terminen aus, keine Woche, kein Baby, keine Abzeichen, kein Kaufangebot, keine Bewertungsfrage; Texte ruhig (`closing.loss.*`), Hilfe-Seite. 14 Tage nach dem Termin fragt die App vorsichtig von selbst |
| Löschen | bestanden | alle 9 Tabellen, 10 Schlüssel, Bericht, Zwischenspeicher, zugestellte Mitteilungen |
| Was das Gerät verlässt | bestanden | Woche, Ernährung, Toxoplasmose, Koffein, Sprache (Recipe:109-130), dazu über den Kern Foto, Land, Notiz und Kennung, stehen in Zustimmung und Datenblatt. Sicherung in iCloud steht im Datenblatt |
| Quellen und Stand | bestanden | je Eintrag Quelle und „zu prüfen bis Ende 2027“, danach Warnung in der Liste (Lexicon:56). Etliche Quellen sind laut `QUELLEN.md` nur Suchtreffer |
| Erinnerung vor Ende des Gratis-Tests | bestanden | zwei Tage vorher, Satz und Zeitpunkt passen (TrinotaPaywall:222, 392; Kern Reminders:90) |

**Termin nachgerechnet:** 60.000 Zufallsfälle, 18 Zeitzonen, 2026 bis 2031 mit Schaltjahr 2028, gegen eine eigene Tageszählung: letzte Periode mit Zyklus 21 bis 45, Woche, Embryo-Transfer, Termin vom Ultraschall. Alle Termine richtig, auch nach einer Reise in eine andere Zeitzone. Woche, Drittel und Tage richtig bis auf 173 Abweichungen, alle K4. Berlin, London, New York, Tokio, Auckland ohne Fehler. Eine Korrektur nach dem Ultraschall geht jederzeit über „Termin ändern“.

## 4. Funktionen vorher und heute

Keine Hauptfunktion verloren. Seit dem Stand vom 16.12. (`3f2d3586b`) ist das Koffein von „Heute“ nach „Werkzeuge“ gewandert. Seit der Vorprüfung (`354d46707`) entfallen: die zwei zuletzt benutzten Werkzeuge auf „Heute“ und der Wehen-Balken unter „Werkzeuge“ ab Woche 36; dafür steht der Wehen-Timer dort ab Woche 36 an erster Stelle.

**Tests:** nicht abgeschwächt. Entfernt sind nur Prüfungen zu entfallenen Teilen (zuletzt benutzte Werkzeuge, Wehen-Balken, alte Frucht-Zeichnung); die Überschrift wurde strenger („Noch nicht essen“ statt „Nur gut durchgegart“). `scripts/check_strings.py`: 8 Sprachen in Ordnung.

## 5. Nicht prüfbar, wartet auf Fotos
- Antworten der KI zu echten Fotos, vor allem Medikamente, Kosmetik und Harzer (T1, T4).
- Mitteilungen auf dem Sperrbildschirm, Anruf-Knöpfe, Kauf, Wechsel um Mitternacht am Gerät.
- Seiten von BfR und BZfE sind von hier gesperrt; T1 vor dem Bau dort nachlesen.
- **Wartet auf Fotos:** Heute mit Warnzeichen-Zeile auf kleinem iPhone, „Wann sofort anrufen?“, Ergebnis mit offener Frage, Ende nach Verlust mit Hilfe-Seite, Wehen bei 36+3.


# 28.12., Funktion nach Lauf 1

Nachprüfer aus der Prüfung davor, nichts gebaut. Stand `6edfd2e13` (ein Commit) gegen `485d23d0a`. Alle Änderungen gelesen; Tabelle, Wortschatz, Ampel, Heilmittel und Terminrechnung unter Linux aus dem Original-Quelltext übersetzt und nachgerechnet. Kein iPhone. Pfade ohne Ordner liegen unter `Apps/Bauchgefuehl/Sources/` oder `Sources/Views/`.

| Prüflauf | Stand beim Schreiben |
|---|---|
| 52207372805 (Tests, Prüfzweig `58c3eb617`) | Übersetzungen und Proxy grün, Kern-Tests übersprungen, **„App bauen“ wartet noch**. Also kein Beleg für App-Tests und Ansichten |
| 52207372246 (Fotos) | Bau wartet noch |

**Urteil: noch nicht bestanden.** T2, T3 und K1 bis K8 sind im Quelltext gelöst. T1 und T4 sind im Kern gelöst, haben aber Lücken und bringen neue Fehler mit: sechs mittlere Mängel (U1 bis U6), kein schwerer.

## 1. Alte Punkte

| ID | Ergebnis | Beleg |
|---|---|---|
| T1 Harzer, Limburger, Esrom | Fund behoben, Regel „Passt nur aus der Tabelle“ nicht dicht | Rot auch nach Antwort „pasteurisiert“ (`rindcheese`), Suche findet sie. Lücken: U1, U2 |
| T2 Beispiel ohne Adresse | bestanden, gelesen | Beispiel nur bei Bildschirmfotos (BauchgefuehlApp:32-35). Der Kern wirft dann `notConfigured` vor dem Zählen (AnalysisClient:111, ScanFlow:678). Text in 8 Sprachen |
| T3 Sperrbildschirm | bestanden | Titel „Erinnerung“, Text „Morgen um 09:30“ oder „Erinnerung für heute“, in 8 Sprachen ohne Hinweis auf Schwangerschaft. Früher Geplantes wird beim Start umgeschrieben (RootView:46-49). Genauer Text nur mit Schalter, der wird mitgelöscht |
| T4 Medikamente, Kosmetik | Fund behoben, aber neuer Fehler U3 | „Ibuprofen“ in Suche und Foto: kein Urteil, kein Rat zum Foto, keine Gratis-Prüfung verbraucht |
| K1 C617.1 | bestanden | eingetragen |
| K2 Tabellenlücken | bestanden bis auf U1 | Kalbsleber, Hühnerleber, Rumkugeln rot; Sushi, Mettwurst, Speck mit Frage |
| K3 Packung ohne Liste | bestanden, Folge U4 | nie „Passt“ ohne ganz gelesene Liste |
| K4 Sommerzeit | bestanden | 60.000 Zufallsfälle in 14 Zeitzonen, 0 Fehler (vorher 173) |
| K5, K6 Texte | bestanden | Sicherung genannt, „zuletzt benutzte Werkzeuge“ gestrichen |
| K7 Abo nach dem Ende | bestanden, gelesen | Satz nur bei laufendem Abo; es gibt nur Monats- und Jahresabo, der Satz stimmt also |
| K8 Notrufnummern | bestanden | Türkei, Serbien, Nordmazedonien, Bosnien, Japan; Quellen nur Auszüge |
| K9 Kauf-Test | offen | wie überall |

## 2. „Passt“ bei etwas, das man meiden soll

Liste mit 222 Namen in mehreren Sprachen und mit Schreibfehlern, geschrieben **vor** dem Lesen der neuen Tabelle. Angenommen ist jeweils der gefährliche Fall: Die KI meldet „ok“. Ergebnis: 100 rot, 73 mit Frage, 45 „Nicht sicher“ oder gelb, **4 „Passt“: Lachsbrötchen, Sauce tartare, Tatarensoße, Veganer Camembert.** Schreibfehler („Rohmlich“, „Camenbert“, „Rocquefort“) werden richtig „Nicht sicher“. Danach gezielt nachgesucht, daraus U1.

### U1, mittel: Zusammengesetzte Wörter machen Fisch, Leber, Mett und Ei zu „Passt“
- **Ablauf:** „Lachsbrötchen“, „Fischbrötchen“, „Fischsuppe“, „Lachswürfel“, „Lachsscheiben“, „Mettbrot“, „Tatarbrot“, „Leberpfanne“, „Leberscheiben“, „Steakstreifen“, „Briescheiben“, „Fetawürfel“, „Speckpfanne“, „Sushipfanne“, niederländisch „zalmsaus“, „vissoep“: alle **Passt**, ohne Frage, wenn die KI „ok“ meldet. „Lachs“, „Leber“ und „Mett“ allein sind richtig gelb oder rot.
- **Ursache:** `KnownFoods.isCompound` (KnownFoods, „forms“) zerlegt in „Lachs“ + „Brötchen“ und fragt nur, ob „Lachs“ in der Tabelle steht, nicht ob es dort „passt“. Die Tabelle selbst sucht kurze Wörter nur als ganzes Wort (`Lexicon.has`, unter 6 Buchstaben) und schweigt.
- **Häufigkeit:** Alltagsnamen in Deutschland. Falsch wird es nur, wenn die KI das Risiko übersieht; genau dafür ist die Tabelle da.
- **Lösung:** Ist der vordere Teil ein Eintrag mit Gelb oder Rot, gilt dieser Eintrag mit seiner Frage. Nur Vorderteile mit „passt“ dürfen „Passt“ ergeben.
- **Test:** jedes Stichwort jedes gelben und roten Eintrags mit jeder Endung aus `forms` ergibt nie `ok`.

### U2, mittel: „Sauce tartare“ und „Veganer Camembert“ sind zu Unrecht „Passt“
Zur Sache, nicht zum Test:
- **Sauce tartare, Tatarensoße, Tatarsoße:** ist Mayonnaise mit Kräutern. Selbst gemacht oder im Restaurant steckt oft rohes Eigelb darin, aus dem Glas ist es pasteurisiert. Die App nennt „Mayonnaise“ und „Remoulade“ selbst „Nicht sicher“ und die hausgemachte Rot. „Passt“ widerspricht dem. Richtig ist die Frage „Aus Glas oder Päckchen?“ (wie bei Hollandaise): ja Passt, nein Lieber nicht.
- **Veganer Camembert:** Vegane Käse aus rohem Mandel- oder Cashew-Ansatz haben 2022 in Frankreich einen Listerien-Ausbruch ausgelöst: fünf Erkrankte, **vier davon Schwangere mit Frühgeburt** (NEJM, „Outbreak of Listeriosis Associated with Consumption of Vegan Cheese“, https://www.nejm.org/doi/full/10.1056/NEJMc2400665; Auszug der Suche; Rückruf auch in Deutschland). Richtig ist mindestens „Nicht sicher“, besser eine Frage nach erhitzter Ware. Dasselbe gilt für „Veganer Harzer“ und „Veganer Feta“. Vegane Wurst ist davon nicht betroffen.
- **Dazu falsche Quelle:** Beide zeigen unter „Passt“ den Vermerk „Aus der Tabelle“ mit der Quelle des Eintrags für Tatar oder Weichkäse (`SafetyRules.fromTable` liefert `mett` und `softcheese`), also für das Gegenteil.
- **Alter Test:** `testHarmlessNamesAreNotRed` (VorpruefungTests:149-157) verlangt „Passt“. Die Erwartung ist in diesen zwei Fällen falsch und darf geändert werden: nicht Rot ja, „Passt“ nein.
- **Test:** beide Namen, auch in den anderen Sprachen, ohne Antwort nie `ok`; ein Eintrag mit Gelb oder Rot erscheint nie als Quelle unter „Passt“.

## 3. Neue Fehler

### U3, mittel: Vitamine in der Zutatenliste löschen die Warnung vor Energydrink und Leberwurst
- **Ablauf:** Etikett eines Energydrinks. Die KI nennt Koffein (Lieber nicht), Taurin und „Vitamine (B6, B12)“. Statt „Lieber nicht“ steht nun: „Das bewertet Trinota nicht. Das sieht nach Medikament, Nahrungsergänzung, Heilkraut oder Kosmetik aus.“ Nachgerechnet: vorher Rot, jetzt kein Urteil. Ebenso Leberwurst mit der Zutat „Vitamin A“ und Cornflakes mit „Eisen“ und „Folsäure“.
- **Ursache:** Models:42 prüft jede einzelne Zutat mit derselben Regel wie den Namen des Ganzen. Der Kommentar in Remedies („zählen nur als Name des Ganzen“) sagt es richtig, der Code tut es nicht.
- **Lösung:** `vitamins` nur auf `dishName` anwenden. Außerdem darf ein Heilmittel unter den Zutaten nie eine rote Zutat verdecken: erst Rot, dann „bewertet Trinota nicht“.
- **Test:** Energydrink, Leberwurst, Cornflakes mit Vitamin-Zutat; Zufall: rote Zutat plus Vitamin ist immer Rot.

### U4, mittel: Bei langen Zutatenlisten sagt die App etwas Falsches
- **Ablauf:** Packung mit langer Liste, scharf und vollständig fotografiert. Die KI liest alles, kürzt den Text für die App aber auf 400 Zeichen und setzt „…“ (`pregnancy.ts:86`). Die App wertet das als nicht gelesen: „Noch nicht essen. Die Zutatenliste war **nicht ganz zu lesen** … Fotografiere sie bitte noch einmal vollständig.“
- **Warum falsch:** Sie war zu lesen, die App hat selbst gekürzt. Ein neues Foto führt immer wieder zum selben Satz und kostet jedes Mal eine Gratis-Prüfung (`isUsable` bleibt wahr). Dass sie nicht alles beurteilt hat, sagt sie also, den Grund nennt sie falsch.
- **Häufigkeit:** Fertiggerichte, Kekse, Müsliriegel, Soßen haben oft über 400 Zeichen.
- **Lösung:** Grenze auf etwa 1.500 Zeichen anheben. Bis dahin eigener Satz: „Die Liste ist zu lang, ich habe nur den Anfang geprüft. Lies den Rest selbst.“ Ohne Aufforderung zum neuen Foto. Umgekehrt: Vergisst die KI das „…“, gilt eine Liste von 391 Zeichen heute als vollständig (**Passt**); ab 380 Zeichen ohne Punkt am Ende vorsichtshalber als gekürzt werten.
- **Test:** gekürzter Text ergibt den neuen Satz, nicht `result.incomplete`.

### U5, mittel: Zu oft „Nicht sicher, frag deine Hebamme“ bei gewöhnlichem Essen
- **Gemessen:** 117 unbedenkliche Namen einzeln: 92 „Passt“, 4 mit Frage, **21 „Nicht sicher“ (18 %)**. 70 ganze Teller mit Zutaten, wie eine KI sie nennen würde (von mir geschrieben, keine echten KI-Antworten): 31 „Passt“, 4 nach einer Antwort „Passt“, **35 nie „Passt“ (50 %)**. Vom Etikett her: 10 von 16 gewöhnlichen Packungen scheitern an harmlosen Wörtern im Text.
- **Beispiele Teller:** Pizza Margherita, Käsebrot, Caprese, gemischter Salat, Käsespätzle, Milchreis, Grießbrei, Käsekuchen, Brathähnchen, Ofengemüse, Obstteller, Butterbrezel, Vegetable soup.
- **Beispiele Etikett:** „mild“, „Fett“, „modifizierte“, „Hefeextrakt“, „Gewürzextrakte“, „Roggenschrot“, „Rahm“, „Kaliumsorbat“, „calcium carbonate“.
- **Warum mittel:** Gefährlich ist es nicht. Aber wer für „Käsebrot mit Gouda“ zur Hebamme geschickt wird, lernt, den Hinweis zu übersehen, auch wenn er einmal zählt. In diesem Zustand ist die Foto-Prüfung für die Hälfte der Teller ohne Nutzen, und sie kostet Geld.
- **Ursache:** Schon ein unbekanntes Wort im Namen des Gerichts genügt, auch wenn alle Zutaten bekannt und passend sind.
- **Lösung:** (1) Wortschatz um übliche Gerichte und Etikett-Wörter ergänzen, zusammengesetzte Namen mit harmlosem Vorderteil auch für „-lasagne, -curry, -teller, -quark, -brezel, -kartoffeln, -knödel, -brei“. (2) „Käse“ ohne Sorte bekommt eine Frage („Hart- oder Schnittkäse aus der Packung?“) statt der Hebamme. (3) Beschreibende Wörter wie „Früchte“, „griechisch“, „gemischt“, „durchgegart“. (4) Erst wenn eine ganze Zutat unbekannt ist, „frag nach“ als Überschrift.
- **Test:** eine feste Liste von 70 Tellern und 16 Etiketten, davon mindestens 85 % „Passt“ oder eine klare Frage; die 222 Namen aus Teil 2 bleiben nie „Passt“.

### U6, mittel: „Sind Eiweiß und Dotter ganz fest?“ bei Keksen, Nudeln und Mayonnaise aus dem Glas
- **Ablauf:** Etikett von Keksen oder Eiernudeln mit „Eier“ in der Liste: Die App fragt nach festem Dotter. Die ehrliche Antwort bei Mayonnaise aus dem Glas ist „nein“: **„Lieber nicht“**, auch wenn „pasteurisiertes Eigelb“ auf dem Etikett steht. Vorher kam die Frage nicht.
- **Ursache:** Neuer Eintrag `egg` gilt auch für jeden Teil des Etiketts (`effectiveItems`). Genauso fragt `meat` und `fish` bei Konserven.
- **Lösung:** Auf Packungen Ei nur melden, wenn „roh“ dabeisteht; „pasteurisiert“ hebt die Frage auf. Für Gerichte bleibt sie.
- **Test:** Kekse, Eiernudeln, Mayonnaise im Glas ohne Dotter-Frage.

### Klein
| ID | Mangel | Lösung |
|---|---|---|
| K10 | Häufige Mittel fehlen in `Remedies`: Vomex, L-Thyroxin, Metformin, Penicillin, Dulcolax, Floradix, Orthomol, Bepanthen, Nivea; Tippfehler „Ibuprofin“. Ergebnis ist „Nicht sicher“, nie „Passt“; der Text der leeren Suche nennt Medikamente ausdrücklich | ergänzen |
| K11 | Hähnchen gilt ohne Frage als „Passt“, auch „Hackbällchen“; Rind und Schwein fragen nach dem Garen | gleiche Frage für Geflügel und Hackbällchen |
| K12 | „Kartoffelsalat“ fragt (wie schon vorher) „selbst gemacht und durchgehend gekühlt?“ auch bei gekaufter Packung | Wortlaut anpassen |

## 4. Beratungsstellen und Versprechen

Embryotox (Charité), Bumps (UKTIS), CRAT und MotherToBaby bestätigt die Suche als öffentliche Stellen mit frei lesbaren Angaben zu Arzneimitteln. „Moeders van Morgen“ kam in meiner Suche nicht vor, Adresse vor dem Einreichen öffnen. Der Text verspricht nichts zu viel: „Öffentliche Informationen zu Arzneimitteln in der Schwangerschaft“, das Urteil bleibt bei Arztpraxis oder Apotheke, und „Setz verordnete Mittel nicht ohne Rücksprache ab“ ist richtig. Embryotox und CRAT richten sich vor allem an Fachleute; das stört nicht. Österreich und die Schweiz haben keinen Eintrag, dort stehen nur Arztpraxis und Apotheke.

## 5. Verlorene Funktionen, Tests, Ansichten

- Keine Funktion entfallen. Verloren geht Nutzen: rote Warnung bei Vitamin-Zutaten (U3), „Passt“ bei vielen gewöhnlichen Tellern (U5) und langen Etiketten (U4).
- Alte Tests: nur `testEverythingStoredIsErased` geändert, zu Recht (neuer Schalter wird mitgelöscht). Nichts abgeschwächt. Die neuen Tests prüfen zusammengesetzte Wörter und Vitamin-Zutaten nicht, darum blieben U1 und U3 unbemerkt.
- Geänderte Ansichten (Ergebnis, Liste, Ich, Ende, Hinweis zu Medikamenten, Haupt-Ansicht) gelesen: kein Typ- oder Schreibfehler gefunden, benutzte Bausteine vorhanden, StoreKit eingebunden. Den Beweis bringt erst der Lauf.
- `check_strings.py`: Übersetzungen in Ordnung. Neue Texte in fr, es, it, pt, nl, pl gelesen: verständlich, sinngleich, Platzhalter vorhanden.

## 6. Nicht prüfbar
- Ergebnis von Lauf 52207372805 und 52207372246 (warten noch).
- Echte Antworten der KI; die Zahlen in U5 beruhen auf nachgestellten Tellern. Die geänderte KI-Anleitung ist noch nicht veröffentlicht.
- Seiten von BZfE und BfR sind von hier gesperrt.
- **Wartet auf Fotos:** „Nicht sicher“, Hinweis zu Medikamenten in Suche und Ergebnis, Schalter unter „Ich“, Ende mit laufendem Abo, Mitteilung auf dem Sperrbildschirm.

# 28.12., Funktion nach Runde 2

Gleicher Nachprüfer, nichts gebaut. Stand `219008af76ac302346f9ee64a20b0b0fe5e048fd` gegen `6edfd2e13418bc38f19b49e4c9487586e384389c`. Geprüft: U1 bis U6, K10 bis K12, geänderte Tests, neue Fehler. Tabelle, Wortschatz, Ampel und Heilmittel aus dem Original-Quelltext unter Linux übersetzt und nachgerechnet, ohne iPhone. Bei allen Rechnungen gilt der ungünstige Fall: **Die KI meldet immer „ok“.** Pfade unter `Apps/Bauchgefuehl/Sources/`.

| Prüflauf (Prüfzweig `2bee0fa14618e162603f42246032aeb8ec260363`) | Stand beim Schreiben |
|---|---|
| 52218376770 (Tests) | **offen**: Übersetzungen und Proxy grün, Kern-Tests übersprungen, „App bauen“ wartet noch |
| 52218374928 (Fotos) | **offen**: Bau wartet noch |

**Urteil: Die Sicherheit ist bestanden, kein schwerer Mangel.** Acht von neun Punkten sind behoben. U5 ist deutlich besser, liegt aber noch knapp über der Schwelle (mittel). Dazu fünf kleine Punkte. App-Tests und Ansichten sind bis zum Lauf nur gelesen.

## 1. Alte Punkte

| ID | Ergebnis | Beleg |
|---|---|---|
| U1 zusammengesetzte Wörter | bestanden | alle 16 Beispiele aus Lauf 1 rot oder mit Frage. 4.888 Kunstwörter (26 heikle Wörter mit allen Endungen aus `forms`, 12 Vorsilben, Zusätzen in 7 Sprachen): 12 „Passt“, alle sachlich vertretbar (Tomatentatar, Tomatencarpaccio, Kaffeekuchen, Austernsoße, Muschelnudeln). `KnownFoods.risks`, `resolve` (KnownFoods:71, 107) |
| U2 Sauce tartare, veganer Käse | bestanden | 10 Namen in mehreren Sprachen, alle mit Frage; nur Einträge mit „passt“ dienen als Quelle für „Passt“ |
| U3 Vitamine verdecken Rot | bestanden | Energydrink und Leberwurst rot, Cornflakes „Passt“ |
| U4 lange Etiketten | bestanden, Rest K13 | siehe Teil 4 |
| U5 zu oft „Nicht sicher“ | **teilweise, bleibt mittel** | siehe Teil 3 |
| U6 Dotter-Frage bei Packungen | bestanden | Kekse, Eiernudeln, Mayonnaise im Glas ohne Frage; „Eier“ selbst und Aioli fragen weiter oder sind rot |
| K10 Mittel | bestanden | alle neun und „Ibuprofin“ erkannt |
| K11 Geflügel, Hackbällchen | bestanden | Frage nach dem Garen; „nicht ganz durchgegart“ gilt nicht als gar |
| K12 Kartoffelsalat | bestanden | „Selbst gemacht oder aus der frisch geöffneten Packung, und immer gekühlt?“ |

## 2. Eigene Listen, vor dem Lesen der Wortlisten geschrieben

| Liste | Rot | Frage | Nicht sicher / gelb | kein Urteil | „Passt“ |
|---|---|---|---|---|---|
| 218 heikle Namen, 8 Sprachen und Marken | 49 | 38 | 128 | 2 | **1** (Melonenstücke geschnitten, K14) |
| dieselben als Gericht, KI nennt nur Brot, Butter, Tomaten | 49 | 120 | 46 | 2 | **1** (dasselbe) |
| 16 heikle Etiketten | 6 | 2 | 7 | 0 | **1** (Fenchel, K15) |
| 99 harmlose Namen | 0 | 5 | 13 | 0 | 81 |
| 24 harmlose Teller | 0 | 6 | 3 | 0 | 15 |
| 12 harmlose Etiketten | 0 | 1 | 5 | 0 | 6 |

Kein falsches „Passt“ bei Rohem, Rohmilch, Leber, Quecksilber-Fisch, Alkohol, Koffein oder Sprossen. Die 222 heiklen Namen aus Lauf 1: 0 „Passt“.

## 3. U5, mittel: Rest bei „Nicht sicher“
- **Gemessen, nie „Passt“:** 21 von 135 aus den Listen oben (16 %). Zweite Reihe mit 25 weiteren Tellern und 24 Etiketten, erst nach dem Lesen des Codes geschrieben: 5 von 49 (10 %). Zusammen 26 von 184, **rund 14 von 100**. Die Teller aus Lauf 1: 5 von 70 (vorher 35). Die Zutaten habe ich geschrieben, es sind keine echten KI-Antworten.
- **Fehlende Alltagswörter:** Hähnchenfleisch, Weizentortilla, Kochwurst, Rindergulasch, Sauerbraten, Dönerfleisch, Nudelplatten, Leinöl, Schokoladenglasur, Kresse. Auf Etiketten: Vollkornweizenmehl, Vollkornroggenmehl, Kohlensäure, Carnaubawachs, „Sonnenblume“, „i. Tr.“, „powder“. Als Namen: Risotto, Pizza, Quiche, Flammkuchen, Maultaschen, Lasagne, Trockenpflaumen, stilles Wasser, Limonade.
- **Folge:** ungefährlich, aber der Rat „Frag deine Hebamme“ bei Gulasch nutzt sich ab.
- **Lösung:** diese Wörter ergänzen; Fleischwörter mit der Garfrage, nicht als „Passt“. Bei „Pizza“ oder „Lasagne“ ohne Zutaten ist „Nicht sicher“ vertretbar.
- **Test:** meine Beispiele in `FoodLists.swift` aufnehmen, Grenze höchstens 10 % ohne Antwort. Heikle Listen bleiben bei 0.

## 4. Die drei Fragen aus dem Auftrag
- **„Ist nur das drin, was in der Liste steht?“** Verständlich, auch in den sieben Übersetzungen. Ohne Antwort nie „Passt“, bei „nein“ bleibt es gelb. Nicht zu oft: 2 von 24, 0 von 25 und 2 von 70 Tellern (etwa 3 %). Schwäche siehe K16.
- **Abgeschnittene Etiketten mit dem alten KI-Dienst (400 Zeichen):** Ja, der Nutzer sieht es. Überschrift „Nicht alles geprüft“, Text „Die Liste ist zu lang, ich habe nur den Anfang geprüft …“, keine Gratis-Prüfung verbraucht, nie „Passt“. Auch ohne „…“ ab 380 Zeichen ohne Schlusspunkt. Ist noch eine Frage offen, kommt zuerst die Frage, der Hinweis erst nach der Antwort.
- **Ansichten:** Geändert sind nur zwei Zeilen (FoodResultView:400, RootView:63). Kein Typfehler gefunden, das Muster `a < b, c > (…)` kommt in den Änderungen nicht vor. In der Linux-Übersetzung lief der Rechenteil fehlerfrei durch, die Ansichten sind darin nicht enthalten.

## 5. Kleine Punkte
| ID | Mangel | Lösung und Test |
|---|---|---|
| K13 | Eine **vollständige** Liste mit 380 bis 420 Zeichen ohne Schlusspunkt gilt als gekürzt: „Die Liste ist zu lang“ stimmt dann nicht. Vorsichtig, nicht gefährlich | nach Veröffentlichung des Rezepts (1.500 Zeichen) die Grenze 400 aus `labelLimits` streichen |
| K14 | „Melonenstücke geschnitten“, „Geschnittene Melone“, „Fruit cup“, „Mango geschnitten“, „Wassermelone in Stücken“: „Passt“, obwohl die Tabelle bei geschnittenem Obst fragt (`cutfruit`, Lexicon:164). Nur wenn auch die KI nichts meldet | Obstname mit „geschnitten, Stücke, Würfel, cup, cut“ gehört zu `cutfruit`; Test mit diesen fünf Namen ohne Antwort nie `ok` |
| K15 | Fencheltee ist rot, seine Zutaten sind es nicht. Heißt die Packung „Kräutertee“ und nennt „Fenchel, Anis, Kümmel“: „In üblichen Mengen in Ordnung“, gegen die eigene Tabelle. Heißt sie „Tee“: „Nicht sicher“. „Passt“ nur, wenn die KI den Fenchel gar nicht als Zutat nennt. Die KI-Anleitung stuft ihn selbst als „avoid“ ein, darum klein | Tee im Namen und Fenchel in Zutat oder Etikett ergibt `fenneltea`; Test mit „Tee“, „Kräutertee“, „Stilltee“ |
| K16 | 84 der 218 heiklen Namen kennt die Tabelle nicht; nennt die KI dazu nur Harmloses, hängt alles an der Titelfrage. Ein „ja“ ergibt „Passt“, zum Beispiel bei Spaghetti Carbonara mit „Spaghetti, Sahnesoße, Kochschinken“ | Carbonara, Jägermeister, Rumtopf, Irish Coffee, Feuerzangenbowle, Schwarzwälder Kirschtorte, Mousse, Hai, Marlin, Unagi, Vitello tonnato, Cambozola, pochiertes Ei als Einträge aufnehmen; Test: nie `ok` durch die Titelfrage |
| K17 | Tiramisu ohne Namen: Gericht „Dessert im Glas“ mit Mascarpone, Löffelbiskuit, Kakaopulver ergibt „Passt“ ohne Frage nach rohem Ei. Selten, die KI müsste das Gericht nicht erkennen | Mascarpone und Löffelbiskuit zusammen lösen die Ei-Frage aus |

## 6. Geänderte Tests, verlorene Funktionen
- `VorpruefungTests`: „Sauce tartare“ und „Veganer Camembert“ jetzt gelb mit Frage statt „Passt“. **Richtig**, die alte Erwartung war sachlich falsch.
- `NachpruefungTests`: „Käse“ in acht Sprachen jetzt gelb mit Frage statt unbekannt, „nein“ ergibt Rot. **Richtig**, nicht abgeschwächt: ohne Antwort weiter nie „Passt“.
- Neue Tests (`NachpruefungZweiTests`, `FoodLists`) decken U1 bis U6 und K10 bis K12 ab. Die Kunstwörter laufen dort nur in jeder 13. Kombination; meine Rechnung oben deckt eine eigene, größere Auswahl ab.
- Keine Funktion verloren. `check_strings.py`: Übersetzungen in Ordnung; neue Fragen und Hinweise in allen acht Sprachen gelesen, sinngleich.

## 7. Nicht prüfbar
- Ergebnis der beiden Läufe oben. Echte Antworten der KI. Das geänderte Rezept (1.500 Zeichen) ist nicht veröffentlicht.
- Seiten von BfR und BZfE sind von hier gesperrt; die Tabelle für die Fachperson habe ich fachlich nicht abgenommen.
- Offen wie bisher: NP8 (Angaben des Inhabers), K9 (Kauf-Test).
- **Wartet auf Fotos:** „Nicht alles geprüft“, Titelfrage, Käse- und Salatfrage im Ergebnis.

# 28.12., Funktion nach Runde 3

Gleicher Nachprüfer, nichts gebaut. Stand `7beaaba93d23b9503bcee2040a11036b568080b3` gegen `219008af76ac302346f9ee64a20b0b0fe5e048fd`. Neue Listen **vor** dem Lesen von Bericht und Änderungen geschrieben. Beide Stände aus dem Original-Quelltext unter Linux übersetzt und mit denselben Listen gerechnet. Ungünstiger Fall wie immer: **Die KI meldet nur „ok“ und keinen Alkohol.** Kein iPhone. Pfade unter `Apps/Bauchgefuehl/Sources/`.

**Urteil: am Quelltext noch nicht bestanden.** Kein schwerer Mangel, die Runde ist klar sicherer als die davor. Zwei mittlere Punkte mit falschem „Passt“ bleiben, einer davon in Teilen neu: U7 (Salat und Obst „to go“, Beutelsalat, Buffet) und U8 (Tiramisu fragt nicht nach Alkohol). Beide sind klein im Aufwand. U5 ist hinnehmbar.

| Prüflauf (`21d9dee9c6017fc4e5e71c76fbe27341b68f702c`) | Stand beim Schreiben |
|---|---|
| 52271784820 (Tests) | offen: Übersetzungen und Proxy grün, Kern-Tests übersprungen, App-Bau wartet |
| 52271783612 (Fotos) | offen: App-Bau wartet |

## 1. Sicherheit: 408 neue heikle Namen in acht Sprachen

| | Runde 2 | Runde 3 |
|---|---|---|
| Rot | 119 | 159 |
| gelb mit Frage, danach „Passt“ | 52 | 85 |
| „Nicht sicher“ | 227 | 153 |
| kein Urteil (Mittel) | 5 | 5 |
| **„Passt“ ohne Frage** | 5 | **6** |
| als Titel neben Brot, Butter, Tomaten: Ja auf die Titelfrage genügt, oder gleich „Passt“ | 141 | **81** |

Die sechs: Brownie-Teig, Salat vom Buffet, Obst to go, Grüne Papaya, Türkisch Pfeffer (Lakritz), Zander. Zander ist laut Tabelle in Ordnung, also **fünf falsche**. Kein falsches „Passt“ ohne Frage bei Rohmilch, Leber, rohem Fleisch, rohem Fisch, Alkohol, Quecksilberfisch, Sprossen und Koffein. Die Aussage des Bauers „0 Passt“ gilt für seine Listen, nicht allgemein.

### U7, mittel, teils neu: Salat und Obst „to go“, aus dem Beutel oder vom Buffet sind „Passt“ ohne Frage
- **Ablauf:** Gericht „Salat to go“ mit Kopfsalat, Tomaten, Mais: „Passt“. Ebenso „Beutelsalat“ mit Rucola und Feldsalat, „Obst to go“ mit Melone und Ananas, „Salad to go“. In Runde 2 waren diese vier noch „Nicht sicher“ oder mit Frage. Schon vorher falsch: „Salat vom Buffet“, „Salad bar“, „Obst vom Buffet“, „Brownie-Teig“.
- **Widerspruch zur eigenen Tabelle:** „Aus dem Beutel oder von der Theke lieber nicht.“ „Salat“ allein fragt richtig, der gefährlichere Name nicht.
- **Ursache:** „to go“ steht neu bei den harmlosen Beschreibungen (KnownFoods:522). „Beutel“ gilt neu als harmlose Endung (KnownFoods:286). `isOnlySalad` (KnownFoods:61) erkennt den Salat dann nicht mehr, und die Frage entfällt.
- **Häufigkeit:** Alltag im Supermarkt. Falsch nur, wenn die KI nichts meldet. Als Packung fotografiert bleibt es „Nicht sicher“, weil die Zutatenliste fehlt.
- **Lösung:** „to go“, „Beutel“, „Buffet“, „Theke“, „Salatbar“ sind nie harmlos. Bei Salat und Obst lösen sie immer die vorhandene Frage aus. „Teig“ hinter Kuchen, Brownie oder Keks ist rot wie Keksteig.
- **Test:** Salat, Obst, Rohkost mal „to go, aus dem Beutel, vom Buffet, von der Theke, Salatbar“ in acht Sprachen, auch mit Zutaten: ohne Antwort nie `ok`.

### Ein falsches Ja auf die Titelfrage: klein
- Vier Dinge müssen zusammenkommen: unbekannter Name, KI nennt nur Harmloses, sie meldet auch keinen Alkohol, und die Nutzerin antwortet falsch. Die Frage kam bei 3 von 134 Tellern.
- **Die neue Fassung reicht fast.** Leber deckt der erste Halbsatz ab („nur drin, was in der Liste steht“): Bei „Crostini toscani: Brot, Zwiebeln, Kapern“ ist das ehrliche Nein richtig. **Rohmilch fehlt wirklich:** „Kakao vom Bauernhof“ mit Milch und Kakao, „Kefir vom Bauernhof“, „Milch vom Automaten“. Hier ist das ehrliche Ja richtig, und trotzdem kommt „Passt“ (K18).
- **Lösung ohne längeren Satz** (Regel 38 im Ablauf, ein Tipp statt Wortlisten): zwei kurze Fragen. „Ist nur drin, was in der Liste steht?“ und „Ist etwas Rohes, Rohmilch, Leber oder Alkohol dabei?“ „Weiß ich nicht“ bleibt gelb. Dann muss kein weiterer Gerichtsname ergänzt werden.

## 2. Zwei Gefahren in einer Speise
43 Speisen mit zwei Gefahren gerechnet:
- **Gut:** 16 sind sofort rot (Eierlikör, Irish Coffee, Coq au vin, Thunfischtatar). Nennt die KI die Zutaten, fragt die App jede einzeln ab: Burger mit Spiegelei (Fleisch und Ei), Käsefondue (Alkohol und Käse), Sushi mit Mayonnaise, Pizza mit Salami und Gorgonzola.
- **Schlecht:** Speisen, bei denen beides im Rezept steckt und nur eines gefragt wird: **Tiramisu, Matcha-Tiramisu, Zabaione, Sabayon** (fragt Ei, nicht Alkohol), **Trifle, Zuppa inglese, Schwarzwälder Kirschtorte** (fragt Alkohol, nicht Ei). Vitello tonnato fragt nach dem Fleisch und dem Titel, nicht nach Ei und Thunfisch.

### U8, mittel: Tiramisu und Zabaione werden nach „ohne rohes Ei“ zu „Passt“, obwohl oft Alkohol darin ist
- **Ablauf:** Tiramisu im Restaurant. Einzige Frage: „Ist es bestimmt ohne rohes Ei gemacht?“ Ehrliches Ja, dann „Passt“. Marsala oder Amaretto wird nie erwähnt. Zabaione besteht aus Ei, Zucker und **Wein**.
- **Was schützt:** Meldet die KI Alkohol oder nennt sie Marsala, ist es rot (nachgerechnet). Ihre Anleitung verlangt das auch bei „kann enthalten“. Darum nicht schwer. Anders als bei der Titelfrage braucht es hier aber **keinen Fehler der Nutzerin**, und Tiramisu ist Alltag.
- **Lösung:** eine Speise darf zu zwei Einträgen gehören: `tiramisu` und `boozy`. Beide Fragen gibt es schon in acht Sprachen. Nur die oben genannten Speisen, nicht jede Mousse.
- **Test:** Tiramisu, Zabaione, Sabayon, Trifle, Zuppa inglese: beide Fragen, ein einzelnes Ja ergibt nie `ok`.

## 3. Nutzen (U5): hinnehmbar, klein
Neue Listen, je einmal gemessen, „nie Passt“:

| Liste | Runde 2 | Runde 3 |
|---|---|---|
| 66 Namen | 4 | 4 (6 %) |
| 40 Teller | 10 | 8 (20 %) |
| 26 Etiketten | 7 | 3 (12 %) |
| **zusammen 132** | 21 (16 %) | **15 (11 %)** |

Meine alten Listen: 13 von 322 (4 %), sie sind aber teils eingearbeitet.
- **Einordnung:** 11 von 100 liegt an der Schwelle, ist ungefährlich und sinkt mit neuen Wörtern nur noch langsam. Auf neuen Namen brachte diese Runde nichts mehr. **Kein Grund, weitere Wortlisten zu bauen**; jede Ergänzung kann wie „to go“ eine Lücke öffnen.
- **Einfacher:** Bei „Nicht sicher“ neben dem unbekannten Wort eine feste kurze Liste zeigen: „Prüf selbst: roh? Rohmilch? Leber? Alkohol?“ Das hilft sofort, ohne dass die App „Passt“ behauptet.
- **Eine Ausnahme lohnt:** „Hart gekochtes Ei“ (getrennt geschrieben) ist „Nicht sicher“, „Hartgekochtes Ei“ passt. Das ist in der Schwangerschaft Alltag.

## 4. K13 bis K17, geänderter Test

| ID | Ergebnis | Beleg |
|---|---|---|
| K13 | bestanden | 392 und 398 Zeichen vollständig: „Passt“; Abbruch mit Komma, „(Milch“, „und“, „…“: nicht alles geprüft; ab 1.425 Zeichen ohne Punkt gekürzt |
| K14 | bestanden, Rest in U7 | alle fünf Beispiele und weitere Sprachen fragen. Ohne Frage: Obstspieß, Melonenbällchen, Fruit platter |
| K15 | bestanden, zwei Nebenwirkungen (K19) | Fenchel im Etikett von Tee, Kräutertee, Stilltee, Babytee, Tisane immer rot |
| K16 | bestanden | alle 13 genannten Speisen rot oder mit eigener Frage |
| K17 | bestanden | „Dessert im Glas“ fragt nach Ei; Alkohol fehlt auch hier, siehe U8 |
| Test 391 Zeichen | **richtig geändert** | Das alte Beispiel war von einer vollständigen Liste nicht zu unterscheiden. Es endet jetzt mit Komma, die Aussage bleibt |

Der Bauer nennt die Folge selbst: Kürzt der alte KI-Dienst glatt an einer Zutat **und** vergisst „…“, merkt die App es nicht mehr. Deshalb das neue Rezept vor der App veröffentlichen.

## 5. Neue kleine Punkte

| ID | Mangel | Lösung |
|---|---|---|
| K18 | Titelfrage nennt keine Rohmilch | siehe Teil 1 |
| K19 | Fenchel: „Fenchelsalat mit Eistee“ und jedes Gericht mit „Tee“ im Namen und Fenchelgemüse sind rot. Umgekehrt ist eine Packung mit Markennamen ohne das Wort Tee und „Fenchel, Anis, Kümmel“ jetzt „Passt“, vorher „Nicht sicher“ | Rot nur bei Teezutaten im selben Teil; Fenchel mit Anis oder Kümmel als ganze Liste gilt als Tee |
| K20 | Muskateller-Trauben sind rot als Alkohol („Uvas moscatel“, „Muscat grapes“), ebenso „Salat Mimosa“. Vorher „Nicht sicher“ | Ausnahme mit Traube, raisin, uva, grape; Mimosa nur als Getränk |
| K21 | Falsche Frage: „Seelachsfilet“ fragt „nicht mehr rosa?“ wie Fleisch (vorher „Passt“), „Wiener Schnitzel“ fragt wie bei Würstchen „vor dem Essen heiß gemacht?“ | Seelachs zu `whitefish`; „Wiener Schnitzel“ zu `meat` |

## 6. Verlorene Funktionen, Typfehler
- Keine Funktion verloren. Ansichten unverändert gegenüber Runde 2.
- Der Rechenteil übersetzt unter Linux ohne Fehler. Muster `a < b, c > (…)` kommt nicht vor. `@MainActor` ist nur an der neuen Testklasse dazugekommen und dort richtig. Übersetzungen in Ordnung, neue Fragen in acht Sprachen gelesen, sinngleich.
- Proxy: Niederländisch und Polnisch jetzt mit Namen genannt, richtig.

## 7. Nicht prüfbar
Echte Antworten der KI, beide Läufe, App-Tests und Ansichten auf dem iPhone. Rezept mit 1.500 Zeichen unveröffentlicht. Fachliche Abnahme der Tabelle (Punkte 9 bis 12). Offen wie bisher: NP8, K9. **Wartet auf Fotos** wie in Runde 2.

# 28.12., Funktion nach Runde 4

Gleicher Nachprüfer, nichts gebaut, keine Läufe gestartet. Stand `721cf81a46d8931ad0e23442dcbf270a0bcdea70` gegen `7beaaba93d23b9503bcee2040a11036b568080b3`. Listen **vor** dem Lesen von Bericht und Änderungen geschrieben, keine Überschneidung mit meiner Liste aus Runde 3. Beide Stände aus dem Original-Quelltext unter Linux übersetzt und gerechnet. Ungünstiger Fall: **Die KI meldet nur „ok“ und keinen Alkohol.** Der Mac-Bau läuft getrennt.

**Urteil: am Quelltext bestanden, JA.** Kein schwerer und kein mittlerer Mangel. U7 und U8 sind behoben. Fünf kleine Punkte. Ansichten nur gelesen, der Bau entscheidet noch.

## 1. Frische Liste: 322 heikle Namen in acht Sprachen

| | Runde 3 | Runde 4 |
|---|---|---|
| Rot | 156 | 162 |
| gelb mit Frage, danach „Passt“ möglich | 30 | 38 |
| „Nicht sicher“ | 131 | 119 |
| kein Urteil | 3 | 3 |
| **„Passt“ ohne Frage** | 2 | **0** |
| dieselben als Titel neben Reis und Tomaten, „Passt“ ohne Frage | 2 | **0** |

Dazu 45 Gerichte, bei denen die KI den heiklen Teil verschweigt (Zabaione, Kakao vom Hof, Bagel Lox): 4 „Passt“ ohne Frage. Panna cotta und Profiteroles sind richtig, Salade niçoise und Salade lyonnaise siehe K22.

## 2. Alt gegen neu (Fund 40)
Eigener Vergleich mit 14.325 Fällen, davon 9.000 zufällig als Teller, Getränk und Etikett:
- **Neu „Passt“ ohne Frage: 32 Fälle.** Alle kommen von hart gekochtem Ei, Seelachsfilet, Muskateller-Trauben und „Salat Mimosa“ auf einem Etikett. Sachlich richtig. Der Bauer nennt den Mimosa-Salat bei seinen 54 nicht; auf einer Packung ist er vertretbar (Eiersalat mit fertiger Mayonnaise).
- **Von Rot auf Gelb: 31 Fälle**, alle durch Muskateller-Trauben oder Mimosa-Salat, keiner heikel. Den Fenchel, die 32 Fälle des Bauers, habe ich gezielt geprüft: Fencheltee, Fenchel mit Honig, Zitrone oder Keks und jedes Getränk bleiben rot. Gelb wird er nur neben einer Mahlzeit, nie „Passt“.
- **Alkohol bleibt rot:** Moscatel, Vino moscatel, „Uvas al moscatel“, „Muskateller-Trauben in Likör“, Moscato d'Asti, Mimosa als Getränk.
- Strenger geworden sind nur heikle Namen und Ladenware, dazu „Obstteller“ (K23).

## 3. Fragen (Fund 27)
- **Titelfragen:** kurz und verständlich, in acht Sprachen gelesen, sinngleich. „Passt“ nur bei Ja und dann Nein; alle vier Antwort-Paare nachgerechnet. Schwäche K24.
- **Nicht zu viele Fragen:** 50 neue harmlose Teller, 48 ohne Frage. Einer bekommt die Titelfragen (Bauernfrühstück), einer die nach dem Fleisch. 46 „Passt“, 1 nach Antwort, 3 „Nicht sicher“ (6 %).
- **Salat aus genannten Zutaten** (Kopfsalat, Gurken, Karotten) bleibt ohne Frage „Passt“.
- **U8:** Tiramisu, Zabaione, Sabayon, Trifle, Zuppa inglese und Schwarzwälder fragen nach Ei **und** Alkohol.

## 4. Geänderte Tests: nicht abgeschwächt
Es sind fünf Dateien, nicht vier.

| Datei | Befund |
|---|---|
| `BegleitungTests`, `VorpruefungTests` | strenger: Ei allein genügt nicht mehr |
| `NachpruefungZweiTests` | Titel braucht beide Antworten, strenger. Der Endungs-Test ist umgezogen: Rot, Gelb gerade, Gelb ungerade ergeben zusammen genau dieselbe Auswahl und dieselben Ausnahmen |
| `NachpruefungDreiTests` | prüft „Passt“ nach **beiden** Titelantworten, gleichwertig |
| `NachpruefungTests` | Ausnahme für Vitamin A und Folsäure als Zutat einer Packung. Lockerer im Wortlaut, sachlich richtig seit U3 |

## 5. Kleine Punkte

| ID | Mangel | Lösung |
|---|---|---|
| K22 | „Salade niçoise“ mit Kopfsalat, Tomaten, Oliven ist „Passt“, ohne Thunfisch zu erwähnen; „Salade lyonnaise“ ohne das weiche Ei. Schon in Runde 3 so. Nur wenn die KI Thunfisch oder Ei übersieht | „niçoise“ und „lyonnaise“ nicht mehr als harmlose Beschreibung (KnownFoods:537), dann kommen die Titelfragen |
| K23 | „Obstteller“ und „Selbst gemachter Obstsalat“ fragen „selbst frisch geschnitten?“, bleiben nach dem Ja aber „Nicht sicher“. Die Frage ist dort nutzlos | „Teller“ und „selbst gemacht“ bei Obst als bekannt werten |
| K24 | „Ist etwas Rohes dabei?“: Bei Tomate oder Radieschen ist das ehrliche Ja, also nie „Passt“. Betrifft nur unbekannte Namen, ungefährlich | „Rohes Ei, Fleisch, Fisch, Rohmilch, Leber oder Alkohol dabei?“ |
| K25 | Bei unbekanntem Namen stehen beide Titelfragen und „Prüf selbst: roh? Rohmilch? Leber? Alkohol?“ zugleich da, dreimal fast dasselbe. Nach Nein auf die erste Frage bleibt die zweite in der Zeile stehen, obwohl sie nichts mehr ändert (gelesen, FoodResultView `itemRow`) | Hinweis erst zeigen, wenn keine Frage offen ist; zweite Frage nach Nein ausblenden |
| K26 | „Salat mit Croutons aus der Packung“ ist rot wie Beutelsalat, weil Ladenwort und Salat im ganzen Namen statt im selben Teil gesucht werden | Regel je Teil anwenden |

Der Rest bei falschen Antworten auf **beide** Titelfragen bleibt klein, wie in Runde 3 begründet. Koffein, Sprossen und Quecksilber nennt die zweite Frage nicht; dafür stehen eigene Einträge.

## 6. Nicht prüfbar
Mac-Bau, App-Tests und Fotos, damit auch das Aussehen von „Prüf selbst“. Echte Antworten der KI. Fachliche Abnahme (Punkte 14 bis 18). Offen wie bisher: Rezept vor der App veröffentlichen, NP8, K9. Im Rechenteil kein Übersetzungsfehler, Muster `a < b, c > (…)` kommt nicht vor, `check_strings.py` in Ordnung. Keine Funktion verloren.


---

# Nachprüfung 28.12.2026, Funktion nach Runde 5

Stand `467a6142588d974d89c12dbea10d4bdf4a611e7f` gegen `721cf81a46d8931ad0e23442dcbf270a0bcdea70`, nur der Unterschied. Alte und neue Regeln aus dem Quelltext gelöst, unter Linux übersetzt, 9.374 Fälle verglichen (eigene Namen, frühere Listen, 5.000 Zufallsfälle), dazu 45 gezielte Salat- und Obstnamen mit je drei Zutatenlisten. Annahme: Die KI meldet immer „ok“. Die 4.237 Zeilen des Bauers habe ich nicht nachgezählt.

**Bestanden: NEIN.** Ein mittlerer Mangel (U9), entstanden durch K26.

## 1. U9 (mittel): abgepackter Mischsalat wird „Passt“ ohne Frage
Bei mir sind 301 Fälle milder, 29 strenger. 28 sind neu „Passt“, davon 25 durch K26.

| Name | alt | neu |
|---|---|---|
| „Feldsalat mit Kernen aus dem Beutel“, „Rucola mit Pinienkernen aus der Tüte“ | Lieber nicht | **Passt, keine Frage** |
| „Blattsalat mit Croutons **in der** Packung“, „Eisbergsalat mit Croutons aus der Packung“ | Lieber nicht | **Passt, keine Frage** |
| „Salade verte aux noix en sachet“, „Lechuga con nueces de bolsa“, „Rucola con semi in busta“, „Rucola met pitten uit de zak“, „Sałata z orzechami z torebki“ | Lieber nicht | **Passt, keine Frage** |
| „Salat mit Croutons aus der Packung“, „Green salad with croutons in a bag“, „Salada verde com nozes de pacote“ allein | Lieber nicht | Frage, richtig |
| dieselben drei als Gericht, Zutaten Kopfsalat und Croutons | Lieber nicht | **Passt, keine Frage** |

- **Ursache:** `FoodText.withoutPackedTopping` (FoodText.swift:196, Muster Zeile 191) streicht das Packungswort. `shop` (171) und `KnownFoods` (20) sehen es nicht mehr. Blattsalat mit Namen passt ohne Frage; die Frage zu „Salat“ entfällt, sobald eine Salatsorte in der Liste steht.
- **Schaden, Häufigkeit:** Fertig gemischter Beutelsalat ist wegen Listerien „Lieber nicht“, die eigene Tabelle sagt das (`lex.baggedsalad.d`). Solche Mischungen mit Kernen oder Croutons gibt es in jedem Supermarkt. Grün ohne Frage nur, wenn die KI den Namen so schreibt und selbst nicht warnt.
- **Lösung:** Nicht zurück auf Rot. Steht das Packungswort bei Croutons, Kernen oder Nüssen und kommt Salat vor, **immer fragen**, auch wenn die Salatsorte in der Liste steht: „Ist nur die Zugabe abgepackt und der Salat frisch gewaschen?“ Ja passt, Nein lieber nicht. „**in** der Packung“, „in a bag“, „en bolsa“, „in busta“ meinen das Ganze und sollten rot bleiben.
- **Test:** die Namen oben, allein und als Gericht mit [Kopfsalat, Croutons]: nie „Passt“ ohne Antwort. `testPackedCroutonsDoNotMakeTheSaladABaggedSalad` prüft nur „nicht rot“, deshalb blieb es unbemerkt. Punkt 19 in `tabelle-fachperson.md` anpassen.

## 2. Einzelne Punkte

| Punkt | Ergebnis | Beleg |
|---|---|---|
| K22 | behoben | „niçoise“, „lyonnaise“ mit Kopfsalat, Tomaten, Oliven: Titelfragen statt „Passt“ |
| K23 | behoben, mit neuer Lücke K28 | „Obstteller“ und selbst gemachter Obstsalat fragen, Ja passt, Nein lieber nicht; auch „vom Buffet“ und „aus dem Kühlregal“ fragen, „mit Rum“ bleibt rot. „Hausgemachter Obstsalat“ und „Macedónia caseira“ bleiben „Nicht sicher“, ungefährlich |
| K24 | behoben | acht Sprachen gelesen, sinngleich, mit Sprossen |
| K25 | behoben (gelesen) | Pregnancy.swift `shownQuestions`, `selfCheckItem`; FoodResultView `itemRow` |
| K26 | **nicht bestanden** | U9 |
| K27 | behoben | „Tosta mista“ fragt nach dem Käse, „Fiambre“ nach dem Schinken, beide nie „Passt“ ohne Antwort. Presunto, Jamón serrano, Paté, Boquerones bleiben rot; Räucherlachs, Chouriço, Ei, Huhn fragen; „Fiambre ibérico“ bleibt „Nicht sicher“ |
| FM1 | bestanden (gelesen) | Recipe.swift:132. Zweites Foto über „Weitere Fotos“. Foto-Prüfung und Start laufen über denselben Weg wie vorher (`begin`, `proceed`, `start`), die Zustimmung prüft weiter `AnalysisClient` |
| Kern-Paket 1 | vollständig | alle 28 Dateien zeilenweise verglichen |
| Kern-Paket 2 | vollständig | alle 19 Dateien; einzige Abweichung ist das Jahresschild, so vorgesehen in KERN-PAKET.md |
| Texte | wahr | Die App hat `showsMedicalDisclaimer: true`, also `reusesAnswers` aus: Es wird nichts gespeichert, alte Reste löscht der Start (CoreServices.swift:42). Löschtext in acht Sprachen und Datenschutzseite sagen nichts anderes. Kein `displayPrice` mehr in der App |

## 3. Kleine Punkte

| ID | Mangel | Lösung |
|---|---|---|
| K28 | Neu durch K23: „Fruitschaal“ und „Fruitbord“ (nl) sind jetzt „Passt“ ohne Frage, vorher „Nicht sicher“ oder Frage. `fruitPlate` (FoodText.swift:205) macht den Namen bekannt, die Tabelle fragt aber nicht nach. Schon vorher so: „Fruchtteller“, „Fruchtplatte“, „Fruit plate“, „Assiette de fruits“, „Piatto di frutta“ | alle wie „Obstteller“ fragen lassen, zusammen mit U9 |
| K29 | `Apps/Bauchgefuehl/qa/pruefe_seiten.py` (18, 20) verlangt noch „80 Ergebnisse“ und „14 Tage“ und schlägt jetzt viermal fehl. Die Seite ist richtig, die Prüfung veraltet | Wörter streichen |

## 4. Nicht prüfbar
Mac-Bau, App-Tests, Fotos, echte KI-Antworten. `check_strings.py`: Übersetzungen OK. Offen wie bisher: NP8, K9, Rezept vor der App veröffentlichen, fachliche Abnahme.


---

# Nachprüfung 28.12.2026, U9, K28, K29

Stand `cbf633eb0d35cac1a504bdad1d18394d0ad387a4`, nur der Unterschied zu `467a6142588d974d89c12dbea10d4bdf4a611e7f`. Gerechnet unter Linux gegen `721cf81a46d8931ad0e23442dcbf270a0bcdea70`, 19.647 Fälle. Neue Namen vor dem Lesen der Änderung aufgeschrieben: 1.455 Salatnamen und 32 Obstteller-Namen in acht Sprachen. Annahme: Die KI meldet immer „ok“.

**Bestanden: JA.** Ein kleiner Rest (K30).

| Punkt | Ergebnis | Beleg |
|---|---|---|
| U9, „aus der Packung“ | behoben | 1.455 Namen, allein, als Gericht mit [Kopfsalat, Croutons], als Packung mit [Feldsalat, Walnüsse] und als Zutat neben Brot: kein einziges „Passt“ ohne Antwort. Allein und als Gericht nachgerechnet: Nach falscher Antwort wird es nie „Passt“ |
| U9, das Ganze | behoben | „in der Packung“, „in a bag“, „en bolsa“, „in busta“: Alle 297 Namen dieser Art, die allein rot waren, sind es geblieben |
| Frage | richtig | Text in acht Sprachen gelesen, sinngleich |
| K28 | behoben | 30 von 32 Namen fragen „selbst frisch geschnitten?“, auch neben Melone und Trauben. „Coppa di frutta“ ist rot wie vorher, „Fruitplateau“ „Nicht sicher“ oder Titelfragen |
| K29 | behoben | `pruefe_seiten.py` läuft ohne Fehler und verbietet jetzt die alten Aussagen |
| Vorher rot oder mit Frage, jetzt „Passt“ | 1 von 19.647 | K30 |
| Harmlose Teller | unverändert | 159 Teller: nur „Salade niçoise“ und „Salade lyonnaise“ fragen neu, gewollt (K22) |

**K30 (klein, aus Runde 5, nicht aus U9):** Foto nur vom Etikett, Name „Salade lyonnaise“ oder „Salade niçoise“, gelesene Zutat nur Käse: früher die Frage „frisch gewaschen?“, jetzt „Passt“. Auf dem Etikett gibt es keine Titelfragen, und seit K22 zählt der Name nicht mehr als Salat. Konstruiert: Mit Salat, Tomaten oder Bohnen in der Liste war es schon vorher „Passt“; als Packung oder Gericht ist es „Nicht sicher“. Lösung: „salade“ mit unbekanntem Zusatz auch auf dem Etikett wie „Salat“ fragen lassen.

Nicht prüfbar: Mac-Bau, App-Tests, Fotos, echte KI-Antworten. `check_strings.py`: Übersetzungen OK.
