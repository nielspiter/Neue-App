# Restitu – Vorstellung (Projekt-id sammelklagen)

Stand 27.12.2026 · Testversion: siehe unten „TestFlight“ · Begründung je Bildschirm mit Alternativen: [`BEGRUENDUNG.md`](BEGRUENDUNG.md) ·
Entscheidungsweg: `koordination/entscheidungen/sammelklagen.md` (Zweig `claude/project-thread-cznay1`).

## Was die App kann
- **Prüfen nach Gesetz:** Flug (EU-Verordnung 261/2004), Bahn (2021/782) und Fernbus (181/2011). Bordkarte mit der Kamera lesen – der Strichcode
  wird auf dem iPhone erkannt – oder alles eintippen. Ergebnis mit Betrag, Rechenweg und Quelle; dazu, welche Voraussetzungen erfüllt sind und wovon es noch abhängt.
  Bei Bahn und Bus fragt die App nach den Ländern. Wo wir keine geprüfte Regel haben (z. B. Bahn in Großbritannien oder der Schweiz, Flüge ab dem 23.10.2027), sagt sie das und nennt keinen Betrag.
  Steht auf der Bordkarte ein Tag, dessen Jahr nicht klar ist, bestätigen Sie das Jahr. Auch im Voraus abgesagte Reisen lassen sich eintragen.
- **Eigener Brief:** fertiger Brief an Fluggesellschaft, Bahn oder Busunternehmen, auf Wunsch in einer anderen Sprache als die App, zum Kopieren, Teilen oder Mailen. Sie schicken ihn selbst –
  das Geld kommt direkt zu Ihnen, **ohne die 20–50 % Provision**, die Inkasso-Portale behalten (Europäisches Verbraucherzentrum).
  Ändern Sie später etwas an der Reise, rechnet die App Betrag, Frist und Brief neu. Der verschickte Brief bleibt unverändert als Beleg und ist als überholt gekennzeichnet.
- **Fristen-Wache:** ein breites Band mit Pfeil zurück zu Ihnen zeigt vergangene und offene Tage, „heute“ und das Fristende; die Frist läuft erst, wenn Sie das Absenden bestätigen; danach Erinnerung → kostenlose Schlichtung (Schlichtungsstelle Reise & Verkehr); Erinnerung am Morgen nach
  Fristende und rechtzeitig vor der Verjährung, dazu 7 Tage und 1 Tag vor dem letzten Anmeldetag einer Klage.
- **Sammelklagen in Deutschland:** eine Liste von Verbandsklagen (z. B. 1&1, Vodafone, Meta, Fernwärme) mit Gericht, Aktenzeichen und Stand der
  Anmeldung. Sechs von sieben sind mit dem Register des Bundesamts für Justiz verglichen (24.12.2026); 1&1 steht dort noch nicht und ist so gekennzeichnet.
  Die Liste lädt sich selbst neu; ist sie älter als 30 Tage, sagt die App das deutlich. Für die Anmeldung zeigt die App die Angaben zum Abschreiben und den Weg ins Register.
- **Akten:** alle Fälle mit Stand; jede offene Akte zeigt ihre Frist als Pfeil, Ausgezahltes steht in Grün. Angemeldete Klagen belegen den Gratis-Platz nicht.
- **8 Sprachen** (DE, EN, FR, ES, IT, PT, NL, PL) mit Sprachwahl unter „Ich“.
- **Datenschutz:** Ihre Akten bleiben auf dem iPhone – kein Konto, keine KI, keine Werbung. Einzige Verbindung: die öffentliche Klagen-Liste wird
  heruntergeladen; dabei wird nichts über Sie gesendet.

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
Anwalts-Prüfung (Rechtsdienstleistung, Brief-Vorlagen, Haftung), Abos anlegen, Markenprüfung „Restitu“,
Anschrift/E-Mail auf der Datenschutzseite, Muttersprachler-Prüfung der Store-Texte, Einreichen bei Apple.
