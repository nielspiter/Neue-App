# Restitu – Vorstellung (Projekt-id sammelklagen)

Stand 18.12.2026 · Testversion: siehe unten „TestFlight“ · Begründung je Bildschirm mit Alternativen: [`BEGRUENDUNG.md`](BEGRUENDUNG.md) ·
Entscheidungsweg: `koordination/entscheidungen/sammelklagen.md` (Zweig `claude/project-thread-cznay1`).

## Was die App kann
- **Prüfen nach Gesetz:** Flug (EU-Verordnung 261/2004), Bahn (2021/782) und Fernbus (181/2011). Bordkarte mit der Kamera lesen – der Strichcode
  wird auf dem iPhone erkannt – oder alles eintippen. Ergebnis mit Betrag, Rechenweg und Quelle; dazu, welche Voraussetzungen erfüllt sind und wovon es noch abhängt.
- **Eigenes Anschreiben:** fertiger Brief an Fluggesellschaft oder Bahn in der gewählten Sprache, zum Kopieren, Teilen oder Mailen. Sie schicken ihn selbst –
  das Geld kommt direkt zu Ihnen, **ohne 20–35 % Provision** wie bei Flightright oder AirHelp.
- **Fristen-Wache:** „Fristfaden“ Geschickt → Frist 1 → Erinnerung → kostenlose Schlichtung (Schlichtungsstelle Reise & Verkehr); Erinnerung am Morgen nach
  Fristende und 60 Tage vor der Verjährung.
- **Sammelklagen in Deutschland:** 7 laufende Verbandsklagen (z. B. 1&1, Vodafone, Meta, Fernwärme) mit Stand der Anmeldung, Land-Filter und dem Weg ins
  Register des Bundesamts für Justiz.
- **Akten:** alle Fälle mit Stand; „Treppe übers Jahr“ zeigt, was schon zurückgeholt ist.
- **8 Sprachen** (DE, EN, FR, ES, IT, PT, NL, PL) mit Sprachwahl unter „Ich“.
- **Datenschutz:** nichts verlässt das iPhone – kein Konto, keine KI, kein Server, keine Werbung.

## Wichtigste Entscheidungen (alle umkehrbar, Alternativen in `BEGRUENDUNG.md`)
| Thema | Entscheidung | Grund in einem Satz |
|---|---|---|
| Vorbild | Catch/Settlemate (US-Sammelklagen) für die Bedienung, Inhalt für Europa | in Europa gibt es keine solche App; Sammelklagen allein sind zu selten, darum Fahrgastrechte dazu |
| Name | Restitu | Einigung Claude + Astra, in 8 Sprachen verständlich |
| Aussehen | Grundstil „Tinte“ (Weiß, Tintenblau, keine Schatten) | Ihr Design-Standard; Blindtest 2 bestanden |
| Start | ein Satz: wer, bis wann, wie viel | Blindtest: eigenständig, nicht wie unsere anderen Apps |
| Preis | Prüfen + 1 Akte gratis, Plus 19,99 €/Jahr oder 2,99 €/Monat | ein fester Preis ist günstiger als jede Provision |
| Recht | Information + Rechnen nach Gesetz, Nutzer schickt selbst | so bleibt es keine Rechtsdienstleistung (Prüfung durch Anwalt empfohlen) |

## TestFlight
18.12.2026: Der Bau für TestFlight ist gelungen (GitHub-Lauf 50254115638, Archiv fertig). Das Hochladen scheiterte nur mit „Error Downloading
App Information“: Apple kennt die App noch nicht. Die App-ID `com.nielspiter.restitu` ist inzwischen angelegt (Lauf „Apple einrichten“ 50265998983).
**Es fehlt nur der App-Eintrag in App Store Connect** (ca. 3 Minuten, Klick-Anleitung in der Frage `sammelklagen-appstore-eintrag` auf der Projektseite).
Danach den Lauf „TestFlight“ mit App „Restitu“ auf Zweig `claude/sammelklagen-leitbild` erneut starten.

## Was noch bei Ihnen liegt (`koordination/FUER_NIELS_AM_ENDE.md`, Abschnitt sammelklagen)
Anwalts-Prüfung (Rechtsdienstleistung, Brief-Vorlagen, Haftung), Abgleich der Klagen-Liste mit dem BfJ-Register, Abos anlegen, Markenprüfung „Restitu“,
Anschrift/E-Mail auf der Datenschutzseite, Muttersprachler-Prüfung der Store-Texte, Einreichen bei Apple.
