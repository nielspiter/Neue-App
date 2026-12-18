# Folenda (Ordner Hausakte): Begründung je Bildschirm, mit Alternativen

Stand 18.12.2026 · Konto 1 · Zweig `claude/scanner-leitbild` · nach `koordination/ENTSCHEIDUNGSWEG.md` Punkt 8–11 (cznay1).
Bilder der gewählten Fassung: `docs/screenshots/Hausakte-*.jpg` auf Zweig `claude/scanner-lauf` (Bildschirmfoto-Lauf der CI, neueste Fassung Lauf 50259653473). Alternativen als Bilder:
`entwuerfe/claude-v2/png/` (K = gewählt „Klammer“, S = „Stapel“, Z = „Zeitband“; Nummer = Bildschirm), Gesamtbild `entwuerfe/claude-v2/uebersicht.png`,
Astra-Entwürfe `entwuerfe/astra/` (Stil „Fundlinie“), ältere Grundstile `entwuerfe/bilder/stil1–5.jpg`, Blindtafeln `entwuerfe/claude-v2/blind/`.
Entscheidungsweg: `koordination/entscheidungen/scanner.md` (cznay1). Abstimmungen: `entwuerfe/abstimmung.md`, `marke/abstimmung.md`.

## Ganze App

| Punkt | Gewählt | Warum (Belege) | Alternativen (wann besser) | Vorbereitet |
|---|---|---|---|---|
| Zweck / Nische | Hausakte: wichtige Papiere des Haushalts ablegen, Fristen mit Textstelle, Notfallmappe | Scanner ist im iPhone eingebaut → reine Scanner-App fiele unter Apple 4.3; 47 Videos zum Marktführer CamScanner zeigen keine Fristen, kein inhaltliches Einsortieren (`LEITBILD.md`, `entwuerfe/abstimmung.md`) | Reiner Scanner mit Werkzeugen wie CamScanner (größerer Markt, aber gesättigt und 4.3-Risiko); Brief-Erklärung (macht schon die Schwester-App Briefklar) | – |
| Name | **Folenda** | Blind Platz 1 bei Claude-Unteragent (25/30) und Astra (26/30); in allen 8 Sprachen sprechbar | Clasio, Dossio, Ordino, Tabento, Docordo (`marke/namen-*.md`); „Hausakte“ (nur deutsch) | Anzeigename an einer Stelle: `Config/Base.xcconfig` + `Recipe.swift` (AppBrand) |
| Logo | „Fristmappe“: Amethyst-Mappe mit weißer Uhr | Einigung Claude + Astra blind, Runde 2 (`marke/abstimmung.md`); verbindet Ablage und Frist | Logo-Entwürfe `marke/logo-v2/` (F mit Reiter, Blatt mit Markierung), `marke/astra/` | SVGs in `marke/final/`, `marke/logo-v2/` |
| Grundstil | **„Klammer“**: Weiß, Systemschrift, Amethyst `#9A3BD9` als einzige Akzentfarbe, lila Tönung nur für die eine wichtigste Frist, Textstellen-Klammer als Markenzeichen | Projektstandard Design des Inhabers (14.12., Cal-AI-Richtung); blind 6 von 7 Bildschirmen Platz 1 (Mittel ca. 84/100) vor „Stapel“, „Zeitband“ und Astras „Fundlinie“ | **Stapel** (hellgrau, schwebende Leiste, Papierstapel – besser, wenn die Mappen wichtiger sind als Fristen), **Zeitband** (Monatsband, Ring, Linien – besser für Nutzer mit sehr vielen Fristen), Astras **Fundlinie** (`entwuerfe/astra/`) | Farben/Schriften zentral in `Recipe.swift` und `Views/Brand.swift` – ein Wechsel der Akzentfarbe ist eine Zeile |
| Bezahlmodell | Gratis 15 Papiere + Notfallmappe für die Familie; danach Jahresabo 9,99 € oder Einmalkauf 19,99 €; kein Wochenabo, kein Wasserzeichen | Hauptklagen beim Marktführer: Wasserzeichen, Wochenabo, Abo-Fallen (`LEITBILD.md` 4); Projektregel „ehrliche Bezahlseite“ | Nur Abo (einfacher, schlechter für ein Archiv, das man selten öffnet); Monatsabo (passt nicht zu seltener Nutzung) | Produkt-IDs `hausakte.voll.yearly`, `hausakte.voll.lifetime` in `Recipe.swift` |
| Datenweg | **Nichts verlässt das iPhone.** Texterkennung, Einsortieren, Fristen-Erkennung laufen auf dem Gerät; PDFs mit Dateischutz | Inhaber 14.12. 19:00: Daten nur raus, wenn Kernfunktion – die Kernfunktion geht ohne; Astra-Sperrgrund 1 (Runde 1) | „Mit KI auslesen“ je Dokument über den Proxy (besser bei schlecht lesbaren Papieren, aber Ausweise an fremde Server) | Bewusst **nicht** gebaut (Entscheidung 18.12.); Rezept wäre `proxy/src/recipes/hausakte.ts` |
| Sprachen | 8 Sprachen + Sprachwahl unter „Ich“ | Inhaber 14.12. | – | `Resources/*.lproj` inkl. Mehrzahl-Formen (`.stringsdict`) |

## Begrüßung – `Hausakte-1-begruessung.jpg`
- **Ziel:** in einem Blick verstehen, was Folenda tut (ablegen, Fristen, Notfallmappe) und dass alles auf dem iPhone bleibt.
- **Warum so:** Kern-Einstieg aller Apps, ruhig, ohne Fragebogen – die App braucht keine Angaben, um zu funktionieren (CamScanner zeigt sofort die Kamera, Video-Katalog).
- **Alternativen:** Einstieg direkt in die Kamera (besser für Leute, die nur scannen wollen; schlechter, weil der Nutzen „Fristen“ unsichtbar bliebe); Fragebogen „Welche Papiere haben Sie?“ (besser für den Vollständigkeits-Check, aber eine Hürde vor dem ersten Scan).

## Akte (Start) – `Hausakte-2-akte.jpg`, Liste `Hausakte-10-akte-liste.jpg`, dunkel `Hausakte-7-akte-dunkel.jpg`
- **Ziel:** sofort sehen, was als Nächstes fällig ist; jedes Papier schnell finden.
- **Warum so:** eine große Frist mit Textstelle oben (bewusste Ungleichheit: Frist groß, Ablage klein, SOLL V1), darunter Suche im Text, Mappen mit echten Seitenvorschauen und Lücken („Übergabeprotokoll fehlt“, SOLL V3), zuletzt Abgelegtes. Blind Platz 1 (K-1, 86).
- **Alternativen:** Stapel-Kacheln 2×2 (`S-1.png`; besser bei wenigen Mappen), Monatsband + Ring + Mappenliste (`Z-1.png`; besser bei vielen Fristen), Astra 1-a/1-b (`entwuerfe/astra/1-*.png`).
- **Vorbereitet:** Mappen als **Liste mit allen 7 Mappen** (aus „Zeitband“) – fertig gebaut und für Nutzer umschaltbar über das Symbol neben „Mappen“; Startargument `-akte.folderLayout list`.

## Scannen – Systemkamera (VisionKit)
- **Ziel:** mehrseitig, Kanten automatisch, in höchstens 4 Tipps bis zur abgelegten PDF (SOLL P2; Marktführer 4–5 Tipps, Videos 8 und 17).
- **Warum so:** Die iPhone-Dokumentkamera kann Kantenerkennung, Auto-Auslösen und Filter zuverlässig und kostet keinen eigenen Code; jede Seite wird sofort gesichert (Klage über Datenverlust, Video 25).
- **Alternativen:** eigene Kamera im Klammer-Stil (`K-2.png`, „Seite 2“, Platz 1 im Entwurf) – schöner und markentypisch, aber mehr Fehlerquellen; Stapel (`S-2.png`), dunkle Kamera (`Z-2.png`).
- **Vorbereitet:** Entwürfe K-2/S-2/Z-2; Umbau nur in `Logic/Scanning.swift` nötig.

## Ablegen (Laufzettel) – im Ablauf nach dem Scan
- **Ziel:** prüfen, was erkannt wurde, und mit einem Tipp in die richtige Mappe legen.
- **Warum so:** „Stimmt das so?“ mit der gefundenen Textstelle, je Angabe „sicher erkannt / nicht erkannt – bitte eintragen“ (Freigabetest: Fristen nie geraten); großes Fristdatum aus „Zeitband“ (Z-3 war blind Platz 1 auf dieser Tafel, 87).
- **Alternativen:** Klammer-Laufzettel ohne großes Datum (`K-3.png`), Stapel mit Dokumentkopf (`S-3.png`), Astra 3-a/3-b.

## Dokument – `DocumentView`
- **Ziel:** Original ansehen, Frist mit Beleg sehen, teilen, umbenennen, Mappe/Person ändern.
- **Warum so:** Seite mit markierter Fundstelle, darunter die Frist groß (K-4, blind 85). Teilen über das iPhone-Teilen-Menü (kein eigener Versand).
- **Alternativen:** Seite + Textansicht umschaltbar (`Z-4.png`; besser zum Kopieren von Text), Stapel mit zweiter Seite daneben (`S-4.png`).

## Fristen – `Hausakte-3-fristen.jpg`
- **Ziel:** alle kommenden Fristen, nach Art filterbar, Erinnerung sichtbar, Erledigtes abhaken.
- **Warum so:** eine Hauptkarte für die nächste Frist mit „Original ansehen“, „Frist ändern“ und **„Erledigt“** (neu 18.12.; im Entwurf K-5 vorgesehen), darunter Tag groß links, Textstelle in der Klammer; Lücken „· · · 3 Monate ohne Frist · · ·“; nicht Erkanntes ehrlich unten; erledigte Fristen einklappbar mit „Zurückholen“. Blind Platz 1 (K-5, 86).
- **Alternativen:** senkrechter Zeitstrahl (`Z-5.png`; besser bei vielen Fristen), Karten-Stapel (`S-5.png`), Astra 5-a/5-b.
- **Nicht gebaut:** „Kündigung vorbereiten“ (Kündigungsschreiben) – das macht die Schwester-App Briefklar; Abgrenzung gegen Apple 4.3.

## Notfallmappe – `Hausakte-4-notfallmappe.jpg`
- **Ziel:** in 3 Tipps ein PDF für Angehörige (Inhaltsverzeichnis, Seiten, Kontaktblatt).
- **Warum so:** „Für wen ist sie?“ (Familie, Hausarztpraxis, Nachbarn, selbst zusammenstellen) – **nichts vorausgewählt** (Astra-Sperrgrund: Gesundheitsdaten nie ungefragt teilen); Vorschau des PDFs mit Seitenzahl. PDF in Systemschrift mit Amethyst-Marke (18.12.). Blind Platz 1 (K-6, 85; Astras 6-a mit Vorauswahl nur 35).
- **Alternativen:** Zwei Schritte „Für wen“ + Mappen (`S-6.png`, `Z-6.png`; besser, wenn man oft unterschiedliche Mappen baut).
- **Geändert 18.12.:** Schild „VOLL“ (Großbuchstaben, missverständlich) → „Vollversion“.

## Ich – `Hausakte-5-ich.jpg`
- **Ziel:** Haushalt und Personen, Face-ID-Sperre, Erinnerungen, Sprache, Datenschutz, Abo.
- **Warum so:** Zähler „x von 15 kostenlosen Papieren“ ehrlich oben, „Datenschutz zuerst“ (K-7, 82).
- **Alternativen:** Ring-Zähler (`Z-7.png`), „Alles bleibt auf diesem iPhone“-Karte zuerst (`S-7.png`).

## Bezahlseite – `Hausakte-6-bezahlseite.jpg`, größte Schrift `-bezahlseite-groesste-schrift.jpg`
- **Warum so:** Kern-Bezahlseite, Jahr vorausgewählt mit Wochenpreis zur Einordnung, Einmalkauf daneben, „kein Wochenabo, kein Wasserzeichen“, Kündigen erklärt.
- **Alternativen:** Einmalkauf zuerst (`listedFirst: true` in `Recipe.swift` – besser, wenn Käufer Abos ablehnen; vorbereitet, eine Zeile).

## Offen / bewusst später
- Schwärzen vor dem Teilen (Ausweisnummer), Abgleich über die eigene iCloud (SOLL 12), eigene Kamera im Klammer-Stil.
