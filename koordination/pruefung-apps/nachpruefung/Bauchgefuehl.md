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
