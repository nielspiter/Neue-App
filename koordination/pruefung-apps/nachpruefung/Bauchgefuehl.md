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
