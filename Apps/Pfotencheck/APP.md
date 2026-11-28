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
| Abos | `pfotencheck.premium.yearly` (Vorschlag 34,99 €, 7 Tage gratis), `pfotencheck.premium.monthly` (6,99 €) (Wochenabo seit Runde 1 entfernt, Messlatte F5) |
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
- Erledigt: einmalige Erinnerung (`Reminders.scheduleOnce`) wird für das Kontrollfoto genutzt.
- `ScanFlowConfig` mit einem Schritt vor der Kamera (Kurz-Abfrage); die App löst das über ein eigenes Blatt vor dem Ablauf.

## Datenblatt (Messlatte 3.0, Stand 2026-11-28, Code-Stand Zweig claude/project-thread-op1qxc)

Gespeichert wird nur auf dem iPhone. Zur Auswertung werden Foto und diese Angaben übertragen:

| Wann | Feld | An wen | Wozu |
| --- | --- | --- | --- |
| Je Auswertung | 1 bis 3 Fotos des Tiers | Proxy → KI-Dienst (OpenAI) | Orientierung |
| Je Auswertung | Körperbereich (`area`), seit wann (`since`), Allgemeinzustand (`general`) | Proxy → KI-Dienst | Dringlichkeit |
| Je Auswertung, wenn angekreuzt | Warnzeichen (`signs`) | Proxy → KI-Dienst | Notfall; das Gerät stuft unabhängig davon selbst auf „sofort“ |
| Je Auswertung, wenn ein Tier angelegt ist | Tierart (`species`), Altersgruppe (`age_group`), Gewicht (`weight_kg`), Vorerkrankungen (`conditions`, freier Text, höchstens 200 Zeichen) | Proxy → KI-Dienst | Einordnung. **Nicht** gesendet: Name des Tiers (seit Runde 1) |
| Nur beim Kontrollfoto | Früherer Befund: vor wie vielen Tagen, Überschrift, Stufe (`previous`) | Proxy → KI-Dienst | Vergleich. **Kann das Urteil färben** (Anker): offen, ob nur „vorher-Foto vorhanden“ gesendet werden soll; Prüfung im Freigabetest mit und ohne `previous` |
| Je Auswertung, wenn eingetragen | Freie Notiz (`description`) | Proxy → KI-Dienst | Zusatzinfo |
| Nur bei „Darf mein Tier das?“ mit Foto | 1 Foto des Etiketts, Lebensmittels oder der Pflanze, Tierart (`species`), Gewicht (`weight_kg`), „schon gefressen“ (`ate_already`), eingetippter Text (`description`) | Proxy (Rezept `petfood`) → KI-Dienst | Zutaten lesen, Giftiges nennen. Eintippen allein bleibt auf dem iPhone (feste Gift-Liste); nichts davon wird gespeichert |
| Immer (Kern) | App-Kennung, Sprache des iPhones, Land der Region | Proxy (Cloudflare) → KI-Dienst | Wählt Rezept, Sprache und Preisland |
| Immer (Kern) | Zufällige Geräte-Kennung (`X-Device-Id`), App-Schlüssel | nur Proxy, nicht an den KI-Dienst | Schutz vor Missbrauch (Anfragen je Gerät begrenzt) |

Wann: nur nach der Zustimmung (Kern-Runde 1, A21), je Auswertung einmal. Nicht übertragen: Name, Standort, Kontakte,
gespeicherte Verläufe. Ortsangaben im Foto: der Kern verkleinert das Bild vor dem Senden (`ImagePrep`); ob dabei alle
Metadaten wegfallen, ist **am gebauten Stand noch nicht geprüft** (bis dahin A17 höchstens „teilweise“).
