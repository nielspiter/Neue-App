# Folenda – Vorstellung (Ordner Hausakte, Projekt „scanner“)

Stand 18.12.2026 · Begründung je Bildschirm mit Alternativen: `BEGRUENDUNG.md` ·
Entscheidungsweg: `koordination/entscheidungen/scanner.md` (Zweig `claude/project-thread-cznay1`) · Store-Texte: `docs/store-texte.md`, `docs/store-texte-sprachen.md`.

## In einem Satz
Folenda ist die Hausakte fürs iPhone: wichtige Papiere einmal abfotografieren, sauber abgelegt wiederfinden, rechtzeitig an Fristen erinnert werden –
und im Notfall alles Nötige als ein PDF für Angehörige. Nichts davon verlässt das iPhone.

## Was die App kann
- **Scannen** mit der iPhone-Dokumentkamera: Kanten automatisch, mehrere Seiten, jede Seite sofort gesichert.
- **Automatisch ablegen:** Folenda liest den Text auf dem iPhone und schlägt Mappe (Ausweise, Wohnen, Versicherung, Auto, Gesundheit, Arbeit, Garantien), Art, Titel und Person vor – ein Tipp zum Bestätigen.
- **Fristen mit Beleg:** Ablaufdatum, TÜV, Vertragsende, Kündigungsfrist, Garantieende – immer mit der Textstelle aus dem Papier („Gültig bis 03.03.2029“). Unsicheres steht als „bitte eintragen“ da; Folenda rät nie.
- **Erinnerungen** vor jeder Frist (Vorlauf je Art, änderbar); Fristen **abhaken** und bei Bedarf zurückholen.
- **Vollständigkeit:** je Mappe sichtbar, welches übliche Papier fehlt (z. B. Übergabeprotokoll).
- **Notfallmappe:** „Für wen?“ wählen (Familie, Hausarztpraxis, Nachbarn, selbst zusammenstellen) → ein PDF mit Inhaltsverzeichnis und Kontaktblatt, teilen über das iPhone. Nichts ist vorausgewählt.
- **Suche** im ganzen erkannten Text, Personen im Haushalt, Face-ID-Sperre, Dunkelmodus, 8 Sprachen mit Sprachwahl.
- **Ehrlich:** gratis 15 Papiere + Notfallmappe für die Familie; danach Jahresabo oder Einmalkauf. Kein Wasserzeichen, keine Werbung, kein Wochenabo.

## Warum es diese App braucht (Apple-Regel 4.3)
Scanner gibt es viele, und das iPhone hat einen eingebaut. Folenda ist keine Scanner-App, sondern eine **Ablage mit Fristen**: Der Marktführer
CamScanner (47 Videos ausgewertet) erkennt weder Fristen noch sortiert er nach Inhalt, und keiner der Wettbewerber baut eine Notfallmappe.

## Wichtigste Entscheidungen (alle umkehrbar, Alternativen in `BEGRUENDUNG.md`)
| Thema | Entscheidung | Grund in einem Satz |
|---|---|---|
| Nische | Hausakte statt Scanner | eigener Nutzen gegen Apple 4.3 und gegen den eingebauten iPhone-Scanner |
| Name, Logo | Folenda, „Fristmappe“ in Amethyst | blind von zwei Prüfern bevorzugt, in 8 Sprachen sprechbar |
| Aussehen | Stil „Klammer“: Weiß, Systemschrift, Amethyst, Textstelle in der Klammer | Ihr Projektstandard Design; blind 6 von 7 Bildschirmen Platz 1 |
| Mappen auf dem Start | Kacheln, Liste umschaltbar | beide fertig gebaut – Wechsel ohne Umbau |
| Datenweg | alles auf dem iPhone, kein KI-Auslesen | Ausweise und Gesundheitspapiere gehören nicht auf fremde Server; die App funktioniert ohne |
| Preis | 15 Papiere gratis, dann 9,99 €/Jahr oder 19,99 € einmalig | ein Archiv öffnet man selten – Einmalkauf ist fair |

## Stand
- Prüfläufe (Bau + Tests) über den Zweig `claude/scanner-lauf`; Bildschirmfotos in `fotos/`.
- **TestFlight:** App-Kennung bei Apple angelegt (18.12.). Der Upload braucht noch den App-Eintrag in App Store Connect – das ist ein 3-Minuten-Schritt für Sie
  (Anleitung in `koordination/FUER_NIELS_AM_ENDE.md`, Abschnitt „scanner“). Danach lädt der Chat die Testversion sofort hoch.

## Was noch bei Ihnen liegt
App-Eintrag in App Store Connect, Preise anlegen, Markenprüfung „Folenda“, Anschrift auf der Datenschutzseite, Muttersprachler-Prüfung der Store-Texte, Einreichen bei Apple.
