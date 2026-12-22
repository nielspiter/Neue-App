# Funktionsbericht BibelGlaube (Lucevia)
App: BibelGlaube · Zweig: claude/bibel-leitbild · Commit: 4f3172a84 (Stand 18.12.) · geprüft 22.12.2026 vor dem Umbau
**Urteil: Bedienung vollständig angelegt, aber das Kernversprechen „ganze Bibel“ ist falsch: In sechs von acht Übersetzungen fehlen 136 Verse, darunter ganz Maleachi 4.**
Belegart: Quelltext + Auszählung der Textdateien + alte Fotos vom 17.12. (`docs/screenshots`). Ein CI-Lauf mit Tests auf diesem Commit existiert nicht, deshalb steht „geht“ nur, wo ein Foto oder ein vorhandener Rechentest die Wirkung zeigt.

| Funktion | Soll-Quelle | Stufe | Beleg |
|---|---|---|---|
| Ganze Bibel lesen, ohne Netz | YouVersion, Bezahlseite | **Schein** | Auszählung: luther1912 30.966, bsb 30.950, segond 31.060, rv1909 30.954, riveduta 30.966, bpm 30.959 statt 31.102. Es fehlen u. a. Mal 4,1–6, Joel 2,28–32 und 3,6–21, 4Mo 16,36–50, 1Kön 4,21–34, Neh 4,18–23, Hiob 41,27–34, 2Kor 13,14. Bible.swift:223 (Maleachi 3 Kapitel). Der Test BibelGlaubeTests.swift:11 schrieb die falschen Zahlen fest |
| Richtige Übersetzung je Sprache | Auftrag, LIZENZ.md | halb | Name und Text stimmen je Sprache; PT „Bíblia Portuguesa Mundial“ ist erkennbar maschinell (Ps 42,1 „Como as calças de veado“) |
| Sauberer Bibeltext | Maßstab | halb | Fremde Marken im Text: Luther 258× „[32:2]“, Riveduta „(H9-5)“, „Matteo Capitolo 4“, Statenvertaling „[“; Gdańska: 1Sam 15, Esr 2, 1Chr 7 um Verse verschoben |
| Tagesvers in allen Sprachen | YouVersion | halb | DailyVerse.swift: Psalmstellen in englischer Zählung; FR/NL/PL zeigten bei Ps 46, 34, 55, 4 den falschen Vers, in DE stand „Ein Psalm Davids.“ mit im Vers |
| Übersetzung wechseln | YouVersion | halb | ReaderView:90; Markierungen landen nach dem Wechsel in FR/NL/PL-Psalmen auf dem Nachbarvers |
| Übersetzungen vergleichen | YouVersion „Compare“ | fehlt | kein Code |
| Vorlesen / Hörbibel | YouVersion, Hallow, Auftrag | fehlt | kein AVSpeechSynthesizer im Ordner; nirgends versprochen |
| Stelle wählen, eintippen | YouVersion | halb | Foto 10-stelle-waehlen; getippter Vers wird verworfen (PickerViews.swift:253), „Mal 3,20“ und „Joel 4,1“ unbekannt |
| Suche im Text | YouVersion | halb | Bible.swift:152 nur zusammenhängender Text, „Glaube Liebe“ findet nichts; bei 200 Schluss und dann „200 Treffer“ als wäre es alles |
| Markieren, Lesezeichen, Notiz | YouVersion | halb | Foto 4-lesen, 7-ich; Speichern nach Neustart nie geprüft (kein SwiftData-Test) |
| Kopieren, Teilen | YouVersion | halb | ReaderView:302–315, ohne Test |
| Vers als Bild | YouVersion | fehlt | LEITBILD „später“, nicht versprochen |
| Lesepläne, 11 Stück | YouVersion | halb | Fotos 5, 11; Rechentests vorhanden; Tag nicht wieder zu öffnen, „Verschieben“ ohne Speichern (PlansView.swift:282), „Gelesen“ im letzten Kapitel hakt auch ungelesene Kapitel ab |
| Serie „Tage in Folge“ | YouVersion | halb | nur Plan-Tag oder Markieren zählt; wer ohne Plan liest, bekommt nie einen Lesetag (ReadingDay.markToday 3 Aufrufe); Eintrag beim Markieren nach dem Speichern (ReaderView:404) |
| Tageswechsel bei offener App | Auftrag | fehlt | TodayView rechnet Datum nur beim Zeichnen, kein Tageswechsel-Signal |
| Tägliche Erinnerung | YouVersion, Bezahltext | **Schein** bei „Nicht erlauben“ | RootView.swift ReminderPlanner: `guard allowed else { return }`, Schalter bleibt an, „Tag geschafft“ zeigt eine Uhrzeit, geplant ist nichts |
| Gebetsliste, „erhört“ | YouVersion | halb | Abhaken/Löschen ohne sofortiges Speichern (DiscoverView.swift); 1 Anliegen gratis steht nirgends |
| Themen | YouVersion | geht (Anzeige) | Foto 6-entdecken; gleiche Psalm-Verschiebung wie Tagesvers |
| Widget | YouVersion | fehlt | kein Ziel im Projekt; LEITBILD „später“; nicht versprochen |
| Konto, Abgleich, Freunde, Videos | YouVersion | fehlt (gewollt) | entscheidungen/bibel.md: kein iCloud, Konto erst 2. Schritt |
| 8 Sprachen sofort wirksam | entscheidungen | halb | App-Texte ja; Bezahlseite und Datenschutzblock des Kerns folgen der iPhone-Sprache |
| Bezahlseite | entscheidungen (24,99 / 3,99 / 7 Tage) | halb | Preise und Gratis-Umfang stimmen; Gebetsliste ohne Gratis-Wert; Preis kommt von Apple (Beispiel nur in Fotos) |
| Notizen als Text teilen (Plus) | Bezahlseite | halb | ProfileView:571; ohne Test |
| Datenschutz-Angaben | Pflicht | **falsch** | Einstellungen zeigen „Ein Foto wird an den KI-Dienst OpenAI übertragen“ (Kern CoreSettingsView), die App hat weder Foto noch KI |
| Alle Daten löschen | Pflicht | halb | zuletzt gelesene Kapitel, letzte Stelle und Fragebogen bleiben; Rückfrage nennt sie nicht |
| Bewertungsfrage | Kern | fehlt | RootView: `isBusy: false` fest, die Frage wird nie ausgelöst |
| Dunkel, große Schrift | Maßstab | geht (Foto) | 9-lesen-dunkel, 10-…-grosse-schrift |

## Aufgaben
- **BibelGlaube-P1 Vollständige Bibel.** Problem: 136 Verse fehlen, Marken im Text, Zählung verschoben, PT maschinell. Änderung: `Resources/Bibel/*`, Bible.swift (einheitliche Zählung als Schlüssel, örtliche Nummer nur für die Anzeige, Psalm-Überschrift getrennt, Maleachi 4), PT = Almeida 1911, LIZENZ.md. Abnahme: 31.102 Verse je Text (BSB 31.086, 16 Verse lässt die Ausgabe selbst weg), keine Klammer-Marken, bekannte Verse je Sprache richtig, Ps 51,12 in DE zeigt „Schaffe in mir“. Inhaber: nein.
- **P2 Vorlesen.** Änderung: neuer `ReadAloud`, Leser. Abnahme: Reihenfolge der Verse, Pause/Weiter, nächstes Kapitel, Stimme in der Sprache der Übersetzung; alles auf dem iPhone. Inhaber: nein.
- **P3 Erinnerung ehrlich.** Änderung: ReminderPlanner, DayDoneView, Einstellungen. Abnahme: abgelehnt → Schalter aus + Weg in die Einstellungen; erlaubt → genau eine geplante Mitteilung. Inhaber: nein.
- **P4 Serie, Tageswechsel, Pläne.** Änderung: Leser zählt gelesenes Kapitel, Tageswechsel-Signal, Tag wieder öffnen, Verschieben speichert. Abnahme: Speicher schließen und neu öffnen → alles da; Folgetag → neuer Tagesvers und Serie läuft weiter. Inhaber: nein.
- **P5 Suche und Stelle.** Abnahme: „Glaube Liebe Hoffnung“ findet 1Kor 13,13; Trefferzahl ehrlich; „Mal 3,20“ öffnet den Vers. Inhaber: nein.
- **P6 Datenschutz und Löschen.** Änderung: `AppConfig(texts:)`, deleteAll, Datenschutzseite. Abnahme: kein Foto-/KI-Satz, nach Löschen sind auch zuletzt gelesene Kapitel weg. Inhaber: nein.
- **P7 Bezahlseite, Sprache des Kerns, Bewertungsfrage.** Abnahme: Gebetsliste „1“ gratis, Kern-Texte in der gewählten Sprache, Frage nach geschafftem Tag möglich. Inhaber: nein.
- **P8 Übersetzungen vergleichen.** Abnahme: ein Vers in allen acht Texten, gleiche Stelle. Inhaber: nein.
- Nicht in diesem Lauf: Vers als Bild; Widget (braucht App-Gruppe bei Apple, Inhaber: ja); Konto/Abgleich (2. Schritt, Inhaber: ja).
