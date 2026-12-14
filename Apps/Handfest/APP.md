# Handfest – Angebote & E-Rechnung

**Zweck:** Angebote und Rechnungen für Handwerker und kleine Betriebe direkt auf dem iPhone schreiben: Angebot mit
einem Tipp in die Rechnung umwandeln (auch Abschlag 30 %), vor dem Senden eine Prüfliste der Pflichtangaben,
PDF und E-Rechnung (XRechnung 3.0, Syntax CII, EN 16931) teilen, offene und bezahlte Rechnungen im Blick.
Eigener KI-Nutzen: „Aus Foto“ – Foto der Arbeit, die KI schlägt Positionen mit Preisspanne vor; jede Zeile ist ein
„Vorschlag – bitte prüfen“ und zählt erst nach Übernahme.

**Zielgruppe:** Handwerk (Sanitär, Elektro, Maler, Tischler, Fliesen, Bau) und Kleinbetriebe in Deutschland,
auch Kleinunternehmer nach § 19 UStG. Leitbild: Invoice Simple (`LEITBILD.md`), Soll: `SOLL.md`, Entwürfe: `entwuerfe/`.

| Was | Wert |
|---|---|
| Bundle-ID | `com.nielspiter.handfest` |
| Proxy-ID | `repair` (`proxy/src/recipes/repair.ts`), nur für „Aus Foto“ |
| Abos | `handfest.premium.yearly`, `handfest.premium.monthly`, 7 Tage gratis; Preis-Vorschlag 134,99 €/Jahr, 12,99 €/Monat (`SOLL.md`, Inhaber kann widersprechen) |
| Gratis | 3 Dokumente (Angebote oder Rechnungen), 3 Auswertungen „Aus Foto“ |
| Aufbau | Menüleiste mit Plus „Neu“ in der Mitte (`.dock`): Rechnungen · Angebote · [+] · Kunden · Mehr. Fragebogen mit Balken, Zeilen, Fragen → „Ihr Betrieb“ → App, Bezahlseite „Zeitleiste“, Listen hell mit Karten (Entwurf Platz 1 je Bildschirm) |
| Farben | Signal-Orange `#E2570F`, Bernstein `#F2A516` |

## Bildschirme (Platz 1 der Entwurfsseite)
- **Rechnungen** (Start-A1): Umschalter Alle/Offen/Überfällig/Bezahlt, Karte „Noch offen / Überfällig“, Zeilen nach Monat mit Zustand.
- **Plus** (Leiste-B1): Blatt „Was möchten Sie schreiben?“ – Rechnung, Angebot, Aus Foto.
- **Rechnung/Angebot schreiben** (Rechnung-B1): ein Formular – Kunde, Nummer, Datum, Leistungsdatum, Fälligkeit, Leitweg-ID,
  Positionen (Menge, Einheit, Preis, MwSt. 19/7/0 %, § 13b, bei § 19 automatisch steuerfrei), Artikel, Aus Foto, Rabatt, Summen,
  Notiz, Zahlungen; unten „Vorschau“ und „Weiter zum Senden“.
- **Angebote** (Angebote-A1): Filter Alle/Offen/Angenommen/Abgelehnt; im Angebot „In Rechnung umwandeln“, „Abschlag 30 %“, „Duplizieren“.
- **Senden** (Senden-B1): PDF mit Betrag, Prüfliste (§ 14 Abs. 4 UStG, Pflichtfelder XRechnung), Schalter „XRechnung (EN 16931)“,
  Hinweis „Steuerliche Fragen klärt Ihr Steuerberater“, „PDF und XRechnung teilen“, „Als gesendet markieren“.
- **Kunden:** Verzeichnis (füllt sich beim Schreiben), je Kunde Dokumente, neue Rechnung oder neues Angebot.
- **Mehr** (Mehr-A1): Betrieb (Firma und Kontakt, Steuernummer/USt-IdNr., Bank, § 19, Zahlungsziel), Arbeiten (Artikel und Preise,
  Übersicht), Konto (Abo verwalten oder kündigen, Datenschutz, Hilfe aus dem Kern).

## Besonderheiten
- Keine Zusage „GoBD-konform“ oder „erfüllt die E-Rechnungspflicht“ (Frage an den Inhaber offen). Die App sagt nur, was sie
  erzeugt (XRechnung nach EN 16931) und dass die Prüfliste beim Ausfüllen hilft.
- Beträge rechnet die App in Cent (keine Rundungsfehler), Steuer je Satz, Nummernkreis RE-/AN-JAHR-NNN ohne Neuvergabe.

## Offene Punkte (Niels)
- Name „Handfest“ ist ein Arbeitsname: vor dem Start im App Store prüfen, ob er frei ist.
- Datenschutz- und Hilfeseite auf den neuen Zweck umschreiben (`docs/handfest/`), Abo-Preise in App Store Connect.
- XRechnung einmal mit dem offiziellen KoSIT-Prüfer prüfen (braucht Mac-Lauf oder Zugang zu github.com/itplr-kosit).

## Datenblatt (Stand 14.12.2026, Zweig claude/handfest-erechnung)

Angebote, Rechnungen, Kunden, Artikel und Firmendaten werden nur auf dem iPhone gespeichert (Datei in Application Support,
Dateischutz „complete“). Zur KI geht nur etwas, wenn der Nutzer „Aus Foto“ nutzt:

| Wann | Feld | An wen | Wozu |
| --- | --- | --- | --- |
| Nur bei „Aus Foto“ | 1 bis 3 Fotos der Arbeit (nah, weit) | Proxy → KI-Dienst | Arbeit erkennen, Posten mit Preisspanne vorschlagen |
| Nur bei „Aus Foto“, wenn eingetragen | Freie Beschreibung (`description`) | Proxy → KI-Dienst | Zusatzinfo (z. B. „Armatur tauschen, 2 Stunden“) |
| Nur bei „Aus Foto“ | Gewerk aus dem Fragebogen (`tools`), fester Satz „Handwerker schreibt Angebot“ (`skill`) | Proxy → KI-Dienst | Passende Posten |
| Immer (Kern, nur bei „Aus Foto“) | App-Kennung, Sprache des iPhones, Land der Region | Proxy (Cloudflare) → KI-Dienst | Wählt Rezept, Sprache und Preisland |
| Immer (Kern, nur bei „Aus Foto“) | Zufällige Geräte-Kennung (`X-Device-Id`), App-Schlüssel | nur Proxy, nicht an den KI-Dienst | Schutz vor Missbrauch |

Nie übertragen: Kunden, Anschriften, Rechnungen, Beträge, Firmendaten, Bankverbindung.
