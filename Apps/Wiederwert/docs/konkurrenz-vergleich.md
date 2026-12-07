# Wiederwert: Konkurrenz-Vergleich und Soll-Konzept-Entwurf

Stand: 7.12.2026 · Auftrag von Niels (7.12.2026 ca. 01:15 UTC, `koordination/zugang2/apps/ALLE-APPS.md` auf `cznay1`,
Abschnitt „Konkurrenz-Vergleich und endgültiges Soll-Konzept“) · Code-Stand: `claude/project-thread-e4wcma` @ `c4768cf7`
(nur gelesen, nichts kompiliert; Wiederwert ist in der CI pausiert) · Nur Recherche und Vorschlag: **`SOLL.md` bleibt
unverändert**, bis Niels Ja sagt.

## 0. Kurz für Niels (in einfachen Worten)

1. **Maßstab:** Die größte App, die aus einem Foto ein Inserat macht, ist **SellRaze** (USA, 4,8 Sterne bei rund 45.500
   Bewertungen). Daneben stehen drei Gratis-Helfer der Plattformen selbst: **Kleinanzeigen**, **Vinted** und **eBay**.
   Mit diesen vier wird Wiederwert verglichen.
2. **Das ärgert SellRaze-Kunden am meisten** (von 238 kritischen Bewertungen): Geld nach dem Test abgebucht oder keine
   Erstattung (101-mal), Abstürze und Langsamkeit (85-mal), Verbinden oder Einstellen klappt nicht (55-mal), schlechter
   Support (40-mal), Grenzen und teurere Stufen nach dem Kauf (37-mal).
3. **Wiederwert vermeidet die meisten dieser Fehler schon vom Bauplan her** (kein Konto, kein Einloggen bei Plattformen,
   eine Preisstufe, Abbuchungstag und Erinnerung vor Testende). Bewiesen ist das am iPhone aber noch nicht.
4. **Wichtigste Änderungen:** Übergabe am iPhone testen; Einfügehilfe Feld für Feld in der Reihenfolge der Plattform;
   „ähnliches Teil“ und eigene Textbausteine; Stapel sichern; sichtbarer Monatszähler; Foto-Hinweis vor der Auswertung;
   willhaben dazu; nie Mängel wegretuschieren.
5. **Weglassen:** alles, was ein Konto, einen eigenen Server oder ein Plattform-Login braucht, US-Plattformen und Dollar,
   eine KI-Preiszahl, Abo-Stufen, Kurzvideos.
6. **Je Bestandteil** (Foto, Einstieg, Angaben, Text, Kategorie, Preis, Teilen, Stapel, nach dem Verkauf, Einnahmen,
   Profil, Bezahlseite) steht in Abschnitt 3a, worin Stärken und Schwächen bestehen (Klarheit, Einfachheit, Tempo,
   Genauigkeit, Umfang, Design, Spaß) und was daraus für Wiederwert folgt.

Grafik zum Ansehen: eigene Seite `wiederwert.html` (im Arbeitsordner von Zugang 2, nicht im Repo).

## 1. Methode, Quellen und Grenzen

| Quelle | Umfang | Abruf |
|---|---|---|
| Video-Recherche 1 (PR 286, `Apps/Wiederwert/docs/video-recherche-1.md` auf Zweig `claude/zugang2-ww-video-1`) | 78 Videos zu Vinted, Kleinanzeigen, eBay, willhaben | 7.12.2026 (schon vorhanden, nur gelesen) |
| **Neue Videos** (Gemini, ein Video je Aufruf) | 38 versucht, **32 ausgewertet**, 6 nicht abspielbar (403) | 7.12.2026 |
| **App-Store-Bewertungen** über die öffentliche Bewertungsliste von Apple | SellRaze USA 500 (20.3.2025 bis 5.12.2026), SellRaze DE 6, Kleinanzeigen DE 500 (1.11. bis 5.12.2026), Vinted DE 500 (26.11. bis 5.12.2026), eBay DE 500 (16.7. bis 5.12.2026) | 7.12.2026 |
| App-Store-Kennzahlen (Apple-Suchschnittstelle, Land DE und US) | Sterne, Zahl der Bewertungen, Fassung | 7.12.2026 |
| Webseiten (über Websuche) | eBay-Mitteilungen, Value Added Resource, mobiflip, GIGA, techbook, t3n, Öko-Test, Trustpilot | 7.12.2026 |
| Vorhandenes Wissen | `SOLL.md`, `APP.md`, `docs/abgleich-leitbild-stand.md`, Marktrunde 12/2026, SellRaze-Inventar (PR 264), `konkurrenz-erfassen/apps/01-wiederwert.md` (cznay1) | gelesen 7.12.2026 |

**Grenzen (bitte mitlesen):**
- Häufigkeiten aus Bewertungen sind **grob**: Stichwort-Zählung über Titel und Text, eine Bewertung kann in mehrere
  Gruppen fallen. Sie zeigen, was oft vorkommt, nicht was geprüft ist.
- Die 500 SellRaze-Bewertungen sind die neuesten aus dem **US-Store** (dort liegt die Masse). Im deutschen Store gibt es
  nur 6 mit Text; ihr Inhalt passt zu den US-Klagen („nur für US“, „ausgeloggt“, Abbuchung nach Test).
- Video-Aussagen stammen von Gemini und sind nicht von Menschen nachgeprüft; viele Videos sind Werbung. Zwei Videos
  waren länger als 20 Minuten (23:26 und 30:01; Länge war vorher nicht abrufbar, YouTube ist aus der Arbeitsumgebung
  gesperrt). Gebühren, Porto und Preise aus Videos sind alt und **nie** Quelle für die App.
- Keine App wurde installiert, kein Konto angelegt, nichts bezahlt. Bildschirme der Konkurrenz sind nur aus Videos
  beschrieben; Farben und Abstände sind nicht gemessen.
- Gemini bekam nur öffentliche Video-Links und eine Frage ohne Personendaten.

## 2. Branchenführer und Konkurrenten

| Rolle | Wer | Warum (Beleg, Abruf 7.12.2026) |
|---|---|---|
| **Branchenführer** (Aufgabe „Foto → Inserat“) | **SellRaze** | Größte App dieser Art: US 4,81 Sterne bei 45.500 Bewertungen, DE 4,70 bei 244 (Apple-Suchschnittstelle). Hat alles, was die Aufgabe ausmacht: Foto, Erkennung, Text, Preis, viele Plattformen, Bestand, Verkäufe. Von Niels am 6.12.2026 als Vorbild bestätigt („SellRaze zu 100 %“). |
| Konkurrent 1 | **Kleinanzeigen** (eigene KI im Inserat) | Größte Plattform in DE: 4,74 bei 4,03 Mio. Bewertungen (DE). KI macht aus Foto und Titel den Text, Kategorie-Vorschlag; Preis per Foto angekündigt (mobiflip 18.11.2025 und 17.11.2026). Gratis. Stärkster direkter Gegner in DE. |
| Konkurrent 2 | **Vinted** (Upload-Hilfen) | Hauptziel für Kleidung: 4,81 bei 1,41 Mio. (DE). Schlägt Kategorie, Farbe, Paketgröße und eine Preisspanne vor (Videos `ZhY1PE-VVvo` 26:13, `nkGuXjcOc20` 07:11, `FiWdagRikTI` 04:08). Kein Inserat aus dem Foto belegt. |
| Konkurrent 3 | **eBay** (KI-Angebot aus Foto) | 4,70 bei 1,09 Mio. (DE). Foto → Titel, Merkmale, Beschreibung, Preis; für Privatverkäufer in DE seit 11/2026 (techbook 12.11.2026). Tests zeigen Lücken (Video `X2Am49vLgro`, Value Added Resource). |
| Am Rand (klein) | VintSnap, YapLens, Vendly, ChatGPT „selbst gemacht“ | VintSnap DE 5,0 bei 3; YapLens nur Werbe-Kurzvideo; ChatGPT-Wege in 8 Videos. Nützlich für Einzelideen, nicht als Maßstab. |

**Warum nicht Kleinanzeigen als Branchenführer?** Kleinanzeigen ist ein Marktplatz, Wiederwert ein Werkzeug **vor** dem
Marktplatz. Für Ablauf und Anordnung des Inserats bleibt Kleinanzeigen das Leitbild (`SOLL.md` Abschnitt 12). Für den
Funktionsumfang einer eigenständigen App ist SellRaze der Maßstab. Beide Sichten stehen unten nebeneinander.

## 3. Vergleichstabelle (Wiederwert mit Code-Beleg)

Zeichen: ● ja · ◐ teilweise · ○ nein · ⊘ bewusst nicht (Konto, Server oder Plattform-Login; Regel Niels 6.12.).
Pfade relativ zu `Apps/Wiederwert/`. „Neue Oberfläche“ = nur mit `NewSurface.isOn` (TestFlight an, App Store aus).

| Nr | Funktion | Wiederwert (Beleg) | SellRaze | Kleinanzeigen | Vinted | eBay |
|---|---|---|---|---|---|---|
| F1 | Foto → Titel und Beschreibung | ● `Sources/Selling.swift:305` (`listing`), `:316` (`safeTitle`) | ● | ● (Foto + Titel) | ○ | ● |
| F2 | Mehrere Fotos | ◐ 3 (Teil, Etikett, Mängel) `Sources/ResultForm.swift:48`; Kern lässt 4 zu | ● | ● bis 20 | ● bis 20 | ● |
| F3 | Kategorie-Vorschlag | ◐ nur Kleinanzeigen und Vinted `Sources/PlatformCategory.swift`, `Sources/Views/PlatformCategoryRow.swift` | ● | ● (oft falsch*) | ● | ● |
| F4 | Marke, Größe, Zustand vorausgefüllt | ● Auswahlzeilen `Sources/FactPick.swift`, `Sources/Views/FactPickRows.swift` | ● | ◐ | ◐ (aus Text) | ● |
| F5 | **Belegpflicht**: ohne Beleg „bitte wählen“ | ● `Sources/FactPick.swift`, Mängel bleiben `Sources/Selling.swift` (`ensuringFlaws`) | ○ | ○ | ○ | ○ |
| F6 | Preisvorschlag | ◐ bewusst nur „grobe Orientierung“ + Link zu verkauften Artikeln `Sources/Selling.swift:7`, `:422` | ● | ◐ angekündigt | ● Spanne | ● |
| F7 | Preisart Festpreis / VB / verschenken | ● `Sources/PriceKind.swift`, `Sources/Views/PriceKindRow.swift` | ○ | ● | ○ | ● |
| F8 | Versand, Paketgröße, „Dir bleiben“ | ● `Sources/Shipping.swift`, `Sources/Views/ShippingSection.swift` | ● (US-Etiketten) | ● | ● | ● |
| F9 | **Ein Teil, mehrere Plattformen** | ● Vinted, Kleinanzeigen, eBay `Sources/Selling.swift:178` | ● (US-lastig) | ○ | ○ | ○ |
| F10 | Direkt veröffentlichen | ⊘ Übergabe: Teilen, Kopieren, Plattform öffnen `Sources/PlatformOpening.swift`, Schritte mit Haken `Sources/Views/StackView.swift:927` | ● (Konto) | ● | ● | ● |
| F11 | Bestand / „meine Inserate“ | ● Stapel `Sources/Views/StackView.swift`, `Sources/StackRowContent.swift`, Filter `Sources/StackFilter.swift` | ● | ● | ● | ● |
| F12 | Nach Verkauf andere Plattformen löschen | ◐ Liste mit Links, von Hand `Sources/SoldElsewhere.swift` | ● (unzuverlässig) | ○ | ○ | ○ |
| F13 | Einnahmen, Einkaufspreis, Gewinn, Zeitraum | ● `Sources/EarningsPeriods.swift`, `Sources/Views/PurchasePriceRow.swift`, `Sources/Views/EarningsPeriodCard.swift` (neue Oberfläche) | ● | ○ | ◐ Geldbörse | ◐ |
| F14 | Antwort-Vorlagen für Käufer | ● 4 Bausteine zum Kopieren `Sources/BuyerReplies.swift` | ◐ angekündigt | ● KI-Antwort | ○ | ○ |
| F15 | Strichcode | ○ | ● | ○ | ○ | ● |
| F16 | Ohne Foto eintippen | ○ (nur `docs/konzept-eintippen-ohne-foto.md`) | ● | ● | ● | ● |
| F17 | **Kein Konto, Bestand nur auf dem iPhone** | ● Kern-Zustimmung, Datenblatt `APP.md`, Test `Tests/DataSheetTests.swift` | ○ | ○ | ○ | ○ |
| F18 | Kostenlos nutzbar | ◐ 3 Teile gratis ohne Ablauf `Sources/Recipe.swift:47`, dann Abo | ◐ Abo nötig | ● | ● | ● |
| F19 | Ehrliche Bezahlseite (eine Stufe, Abbuchungstag, Erinnerung vor Testende, Grenzen genannt) | ● Kern `PaywallView.swift:49`, `:650`; Grenze 25/Tag, 150/Monat `Sources/FairCap.swift:19`, `:21`, Text `paywall.sub.new` | ○ | ● (gratis) | ● (gratis) | ● (gratis) |
| F20 | Vorlage / „ähnliches Teil“ | ○ | ○ (nicht belegt) | ● Vorlage speichern (Videos `RaJGyYHd008`, `wLEJDCZFgTI`) | ○ | ● „Ähnlichen Artikel einstellen“ (`O-7Ws_fXL-E` 01:28) |
| F21 | Deutsche Plattformen, Euro | ● | ◐ (kein Kleinanzeigen; Konto in DE teils nicht möglich, DE-Bewertung 19.10.2026) | ● | ● | ● |
| F22 | Maße, Menge, Foto zuschneiden | ● `Sources/ItemQuantity.swift`, `Sources/PhotoCrop.swift` (neue Oberfläche) | ● | ◐ | ◐ | ● |
| F23 | Stapel sichern / auf neues iPhone | ◐ nur Tabelle (CSV) `Sources/Selling.swift:675` | ● (Konto) | ● (Konto) | ● (Konto) | ● (Konto) |

\* Kategorie falsch: Video `kXEz7T2Kr-k` 04:56, Bewertung Kleinanzeigen DE 3.12.2026.

### Abdeckung als Balken (F1 bis F21, ● = 1, ◐ = ½; nur Grobmaß)

```mermaid
xychart-beta
    title "Abdeckung F1–F21 (Prozent, grob)"
    x-axis ["Wiederwert", "SellRaze", "Kleinanzeigen", "Vinted", "eBay"]
    y-axis "Prozent" 0 --> 100
    bar [69, 69, 67, 52, 74]
```

| App | Abdeckung | Balken |
|---|---|---|
| Wiederwert | 69 % (14,5 von 21) | `█████████████▊      ` |
| SellRaze | 69 % (14,5 von 21) | `█████████████▊      ` |
| Kleinanzeigen | 67 % (14 von 21) | `█████████████▍      ` |
| Vinted | 52 % (11 von 21) | `██████████▍         ` |
| eBay | 74 % (15,5 von 21) | `██████████████▊     ` |

Lesart: Gleich viel ist nicht gleich gut. Wiederwert fehlt vor allem, was ein Konto braucht (bewusst) und Strichcode,
Eintippen ohne Foto, Vorlage. Die Konkurrenz hat dafür keine Belegpflicht, kein „ohne Konto“ und (außer SellRaze) keine
mehreren Plattformen.

## 3a. Stärken und Schwächen je Bestandteil der App (Ergänzung Niels 7.12.)

Jede Stärke (+) und Schwäche (−) ist einem **Bestandteil** zugeordnet und einem festen **Merkmal**:
**Kl** Klarheit im Ablauf / Orientierung · **Ei** Einfachheit der Bedienung · **Te** Tempo / wenige Schritte ·
**Ge** Genauigkeit / Zuverlässigkeit · **Um** Umfang / Anpassbarkeit · **De** Design / Optik · **Sp** Spaß in der
Interaktion (Animation, Rückmeldung, Belohnung).

Belegzahlen: **B a+/b−** = Bewertungen, die Bestandteil und Merkmal zusammen nennen (a mit 4–5 Sternen, b mit 1–2
Sternen; je 500 neueste Bewertungen, Abschnitt 1; Stichwort-Zählung, grob). **V n** = Zahl der Videos (32 neue + 73
Abschnitte aus Video-Recherche 1). **K n** = Zahl der Kategorie-Treffer aus Abschnitt 4. Ohne Zahl = einzelner Beleg.
Vorsicht Vinted: Viele Vinted-Bewertungen im Store loben in Wahrheit einen Verkäufer („schnell geliefert“); die hohe
Zahl bei „Nach dem Verkauf / Tempo“ (B 74+) beschreibt Versand von Ware, nicht die App.

| Bestandteil | SellRaze | Kleinanzeigen | Vinted | eBay | Wiederwert heute |
|---|---|---|---|---|---|
| **Foto / Scan** | +Te Foto → Inserat in wenigen Sekunden, 3–4 Schritte (V 3: `66PgqaoGJQ8` 00:35–00:44, `srXYIhV75Xc`, `KVqX2UhxEwM`); −Ge Erkennung unzuverlässig (B 1+/6−, K 26); −Um Erkennen nur noch mit Abo (B 5, z. B. 8.7., 15.10.2026) | +Um bis 20 Fotos (V 1); −Ge Bilder laden nicht hoch (B 0+/10− „Foto × Fehler“, z. B. 3.12., 29.11.2026) | +Um bis 20 Fotos, Etikett-Foto bei Marken Pflicht (V 2); −Ge versteckt freigestellte Fotos (V 1, `cYPkvg4OodE` 08:12) | +Te Foto → Merkmale in 1–2 s (V 1, Werbung `BKy_dOtbmqc`); −Ge Massen-KI füllt Kategorie, Titel, Preis nicht (V 1, `X2Am49vLgro` 02:45–03:52); −Ei Hochladen nur aus eigener Galerie (B 1) | 3 feste Fotos Teil/Etikett/Mängel (`ResultForm.swift:48`), Zuschneiden (`PhotoCrop.swift`); kein Foto-Hinweis vor der Auswertung |
| **Einstieg** (Fragebogen, Konto) | −Te 8 Fragen inkl. Alter und Geschlecht vor dem Nutzen (V 1, `srXYIhV75Xc` 00:13–00:52); −Ei viele Abo-Pop-ups (B 3, 27.9., 28.9., 27.7.2026); −Ge Anmeldung scheitert (K 21) | −Ei Konto Pflicht; Anmeldung durch Automatik abgelehnt (B 1, 1.11.2026) | −Ei Konto nötig zum Verkaufen (Quelle VZ in `01-wiederwert.md`) | −Ge Anmeldung friert ein, 2FA (B 1, 12.11.2026) | kein Konto; Fragebogen überspringbar; 3 Teile vor der Bezahlseite (Marktrunde Nr. 10) |
| **Marke / Größe / Zustand** | +Te vorausgefüllt (V 2); −Ge Zustand muss ständig korrigiert werden (B 1, 3.12.2026) | −Um Größenmenü ohne Jeansgrößen (V 1, `o0TOh2da29o` 02:02) | +Kl feste Zustands-Liste, Marke Pflicht (V 12 „Pflichtfelder“); −Um Doppelgrößen bei Kinderkleidung fehlen (B 1, 3.12.2026) | +Um viele Merkmale automatisch (V 2, `CZspTLHxnCw` 20:23); −Ge Zustand zu vorsichtig (V 1, 18:50) | Auswahlzeilen mit „bitte wählen“ ohne Beleg (`FactPick.swift`); Maße und Menge (`ItemQuantity.swift`) |
| **Titel / Beschreibung** | +Te Text automatisch (B 4+/5− Tempo); −Ge „mal gut, mal unbrauchbar“ (B 1+/2−, 15.10.2026) | +Te KI-Text spart Zeit (B 1, 1.11.2026); −Ge Titel mind. 10, max. 65 Zeichen (V 1) | −Ei keine KI, alles von Hand oder kopiert (V 3: `cYPkvg4OodE`, `jSm2YoTry3k`, `4XBLxghcpoI`) | −Ge „Worthülsen“, KI nicht abschaltbar (B 14, Forum); −Ge Titel zu lang (V 1, `CZspTLHxnCw` 17:46) | Text je Plattform nur aus belegten Angaben (`Selling.swift:305`, `:316`); Mängel bleiben |
| **Kategorie** | +Te vorausgefüllt (V 1) | −Ge KI ordnet oft falsch ein (V 1 `kXEz7T2Kr-k` 04:56, B 1 3.12.2026) | +Ge Vorschlag aus Foto/Text hilft (V 3: `ZhY1PE-VVvo` 26:13, `FiWdagRikTI` 04:08, `jSm2YoTry3k` 03:14) | −Ge Massen-KI erkennt Kategorie nicht (V 1) | Vorschlag für Kleinanzeigen und Vinted mit „kann anders heißen“ (`PlatformCategory.swift`); eBay fehlt |
| **Preis** | +Te Spanne sofort (V 2); −Ge Schätzung weit daneben (B 4+/11−, K 26; „250 $ gegen 19,99 $“, 4.11.2026) | +Kl Preisart VB / Festpreis klar wählbar (V 3: `ZisXlpizaIs`, `UEmajxgv6b0`, `kXEz7T2Kr-k`); Preis per Foto erst angekündigt | +Kl Spanne aus ähnlichen Artikeln (V 3); −Ge Vorschläge zu niedrig (V 24 „Preisvorschläge“, `jSm2YoTry3k` 03:32); −Ge Preis springt auf 0 (V 1) | −Ei Option „Preisvorschlag“ lässt sich nicht abschalten (B 6, 12/2026) | keine KI-Zahl, grobe Orientierung + Link zu verkauften Artikeln (`Selling.swift:7`, `:422`); Preisart (`PriceKind.swift`) |
| **Vorschau / Teilen an Plattform** | +Sp „mehrere Plattformen auf einmal“ begeistert (B 13+/1− „Spaß“); −Ge Einstellen/Verbinden scheitert (B 4+/12−, K 55); −Te „dauert ewig“ (B 19+/29−) | +Ei Inserieren leicht (B 10+/5−); −Ge Inserat verschwindet nach Bearbeiten, Feld-Fehler (B 1+/8−) | eigenes Formular: +Kl springt zum fehlenden Pflichtfeld (V 1, `VmVO3KvVkV4` 01:50); −Ei Pflichtfehler erst nach Absenden (Design-Kritik PSI) | −Ge Angebote „aktiv“, aber unsichtbar (B 1, 29.11.2026); −Um KI beim Einstellen aufgezwungen (B 14) | Vorschau wie für Käufer (`ListingPreview.swift`), Schritte mit Haken Titel/Text/Foto/Öffnen (`StackView.swift:927`); **am iPhone ungeprüft** |
| **Stapel / Inventar** | +Um Bestandswert, Übersicht (V 2, `G2z-NPHAEYY` 00:57; B 6+/4−) | +Ei Entwürfe/Vorlagen speichern (V 3: `6CraxBCIVio`, `RaJGyYHd008`, `wLEJDCZFgTI`); −Kl „Meine Anzeigen“ unübersichtlich, Datum nur noch in Wochen (B 5+/9−) | −Kl Paketmaße verkaufter Artikel nicht mehr sichtbar (B 1, 29.11.2026) | −Kl unübersichtlich, Live-Verkäufe drängen sich vor (B 0+/14−, „Werbung/Live“ 79) | Stapel als Arbeitsliste mit „brauchen dich“, Filter, Suche, langes Drücken (`StackRowContent.swift`, `StackFilter.swift`) |
| **Nach dem Verkauf** | −Ge Doppelverkauf, Löschen klappt nur halb (K 15, B 2+/11− Genauigkeit) | −Ge Käuferschutz/Betrug, Support (B 38 Betrug, 49 Support) | +Te Etikett automatisch nach Zahlung, QR-Code (V 5: `3i8X5w6y5zQ`, `L2l4BAqWAAU`, `FiWdagRikTI` 16:21); −Ge Streit meist für Käufer, Sperren (B 19 Sperre, V 2) | −Te Geld erst nach Tagen/Wochen (B 2) | Fahrplan je Teil, „Als verkauft“, „dort löschen“-Liste (`SellPlanView.swift`, `SoldElsewhere.swift`) |
| **Einnahmen** | +Um Umsatz, Kennzahlen, Dashboard (V 2: `srXYIhV75Xc` 01:06, `G2z-NPHAEYY` 00:12) | – keine | +Kl Geldbörse „ausstehend / verfügbar“ (V 1, `dLdm3Yt5FNs` 10:08) | – | Einkaufspreis, Gewinn, Zeitraum, Sparziel-Ring, „geschätzt → erzielt“ (`EarningsPeriods.swift`, `PurchasePriceRow.swift`) |
| **Profil / Einstellungen** | −De Dunkel erzwungen, Schrift zu klein (B 1, 13.11.2026) | −Ei KI-Knopf nicht abschaltbar, Glocke ersetzt (B 5); −De dunkelgrün auf schwarz unlesbar (B 1, 4.11.2026) | – | −Ei KI und „Live“ nicht abschaltbar (B 14 + 79) | Zustimmung zurücknehmen, Schalter Preisorientierung/Ladenhüter; „Alle Daten löschen“ (`OtherViews.swift:276`) |
| **Bezahlseite / Abo** | −Ge Abbuchung nach Test, keine Erstattung (K 101); −Kl Grenzen und Stufen erst nach Kauf sichtbar (K 37) | +Ei Inserieren gratis; Extras kosten (V 2, widersprüchliche Preise) | +Ei für Verkäufer gratis (V 31 „Gebühr“) | +Ei gratis für Private | eine Stufe, Abbuchungstag, Erinnerung vor Testende, Grenze 25/150 genannt (Kern `PaywallView.swift:49`, `:650`; `FairCap.swift`) |

**Spaß (Sp):** Bei keinem Konkurrenten ist eine Belohnung oder Animation belegt; Lob für „Spaß“ betrifft bei SellRaze
das Gefühl „alles auf einmal einstellen“ (B 13+) und bei Vinted den schnellen Verkauf. Wiederwert hat schon
Rückmeldungen (`WWMotion.swift`, Haptik bei „Foto sichern“, Erfolgsseite `AfterSharePage.swift`, Sparziel-Ring,
Abzeichen); das ist ein möglicher eigener Vorsprung, aber ungeprüft.

### Folgerungen je Bestandteil für Wiederwert

| Bestandteil | Was der Vergleich zeigt | Folgerung (Merkmal) | Vorschlag (Abschnitt 6) |
|---|---|---|---|
| Foto / Scan | Tempo ist überall Standard; Ärger entsteht bei unzuverlässiger Erkennung und gesperrtem Erkennen | **Ge + Kl:** vor der Auswertung sagen, ob Foto und Etikett taugen; Erkennen nie hinter die Bezahlschranke über die 3 Gratis-Teile hinaus verstecken, ohne es vorher zu sagen | D6, D8 |
| Einstieg | Lange Fragen und Pop-ups ärgern | **Te + Ei:** höchstens die heutigen überspringbaren Fragen, keine Fragen nach Alter/Geschlecht, kein Upgrade-Pop-up | halten |
| Marke / Größe / Zustand | Plattform-Listen sind starr (Jeans, Doppelgrößen); KI-Zustand muss oft korrigiert werden | **Ge + Um:** „bitte wählen“ halten; Größen frei eintippbar (W/L, Doppelgrößen) prüfen | neu, S |
| Titel / Beschreibung | KI-Text spart Zeit, wirkt aber hohl; Zeichengrenzen | **Ge + Kl:** kurz und sachlich, Zeichengrenze je Plattform anzeigen | A3 |
| Kategorie | Vinted gut, Kleinanzeigen/eBay oft falsch | **Ge:** nur Vorschlag, eBay ergänzen erst mit Beleg | V (später) |
| Preis | KI-Zahlen sind der häufigste Genauigkeits-Ärger; Preisart wird geschätzt | **Ge + Kl:** keine KI-Zahl; drei Knöpfe aus dem eigenen Vergleich | A2 |
| Vorschau / Teilen | Größter Ärger beim Branchenführer; größte Freude auch | **Ge + Sp:** Übergabe beweisen; Feld-für-Feld mit Haken, je erledigter Plattform eine kleine Rückmeldung | V1, D1, A1 |
| Stapel / Inventar | Übersicht wird bei allen unübersichtlicher | **Kl:** Arbeitsliste ruhig halten; Datum genau anzeigen; „ähnliches Teil“ | D2, D3 |
| Nach dem Verkauf | Doppelverkauf und Streit | **Ge:** „dort löschen“-Liste sofort beim Eintragen; Mängel-Foto als Beleg behalten | halten, D8 |
| Einnahmen | nur SellRaze stark | **Um + Sp:** behalten (Gewinn, Zeitraum, Ziel-Ring) – hier ist Wiederwert vorn | halten |
| Profil | KI und Extras nicht abschaltbar ärgern bei Plattformen | **Ei + De:** Schalter halten; Hell/Dunkel folgt dem iPhone; „Abo verwalten“ sichtbar | A4, A5 |
| Bezahlseite | Häufigste Klage beim Branchenführer überhaupt | **Kl + Ge:** Abbuchungstag, Erinnerung, Monatszähler, Grenze nie senken | D5, A5 |

## 4. Schwächen des Branchenführers (je öfter, desto wichtiger)

Grundlage: 238 Bewertungen mit 1 bis 3 Sternen unter den 500 neuesten im US-Store (20.3.2025 bis 5.12.2026; davon 167 mit
einem Stern), dazu 6 deutsche Bewertungen und die Videos. Stichwort-Zählung, Mehrfachnennung möglich.

```mermaid
xychart-beta
    title "SellRaze: Klagen in 238 kritischen Bewertungen"
    x-axis ["Abo/Test", "Fehler/langsam", "Verbinden/Einstellen", "Support", "Grenzen/Stufen", "Falsch erkannt", "Login", "Doppelverkauf"]
    y-axis "Anzahl" 0 --> 110
    bar [101, 85, 55, 40, 37, 26, 21, 15]
```

| Rang | Schwäche SellRaze | Häufigkeit | Beispiele (eigene Worte, Datum) | Wer löst es besser | Vorschlag für Wiederwert |
|---|---|---|---|---|---|
| S1 | **Abo-Falle**: Test endet mit Jahresabbuchung, Kündigung im Test trotzdem belastet, keine Erstattung | 101 (42 %); DE 15.4.2025 | „Test, aber voller Betrag abgebucht“ (5.12.2026), Erinnerung vor Testende kam nicht (16.10.2026) | VintSnap, JustSell.it (Guthaben ohne Abo, Marktrunde 3.12.); Wiederwert-Kern (Abbuchungstag, Erinnerung) | **Halten** (F19). Dazu: Weg zum Kündigen im Profil sichtbar machen (Kern hat `manageSubscriptionsSheet`, `CoreSettingsView.swift:42`); Frage an Niels: Einmal-Paket für Gelegenheitsverkäufer |
| S2 | **Abstürze, Einfrieren, langsam** | 85 (36 %); Video `srXYIhV75Xc` 01:13 | „friert ständig ein“ (27.11.2026), „öffnet erst beim zehnten Mal“ (22.10.2026) | Vendoo (Video `SjeZTSaxcR0` 10:25: stabile App) | Kein Server-Abgleich ist schon ein Vorteil. **Messen** statt glauben: Start- und Auswertungszeit am iPhone, künstliche Wartezeit prüfen (`SOLL.md` F12) |
| S3 | **Verbinden mit Plattformen / Einstellen scheitert** | 55 (23 %); DE: „Konto geht nur in den USA“ (19.10.2026) | Vinted-Einstellen nur Fehler (25.9.2026), Fotos unscharf hochgeladen (3.6.2025) | VintSnap, YapLens (kein Passwort, Kopieren je Feld; Marktrunde, Video `B0TL_ql3w0U` 00:26) | **Einfügehilfe Feld für Feld** in der Reihenfolge des Plattform-Formulars (Vinted: Fotos, Titel, Beschreibung, Kategorie, Marke, Größe, Zustand, Farbe, Preis, Paketgröße). Heute nur Titel, Text, Foto, Öffnen (`StackView.swift:927`). Und **Gerätetest W-12** |
| S4 | **Support** antwortet nicht oder nur mit Vorlagen | 40 (17 %) | „Antwort ist nur ein KI-Bot“ (6.8.2026) | Vendoo (schneller Chat, Video `SjeZTSaxcR0` 10:41) | Hilfe-Link halten (`Recipe.swift:60`); kurze Hilfe-Seite in der App zu den drei häufigsten Fragen (Übergabe, Abo, Grenze). Kein eigener Chat (Server) |
| S5 | **Grenzen und Stufen nach dem Kauf** (25 Inserate/Monat, Aufpreis für „Pro“/„Elite“) | 37 (16 %) | Jahresabo, später auf 25 im Monat gedeckelt (29.11.2026, 26.10.2026) | niemand richtig; Kleinanzeigen/Vinted/eBay sind gratis | Grenze 150/Monat steht schon auf der Bezahlseite. **Neu:** Zähler „noch X Auswertungen diesen Monat“ im Profil; Regel: Grenze **nie** nachträglich senken |
| S6 | Falsche Erkennung, falscher Preis, erfundene Angaben | 26 (11 %); Videos `CZspTLHxnCw` 16:02 (falsches Modell), 18:50 (Zustand zu vorsichtig), `X2Am49vLgro` 03:52 (Felder leer) | Vintage-Shirt: Vergleich 250 $, App 19,99 $ (4.11.2026) | Vinted (Spanne aus echten ähnlichen Artikeln) | **Halten**: Belegpflicht (F5) und keine KI-Preiszahl. Link zu verkauften Artikeln bleibt der Preisweg |
| S7 | Ausgeloggt, Anmeldung klappt nicht | 21 (9 %); DE 8.8.2025 | „jeden Monat ausgeloggt“ (12.7.2026) | – | Kein Konto (F17). Im Store-Text als Vorteil nennen |
| S8 | Nach Verkauf nicht überall entfernt → Doppelverkauf | 15 (6 %) | Doppelverkäufe nach 250 Artikeln (15.11.2026) | Vendoo (Verkaufserkennung, `SjeZTSaxcR0` 02:01) – braucht Konto | ⊘ automatisch. Halten: Liste „dort löschen“ (`SoldElsewhere.swift`); Hinweis gleich beim Eintragen des Verkaufs |
| S9 | Plattform-Konto beschädigt oder gesperrt, weniger Reichweite | 6 (3 %); Video `B5BYl5qZUP4` 03:37 (Crosslist-Test: 5 statt 17 Verkäufe, UK) | eBay-Konto gesperrt (18.5.2025), Versandregeln überschrieben (15.7.2026) | Wiederwert selbst (fasst kein Konto an) | Halten und sagen: „Dein Konto bei der Plattform bleibt unberührt“ (Marktrunde Nr. 9) |

**Auch bei den Plattform-KIs (Konkurrenten) oft bestätigt** (deutsche Bewertungen, 7.12.2026):

| Schwäche | Häufigkeit | Bedeutung für Wiederwert |
|---|---|---|
| KI beim Inserieren aufgezwungen, nicht abschaltbar, „Worthülsen“ (eBay) | eBay 14 von 479 kritischen (11/2026 gehäuft), dazu Forum „KI-Text-Assistent schadet mehr als er nützt“ (Marktrunde) | Text kurz und sachlich halten; Nutzer bestätigt jede Angabe (F5). Vorschlag A3: Textstil „kurz und sachlich“ als Standard |
| KI-Knopf nicht abschaltbar, KI ordnet Kategorie falsch (Kleinanzeigen) | 5 von 284 kritischen | Kategorie nur als Vorschlag mit „kann bei der Plattform anders heißen“ (schon so) |
| Automatische Sperren und Löschungen (Kleinanzeigen 63 von 284, Vinted 19 von 116, eBay 18 von 479) | häufig | nichts zu bauen; nie versprechen, dass die Plattform nicht sperrt |
| KI-geschönte Fotos anderer Verkäufer (Vinted 5 von 116, NL-Fernsehbericht `N8sLlWbWYHw` 01:43) | mittel, steigend | **Nie** Mängel wegretuschieren; Fotostudio ändert nur Licht und Hintergrund, Mängel-Foto bleibt Original |
| Vinted versteckt Fotos mit weißem, freigestelltem Hintergrund als vermutete Fremdfotos | 1 Video (`cYPkvg4OodE` 08:12) – einmal gesehen | Hinweis beim Freistellen für Vinted; nicht als gesichert behandeln |

## 5. Gemeinsame Stärken leicht anders umsetzen (ein Konzept)

Leitgedanke von Wiederwert bleibt: **„Abhaken statt Glauben, ein Stapel für mehrere Plattformen, nichts verlässt das
iPhone außer der Auswertung.“** Was mehrere Konkurrenten haben, bekommt Wiederwert in dieser Sprache, nicht als Kopie.

| Stärke, die mehrere haben | Wer | Wiederwert macht es so (anders, aber passend) |
|---|---|---|
| Foto → fertiges Inserat in Sekunden | alle vier | Gleich schnell, aber jede Angabe mit Haken oder „bitte wählen“; Ergebnis als Formular von oben nach unten (Leitbild Kleinanzeigen, schon gebaut) |
| Preisvorschlag als Zahl | SellRaze, eBay, Vinted, YapLens, VintSnap | **Keine KI-Zahl.** Stattdessen drei Knöpfe aus **dem eigenen** Vergleichspreis: „schnell weg“ (−10 %), „fair“ (gleich), „geduldig“ (+10 %), gerundet; Preisart VB bleibt wählbar. Kein neuer Datenfluss |
| Mehrere Plattformen auf einmal | SellRaze, Crosslist, Vendoo, YapLens | Kein Einstellen per Login. Eine **Übergabe-Liste je Teil** mit Haken je Plattform („Vinted erledigt, Kleinanzeigen offen“) – das gleiche Abhaken wie bei den Angaben |
| Vorlagen / Entwürfe wiederverwenden | Kleinanzeigen, Vendoo, eBay | **„Ähnliches Teil“** (Angaben ohne Fotos übernehmen) und **„Meine Sätze“** (z. B. Privatverkauf ohne Rücknahme, Nichtraucherhaushalt) – nur lokal |
| Bestand mit Wert | SellRaze, Vendoo, AI Listing Assistant | Stapel als Arbeitsliste („2 Teile brauchen dich“), Summe nur aus **bestätigten** Preisen (schon gebaut) |
| Aussehen | SellRaze dunkel mit Blau (Videos `66PgqaoGJQ8`, `srXYIhV75Xc`); Vendoo weiß/pink; eBay weiß/blau | Hell, eigenes Violett, ruhige Karten mit viel Weißraum, eine große Zahl oben (Cal-AI-Stil wie GainPlate). Dunkel nur, wenn das iPhone dunkel ist (Klage über erzwungenes Dunkel bei SellRaze, 13.11.2026) |
| Hauptknopf Mitte unten | Vinted, Vendoo, eBay | Bleibt (Mittelknopf „Fotografieren“, `Views/RootView.swift:38`); eigene Form als Kapsel, kein „+“ wie bei Vinted |
| Kurzer Ablauf (3–5 Schritte) | SellRaze (Video `66PgqaoGJQ8` 00:35–00:44), YapLens, Kleinanzeigen | Schneller Weg 5 + 1 Tipper (mit Vorschau). Ziel: nicht mehr Tipper; neue Schritte nur, wenn sie einen Tipper an anderer Stelle sparen |

## 6. Liste: vervollständigen, dazunehmen, weglassen, anders machen

Aufwand: **S** bis 1 Paket ohne Kern · **M** mehrere Dateien oder ein Wunsch an Zugang 1 (Kern/Vermittler) · **L** neue
Datenquelle oder Entscheidung von Niels. Regeln: Nutzerdaten nur lokal; nur-US-Funktionen raus (Niels 6.12.); Konto- und
Server-Funktionen bleiben ausgenommen; ehrliche Bezahlseite.

### 6.1 Vervollständigen (angefangen, Beweis fehlt)

| Nr | Was | Gegen welche Schwäche | Aufwand |
|---|---|---|---|
| V1 | **Gerätetest Übergabe W-12** (Vinted, Kleinanzeigen, eBay; Text und Foto kommen an, nichts vom vorigen Teil) | S3 (23 %), Marktrunde Nr. 3 | S (Niels, 1–2 Std.) |
| V2 | Leistung messen: Start, Zeit bis zum Ergebnis, keine künstliche Wartezeit | S2 (36 %) | S |
| V3 | Abfang-Test Datenblatt am neuen Stand laufen lassen | Vertrauen, F17 | S |
| V4 | Gültiger verdeckter Lauf am Einreich-Stand (0 Sperrfehler) | S6 (11 %), eBay-„Worthülsen“ | M |
| V5 | Strichcode für Bücher, Spiele, Technik (SellRaze-Lücke L2) | F15 | M (Kern) |
| V6 | Eintippen ohne Foto (L3, Konzept liegt vor) | F16 | M (Vermittler) |

### 6.2 Dazunehmen

| Nr | Was | Vorbild / Grund | Aufwand |
|---|---|---|---|
| D1 | **Einfügehilfe Feld für Feld** je Plattform in deren Formular-Reihenfolge, jedes Feld mit Haken | VintSnap/YapLens; S3 | S–M |
| D2 | **„Ähnliches Teil“**: Angaben eines Teils als Start für das nächste | Kleinanzeigen-Vorlage, eBay „Ähnlichen Artikel“ | S |
| D3 | **„Meine Sätze“**: eigene feste Textbausteine (Privatverkauf, Nichtraucher, Tiere) | Video-Recherche 1 B9 (4 Videos) | S |
| D4 | **Stapel sichern und wiederherstellen** als Datei (Dateien-App/Teilen-Menü), ohne Server | `SOLL.md` F8, Flippr-Klage (Marktrunde Nr. 7) | M |
| D5 | **Monatszähler** im Profil („noch 120 von 150“) und Regel „Grenze nie nachträglich senken“ | S5 (16 %) | S |
| D6 | **Foto-Hinweis vor der Auswertung** (zu dunkel, Etikett unscharf), auf dem iPhone geprüft | VintSnap „Qualitätsprüfung je Foto“; Video-Recherche 1 B2 (22 von 73) | M (Kern-Kamera) |
| D7 | **willhaben (AT)** als vierte Plattform (Konzept `docs/willhaben-konzept.md`) | DACH; SellRaze hat viele Plattformen, wir die richtigen | M |
| D8 | **Foto-Ehrlichkeit**: Mängel-Foto nie bearbeiten; Hinweis beim Freistellen für Vinted | Vinted-Klagen über KI-Fotos (5), NL-Bericht, `cYPkvg4OodE` 08:12 | S |

### 6.3 Weglassen (und warum)

| Was | Wer hat es | Grund |
|---|---|---|
| Direkt einstellen mit Plattform-Login, Konten verbinden, Import, Massen-Ändern | SellRaze, Vendoo, Crosslist | Konto/Login (ausgenommen); 23 % der SellRaze-Klagen kommen genau daher; Crosslist-Test: weniger Verkäufe (`B5BYl5qZUP4`) |
| Automatisch überall löschen, Versandetikett, Abholung | SellRaze, Vendoo | Konto/Server (ausgenommen); bei SellRaze unzuverlässig (S8) |
| US-Plattformen (Poshmark, Mercari, Depop, GOAT, Whatnot), USPS, Dollar, Zoll/Pfund | SellRaze, Vendoo, ListAgent | nur US sinnvoll (Niels 6.12.) |
| KI-Preis als Zahl | alle | eigene Messung 6 von 20; S6; Klagen über zu niedrige Plattform-Preise (`jSm2YoTry3k` 03:32) |
| Abo-Stufen, Wochenabo, Pop-ups zum Upgrade | SellRaze (S1, S5), Vendoo (5 Stufen) | ehrliche Bezahlseite |
| Kurzvideo-Feed, TikTok-Skript | SellRaze (Feed beklagt), YapLens | lenkt ab, kein Verkaufsnutzen |
| KI-Tragebilder, „gereinigte“ Fotos | ChatGPT-Wege, Vinted-Verkäufer | täuscht Käufer, Sperrgefahr (NL-Bericht) |
| Browser-Agent, der selbst inseriert | ChatGPT-/Claude-Wege (5 Kurzvideos) | Plattform-Regeln, Login, Wartezeit bis 8 Min. (`4XBLxghcpoI` 00:30) |
| Nachrichten aller Plattformen an einer Stelle | SellRaze (angekündigt) | Konto (ausgenommen); Antwort-Bausteine bleiben |

### 6.4 Anders machen

| Nr | Heute | Neu | Aufwand |
|---|---|---|---|
| A1 | Übergabe-Schritte je Plattform einzeln am Teil | Eine Übergabe-Liste je Teil mit Haken je Plattform und je Feld (zusammen mit D1) | M |
| A2 | Preis: Orientierung oder eigener Wert | Drei Knöpfe aus dem eigenen Vergleichspreis (schnell / fair / geduldig) | S |
| A3 | Ein Textstil | Standard „kurz und sachlich“ (Stichpunkte aus Belegen), wahlweise Fließtext; nie Füllsätze | S–M (Rezept, Zugang 1) |
| A4 | Gestaltung „nahe Fassung“ | Stufe 2 nach Inventar PR 264 Abschnitt 5: hell, Violett, Karten mit Schatten, Kapsel-Knopf, eine große Zahl; Dunkel nur nach Systemeinstellung | M (nach Ja von Niels) |
| A5 | Kündigen nur über die Apple-Einstellungen bekannt | „Abo verwalten“ sichtbar im Profil und auf der Testende-Erinnerung | S (Kern prüfen) |

## 7. Die 8 wichtigsten Änderungsvorschläge (Reihenfolge = Nutzen)

1. **V1 Gerätetest Übergabe** (S): trifft die drittgrößte SellRaze-Klage und ist der wichtigste offene Beweis.
2. **D1 + A1 Einfügehilfe Feld für Feld mit Haken je Plattform** (M): unser Ersatz für „direkt einstellen“, ohne Login.
3. **D5 Monatszähler und „Grenze nie senken“** (S): gegen S5 (16 %) und S1 (42 %).
4. **A5 Abo verwalten sichtbar** (S): gegen S1, die häufigste Klage überhaupt.
5. **D2 „Ähnliches Teil“ + D3 „Meine Sätze“** (S): Vorlagen wie Kleinanzeigen/eBay, nur lokal.
6. **D4 Stapel sichern** (M): ohne Konto gegen Datenverlust.
7. **A2 Drei Preis-Knöpfe aus eigenem Vergleich** (S): Antwort auf „alle haben Preisvorschlag“ ohne KI-Zahl.
8. **D7 willhaben (AT)** (M) und **D8 Foto-Ehrlichkeit** (S): DACH vollständig, Vertrauen.

Danach: V5 Strichcode, V6 Eintippen ohne Foto, D6 Foto-Hinweis, A3 Textstil, A4 Gestaltung Stufe 2.

## 8. Soll-Konzept-Entwurf (Vorschlag, ersetzt `SOLL.md` erst nach Ja von Niels)

**Anspruch (ein Satz):** Für Privatleute in Deutschland und Österreich, die gebrauchte Teile auf mehreren Plattformen
verkaufen: aus einem Foto ein geprüfter Inseratsentwurf für Vinted, Kleinanzeigen, eBay und willhaben, Feld für Feld
abgehakt und ohne Konto, mit einer Arbeitsliste für viele Teile.

**Maßstab:** SellRaze für den Funktionsumfang (ohne Konto/Server/US), Kleinanzeigen für Ablauf und Anordnung des
Inserats, Vinted für die Felder bei Kleidung.

| Teil | Inhalt | Stand |
|---|---|---|
| **Pflicht** | Einreich-Stand W-1 bis W-14 (`SOLL.md` Abschnitt 5) + V1 Gerätetest + V2 Leistung + V3 Abfang-Test + V4 verdeckter Lauf | im Code fertig, Beweise offen |
| **Vorsprung 1** | Mehrere Plattformen aus einem Stapel, mit Übergabe-Liste und Einfügehilfe Feld für Feld (F9, D1, A1) | F9 gebaut; D1/A1 neu |
| **Vorsprung 2** | Abhaken statt Glauben: Belegpflicht, kurze sachliche Texte, Mängel bleiben, Fotos ehrlich (F5, A3, D8) | F5 gebaut; A3/D8 neu |
| **Vorsprung 3** | Ehrliches Geld: eine Stufe, Abbuchungstag, Erinnerung, Monatszähler, Grenze nie senken, Abo verwalten sichtbar; „Dir bleiben“, Einkaufspreis, Gewinn (F19, D5, A5, F13) | F19/F13 gebaut; D5/A5 neu |
| **Vorsprung 4** | Kein Konto, nichts beim Plattform-Konto anfassen, Stapel als Datei sichern (F17, D4) | F17 gebaut; D4 neu |
| **Zusatz (Update)** | Ähnliches Teil, Meine Sätze, drei Preis-Knöpfe, willhaben, Strichcode, Eintippen ohne Foto, Foto-Hinweis | neu |
| **Weglassen** | Abschnitt 6.3 | – |
| **Gestaltung** | Stufe 2 hell/Violett/Karten (A4), nach Ja von Niels | offen |
| **Messgrößen** | 0 Sperrfehler im verdeckten Lauf; Übergabe kommt bei allen Plattformen an; Tipper zweites Teil ≤ 6 + 1; Zeit bis Ergebnis gemessen | offen |

**Offene Fragen an Niels:** (1) Einmal-Paket für Gelegenheitsverkäufer zusätzlich zum Abo? (2) willhaben jetzt oder
später? (3) Gestaltung Stufe 2 freigeben? (4) Drei Preis-Knöpfe aus eigenem Vergleich: passt das zu „kein Preisurteil“?

## 9. Neue Videos dieser Runde (32 ausgewertet)

Minuten gelten für das jeweilige Video (ein Video je Aufruf). Inhalt in eigenen Worten.

| Video | Länge, Markt | Thema | Wichtigster Befund |
|---|---|---|---|
| [66PgqaoGJQ8](https://www.youtube.com/watch?v=66PgqaoGJQ8) | 00:48, US | SellRaze Werbung | Foto → Titel, Marke, Zustand, Maße, Preis; Plattformen wählen; ca. 3–4 Schritte; dunkel/blau |
| [srXYIhV75Xc](https://www.youtube.com/watch?v=srXYIhV75Xc) | 02:28, US | SellRaze Bewertung | 8 Fragebogen-Schritte; Klagen über Abstürze und Verbindungsfehler (01:13–01:24) |
| [G2z-NPHAEYY](https://www.youtube.com/watch?v=G2z-NPHAEYY) | 01:10, US | SellRaze Überblick | Dashboard, Strichcode, Nachrichten, Bestandswert (nur Store-Bilder) |
| [KVqX2UhxEwM](https://www.youtube.com/watch?v=KVqX2UhxEwM) | 01:03, US | SellRaze Anleitung | Reiter Auflisten/Verwalten/Beobachten/Versand; USPS-Etiketten (nur US) |
| [X2Am49vLgro](https://www.youtube.com/watch?v=X2Am49vLgro) | 23:26, US | eBay Massen-KI aus Fotos | Kategorie nicht erkannt (02:45), Einstellen scheitert (03:36), Titel/Preis leer (03:52); Note „D“ (18:25) |
| [BKy_dOtbmqc](https://www.youtube.com/watch?v=BKy_dOtbmqc) | 00:40, US | eBay Werbung | Foto → Titel, Merkmale, Text in ca. 5 Schritten |
| [gxLBeIGkCZU](https://www.youtube.com/watch?v=gxLBeIGkCZU) | 02:22, US | 3Dsellers (eBay) | Stapel aus Fotos, < 30 s für 3 Teile; Werbung |
| [68kpegKzThY](https://www.youtube.com/watch?v=68kpegKzThY) | 00:20, DE | Browser-Erweiterung für Kleinanzeigen | Foto + Stichwort → Formular inkl. Preis „VB“; Guthaben |
| [6CraxBCIVio](https://www.youtube.com/watch?v=6CraxBCIVio) | 00:35, DE | Erweiterung: Entwurf speichern | Inventar von Entwürfen, Formular per Klick neu befüllt |
| [ZisXlpizaIs](https://www.youtube.com/watch?v=ZisXlpizaIs) | 00:43, DE | Kleinanzeigen Preistyp | VB ↔ Festpreis als Auswahlblatt unten |
| [J2Zslfy91fE](https://www.youtube.com/watch?v=J2Zslfy91fE) | 00:36, DE | Browser-KI füllt Kleinanzeigen | bezahltes Konto nötig, Beta, nachprüfen nötig |
| [ohCvzxtJW7Y](https://www.youtube.com/watch?v=ohCvzxtJW7Y) | 00:50, DE | ChatGPT-Ordner mit Fotos | Fotos → Entwürfe mit Preis; nur Konzept-Grafik |
| [tMDDI14hksw](https://www.youtube.com/watch?v=tMDDI14hksw) | 01:18, DE | ChatGPT verkauft | Login/Captcha-Probleme ausgeblendet (01:00) |
| [pdjoKlD4t7E](https://www.youtube.com/watch?v=pdjoKlD4t7E) | 01:07, DE | ChatGPT auf Kleinanzeigen | auch Verhandeln automatisch (00:56) |
| [4XBLxghcpoI](https://www.youtube.com/watch?v=4XBLxghcpoI) | 00:44, DE | ChatGPT füllt Vinted | fast 8 Min. für 2 Teile (00:30), Browser-Rechte nötig |
| [cYPkvg4OodE](https://www.youtube.com/watch?v=cYPkvg4OodE) | 09:32, US | ChatGPT + Vinted | Marke falsch (06:20); Vinted versteckt Freisteller-Fotos (08:12) |
| [jSm2YoTry3k](https://www.youtube.com/watch?v=jSm2YoTry3k) | 04:35, UK | ChatGPT + Vinted | 9 Schritte, Kopieren zwischen Apps (02:45); Vinted-Preis zu niedrig (03:32) |
| [-7com_Rpj2I](https://www.youtube.com/watch?v=-7com_Rpj2I) | 01:03, EU | Gespräch über Vinted-KI | nur mündlich: Übersetzung, Foto → Felder; nichts gezeigt |
| [lbtmmaYuDS4](https://www.youtube.com/watch?v=lbtmmaYuDS4) | 00:17 | Werbung unbenannte App | nichts belegt |
| [B0TL_ql3w0U](https://www.youtube.com/watch?v=B0TL_ql3w0U) | 00:41, UK | YapLens | Reiter je Plattform, Kopieren je Feld, Spanne in £; dunkel/gelb |
| [N8sLlWbWYHw](https://www.youtube.com/watch?v=N8sLlWbWYHw) | 03:16, NL | TV-Bericht KI-Fotos | geschönte Fotos täuschen, Sperrgefahr (01:43–02:42) |
| [u39mWoKcL78](https://www.youtube.com/watch?v=u39mWoKcL78) | 10:18, US | Vendoo | Vorlagen je Kategorie (02:38), vieles nur am PC (07:10) |
| [SjeZTSaxcR0](https://www.youtube.com/watch?v=SjeZTSaxcR0) | 11:53, US | Vendoo nach 1 Jahr | Verkaufserkennung (02:01); 5 Monatsstufen 8,99–69,99 $ |
| [B5BYl5qZUP4](https://www.youtube.com/watch?v=B5BYl5qZUP4) | 05:22, UK | Crosslist-Test | mit Werkzeug 5, von Hand 17 Verkäufe bei je 70 Teilen (03:37) |
| [2QYislegn7w](https://www.youtube.com/watch?v=2QYislegn7w) | 05:50, US | Underpriced | Scan-Pakete, KI-Fehler möglich (04:15) |
| [CZspTLHxnCw](https://www.youtube.com/watch?v=CZspTLHxnCw) | 30:01, UK | ListAgent (eBay) | falsches Modell (16:02), Preis bei Nischen ungenau (16:18), Titel zu lang (17:46) |
| [9E5kSqKnBcs](https://www.youtube.com/watch?v=9E5kSqKnBcs) | 01:43, US | Gespräch KI-Inserate | Zeitersparnis lohnt auch Billigware; nichts gezeigt |
| [1hLhP1g6Rv0](https://www.youtube.com/watch?v=1hLhP1g6Rv0) | 03:44, US | Vinted-Kritik | Support schwach, Betrug bei Nichtzustellung |
| [w_E5jIgmYho](https://www.youtube.com/watch?v=w_E5jIgmYho) | 03:49, EU | Vinted-Kritik | Automaten entscheiden starr, Verkäufer tragen Beweislast (01:43–02:40) |
| [e-Nirgh9LKQ](https://www.youtube.com/watch?v=e-Nirgh9LKQ) | 08:00, UK | Vinted-Gebühr? | Support widersprüchlich (01:03 / 02:19); unbestätigt |
| [PEGsL3M95Qw](https://www.youtube.com/watch?v=PEGsL3M95Qw) | 00:44, DE | Portale für Kleidung | Ankauf zahlt wenig, Einzelverkauf heißt Verhandeln |
| [FiWdagRikTI](https://www.youtube.com/watch?v=FiWdagRikTI) | 17:45, DE | Zadaa gegen Vinted (ca. 2020/21) | Vinted: Preis- und Kategoriehinweise (04:08); Zadaa: höchstens 4 Fotos, starre Pflichtfelder |

Nicht abspielbar (403): `jeTub3lijuU`, `KIGeuedEptk`, `MZcTj3LWT-4`, `UbteobZxsV4`, `Go4gJYn2F5A`, `LCwDy_OqJHU`.

**Verbrauch Gemini:** 866.631 Eingabe-Tokens und 18.178 Ausgabe-Tokens (32 erfolgreiche Aufrufe; die 6 abgelehnten
zählten nichts). Bei 1,50 USD je Mio. Eingabe-Tokens (unbestätigt) etwa 1,30 USD. Zwei lange Videos (23:26, 30:01)
kosteten allein 292.710 Tokens (34 %).

## 10. Weitere Quellen (Abruf 7.12.2026)

- Apple-Bewertungslisten (öffentlich): SellRaze US/DE `id6455042085`, Kleinanzeigen DE `id382596778`, Vinted DE
  `id632064380`, eBay DE `id282614216`, VintSnap DE `id6761385561`; Kennzahlen über die Apple-Suchschnittstelle.
- eBay: [Magical Listing (eBay Innovation)](https://innovation.ebayinc.com/tech/features/magical-listing-tool-harnesses-the-power-of-ai-to-make-selling-on-ebay-faster-easier-and-more-accurate/),
  [Value Added Resource, Test](https://valueaddedresource.net/ebay-magical-listing-ai), [Value Added Resource, Massen-KI](https://valueaddedresource.net/ebay-expands-ai-bulk-listing-categories),
  [Digital Commerce 360, 11.11.2026](https://www.digitalcommerce360.com/2026/11/11/ebay-visual-identification-magical-listing-tool/), [techbook, 12.11.2026](https://www.techbook.de/shop-pay/shops-marktplaetze/ebay-angebot-ki-foto).
- Kleinanzeigen: [mobiflip 18.11.2025](https://www.mobiflip.de/?p=471571), [mobiflip 17.11.2026](https://www.mobiflip.de/?p=495467), [GIGA](https://www.giga.de/tech/neue-funktion-bei-kleinanzeigen-nimmt-euch-die-laestigste-arbeit-ab--01M896WYYQGVVDZ1CCPPF7WMKB), [Händlerbund](https://ohn.haendlerbund.de/themen/marktplaetze/kleinanzeigen-leicht-inserieren-ki).
- Vinted und KI-Fotos: [Öko-Test](https://www.oekotest.de/freizeit-technik/ki-bilder-auf-vinted-co-sind-ki-tragebilder-erlaubt_601462_1.html), [mobiflip 5.8.2025](https://www.mobiflip.de/ki-auswertung-bei-vinted-nutzerinhalte-werden-trainingsmaterial/).
- SellRaze: [Trustpilot](https://nz.trustpilot.com/review/sellraze.com) (eine Bewertung, 3,2), [Y Combinator](https://www.ycombinator.com/companies/sellraze), App Store US/DE.
