# Belego (Projekt boerse) – Steckbrief

**Zweck in einem Satz:** Belego liest die Abrechnungen und Gutschriften der eigenen Bank (Foto oder PDF) auf dem iPhone und
erklärt das eigene Depot in einfachen Worten: was es im Jahr kostet, wie viel Freibetrag verbraucht ist, wann Ausschüttungen kommen
und wo zu viel Gewicht liegt. Keine Anlage- oder Steuerberatung.

**Zielgruppe:** Einsteiger und Ältere im DACH-Raum mit einem Depot bei einer Bank oder Neobroker, die ihre Unterlagen verstehen wollen.

**Eigener Nutzen (Apple 4.3):** keine Chart- oder Handels-App, kein Konto, keine Bank-Anbindung. Erfassung über das Papier, das der
Nutzer ohnehin bekommt. Kosten-Beleg, Freibetrag-Zählwerk, 12 Monatsstreifen, Klumpen-Feststellungen, Wörterbuch.

| Angabe | Wert |
|---|---|
| Ordner | `Apps/Boerse` |
| Anzeigename | Belego |
| Bundle-ID | `com.nielspiter.depotlupe` |
| App-ID (Proxy) | `depot` (Fassung 1 nutzt den Proxy nicht) |
| Abo Jahr | `depotlupe.plus.yearly` – Vorschlag 19,99 €/Jahr, 7 Tage gratis |
| Abo Monat | `depotlupe.plus.monthly` – Vorschlag 2,99 €/Monat |
| Wochenabo | keines (Messlatte Nr. 23) |
| Mindestalter | keines in der App; App-Store-Altersfreigabe 17+ prüfen (Finanzthema) |

**Gratis:** Handeingabe, Wörterbuch, bis 10 Positionen, 3 gelesene Dokumente.
**Plus:** Dokumente unbegrenzt, Kosten-Beleg und Auswertung, Freibetrag-Zählwerk, Ausschüttungs-Kalender, Export (CSV).

**Aufbau-Variante (Vorschlag, noch nicht in `docs/VARIANTEN.md` eingetragen):**
quiet · segments · rows · links · planThenMain · calm · beam · portrait · stepper · filled · capsule/solid · grouped · rounded/semibold.
Abstand zu jeder vergebenen Zeile (inkl. Nachtbuch): mindestens 8 von 15 Einstellungen. Muss vom führenden Strang eingetragen werden.
Menü: Depot · Ausschüttungen · [Erfassen, Mittelknopf] · Wissen · Ich.

**Grundstil:** vorläufig Tintenblau #1F2A44 auf Papierweiß #F7F7F4, Akzent Messing #B08D3C. Alle Farben, Schriften, Radien und
Linienstärken stehen nur in `Sources/Stil.swift`; nach der Design-Wahl wird nur diese Datei geändert (und das App-Symbol).

**Daten:** in der App auf dem iPhone (SwiftData: Positionen und Buchungen), damit auch in der Sicherung des Nutzers. Texterkennung mit Apple
Vision auf dem Gerät, die App überträgt nichts. Im Schlüsselbund bleibt der Zähler der Gratis-Auslesungen, auch nach dem Löschen der App. Kein Konto, keine Bank-Anbindung, keine laufenden Kurse (Kurs aus dem letzten Dokument oder von Hand, Datum immer sichtbar).

**Steuer je Land:** DE Sparer-Pauschbetrag 1.000 € / 2.000 € gemeinsam (Zählwerk), AT keine Freigrenze – einbehaltene KESt (27,5 %),
CH einbehaltene Verrechnungssteuer (35 %), teils rückforderbar. Nur Übersicht.

**Kosten:** „Kostet mich im Jahr“ = Depotgebühr + Summe(Wert × TER). Ordergebühren der letzten 12 Monate getrennt als „Einmalige Gebühren“.

**Hinweise:** Pflicht-Hinweis im Erststart, im Startplan und im Profil: „Belego zeigt Ihre eigenen Daten und erklärt Begriffe.
Keine Anlage- oder Steuerberatung.“ Rechtsprüfung (WpHG/KWG) vor Veröffentlichung.

**Offene Punkte:**
- `scripts/aktive_apps.txt` (Pause des Inhabers) enthält Boerse nicht: Die CI baut die App erst, wenn sie dort eingetragen wird.
- `docs/belego/privacy.html` und `support.html`: Name, Anschrift und E-Mail des Inhabers fehlen noch.
- Eintrag der Aufbau-Variante in `docs/VARIANTEN.md` (führender Strang).
- Verkaufsgewinne und Vorabpauschale zählen noch nicht zum Freibetrag.
- Optionale KI-Auswertung schwer lesbarer Dokumente (mit Schwärzen und Zustimmung) erst in einem späteren Schritt.

**Wünsche an den Kern:** keine.

## Depotauszug und Vorschläge (28.12.2026)
- `Depotauszug.swift` liest je ISIN Stück und Kurs. Sicher ist eine Zeile nur, wenn Stück × Kurs den gedruckten Wert ergibt; sonst bleibt das Feld in `AuszugBlatt` leer.
- Übernommen wird die Buchungsart `bestand`, nie ein Kauf. Der Kaufpreis ist unbekannt (`einstandUnbekannt`) und zählt weder in Gewinn noch Steuer. Ergeben nachgetragene Käufe genau die Stücke des Auszugs, ist er wieder bekannt.
- `Vorschlag.swift`: Land, Branche, Anbieter nur aus ISIN, Indexname und einer kleinen Tabelle; gekennzeichnet („Vorschlag“) und änderbar, Unbekanntes bleibt offen.

## Erträge und Position (31.12.2026)
- Erträge: statt zwölf Säulen je Monat mit Zahlung eine Zeile (`MonatsBalken`): Name, Balken, Betrag. Ein Maßstab für alle, keine gebrochene Achse; Annahmen gestrichelt.
- Position: kein Band mehr von der Stückzahl zur Summe, nur die Summenzeile ist hinterlegt. „Was ist das?“ steht immer ganz da.

## Neue Gestaltung des Depots (nur zum Testen)
- `Flaechenblatt` (`LookVariant.bold`) statt Blattstapel: je Position eine Säule, Breite = bezahltes Geld, Höhe = heutiger Wert gegenüber dem Kaufpreis, die Fläche ist also der Wert heute. Linie „bezahlt“; hellblau darüber, gestrichelt darunter. Kein Rot und Grün, keine Prognose. Rechnung rein in `Depotflaeche`.
- Tipp auf eine Säule hebt ihre Zeile hervor und nennt sie unter dem Diagramm; unter jeder Säule steht dieselbe Nummer wie vor ihrer Zeile (`Nummernmarke`), auf breiten zusätzlich das erste Wort. Ab der sechsten Position ein gemeinsamer Rest mit „+“. Auf niedrigen iPhones enger, damit „9 Belege …“ ganz über der Menüleiste steht.
- Erträge (`JahresSaeulen`): zwölf Säulen im selben Maßstab ohne Mindesthöhe, nur der stärkste Monat trägt seine Summe; die Beträge stehen bei den Gutschriften darunter. Nach dem Vorjahr Mögliches gestrichelt, mit Monat und Betrag darunter.
- Ohne Kaufpreis (Depotauszug, fehlender Kaufbeleg): schraffiert, „Kaufpreis fehlt“, nie ein Gewinn. Beträge verborgen: alle Säulen gleich hoch, Breite nur Anteil am Depotwert, keine Linie.
- Stand älter als 60 Tage (`Depotflaeche.altAb`): Datum und Alter in Magenta, dazu „Neueren Depotauszug erfassen“.
- Eine Position ohne Änderung seit dem Kauf: kein Diagramm. Leeres Depot: wie bisher.
- Umschalten: Ich, letzte Zeile unter „App“, nur in Testversionen; voreingestellt „Bisher“, Startargument `-lookVariant bold`. Vor dem Einreichen `LookVariant.inThisBuild` auf `false`.
