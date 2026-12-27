# Restitu (Projekt-id sammelklagen): Begründung je Bildschirm, mit Alternativen

Stand 18.12.2026 · Konto 1 (Besitzer) · Zweig `claude/sammelklagen-leitbild` · nach `koordination/ENTSCHEIDUNGSWEG.md` Punkt 8–11 (cznay1).
Bilder der gewählten Fassung: `docs/screenshots/Restitu-*.jpg` (aus dem Simulator, gleicher Zweig). Alternativen als Bilder:
`Apps/Sammelklagen/entwuerfe/v2/bilder/varianten/<Bildschirm>-<Variante>.jpg` (Variante 1 = Nachzeichnung des Marktführers, wird nie gebaut),
Grundstile `…/v2/bilder/grundstil-1..5.png`, umschaltbare Vorschau `…/v2/auswahl-v2.html`. Punkte und Blindtests: `…/v2/bewertung.md`,
`blindtest-1.md`, `blindtest-2.md`. Entscheidungsweg: `koordination/entscheidungen/sammelklagen.md` (cznay1).

## Ganze App

| Punkt | Gewählt | Warum (Belege) | Alternativen (wann besser) | Vorbereitet |
|---|---|---|---|---|
| Zweck | **Fahrgastrechte selbst durchsetzen** (Flug, Bahn, Fernbus) + **Sammelklagen in Deutschland** finden | Marktführer Catch/Settlemate (US-Sammelklagen, 4,8★/1.700 bzw. ≈ 4 Mio. $ Umsatz) gibt es in Europa nicht; Verbandsklagen allein sind zu selten für eine App, die man öfter öffnet (`LEITBILD.md`, `SOLL.md` §14) | nur Sammelklagen (wie Catch; besser, sobald das BfJ-Register viele offene Klagen hat); nur Flug (wie Flightright, aber dann gegen Provisionsdienste ohne Vorsprung) | Reiter „Verfahren“ und „Prüfen“ getrennt – einer lässt sich ausblenden |
| Kern-Versprechen | **Ohne Provision**: Brief selbst schicken, Geld kommt direkt | Inkasso-Portale behalten 20–50 % (evz.de; RECHERCHE.md, 73 Bewertungen: häufigste Klage); Vorbild Flugärger der VZ NRW | Weiterleitung an Provisionsdienst gegen Vermittlungsgebühr (mehr Umsatz, aber gegen die Markenidee und rechtlich heikler) | – |
| Name | **Restitu** | Einigung Claude („Restituo“) + Astra („Restitu“), in 8 Sprachen verständlich („restituieren“), kurz (`Apps/Sammelklagen/marke/NAME.md`) | „Mitklage“ (nur deutsch, eng auf Sammelklagen) | Anzeigename steht nur in `Recipe.swift` und den Store-Texten |
| Logo | Beleg mit Zackenrand, der in einen Rückpfeil übergeht (`v2/logo-restitu.svg`), Tintenblau | Astra-Idee 3.1, trägt die Markenidee „Beleg findet den Weg zurück“, bei 60 px lesbar | `logo-alt-1.svg` Rückhol-Bogen (gleich dem Diagramm), `logo-alt-2.svg` Kreis-Pfeil (verwechselbar mit „Neu laden“) | alle SVGs liegen bereit, Bild `v2/bilder/logos.png` |
| Grundstil | **„Tinte“**: Weiß, Flächen #F6F7F9, SF Pro, Radius 20, keine Schatten, **eine** Akzentfarbe Tintenblau #1D3C8F; Grün nur „ausgezahlt“ | DESIGN_STANDARD (leicht, Cal-AI-Richtung); Blindtest 2 bestanden (ja / menschlich / nicht verwechselbar); Blau steht für Amt und Vertrauen, ohne Werbe-Laune | 1 „Rückweg“ Schwarz (ruhiger, aber Blindtest 1: zu nah an Zyklus), 2 „Rücklicht“ Orange (mehr Auffallen im Store, Kontrast nur 3,3:1), 3 „Orchidee“ Lila-Pink, 4 „Zitrus“ Gelb (Astras Wahl R1; als Akzent schlecht lesbar) | Farben zentral in `Sources/Views/Brand.swift` (`Palette`) – Wechsel = eine Datei |
| Bezahlmodell | Prüfen, Klagen-Liste und **1 offene Akte gratis**; Plus 19,99 €/Jahr (7 Tage gratis) oder 2,99 €/Monat | ehrlich und günstiger als jede Provision (400 € Anspruch → 80–140 € Provision); Settlemate-Kritik: Bezahlschranke vor dem Fund | 3 Prüfungen gratis (Annahme 14.12.; schwächer, weil die Prüfung das Vertrauen schafft); Einmalkauf 9,99 € je Akte | Preise in App Store Connect änderbar, Grenze `Ledger.freeOpenCases` |
| Datenweg | **Nichts verlässt das iPhone**: kein Proxy, keine KI, Bordkarten-Strichcode wird mit VisionKit auf dem Gerät gelesen | Inhaber 14.12. 19:00 (nur senden, wenn Kernfunktion); Strichcode (IATA BCBP) enthält alles Nötige → Foto-KI unnötig | Foto der Rechnung/des Briefs per KI lesen (bequemer für Bahn-Tickets, aber Daten verlassen das Gerät) | Kern-Proxy wäre nachrüstbar (`proxy/src/recipes/`), bewusst nicht gebaut |
| Recht | Information + Rechnen nach festen Gesetzessätzen, nie „Sie bekommen“, nie in fremdem Namen einreichen; Hinweis „keine Rechtsberatung“ | RDG § 2: allgemeine Information ohne Einzelfallprüfung ist keine Rechtsdienstleistung (Annahme, Prüfung durch Anwalt empfohlen → FUER_NIELS_AM_ENDE.md) | Partner-Kanzlei für Einzelfälle (später, mit Vertrag) | Texte zentral in `Localizable.strings` |
| Sprachen | 8 Sprachen + Sprachwahl unter „Ich“ | Inhaber 14.12. | – | `Resources/*.lproj`, `L10n.swift` |

## 1 Fristen (Start) – `docs/screenshots/Restitu-2-fristen.jpg`, leer: `Restitu-2b-fristen-leer.jpg`
- **Ziel:** in einem Blick wissen, was als Nächstes passiert und wann man handeln muss.
- **Warum so (V5 „Ein Satz“):** Ein ganzer Satz als Überschrift („Lufthansa hat noch 4 Tage, um auf Ihre Forderung über 400 € zu antworten.“) statt Zahl + Karte.
  Blindtest 1 fand den Vorgänger (große Zahl in Karte + Zeitstrahl) zu nah an der Zyklus-App; Blindtest 2 mit dem Satz bestanden (Start 80/100).
  Astra-Einwand übernommen: kein Zahlungsversprechen im Satz. Unten ruhig „2026 zurückgeholt … · ohne Provision“ als Markenzeichen (Auflage 1).
  Leerzustand beim ersten Start mit Satz und Weg zu „Prüfen“ (Astra-Einwand).
- **Annahmen:** Nutzer haben selten mehr als 3 offene Fälle; eine Frist ist wichtiger als eine Übersicht.
- **Alternativen:** V2 Fristfaden groß (`varianten/1-2.jpg`, 92 Punkte – besser bei vielen gleichzeitigen Fällen), V3 Zwei-Wochen-Leiste (`1-3.jpg`, besser für Vielreisende),
  V4 ruhiger Satz ohne Liste (`1-4.jpg`, noch leichter, aber „Danach“ fehlt); Marktführer `1-1.jpg` („bis zu … $“-Betrag oben – bewusst nicht).
- **Vorbereitet:** Der frühere Fristfaden (`DeadlineThread`) ist entfernt; an seiner Stelle steht die „Kehre“ (`ReturnLane`/`MiniLane` in Sources/Views/Lane.swift; sie löst auch das Fristband ab) auf Fristen, im Fall-Detail und klein in den Akten.

## 2 Prüfen – `Restitu-3-pruefen.jpg`, Ergebnis: `Restitu-3b-pruefen-ergebnis.jpg`
- **Ziel:** in unter einer Minute wissen, ob und wie viel Geld zusteht, und warum.
- **Warum so (V4 „Ihre Angaben → was daraus folgt“):** Blindtest-1-Wahl (84 vor 82). Oben die Angaben (jede Zeile antippbar, sichtbarer „Bearbeiten“-Knopf),
  darunter Betrag mit Rechenweg und Quelle (Artikel der Verordnung). Astra-Einwände übernommen: nicht „aus der Bordkarte gelesen“, sondern „Ihre Angaben“;
  statt „Sicherheit: hoch“ der Satz „Diese Voraussetzungen sind erfüllt / hängt noch von der Ursache ab“. Zwei Wege: Bordkarte scannen oder eintippen.
- **Annahmen:** Flughafen-Entfernung per Großkreis reicht für die 1.500/3.500-km-Grenzen; „außergewöhnliche Umstände“ kann die App nicht wissen und sagt das.
- **Alternativen:** V2 Bescheid mit Rechenweg (`2-2.jpg`, 90 Punkte, unsere ursprüngliche Empfehlung – besser für Erfahrene), V3 Rechen-Lineale (`2-3.jpg`, anschaulicher,
  aber mehr Platz); Marktführer `2-1.jpg`.
- **Seit 27.12.2026:** Länder werden bei Bahn und Bus gefragt, nie angenommen. Ohne geprüfte Regel steht „Dafür haben wir keine geprüfte Regel.“ statt eines Betrags.
- **Vorbereitet:** Rechenregeln getrennt von der Ansicht (`Rules.swift`) – jede Darstellung nutzt dieselbe `Assessment`.

## 3 Verfahren (Sammelklagen) – `Restitu-4-verfahren.jpg`
- **Ziel:** sehen, ob eine laufende Verbandsklage mich betrifft und ob die Anmeldung offen ist.
- **Warum so (V2 „Register nach Klage-Art“):** 87 Punkte, Blindtest-1-Wahl. Klagen nach Art (Abhilfe / Musterfeststellung), Stand der Anmeldung (offen, bald, beendet),
  Land-Filter (Astra-Einwand), Plaketten grau, Blau nur für „betrifft Sie“ (Auflage 2). 7 Klagen mit Quelle; „Angaben prüfen“, bis sie mit dem BfJ-Register abgeglichen sind.
- **Stand 27.12.2026:** Katalog in der App, dazu lädt sie die öffentliche Liste nach (nur Abruf, keine Nutzerdaten); neue Klagen brauchen kein App-Update.
- **Alternativen:** V3 Drei Fragen zuerst (`3-3.jpg`, besser für Neulinge), V4 Mini-Fristfaden je Verfahren (`3-4.jpg`, besser bei vielen offenen Anmeldefristen); Marktführer `3-1.jpg`.
- **Vorbereitet:** Katalog als Datei `Resources/verfahren.json` – neue Klagen ohne Code.

## 4 Fall (Akte) und Brief – `Restitu-6-fall.jpg`, `Restitu-6b-brief.jpg`
- **Ziel:** wissen, wo der Fall steht, und mit einem Tipp den nächsten Schritt tun (Brief, Erinnerung, Schlichtung, „Geld ist da“).
- **Warum so (V2 „Fristfaden über dem eigenen Brief“; Fristfaden inzwischen ersetzt durch die „Kehre“: eine Bahn, die wendet, verstrichene Tage dunkel, offene hell, „heute“ und Fristende beschriftet):** 94 Punkte, höchster Wert. Markenzeichen ist jetzt die Kehre (früher Fristfaden: Geschickt → Frist 1 → Erinnerung → Frist 2).
  Brief als eigener Vollbildschirm mit feiner Unterstreichung der zu prüfenden Felder (Auflage 2), IBAN freiwillig und nur auf dem iPhone gespeichert (Stand 27.12.2026).
  Ein breiter Hauptknopf + Textlink „Geld ist da“ (Auflage 3). Schlichtung: Schlichtungsstelle Reise & Verkehr (früher söp, Name 2024 geändert, Link angepasst).
- **Alternativen:** V3 Amtsformular Feld für Feld (`4-3.jpg`, besser für die BfJ-Anmeldung), V4 Ein Schritt pro Seite (`4-4.jpg`, besser für Ungeübte); Marktführer `4-1.jpg`.
- **Vorbereitet:** Brieftext getrennt (`LetterBuilder` in `Claims.swift`), Feldliste für Feld-für-Feld-Kopieren schon vorhanden (`LetterBuilder.fields`).

## 5 Akten – `Restitu-5-akten.jpg`
- **Ziel:** alle Fälle und was schon zurückgeholt ist.
- **Seit 25.12.2026:** Der Jahrespfeil (`YearArrow`, grün) ersetzt die Treppe, passend zur Kehre auf allen Seiten.
- **Meisterentwurf 25.12.2026:** Die Kehre ist jetzt ein breites Band (`BandView`), der Jahrespfeil entfällt; jede Akte trägt stattdessen ihren eigenen Pfeil im selben Maßstab (`BandRule`: 30 Tage = ganze Länge). Grund: Resttage waren je Seite verschieden lang gezeichnet, jetzt sind 4 Tage überall kürzer als 13.
- **Warum früher so (V3 „Treppe übers Jahr“):** Blindtest-1-Wahl (81 vor 72); Astra wählte V2 ohne Bogen → Abweichung, Claude entscheidet (Astra ohne Guthaben, Inhaber 17.12.):
  die Treppe zeigt den Fortschritt übers Jahr ruhiger als der Rückhol-Bogen und ähnelt keiner unserer Apps. Inkasso-Satz aus Akten entfernt (Astra-Einwand).
- **Alternativen:** V2 Rückhol-Bogen (`5-2.jpg`, 92 nach eigener Bewertung – eigenständiger, aber schwerer zu lesen), V4 Säule je Akte (`5-4.jpg`); Marktführer `5-1.jpg`.
- **Vorbereitet:** Bogen-Form als Entwurf in `v2/gen_v2_b.py`; Daten je Akte (`CaseFile`) für beide Darstellungen gleich.

## 6 Bezahlseite – `Restitu-8-bezahlseite.jpg`, größte Schrift: `Restitu-bezahlseite-groesste-schrift.jpg`
- **Ziel:** ehrlich zeigen, was gratis bleibt und was Plus kostet.
- **Warum so (V2 „Gratis zuerst, Probezeit als Fristfaden“):** 90 Punkte; Kern-Bezahlseite mit Aufbau „timeline“ (Tag 1 – Erinnerung – erste Zahlung), Satz
  „Ein fester Preis statt Provision von Ihrem Geld“, Gratis-Liste oben (Projektregel ehrliche Bezahlseite).
- **Alternativen:** V3 Zwei Spalten Gratis/Plus (`6-3.jpg`, nüchterner), V4 Rechnung gegen Provision (`6-4.jpg`, verkaufsstärker, aber rechnet mit fremdem Geld); Marktführer `6-1.jpg`.
- **Vorbereitet:** `LayoutVariants.paywall` im Kern (`.timeline` gewählt, andere Ausführungen per Zeile in `Recipe.swift`).

## 7 Ich – `Restitu-7-ich.jpg`
- **Ziel:** Sprache, Erinnerungen, Aussehen, Datenblatt, alles löschen.
- **Warum so (V2 „Auf diesem iPhone“):** 90 Punkte; Zahlenreihe als ein Satz (Auflage 4), Datenblatt sagt klar: nichts verlässt das Gerät.
- **Alternativen:** V3 Datenblatt als Tabelle (`7-3.jpg`), V4 Schalter mit einem Satz (`7-4.jpg`); Marktführer `7-1.jpg`.
- **Vorbereitet:** Kern-Profil (`CoreSettingsView`) mit eigenen Abschnitten.

## Einstieg (Fragebogen) – `Restitu-1-begruessung.jpg`
- Kurz: Begrüßung mit drei Sätzen (ohne Provision, Fristen, alles auf dem iPhone), eine Frage „Worum geht es?“ (Flug, Bahn, Sammelklage), dann direkt zu „Prüfen“
  (`entry: .straightToScan`). Alternative: ohne Fragebogen (schneller, aber ohne passenden ersten Reiter).
