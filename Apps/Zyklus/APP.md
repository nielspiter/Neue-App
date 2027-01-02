# Calendula (früher Zyklusbuch)

**Zweck:** Periode, Symptome und Stimmung in wenigen Tipps eintragen, die nächste Periode und die fruchtbaren Tage
geschätzt sehen und der Frauenärztin einen Bericht (PDF/CSV) mitgeben. Nur Tagebuch: keine Diagnose, nicht zur Verhütung
(kein Medizinprodukt). Beim positiven Schwangerschaftstest pausieren Vorausschau und Erinnerungen.

**Zielgruppe:** Frauen und Mädchen ab 16, die ihre Periode verfolgen; Paare mit Kinderwunsch.

| Was | Wert |
|---|---|
| Ordner / Anzeigename | `Apps/Zyklus` / „Calendula“ (Einigung Name 15.12.2026, entwuerfe/abstimmung.md; Marke Klasse 9/44 vor Veröffentlichung prüfen) |
| Bundle-ID | `com.nielspiter.zyklus` |
| Proxy-ID | keine (keine KI-Auswertung, kein Server) |
| Abos | `zyklus.premium.yearly` 35,99 € (7 Tage gratis), `zyklus.premium.monthly` 6,99 €; **kein Wochenabo** |
| Gratis | eintragen ohne Grenze, Kalender, Vorausschau, Erinnerungen, Bericht der letzten 3 abgeschlossenen Zyklen samt laufendem, sichern (CSV) und wieder einlesen |
| Abo | Muster rund um die Periode, Bericht über alle Zyklen |
| Sprachen | DE, EN, FR, ES, IT, PT, NL, PL; Auswahl unter Ich → Sprache (sofort) |
| Aufbau | eigene Wurzel, Leiste, Fragebogen und Bezahlseite in der App; Kern-Variante: classic (ohne Mittelknopf) · counter · tiles · planThenMain · calm · calm · none · cards · filled · capsule, solid · plain · default, semibold |
| Farben | Weiß bzw. echtes Dunkel (#0B0B0F), keine Karten, keine Schatten; Koralle #F2655A (Blüten), Knöpfe #D0473C mit weißer Schrift 4,52:1 (dunkel #F2655A mit dunkler Schrift), Text-Koralle #B8392F (dunkel #FF8A80); Hellblau #C3DEFB (fruchtbar, geschätzt) – gültig: Sources/Recipe.swift (Palette) |
| Schrift | SF Pro (Systemschrift) überall: Titel halbfett, große Zahlen leicht, Text normal; keine Serife, kein Rounded (seit 19.12., DESIGN_STANDARD §1 „Keine Serifen-Titel“) – gültig: Sources/Recipe.swift (Typo) |

## Stand der Bildschirme (25.12.2026): „Der Zyklus wächst, die Periode ist die Blüte“
Vier Zeichen, überall gleich: volle Blüte (im Kalender Fläche hinter der Zahl) = eingetragene Periode, Umriss = möglich, hellblaue Fläche = fruchtbar (geschätzt), Blatt = eigener Eintrag; Punkt in Tinte = heute (`Views/Bloom.swift`).
- Fünf kurze Startseiten (`Views/StartFlow.swift`), dann eine Frage: Wann begann die letzte Periode? („Weiß ich nicht“ geht auch). Zykluslänge und Periodenlänge wachsen neben dem Zahlenrad als Pflanze mit; nach der Wahl des ersten Tags zeigt das Band, welche Tage als Periode eingetragen werden.
- Heute: große Spanne („5–7 Tage“), darunter die Pflanze (`Plant.swift`, `Views/PlantView.swift`), Eintragen, Beginn/Ende mit Rückgängig den ganzen Tag. Unter dem Punkt für heute je Zeichen eine Zeile: links wann, rechts was (letzter Eintrag, fruchtbare Tage, Beginn der Periode als eine volle Blüte). Sind fruchtbare Tage im Bild, steht „Nicht zur Verhütung“ im Kopf gleich unter der Spanne, nie unter den Knöpfen. Am ersten Tag der Periode öffnet sich die Blüte. Größte Schrift: Knöpfe gleich unter der Spanne, dann eine Liste derselben Zeichen.
- Eintragen: „Wie gestern“ zum Übernehmen, Blutung als Blüten, Stimmung als kleine Blumen, Knopf zählt mit.
- Kalender mit denselben Tagen wie Heute, Zeichenerklärung hinter dem Info-Zeichen. Verlauf: ein Stiel je Zyklus ab null; Muster (Premium) und Tabelle auf eigenen Unterseiten; Bericht.
- Ich: Werte, Ziel, Erinnerungen mit Vorschau (anfangs aus, neutraler Text), sichern und einlesen, alles löschen, Quellen. Der Bericht steht nur im Verlauf.
- Mit Pille und bei überfälliger Periode keine fruchtbaren Tage.

## Regeln seit der Nachprüfung (28.12.2026)
- Die App trägt keine Periodentage von selbst ein. Auf „Heute“ steht eine Frage; erst die Bestätigung trägt ein. Ist nur der Beginn eingetragen, gilt die Dauer als unbekannt („–“). Eine Dauer gilt nur als bekannt, wenn das Ende bekannt ist: letzter Tag genannt („Periode beendet“, Antwort auf „Nein, sie war vorbei“, am Tag im Kalender, „Ja, alle Tage“ nach dem Ändern im Kalender) oder am Folgetag „keine Blutung“ bzw. Schmierblutung. Nie wegen der Zahl der Tage. Sonst „–“, nicht im Durchschnitt und nicht in der üblichen Dauer. Entschieden wird das nur in `CycleMath.spans(periodDays:…)`. Ist die übliche Dauer erreicht, fragt die App einen Tag weiter, bis sie das Ende kennt. Enden aus älteren Fassungen gelten mit Hinweis („5 °“). Die Sicherung enthält bekannte Enden.
- „Periode fehlt“ ist nur eine Vermutung (`CycleMath.verdicts`): ein Abstand von über 45 Tagen, der mindestens das 1,5-Fache des mittleren der letzten sechs gezählten Zyklen und des letzten davon misst. Er zählt nicht im Durchschnitt, bis die Person „Der Abstand stimmt“ antippt oder sich ein langer Abstand wiederholt (zwei unter drei aufeinanderfolgenden, der längere unter dem 1,75-Fachen des kürzeren). Dann gelten beide als echt; solange sie niemand bestätigt, bleiben „Periode nachtragen“ im Verlauf und „**“ im Bericht.
- Der Rat zur Ärztin rechnet mit allen Längen außer nach positivem Test, auch mit den vermuteten; dann heißt er „Fehlt kein Eintrag, sprich mit deiner Frauenärztin“.
- Fruchtbare Tage: sieben Tage bei Zyklen, die um höchstens 2 Tage schwanken; sonst vom kürzesten bis zum längsten Zyklus. Ohne zwei eigene Zyklen drei Tage früher und später, wie beim Beginn der Periode. Kann an einem Tag beides sein, zeigt der Kalender beide Zeichen übereinander. Immer „geschätzt“, nie „sichere Tage“.
- Pille, Sex, Tests und Ausfluss sind keine Beschwerden und stehen nicht im PDF. Wohlbefinden (ruhig, glücklich, energiegeladen) hat dort eine eigene Spalte und auf der Musterseite einen eigenen Abschnitt. Vorschau und PDF entstehen aus demselben Inhalt (`CycleReport.Content`). Die Sicherung (CSV) enthält alles und sagt das.
- Wer die Tage einzeln und verspätet einträgt, wird bis zu sieben Tage nach dem letzten nach dem Ende gefragt; eingetragen wird auch dann nichts von selbst.
- Unter dem Bild im Verlauf steht höchstens ein Hinweis (`HistoryText.hint`), der Rat zur Ärztin darin höchstens einmal. Die Spalte „Beschwerden“ der Tabelle enthält weder Notizen noch Wohlbefinden.
- Fruchtbare Tage beim Kinderwunsch: ab zehn Tagen keine Ziffern in der blauen Fläche, nur Anfang und Ende mit Monat. Die Pflanze behält ihre feste Höhe, ohne „später/früher“ am Stiel und ohne grauen Satz im Kopf: Die Umbauten davon haben im Blindvergleich zweimal verloren (2.1.2027), nicht wieder einbauen. Reichen die fruchtbaren Tage bis in die möglichen Periodentage, steht hinter dem Info-Zeichen ein Satz, warum (`today.overlap`); auf der Seite bleibt „nicht zur Verhütung“.
- Sperre mit Face ID oder Code (`Lock.swift`, anfangs aus), Abdeckung beim Wechseln der Apps, voller Dateischutz der Datenbank.

## Eigener Nutzen (Apple 4.3)
Nichts verlässt das iPhone (kein Konto, keine Cloud, keine Gemeinschaft), Bericht für die Frauenärztin (letzte 3 Zyklen gratis, alle mit Premium),
Periode in 1 Tipp, keine Kaufaufforderung vor dem ersten Eintrag. Klar getrennt von „Schwangerschaft“ (andere Lebensphase).
Abgrenzung zu Apple Health (Zyklusprotokoll, gratis, auf dem Gerät): Tagebuch mit fast 40 Merkmalen, Bericht für die Frauenärztin,
Verlauf mit einem Stiel je Zyklus, Kinderwunsch-Modus mit Basaltemperatur und LH-Tests (Prüfnotiz in appstore/README.md).

## Datenblatt
Perioden, Merkmale, Notizen, Temperaturen nur auf dem iPhone (SwiftData). Kein Server, keine KI, kein Konto.
Bericht verlässt das Gerät nur, wenn die Nutzerin ihn selbst teilt. `PrivacyInfo.xcprivacy`: keine erhobenen Daten; Gründe für
UserDefaults (CA92.1) und Datei-Zeitstempel (C617.1, `ResultCache` im Kern).

## Restrisiko ohne Prüfung
Vorausschau nur nach dem Kalender, überall „geschätzt“ und „nicht zur Verhütung“; keine Krankheitsnamen. Damit kein
Medizinprodukt (MDR) – Einschätzung ohne Fachprüfung. Fruchtbare Tage hinter `FertileWindow.enabled` (vor Veröffentlichung
Ja des Inhabers, Frage `zyklus-fruchtbar`).

## Quellen der Gesundheitsaussagen
gesundheit.gv.at (Zykluslänge, zweite Hälfte 14 bis 15 Tage), NHS (fruchtbare Tage, Eisprung 10 bis 16 Tage vor der Periode, späte
und unregelmäßige Periode), gelesen im Dezember 2026; Liste in `HealthSource` (Views/MeView.swift), sichtbar unter „Ich“.

## Offene Punkte
- Name/Marke prüfen. Datenschutz-/Hilfeseiten unter `docs/zyklus/` (Name, Anschrift trägt der Inhaber ein).
- Apple Health: Periodentage lesen ist gebaut (`HealthSync.swift`, nur lesen, nur auf Tipp). Die Fähigkeit HealthKit muss an der App-ID `com.nielspiter.zyklus` eingeschaltet sein. Schreiben nicht geplant.
