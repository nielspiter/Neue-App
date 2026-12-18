# PlanDuo – Vorstellung (Ordner Verabredet, Projekt „partnersuche“)

Stand 18.12.2026 · Testversion fertig gebaut und geprüft (Bau + Tests grün, mit Beispiel-Personen auf dem Gerät, noch ohne Server); der Upload zu TestFlight lief bis zum letzten Schritt und wartet nur auf den App-Eintrag bei Apple · Begründung je Bildschirm mit Alternativen: `BEGRUENDUNG.md` ·
Entscheidungsweg: `koordination/entscheidungen/partnersuche.md` (Zweig `claude/project-thread-cznay1`) · Bildschirmfotos: `docs/screenshots/Verabredet-*.jpg`.

## Was die App kann
- **Erst der Plan, dann die Person:** Statt Fotos zu wischen, hängt man ein echtes Treffen aus – „Flohmarkt, danach Kaffee · Samstag 15:00 · Wieden“.
  Andere bewerben sich mit **genau einem Satz**. Kein Kartenstapel, kein „Match“-Feuerwerk.
- **Wochenblatt** als Start: alle Pläne der Woche in der eigenen Stadt nach Tag und Uhrzeit, dazu groß die eigenen freien Bewerbungen.
- **Vorschlagen auf einer Seite**, alles schon vorausgewählt – im besten Fall ein Tipp.
- **Meine Pläne:** Bewerbungen nacheinander lesen, eine annehmen; die anderen bekommen automatisch eine freundliche Absage.
- **Gespräch erst mit Zusage**, nur Text, schließt 48 Stunden nach dem Treffen. Genauer Ort erst nach der Zusage.
- **Treffen-Begleiter:** Ort und Zeit mit einer Vertrauensperson teilen, Erinnerung 2 Stunden nach Beginn „Ist alles gut?“.
- **Echtheits-Prüfung per Selfie** („Echt geprüft“ mit Datum, nie „Fake“) und **ehrlicher Foto-Rat** fürs eigene Profil (bewertet nie Aussehen oder Körper).
- **Schutz:** ab 18, Hausregeln vor dem ersten Plan, Melden/Blockieren/Absagen in höchstens 2 Tipps, Pausieren statt Löschen.
- **Ehrliche Bezahlung:** gratis 1 Plan und 2 Bewerbungen pro Woche; Plus 9,99 €/Monat oder 59,99 €/Jahr für 3 Pläne und 5 Bewerbungen.
  Gleicher Preis für jedes Alter, kein Wochenabo, und niemand kann sich im Wochenblatt nach oben kaufen.
- **8 Sprachen** (DE, EN, FR, ES, IT, PT, NL, PL) mit Sprachwahl im Profil, hell und dunkel.

## Wichtigste Entscheidungen (alle umkehrbar, Alternativen in `BEGRUENDUNG.md`)
| Thema | Entscheidung | Grund in einem Satz |
|---|---|---|
| Vorbild | Tinder (Marktführer) nur als Gegenbild, Hinge für „ein Satz statt Like“ | Wisch-Müdigkeit, Fakes und Chats ohne Treffen sind die Hauptklagen – und Apple will bei Dating ein klar anderes Erlebnis |
| Name | PlanDuo („Erst der Plan. Dann die Person.“), Ersatz Randevo | von Claude und Astra unabhängig auf Platz 1 |
| Logo | P mit zwei Punkten (Jade + Minze) | auch winzig auf dem Home-Bildschirm klar |
| Aussehen | Stil „Doppelpunkt“: Weiß, feine Linien, Jade-Grün als einziger Akzent | blind Platz 1 bei beiden Prüfern, passt zu Ihrem Design-Standard |
| Bildschirme | je Bildschirm Platz 1 aus der Blindprüfung (1B, 2B, 3B, 4A, 5B, 6A) | bei 1–3 hat Claude allein entschieden, weil Astra seit 17.12. ausfällt |
| Preis | Monat/Jahr, kein Boost, kein Alterspreis | genau das wird bei Tinder am meisten beklagt |
| Daten | Testversion ganz auf dem Gerät (Beispiel-Personen) | echter Betrieb braucht einen Server – das kostet Geld und braucht Ihr Ja |

## Was noch bei Ihnen liegt (`koordination/FUER_NIELS_AM_ENDE.md`)
1. **App-Eintrag bei Apple** für `com.nielspiter.verabredet` (Name PlanDuo) anlegen, falls der TestFlight-Upload daran scheitert (wie bei anderen Apps).
2. **Server und Moderation** (Anbieter, laufende Kosten, Vertrag) – ohne Server sieht man nur Beispiel-Personen.
3. **Recht:** Altersprüfung, Meldewege nach DSA, Impressum, AGB prüfen lassen; **Markenprüfung „PlanDuo“**.
4. **Einreichen bei Apple** (Prüfnotiz zu Regel 4.3 liegt in `SOLL.md` Abschnitt 3).
