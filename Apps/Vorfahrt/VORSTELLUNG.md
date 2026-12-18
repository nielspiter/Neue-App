# Etavo: Führerschein Theorie – Vorstellung

**In einem Satz:** Jeden Tag eine Etappe – bis zur bestandenen Theorieprüfung Klasse B.

## Was die App kann
- **Tagesetappe:** Aus deinem Prüfungstermin rechnet Etavo aus, wie viele Fragen heute dran sind (Wiederholungen zuerst). Start mit einem Tipp.
- **Lernstrecke:** Jede Frage fährt durch vier Stationen – Neu, Unsicher, Fast sicher, Sicher. Falsche Fragen kommen planmäßig wieder.
- **Übungsprüfung wie echt:** 30 Fragen, Fehlerpunkte, volle Regel (höchstens 10 Punkte, zweimal 5 Punkte falsch = durchgefallen), teuerste Fehler zuerst.
- **Ehrliche Prüfungsreife:** als Schätzung mit Spanne – erst, wenn es genug Daten gibt. Keine Ampel, keine Versprechen.
- **Schild-Kamera:** Verkehrszeichen fotografieren → Name, Bedeutung, passende Fragen. Das Foto geht nur auf Knopfdruck und mit Zustimmung raus und wird nicht gespeichert.
- **251 eigene Übungsfragen** nach dem Prüfungsstoff (nicht der amtliche Katalog), Suche, Filter „Zahlenfragen“ und „noch nie gesehen“.
- **8 Sprachen** mit Sprachauswahl in der App (DE, EN, FR, ES, IT, PT, NL, PL). Kein Konto, keine Werbung, Lernstand nur auf dem iPhone.
- **Preis:** Einmalkauf „Bis zur Prüfung“ (Empfehlung 9,99 €), kein Abo. Gratis: 15 Fragen und 1 Übungsprüfung am Tag, alle Schilder, 3 Schild-Fotos.

## Wichtigste Entscheidungen
| Was | Gewählt | Statt |
|---|---|---|
| Name / Logo | Etavo + „Etappen-E“ | Zebro, Semaro, Kurso; Schild-Dreieck |
| Aussehen | „Etappe“: Weiß, Schwarz, Gelb nur als Leuchtstift | Grüne Welle, Morgenfahrt, Astras Violett |
| Startseite | Ein ruhiger Satz + Fahrstreifen (V4, beste Summe beider Blindbewertungen) | Spanne groß oben (V2), Tageskurve (Astra) |
| Themen | Lernstrecke (beide Bewerter Platz 1) | Themenliste, Netzdiagramm (verworfen) |
| Bezahlung | Einmalkauf | Abo, Werbung |
| Fragen | eigene Übungsfragen | amtlicher Katalog (Lizenz = Ihre Entscheidung) |

Alle Bildschirme mit Begründung, Bildern und Alternativen: **[BEGRUENDUNG.md](BEGRUENDUNG.md)**.
Entscheidungsweg mit Uhrzeit: `koordination/entscheidungen/fuehrerschein.md` (Zweig claude/project-thread-cznay1).

## Stand 18.12.2026
- Gebaut und alle Prüfungen in der CI grün (Bau + Tests, Prüflauf 49452891376).
- **TestFlight:** App fertig gebaut, der Upload scheitert nur am fehlenden App-Eintrag bei Apple (Lauf 50253976320, „Error Downloading App Information“).
  Ihre Aufgabe (3 Minuten): siehe `koordination/FUER_NIELS_AM_ENDE.md`, Abschnitt „fuehrerschein“. Danach wird sofort hochgeladen.
- Weiter bei Ihnen: Einmalkauf in App Store Connect, Markenprüfung „Etavo“, Ihr Name/Anschrift in der Datenschutzseite, Lizenzfrage, Einreichen.
