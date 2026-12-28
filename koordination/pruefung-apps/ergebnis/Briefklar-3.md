# Briefklar, Bau-Lauf 3 (28.12.2026), Nachtrag zu Briefklar-2.md

## Stand
- App-Zweig `claude/pruefung-briefklar`, Commit `8fa6ff2940f1ba37dae18bf65668fc0a2ca06afe` (Ausgang `6f76bd1950b9d80f8d0f9dd56804c97515c78ac3`).
- Prüfzweig `claude/pruef-briefklar3`, Commit `3933a6f39d00e0de1ec38bb4c695e2e53c2e6be0` (nur Mac-Typ, Zeitgrenze, aktive App, Kern-Tests immer an).
- Prüflauf (Bau, Tests, Kern-Tests): **52221060438**. Voller Fotosatz (90 Fotos, 3 Teile): **52221059229**. Beide bei Übergabe gerade gestartet, kein Ergebnis.
- Alte Läufe 52217176618 und 52217175337: App-Bau hatte nicht begonnen, abgebrochen. Daraus gibt es also **keine** Baufehler zum Mitnehmen.
- **Der Swift-Code der Oberfläche aus Lauf 1 bis 3 ist noch nirgends übersetzt worden.**
- Hier geprüft (Linux): `check_strings.py` „Übersetzungen OK“; Proxy `typecheck` sauber, 170 von 170 Tests; 45 eigene Logik-Tests (Lauf 1 bis 3) ohne Fehler;
  49 alte Tests ohne Oberfläche: 1 Fehler, nur durch den Linux-Ersatz für Sprachnamen. `MarkerTests` lief hier nicht. 20.000 gewöhnliche Fristen: 0 Abweichungen.

## N11: Messung der Kündigungserkennung
Liste vor der Änderung geschrieben: 40 Kündigungen (20 Arbeit, 20 Wohnung), 60 harmlose oder ankündigende Briefe, acht Sprachen. Die Einordnung stammt von mir.

| Stand | richtig | übersehen | Fehlalarm |
|---|---|---|---|
| Lauf 2 (alt) | 65 von 100 | 5 | 30 |
| **neuer Erkenner, erste Messung** | **94 von 100** | 1 | 5 |
| nach Korrektur | 100 von 100 | 0 | 0 |
| Kontrollliste (32 weitere Briefe), erste Messung | 31 von 32 | 1 | 0 |
| Kontrollliste nach Korrektur | 32 von 32 | 0 | 0 |

- Den Erkenner habe ich mit Blick auf die erste Liste gebaut; 94 und 100 sind deshalb zu günstig. Ehrlicher ist die Kontrollliste: vor dem Bauen geschrieben, erst nach der ersten Korrektur gemessen. Auch sie ist klein und von derselben Hand.
- Übersehen war zuletzt ein polnischer Satz („Proszę opróżnić lokal …“).
- Beide Listen und 7 Grenzfälle liegen als Test in `Tests/Kuendigungsliste.swift`.

## Punkte (Tests in `Nachpruefung3Tests.swift`)
| Punkt | Änderung | Test |
|---|---|---|
| N11, K17 | Neue Datei `Termination.swift`: ganze Wörter und Zusammenhang. Ankündigung, Kündigungsrecht, Kündigungsfrist, Drohung, Rücknahme, eigene Kündigung, Kaution, Keller und Treppenhaus zählen nicht | testAnnouncementsAreNoTermination, testOwnTerminationWins… |
| N12 | Link/QR-Code und Gutschein/Krypto genügen allein. Überschrift „Bis 15. Januar / Warnzeichen: erst prüfen“; Vorlesen und Mitteilung beginnen mit dem Warnzeichen, danach die Frist. Die Aufforderung steht nur noch unter „Das behauptet der Brief“ | testBankLetterWithQRCode…, testDoubtNeverHides… |
| N13 | DE, Behörde, „Bekanntgabe“: Frage nach der Post nur, wenn ein späterer Tag als der Vorschlag getippt wird (oder das Briefdatum fehlt), mit Hinweis auf den gelben Umschlag. „Weiß nicht“ rechnet ab dem Tag nach dem Briefdatum, „geschätzt“ | testLaterDayNeedsAnAnswer, testNoCertainDeadlineIsTooLate |
| K15 | Firma oder Inkasso mit Auslandskonto: ruhiger Hinweis, kein Verdacht | testForeignAccount… |
| K16 | „haben … erhoben“, „Ihr Widerspruch …“ öffnet keinen Weg; „eingereicht/einreichen“ schon. Ist der Weg nicht eindeutig, fragt die App „Welcher Weg gilt?“; bis zur Antwort keine Vorlage und kein KI-Entwurf mit Rechtsmittel. Antwort änderbar | testFiledRemedy…, testUnclearRoute… |
| K18 | „Rückgängig: Warnung wieder zeigen“ | testClearedWarning… |

## N13: Zufallsfälle
4.000 eigene Fälle (DE, AT, CH; Behörde, Finanzamt, Jobcenter, Gericht, Polizei; „Bekanntgabe“ und „Zustellung“; direkt, abgeholt, Tag unbekannt): wo die Seite fragt, 0 sichere Fristen zu spät, 0 geschätzte zu spät. Voraussetzung: Der Nutzer folgt dem Hinweis.

**Bekannter Rest:** In DE bei „Bekanntgabe“ fragt die Seite nach der Vorgabe nur bei einem späteren Tag. Wer den gelben Brief schon bis zum 4. Tag abholt, wird nicht gefragt: 25 der 4.000 Fälle, davon 18 zu spät (höchstens drei Tage) und als sicher gezeigt. Dasselbe gilt, wenn der Nutzer den Vorschlag einfach bestätigt. Schließen ließe sich das nur mit einer Frage an alle.

## Geänderte alte Tests (bitte ansehen)
- `Nachpruefung2Tests.testDoubtNeverHidesWhatIsUrgent`: wie beauftragt angepasst. Jetzt 9 Brieftypen × 8 Verdachtsstufen = 72 Fälle; Gutschein und Link/QR sind allein ein Verdacht, ein schwaches Zeichen („Es fehlt ein Aktenzeichen“) hat die alte Regel. Warnung steht in Mitteilung und Vorlesen vorn.
- `NachpruefungTests.testSuspiciousLetterNeverRepeatsTheDemand`: Reihenfolge in der Mitteilung umgedreht (Warnung zuerst).
- `proxy/test/letter.test.ts`: Fassung 5, ein Test mehr. Entfernt wurde kein Test.

## Entscheidungen
- Bei einem Termin mit nur einem Link-Zeichen bleibt der Termin genannt (Lösung des Prüfers), die Warnung steht davor.
- Ein Rechtsmittel wird auch bei einer Betrugsmasche nie verdrängt.
- Auch beim Arbeitgeber zählen Drohung und Bestätigung jetzt nicht mehr als Kündigung; in Lauf 2 zählte dort jede Erwähnung.
- Das Auslandskonto bekommt keinen „Stimmt“-Knopf, es ist nur ein Satz.

## Vor dem Hochladen
1. Rezept **`letter` Fassung 5** und `types.ts` veröffentlichen. Neu darin: Ankündigung ist keine Kündigung, Zahl-QR auf normalen Rechnungen ist kein Warnzeichen, schon Erhobenes ist kein Rechtsmittel. An echten Briefen nicht erprobt.
2. Rechtskundige Person: zusätzlich `deposit.DE.yellow` und `remedy.ask`. Quelle für N13 wie in Lauf 2 § 181 ZPO, „nur Suchauszug“; dass beim Einschreiben in DE der Abholtag zählt, stammt aus dem Prüfbericht, ich habe dafür keine eigene Quelle.
3. Neue Texte in 7 Sprachen hat niemand mit Muttersprache gelesen.

## Offen
- K14 (Impressum, Support-Adresse) braucht den Inhaber.
- Die Erkennung von Kündigung, Betrugsmasche und schon Erhobenem hängt an Wörtern. K16 kennt nur deutsche Sätze (Zitate aus DE, AT, CH); französische und italienische Belehrungen aus der Schweiz bleiben wie bisher ohne erkanntes Rechtsmittel, mit Lücke in der Vorlage.
