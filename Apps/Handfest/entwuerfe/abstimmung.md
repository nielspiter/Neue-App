# Design-Abstimmung Claude ⇄ Astra · Handfest „Angebote & E-Rechnung“

Regeln: koordination/SOLL.md Nachträge 17:30 (Aufbau-Abstand), 17:45 (Abstimmung, höchstens 3 Runden), 18:15 (Vorab-Zusage, kein KI-Look).
Bilder: `docs/qualitaet/gegenlesen/eingabe/design-handfest/sN-vM.jpg` (Zweig cznay1; N = Bildschirm, M = Variante, V1 = Marktführer
Invoice Simple, nur Vergleich). Auftrag: `docs/qualitaet/gegenlesen/eingabe/design-handfest-auftrag.md`.
Claude-Wahl (Platz 1, aus `bewertung.md`): Start V2 · Rechnung V4 · Leiste V2 · Angebote V2 · Senden V2 · Mehr V2 · Gesamtbild V2.

## Runde 0 · Blindprüfung durch Claude-Unter-Agent (14.12.2026, Konto 2)

Graustufen-Paare Marktführer gegen Platz 1, ohne Namen. Aufbau-Punkte a–f (17:30):

| Bildschirm | a | b | c | d | e | f | anders | Urteil |
|---|---|---|---|---|---|---|---|---|
| 1 Start | anders | anders | anders | anders | anders | gleich | 5/6 | dieselbe App* |
| 2 Rechnung (Aus Foto) | anders | anders | gleich | anders | anders | gleich | 4/6 | dieselbe App* |
| 3 Leiste + Neu | anders | anders | gleich | anders | anders | anders | 5/6 | dieselbe App* |
| 4 Angebote | anders | anders | gleich | anders | anders | gleich | 4/6 | dieselbe App* |
| 5 Senden | anders | anders | anders | anders | anders | anders | 6/6 | dieselbe App* |
| 6 Mehr | gleich | anders | gleich | gleich | anders | gleich | **2/6** | Kopie |
| 7 Gesamtbild | gleich | gleich | gleich | gleich | gleich | gleich | **0/6** | Kopie |

\* Begründung des Prüfers: Aufbau und Bedienung klar anders, aber die Nachzeichnung des Marktführers war im selben Grundstil
(Zollstock) gezeichnet – deshalb „neue Fassung derselben App“. Das ist eine Schwäche der Prüfbilder, nicht des Entwurfs:
Nachtrag 17:15 verlangt den Marktführer in neutraler Gestaltung. Für Runde 2 wird V1 im neutralen Blau nachgestellt.

KI-Look (farbige Übersicht, blind): **„Agentur“ (knapp)**. Gefundene Muster: Symbol-Quadrate im Plus-Blatt, Funkelstern bei
„Vorschläge der KI“, teils Titel + grauer Untertitel, gleiche Abstände überall, jede Seite „Titel – Lineal – umrandete Kästen“.

Sofort umgesetzt (App, 14.12.): Plus-Blatt ohne Symbol-Quadrate/Schatten/runde Karten – „Aus Foto“ als große gelbe Fläche oben,
Rechnung/Angebot als große Textzeilen mit Linien; Funkelstern ersetzt durch Stempel-Etikett „Vorschlag“.
Offen bis nach Astra Runde 1: Mehr neu (Briefkopf/Visitenkarte oben, offene Liste, abgestufte Abstände), Start-Summen als Band
statt Kästen, Senden-Prüfliste verdichtet („7 von 8“ groß, nur Fehlendes offen), Angebote „angenommen“ als Band oben.
Gesamtbild (7) ist kein Bildschirm der App, sondern eine Ablauf-Übersicht; wird als Plakat ohne Lineal neu gezeichnet.

## Runde 1 · Astra blind (14.12.2026, `docs/qualitaet/gegenlesen/frage-design-handfest-1a/1b/1c.md` auf cznay1)

| Bildschirm | Claude vorher | Astra Platz 1 | Summe Astra | sichtbar | Aufbau | KI-Look | Einwand „hoch“ |
|---|---|---|---|---|---|---|---|
| 1 Start | V2 | **V4** (nach Zustand gruppiert, „Erinnern“) | 4,55 | 4/6 | 3/6 | Agentur | nein |
| 2 Rechnung | V4 Foto zuerst | **V2** Formular | 3,80 | 3/6 ✗ | 3/6 | Agentur | ja: sichtbarer Abstand, freie Position, Belegkopf |
| 3 Leiste + Neu | V2 | V2 | 4,25 | 4/6 | 5/6 | eher KI-Standard | ja: Dokumentart und Foto vermischt |
| 4 Angebote | V2 | **V4** (Aufklappen in der Zeile) | 4,40 | 4/6 | 5/6 | Agentur | nein |
| 5 Senden | V2 | V2 | 3,80 | 4/6 | 5/6 | Agentur | ja: XRechnung teilbar trotz fehlender Käuferreferenz |
| 6 Mehr | V2 | **V3** (Briefkopf oben) | 4,20 | 3/6 ✗ | 4/6 | Agentur | ja: sichtbarer Abstand |
| 7 Gesamtbild | V2 | V2 | 3,95 | 4/6 | 4/6 | Agentur | ja: Versandstatus, Tipp-Zahlen unbelegt |

**Entscheidung Claude:** Astras Wahl übernommen (Begründungen tragen und decken sich mit dem blinden Claude-Prüfer:
keine Kacheln, Briefkopf statt Liste, Foto ist Eingabeart statt Dokumentart). Damit nennen beide dieselbe Variante je Bildschirm.
Umgesetzt im Quellcode (14.12., nicht kompiliert): Start V4, Plus-Blatt mit zwei Wegen, Angebote V4 aufklappbar, Mehr V3 Briefkopf,
Senden teilt XML nur bei vollständiger E-Rechnung + Käuferreferenz direkt eintragbar, Prüftext BT-10 sauber benannt.
Sichtbarer Abstand 3/6: Ursache war die Nachzeichnung des Marktführers im Zollstock-Stil; neutral nachgezeichnet
(`neutral-sN-v1.jpg`) und Astra in Runde 2 vorgelegt. Rechnung V2 Belegkopf / „+ Position“ zuerst: Bauauftrag für die nächste Fassung.

## Runde 2 · Erwiderung (angefragt 14.12.2026, Lauf `design-handfest-2`)

Stellungnahme: `docs/qualitaet/gegenlesen/stellungnahme-design-handfest-1.md` (cznay1). Ergebnis: `docs/qualitaet/gegenlesen/design-handfest-2.md`.
Hinweis: Die Anfrage-Liste hatte viele Einträge anderer Apps (höchstens 8 je Lauf) – Ergebnis kann einige Läufe dauern.

## Runde 2 · Ergebnis Astra (`docs/qualitaet/gegenlesen/design-handfest-2.md`) – EINIGUNG zum Design

Astra stimmt allen 7 gemeinsamen Wahlen zu (Start V4, Rechnung V2, Neu V2 vereinfacht, Angebote V4, Senden V2, Mehr V3, Gesamtbild V2 mit Start V4);
sichtbarer Mindestabstand bei Rechnung und Mehr mit neutraler Nachzeichnung erfüllt. „Eine weitere breite Variantenrunde halte ich nicht für erforderlich.“
→ Design-Auswahl abgeschlossen und nach SOLL.md 18:15 A vorab freigegeben. Alle anderen Entwürfe bleiben in `auswahl.html`/`bilder/`.

Verbleibende Einwände „hoch“ betreffen Abläufe (nicht das Aussehen) → Aufgaben:
1. Senden: gewählte E-Rechnung nicht still durch PDF ersetzen → **erledigt** (Hauptknopf „Fehlende Angabe ergänzen“, „Nur PDF teilen“ als bewusste Wahl).
2. XML technisch prüfen (KoSIT-Prüfer) statt nur Vollständigkeit → offen (Aufgabe 25.1).
3. Zustandsregeln: „Überfällig“ (und damit „Erinnern“) gibt es nur für als gesendet markierte Rechnungen (`DocumentStatus.of`: ohne `sentAt` → Entwurf);
   Entwürfe zählen nicht in die offene Summe; Teilen allein setzt keinen Status → **erfüllt**.
4. Doppelabrechnung/Abschläge → **erledigt** (zweites Umwandeln öffnet die vorhandene Rechnung; mit Abschlägen entsteht eine Schlussrechnung, die
   Abschläge abzieht; nach der Schlussrechnung kein weiterer Abschlag; Tests).
5. Ausgestellte Rechnungen ändern sich nicht durch spätere Firmenänderungen → **erledigt** („Als gesendet markieren“ schreibt die Firmendaten ins
   Dokument, PDF/XRechnung/Vorschau nutzen sie; Test `testSentInvoiceKeepsCompanyData`).

## v2 nach Projektstandard Design 23:25 (15.12.2026, Konto 2 Teil 5)

Aufbau und Abläufe bleiben wie oben geeinigt; neu ist nur das Aussehen (koordination/DESIGN_STANDARD.md). Dateien: `entwuerfe/v2/`
(`metriva-v2.html` = Schlussfassung, `metriva-v2-runde1..3.html` + Ordner `runde1..3/` = Zwischenstände, Bilder `metriva-v2-s1..s7.png`).

| Runde | Prüfer (blind) | (a) leicht/hochwertig | (b) menschlich/KI | Note | Wichtigste Einwände → umgesetzt |
|---|---|---|---|---|---|
| 1 | Claude-Unter-Agent | eher ja | eher KI | 6/10 | Markierstift über Ziffern, zwei schwarze Knöpfe, überall gleiche Karten, Ablauf-Folie → Runde 2 |
| 1 | Astra (`frage-prio-design-metriva-1`) | eher ja | **eher menschlich** | – | Richtung freigeben; Marker behalten aber schmal; Segmentleiste widersprüchlich; Briefkopf als gesetztes Blatt |
| 2 | Claude-Unter-Agent (neu) | eher ja | **eher menschlich** | 7/10 | Legende unlogisch, Plus-Blatt mit Platzhaltern, Ablauf-Kacheln → Runde 3 |
| 3 | Claude-Unter-Agent (neu) | eher ja | eher KI | 6,5/10 | eigene Handschrift, Farben einheitlich, Briefkopf fertig |

Schlussfassung = Runde 3 + Astras Gegenentwurf Mehr (Raster-Briefkopf) + schmaler Limetten-Strich unter dem Hauptbetrag (Kompromiss: Astra „behalten“,
Claude „nicht über die Ziffern“). Höchstzahl von 3 Runden erreicht; Platz 1 = Schlussfassung (SOLL 18:15 A, vorab freigegeben).
Offen für den Bau: Leiste Farben einheitlich (Schwarz = im Ziel, Rot = überfällig, Limette = bezahlt), „Erinnern“ als Umriss-Knopf.

**App-Symbol** (`marke/symbol/`): A Faltmaß-M (Astra-Idee, Schwarz auf Weiß), B Beleg, C Gelenk-M auf Limette. Blind: Astra A 22 · C 21 · B 13;
Claude-Prüfer C 21 · A 16 · B 10 → **C gewinnt (42 : 38)**. Beide wollten Skalenstriche/größere Gelenke → C2 (`c2-faltmass-linie.svg`) eingebaut
in `Resources/Assets.xcassets/AppIcon.appiconset/icon.png`. A2 (Astras Verbesserungen an A) bleibt als Ersatz.
Hinweis: Limette ist im Stilregister auch bei Satzbuch (21:53) eingetragen → an Steuerung gemeldet; Annahme: Metriva bleibt Limette.

## Nachbesserung bei 46 Videos (16.12.2026, Konto 1, SOLL.md Nachtrag 23:40 Nr. 2)
Abgleich App ↔ Bildschirm-Katalog (docs/leitbild/videos/Handfest/BILDSCHIRME.md, 46 Videos): `nachbesserung-46-videos.md` (63 Zeilen, Tipp-Zählung, 10 Verbesserungen).
Umgesetzt (Build 5):
1. Gesendete Rechnungsnummern werden nie wieder vergeben, auch nach Löschen (Klage über das Leitbild, V20) – `BillingData.usedNumbers`.
2. „Als bezahlt markieren“ oben in der Rechnung und per langem Druck in der Liste (Zahlung 3 Tipps + Scrollen → 2 Tipps).
3. XRechnung je Rechnung, Vorschlag nach Kunde (Firma/Behörde an, Privatkunde aus) statt eines Schalters für alle – Privatkunden werden nicht mehr nach der Käuferreferenz gefragt.
Als Nächstes: direkt per Mail senden mit Kundenadresse und automatisch „gesendet“ (Rechnung 12 → 9 Tipps), bekannte Kunden zuerst.
Bestätigt mit 46 Videos (unverändert, Begründung in nachbesserung-46-videos.md Abschnitt 4): Menüleiste, Angebot → Rechnung mit einem Knopf, Abschlag, Prüfliste, Daten nur auf dem iPhone.
Astra-Gegenprüfung dieser Nachbesserung: NACHHOLEN – OpenAI-Guthaben leer (HTTP 429 insufficient_quota seit 15.12., Frage astra-guthaben-1512 auf der Projektseite). Gebaute Punkte gelten bis dahin als vorläufig (SOLL.md 23:40 Nr. 4).
