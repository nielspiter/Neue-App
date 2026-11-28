# Pfotencheck (Arbeitsname)

**Zweck:** Haustier fotografieren (Haut, Auge, Ohr, Maul, Fell, Figur, Pfote) und eine verständliche Einschätzung
bekommen: Was ist zu sehen, und **muss das zum Tierarzt, und wie schnell?** Dazu eine Gesundheits-Akte je Tier.
Orientierung, keine Diagnose.

**Zielgruppe:** Hunde-, Katzen- und Kleintierhalter in Deutschland und Österreich, die unsicher sind,
ob etwas harmlos ist oder in die Praxis gehört.

| Was | Wert |
|---|---|
| Bundle-ID | `com.nielspiter.pfotencheck` |
| Proxy-ID | `pethealth` (`proxy/src/recipes/pethealth.ts`) |
| Abos | `pfotencheck.premium.yearly` (Vorschlag 34,99 €, 7 Tage gratis), `pfotencheck.premium.monthly` (6,99 €), `pfotencheck.premium.weekly` (2,99 €) |
| Gratis | 3 Foto-Checks; Notfall-Bereich, Akte, Kontrollfotos-Ansicht und Praxis-Bericht immer frei |
| Aufbau (Zeile „Haustier-Gesundheit“ in `docs/VARIANTEN.md`) | Menü mit großem Mittelknopf, Fragebogen in Abschnitten mit Kacheln und mittig, Fragen → Plan → App, Bezahlseite als Vergleichstabelle, Analyse mit Ringen, runder Kamerarahmen, Fahrplan als Zeitleiste, gefüllte Karten, Kapsel-Knöpfe einfarbig, getönter Hintergrund, runde Schrift fett |
| Farben | Blau `#1D7FD8`, Himmelblau `#46C2E8`; Ampel-Farben rot, orange, gelb, grün für die Dringlichkeit |
| Datenschutz | `docs/pfotencheck/privacy.html`, `docs/pfotencheck/support.html` |

## Eigener Nutzen (anders als die anderen Apps)
- **Kurz-Abfrage vor dem Foto:** Tier, Bereich, Warnzeichen je Tierart, Allgemeinzustand, seit wann.
  Wer ein Warnzeichen ankreuzt (Atemnot, Krampf, Blutung, Gift, Hitzschlag ...), kommt **sofort** zur Notfall-Seite,
  ohne auf die KI zu warten.
- **Tierarzt-Ampel** mit vier Stufen: sofort, heute, bald, beobachten. Die App-Regeln können die KI-Einschätzung
  nur **dringender** machen (z. B. Tier wirkt krank, Problem seit über einer Woche, Kaninchen oder Senior, unscharfes Foto).
- Ergebnis: was zu sehen ist, mögliche Ursachen (als Möglichkeiten gekennzeichnet), „Sofort zum Tierarzt, wenn …“,
  sichere Schritte bis zum Termin (nie Medikamente), Fragen für die Praxis zum Teilen, Figur-Wert 1 bis 9.
- **Kontrollfoto** nach einigen Tagen mit Erinnerung und Vergleich vorher/nachher.
- **Gesundheits-Akte** je Tier (mehrere Tiere), Notizen „Was hat die Praxis gesagt?“, Figur-Verlauf,
  **Bericht für die Praxis** zum Teilen.
- **Notfall-Bereich** immer frei: eigene Praxis anrufen (Nummer nur auf dem iPhone), Notdienst in der Nähe über Karten,
  Warnzeichen je Tierart, Tipps für den Weg.
- Vorsorge-Erinnerung (jährlich, Senioren halbjährlich) und wöchentlicher Rundum-Check.

## Besonderheiten
- Kein Mindestalter. Eigener Hinweis „ersetzt keinen Tierarzt“ (der Hinweis des Kerns spricht von Ärzten für Menschen
  und ist deshalb ausgeschaltet).
- KI-Anleitung verbietet Medikamente, Dosierungen, Hausmittel und Eingriffe; im Zweifel immer die dringendere Stufe.
- App-Store-Hinweis für Niels: In der Beschreibung „Einschätzung, keine Diagnose“ schreiben. Kategorie Lifestyle
  oder Gesundheit (nicht Medizin).

## Offene Punkte (Niels)
- Name prüfen (Markenrecht, App Store). „Pfotencheck“ ist ein Arbeitsname.
- Datenschutz- und Hilfeseite: Name, Anschrift, E-Mail eintragen (gelb markiert).
- App-ID, App in App Store Connect und die drei Abos anlegen (wie in `docs/EINRICHTUNG.md`).
- Vor dem Start: Einschätzungen mit echten Fotos testen; ideal wäre ein kurzer Blick einer Tierärztin auf die
  Warnzeichen-Liste (`Sources/Triage.swift`, Texte `flag.*`).

## Wünsche an den Kern
- Einmalige Erinnerung zu einem Datum (`Reminders.scheduleOnce`). Die App plant das Kontrollfoto derzeit selbst.
- Hinweis-Text von `MedicalDisclaimer` je App einstellbar (z. B. Tierarzt statt Arzt), dann könnte die App den
  Kern-Hinweis im Profil nutzen.
- `ScanFlowConfig` mit einem Schritt vor der Kamera (Kurz-Abfrage); die App löst das über ein eigenes Blatt vor dem Ablauf.
