# Calendula: App-Store-Texte (Entwurf)

Stand 15.12.2026, abgeglichen mit den gegengelesenen App-Texten am 17.12.2026; Vorausschau-Beispiel, Abgrenzung und Grenzen nachgezählt am 19.12.2026 (Prüfung Zugang 2); Sichern und Einlesen, Pille am 24.12.2026; Pflanze statt Linie am 25.12.2026; letzte Zyklen, Beschwerden im PDF und Erinnerung am 28.12.2026. Nichts davon ist eingereicht. Eingereicht wird nur nach der Freigaberegel der Messlatte und mit dem Ja des Inhabers.
Eine Datei je Sprache mit Name, Untertitel, Werbetext, Beschreibung, Stichwörtern, „Neu in dieser Version“, Datenschutz-Etiketten,
Alterseinstufung und Zeichenzählung. Aufbau angelehnt an `Apps/Fundwert/STORE.md` (eine Datei je Sprache, weil es acht Sprachen sind).

## Zeichenzählung (alle innerhalb der Grenzen)

Gezählt mit Python (`len(text)`; Stichwörter als UTF-8-Bytes, ohne Leerzeichen nach Kommas, ohne „Calendula“, ohne fremde Markennamen).

| Sprache | Name (≤ 30) | Untertitel (≤ 30) | Werbetext (≤ 170) | Beschreibung (≤ 4000) | Stichwörter (≤ 100 Bytes) | Neu in dieser Version (≤ 4000) |
|---|---|---|---|---|---|---|
| [Deutsch (de-DE)](de.md) | 9 | 30 | 148 | 3972 | 99 | 203 |
| [Englisch (en-GB/en-US)](en.md) | 9 | 26 | 165 | 3749 | 100 | 204 |
| [Französisch (fr-FR)](fr.md) | 9 | 30 | 156 | 3981 | 100 | 196 |
| [Spanisch (es-ES)](es.md) | 9 | 30 | 148 | 3865 | 98 | 203 |
| [Italienisch (it-IT)](it.md) | 9 | 29 | 154 | 3968 | 97 | 203 |
| [Portugiesisch (pt-PT)](pt.md) | 9 | 28 | 154 | 3914 | 94 | 211 |
| [Niederländisch (nl-NL)](nl.md) | 9 | 26 | 158 | 3879 | 100 | 200 |
| [Polnisch (pl-PL)](pl.md) | 9 | 26 | 137 | 3838 | 99 | 186 |

## Regeln, nach denen die Texte geschrieben sind
- Name überall „Calendula“; Untertitel je Sprache eigen formuliert, nicht wörtlich übersetzt.
- Ehrlich: Vorausschau, Eisprung und fruchtbare Tage immer „geschätzt“; in jeder Sprache „nicht zur Verhütung“ und „keine Diagnose“, „kein Medizinprodukt“, „ab 16“.
- Keine Superlative, keine Nutzerzahlen, keine Sterne, keine Konkurrenten-Namen (auch nicht in Stichwörtern, Richtlinie 2.3.7).
- Datenschutz genau: Einträge nur auf dem iPhone und in der eigenen Geräte-Sicherung (iCloud-Backup oder Computer); kein Konto, kein Server,
  keine Cloud-Synchronisierung, keine KI. Bericht und CSV verlassen das Gerät nur, wenn die Nutzerin sie teilt. Darum nicht „nichts verlässt je das Gerät“.
- Knopf- und Menünamen wörtlich wie in der App (`texte/de_en.py`, `texte/uebersetzt.json`): z. B. „Periode hat heute begonnen“, „Ich → Sprache“,
  „Abo verwalten oder kündigen“, Ziel „Kinderwunsch“ (FR „Désir d'enfant“, ES „Buscar embarazo“, IT „Voglio un figlio“,
  PT „Tentar engravidar“, PL „Staranie o dziecko“).
- Preise: 35,99 €/Jahr mit 7 Tagen gratis, 6,99 €/Monat, kein Wochenabo. In Euro-Sprachen mit Betrag; EN nennt Euro „in euro countries“,
  PL nennt keinen Betrag (Złoty-Preis legt App Store Connect fest). Abo-Pflichtangaben (automatische Verlängerung, 24 Stunden, Kündigen, Apple-Konto,
  Nutzungsbedingungen, Datenschutz-Link) in jeder Sprache.
- Portugiesisch ist europäisches Portugiesisch wie in der App; für Brasilien (pt-BR) bräuchte es eine eigene Fassung.

## Datenschutz-Etiketten und Alterseinstufung (gilt für alle Sprachen)
- App-Datenschutz: **„Daten werden nicht erfasst“**. Begründung in jeder Sprachdatei.
- Alterseinstufung: Fragebogen ergibt voraussichtlich 13+; Empfehlung **16+** passend zur Altersabfrage in der App. Antworten in jeder Sprachdatei.

## Vor dem Einreichen prüfen
1. Fruchtbare Tage stehen in den Texten. Sie sind hinter dem Schalter `FertileWindow.enabled` und brauchen das Ja des Inhabers (Frage `zyklus-fruchtbar`).
   Ohne Ja: Zeilen zu fruchtbaren Tagen und Eisprung sowie die Erinnerung „Beginn der fruchtbaren Tage“ streichen.
2. Name und Marke „Calendula“ (Klassen 9/44) und Verfügbarkeit des Namens im App Store prüfen.
3. Preise in App Store Connect anlegen und mit den Texten abgleichen; Datenschutz-Seite `docs/zyklus/privacy.html` mit Name und Anschrift veröffentlichen.
4. Jede genannte Funktion auf Bildschirmfotos belegen (`screenshots.txt`), besonders die Pflanze (Heute), der Kalender, Premium „Beschwerden rund um die Periode“ (Verlauf) und Pause nach positivem Test.
   Premium enthält bewusst keine Kinderwunsch-Auswertung (Stand 17.12.2026: nur Häufigkeiten rund um die Periode und Bericht über alle Zyklen).
5. Muttersprachliche Durchsicht von FR, ES, IT, PT, NL, PL (Texte sind natürlich formuliert, aber nicht von Muttersprachlern gegengelesen).

## Prüfnotiz für Apple (App Review, Feld „Notes“, Englisch)

Abgrenzung zu Apple Health (Richtlinie 4.3, Prüfung Zugang 2 vom 19.12.2026). Im Store-Text steht dieselbe Abgrenzung ohne fremden
Produktnamen („mehr als eine einfache Zyklus-Anzeige“), weil die Texte keine fremden Namen nennen (Regel oben).

> Calendula is a private cycle diary, not a copy of the cycle tracking built into Apple Health. What it adds: a diary with almost
> 40 symptoms in groups plus notes; a PDF report for the user's gynaecologist (last 3 cycles free, all cycles with Premium) and a
> CSV export; recent cycles as stems on one scale in the history; a trying-to-conceive mode with basal temperature, LH tests and
> pregnancy tests (the forecast pauses after a positive test). All data stays on the device (SwiftData), no account, no server,
> no AI. Forecasts are calendar-based estimates, marked as such, not for contraception, no diagnosis. Age 16+.
