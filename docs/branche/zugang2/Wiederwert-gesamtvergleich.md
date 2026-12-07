# Wiederwert im großen Wettbewerbsvergleich: 21 Anbieter, Funktionen, Schritte, Lücken, Soll-Konzept

Stand: 7.12.2026. Auftraggeber: Inhaber. Das ist eine Einordnung und keine Rechtsberatung.

**Grundlage.** Die Datei baut auf vier Vorarbeiten auf und wiederholt sie nicht: `recherche.md` [R1], `recherche-teil2.md` [R2], `vertiefung.md` [R3], `clasify-recht.md` [R4]. Dazu kommen der Konkurrenzvergleich im Repo `Apps/Wiederwert/docs/konkurrenz-vergleich.md` [KV] (500 SellRaze-Bewertungen, 32 Videos) sowie `APP.md` [APP] und `SOLL.md` [SOLL] vom Zweig `claude/project-thread-e4wcma` (Stand `1ccc77fe`, nur gelesen).

**Neu in dieser Runde:**
- Apple-Kennzahlen für 40 Apps über die öffentliche Such- und Abfrage-Schnittstelle [Q1].
- 9 App-Store-Seiten mit In-App-Preisen, Datenschutz-Angaben und sichtbaren Bewertungen [Q2–Q10].
- 22 Web-Suchen.
- 10 Videos über Gemini, davon 9 ausgewertet und 1 abgelehnt (Fehler 403).
- Nachtrag des Inhabers: Bildschirmfoto der neuen clasify-App [N1].

**Grenzen.**
- Direkt abrufbar war nur apps.apple.com. Nicht erreichbar waren play.google.com, kleidio.com, nifty.ai, vintagelab.org, futurezone.at und chrome-stats.com. Für diese Anbieter gibt es nur Suchauszüge.
- Viele Preisangaben stammen von Konkurrenz-Blogs und widersprechen sich. Sie sind mit **[unsicher]** markiert.
- Keine App wurde installiert, nichts wurde gekauft.
- Was die Videos zeigen, beschreibt Gemini. Ein Mensch hat es nicht nachgeprüft.
- Bewertungen auf der Store-Seite sind Einzelstimmen und keine Statistik. Die Statistik mit Zählungen steht in [KV] Abschnitt 4.

---

## 0. Kurz für den Inhaber

1. **Die härtesten Gegner in DACH sind (1) die Börsen selbst und (2) neue kleine iPhone-Apps.**
   - Die Börsen sind gratis, die KI ist eingebaut, und das Inserat landet ohne Umweg in der Börse. Kleinanzeigen erstellt Anzeigen per Foto, eBay seit 11/2026 ebenfalls ("Kamera zuerst").
   - Die kleinen Apps machen fast dasselbe wie Wiederwert: **FlipFast**, **Vendly** und **Listed AI**. Alle drei sind deutschsprachig, haben eine Kopierhilfe und Preisvorschläge, zwei davon auch Inventar und Gewinn.
   - **clasify** hat seit Kurzem eine eigene App: Android im Play Store, iPhone als TestFlight-Beta. Sie stellt nach eigener Aussage selbst bei Kleinanzeigen ein. Das gilt aber nur mit einem gewerblichen PRO-Konto [R4][N1].
2. **Wo Wiederwert vorne liegt:**
   - kein Konto, Bestand nur auf dem iPhone, belegt durch einen Test;
   - Belegpflicht: Es wird nichts erfunden, und Mängel bleiben im Text;
   - ehrlichste Bezahlseite im Feld;
   - "Dir bleiben" nach Gebühren und DHL-Porto;
   - Fahrplan je Teil, Liste "dort löschen" und Einnahmen mit Gewinn.

   Diese Mischung hat kein anderer Anbieter.
3. **Wo Wiederwert hinten liegt:**
   - Abdeckung: nur DE und nur 3 Börsen. willhaben, Ricardo und tutti fehlen.
   - Höchstens 3 Fotos (andere 4–25).
   - Es fehlt ein Preisvorschlag mit Knöpfen. Die "drei Preisknöpfe" sind im Code **nicht** gebaut: Heute gibt es Orientierung, eigenen Preis, "wie letzter Verkauf" und "ohne Preis".
   - Die Einfügehilfe arbeitet nur mit Titel, Text und Foto, nicht Feld für Feld.
   - Es fehlen mehrere Teile auf einmal, Textbausteine, Strichcode, Eintippen ohne Foto und eine Sicherung.
   - Die Übergabe ist am echten iPhone nicht bewiesen (W-12 leer).
   - Die App ist noch nicht im App Store.
4. **Größte Hebel (Abschnitt 4):**
   - Einstell-Assistent Feld für Feld in den Wörtern der Börse;
   - willhaben, Ricardo und tutti als Assistent;
   - drei Preisknöpfe aus dem eigenen Vergleich;
   - Textbausteine und "ähnliches Teil";
   - Stapel-Erfassung mit mehreren Teilen;
   - sichtbarer Monatszähler und "Abo verwalten";
   - eBay per offizieller Schnittstelle, aber erst nach der Firmengründung.

---

## 1. Grobübersicht

### 1.1 Wer ist im Vergleich

| Gruppe | Anbieter | Herkunft | Art | Belegquelle |
|---|---|---|---|---|
| DACH, hart | **clasify** | Dresden (Clasify GmbH, HRB 46204) | App (Android, iOS-Beta), Web, Shopify-App | [R4 A.1][N1][Q11] |
| | **Kleidio** | DE (Umfeld VintageLab) | Web, Windows, Chrome-/Edge-Erweiterung | [R3 A6][Q12] |
| | **Listed AI** | Paris (Hersteller WIL7/Boissier), auf Deutsch | iOS, Android | [Q4][R3 A1] |
| | **FlipFast** (neu gefunden) | PL/UK, auf Deutsch | iOS | [Q2] |
| | **Vendly** (neu) | FR, auf Deutsch | iOS | [Q3] |
| | **Kleinanzeigen-Enhanced** | Dresden (gleiche Firma wie clasify) | Chrome-Erweiterung | [R2][R4 A.1] |
| | **VintSnap / Vintly** | PL / (unbekannt), nur Vinted | iOS | [R3 A3][Q10] |
| Börsen als Referenz | **Kleinanzeigen-KI** | DE | in der Börsen-App | [R3 A9–A11][V9] |
| | **eBay "Kamera zuerst" / Magical Listing** | US/DE | in der Börsen-App | [R3 A12][V8] |
| | **Vinted** | LT | Börsen-App; Foto-KI **nicht** gefunden | [R3 A13][S1] |
| International | **SellRaze** | US | iOS, Android, Chrome | [Q6][KV][R2] |
| | **Vendoo** | US | iOS, Web, Chrome | [Q7][V2] |
| | **List Perfectly** | US | Web, Chrome, mobiles Web | [V6] |
| | **Crosslist** | UK/US | Web, iOS, Chrome | [Q8][V3] |
| | **Closo** | US | Web, Chrome | [V4][S5] |
| | **Flyp** | US | Web, Chrome | [V5][S6] |
| | **Nifty** | US | Web, Chrome, Cloud | [S7][R3 D7] |
| | **Hero** ("Hero Stuff") | US | iOS, Web | [Q5][V1] |
| | **"Reeva"** | – | **nicht auffindbar**: weder App Store noch Web [Q1][S8]. Hero ersetzt ihn als starke Foto-zu-Inserat-App | – |
| Eigen | **Wiederwert** | DE | iOS (TestFlight) | [APP][SOLL] |

### 1.2 Anbieter × Hauptfunktionen

Zeichen: ● ja · ◐ teilweise · ○ nein · ⊘ bewusst nicht · ? unbelegt. "Übergabe" bedeutet: **API** = offizielle Schnittstelle, **Erw** = Browser-Erweiterung oder Fernsteuerung, **Login** = Anmeldung bei der Börse in einem Fenster der App, **Kop** = kopieren und Börse öffnen.

| Funktion | Wiederwert | clasify | Kleidio | Listed AI | FlipFast | Vendly | Kleinanz.-KI | eBay-KI | SellRaze | Vendoo | List Perf. | Crosslist | Closo | Flyp | Nifty | Hero |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| Foto in der App | ● 1–3 | ● bis 10 [N1] | ● (Web) | ● 2–4 | ● 4, Pro 6 | ● | ● bis 20 | ● (9 in [V8]) | ● | ● bis 25 [V2 08:01] | ◐ mobiles Web | ◐ Web | ○ Import [V4] | ○ Import [V5] | ? | ● |
| Hintergrund/Fotostudio | ● freistellen | ● Zauberstab [N1] | ? | ● | ● Licht, Falten, Kulisse | ● | ○ | ○ | ? | ● PhotoRoom | ● (Pro) | ● | ? | ● | ? | ● + virtuelle Models |
| KI erkennt Teil/Marke/Zustand | ● mit Belegregel | ● | ● | ● | ● | ● | ● (1. Foto, Titel) | ● | ● | ○ (im Video von Hand [V2]) | ○ | ● | ? | ○ | ● Smart Credits | ● |
| Text je Börse | ● 3 Fassungen | ? | ● | ◐ | ◐ | ● 3 Fassungen | – | – | ● | ◐ Formular je Börse | ◐ | ● | ? | ◐ | ● | ● |
| Preisvorschlag | ◐ grobe Orientierung + Link zu verkauften eBay-Artikeln | ● "Preis VB" [N1] | ● DE-Spanne aus eigenen Verkäufen | ● Spanne | ● 3 Stile (Normal / Schnell / Max.) | ● Schätzung; "echter Marktpreis" im Top-Tarif | ● seit 11/2026 | ● Zahl + Skala "schneller / langsamer" [V8 02:05] | ● (Klagen: daneben) | ○ | ○ | ● Zahl | ? | ○ ("You earn") | ? | ● eBay+FB-Verkäufe |
| Preisart VB/Fest/verschenken | ● | ● | ? | ? | ? | ? | ● | ● | ○ | ○ | ○ | ○ | ○ | ○ | ○ | ○ |
| Felder der Börse (Kategorie, Zustand) | ◐ Kategorie Kleinanz./Vinted | ● | ● | ○ | ○ | ○ | ● | ● | ● | ● | ◐ | ● | ● | ● | ● | ● |
| Übergabe an Börsen | Kop + Teilen + Album | **Login** (Kleinanz. nur PRO) | Erw "vorausfüllen, Mensch klickt" | Kop | Kop + Galerie | Kop | direkt | direkt | API (eBay) + Erw | API (eBay) + Erw | Erw, Mensch klickt | API (eBay) + Erw | API + Erw | Erw | Cloud + Erw | direkt (eBay/FB) |
| Börsen DE/AT/CH | Vinted, Kleinanz., eBay (DE) | Kleinanz., Flinkanz., eBay.de ausstehend; willhaben/Vinted "experimentell" | Vinted, Kleinanz., eBay, Marko | "alle" per Kopie | "jede" per Kopie | "große Plattformen" | Kleinanz. | eBay.de/.at | ○ (US) | ◐ EU-Hilfe, Vinted [R1] | ◐ Vinted-Beta | ◐ Vinted für Neukunden gestoppt | ◐ Vinted | ○ | ○ | ○ |
| Inventar/Bestand | ● Stapel | ● "72 Artikel bereit" [N1] | ● | ○ | ● eingestellt/verkauft | ● online/zu posten/verkauft | ● Meine Anzeigen | ● | ● | ● | ● | ● | ● | ● | ● | ◐ |
| Verkauft-Abgleich/Delisting | ◐ Liste "dort löschen" | ? | ● "erkennt Verkauf, nimmt überall raus" [Q12] | ○ | ○ | ○ | – | – | ◐ (unzuverlässig) | ● [V2 16:30] | ◐ | ● (Gold/Diamond) | ● | ● [V5 18:53] | ● | ○ |
| Einnahmen/Gewinn | ● Zeitraum, Einkauf, Sparziel | ◐ "Lebenszeit gespart" | ? | ○ | ● | ● Marge, "Deine Woche" | ○ | ◐ | ● | ● | ● | ◐ | ● | ● | ● | ○ |
| Versand/Etiketten | ◐ Porto-Rechnung DHL | ? | ? | ○ | ○ | ○ | ● (Kleinanz.-Versand) | ● | ● (US) | ○ | ○ | ◐ Profile | ? | ● Etikett | ? | ○ |
| Mehrere Teile/Stapel | ◐ nacheinander | ● | ● | ● 15 auf einmal | ◐ parallel (Pro) | ◐ "Abendrunde 3" | ○ | ● (Massen-KI, US) | ● | ● | ● | ● Massen-Import | ● | ● | ● | ○ |
| Sprachen | DE, EN | DE | DE | 18 | 8 | 8 | DE | viele | 6 | EN | EN | EN | EN | EN | EN | EN |
| Plattform | iOS | Android, iOS-Beta, Web | Web/Win/Chrome | iOS, Android | iOS | iOS | iOS/Android/Web | alle | iOS/Android | iOS/Web | Web | iOS/Web | Web | Web | Web | iOS/Web |
| Konto nötig | **nein** | ja | ja | ja | ja (Apple/Google) | ja | ja | ja | ja | ja | ja | ja | ja | ja | ja | ja |
| Daten beim Anbieter | **nein** (nur Auswertung) | ja + Börsen-Sitzung [unsicher] | ja (Erweiterung lokal) | ja, **Tracking** [Q4] | ja, **Tracking** [Q2] | ja (Vorschaubild, Kontakt) [Q3] | ja | ja | ja | ja | ja | ja | ja | ja | ja + Sitzung | ja, Tracking [Q5] |

### 1.3 Preise und Abo-Modelle

| Anbieter | Gratis | Bezahlt | Testzeit | Beleg |
|---|---|---|---|---|
| **Wiederwert** | 3 Teile, ohne Ablauf | 4,99 €/Monat, 39,99 €/Jahr; faire Grenze 25 pro Tag und 150 pro Monat | 7 Tage (Jahresabo) | [APP] |
| clasify (privat) | ? | Kleinanzeigen-Anbindung nur mit Kleinanzeigen-PRO (35–99 € netto pro Monat an Kleinanzeigen) [unsicher]; Shopify 69,90–229,90 $ | ? | [R4 A.3][Q11] |
| Kleidio | ? | Pro 14,99 €/Monat [unsicher]; Stufen 50 Teile + 1 Börse, 150 + 2 Börsen, unbegrenzt | 7 Tage [unsicher] | [R3][Q12] |
| Listed AI | mit Werbung | 4,99 €/Woche, 6,99 €/Monat, 29,99 oder 59,99 €/Jahr | ? | [Q4] |
| FlipFast | mit Werbung und Wartezeit | Pro 7,99 €, Ultimate 19,99 € | in der App | [Q2] |
| Vendly | 1 Inserat, dann 3 pro Monat | Paket 10 Inserate 4,99 € einmalig; Lite 5,99; Pro 9,99 / 99,99 €/Jahr; Unbegrenzt 24,99 / 249,99 € | "gratis testen" | [Q3] |
| Kleinanzeigen-KI, eBay-KI, Vinted | ganz | – | – | [R3] |
| SellRaze | Erkennen eingeschränkt; Einstellen nur mit Abo | 10 Stufen von 9,99 bis 191,99 $ (Plus, Premium, Elite, Pro) | ja (Hauptklage: Abbuchung nach dem Test) | [Q6][KV S1] |
| Vendoo | 5 Teile pro Monat [unsicher] | 14,99–59,99 $/Monat [unsicher]; "Unlimited" 600 $/Jahr [V2 01:56] | ? | [S2][V2] |
| List Perfectly | – | Simple 29, Business 49, Pro 69 $/Monat | – | [V6 02:02] |
| Crosslist | – | ca. 29,99–44,99 $/Monat [unsicher] | 3 Tage oder 20 Inserate | [S3] |
| Closo | Basis gratis [unsicher] | 29/59 $ im Monat oder 99/252/499 $ im Jahr (Angaben widersprechen sich) | – | [S5] |
| Flyp | – | 9 $/Monat | 100 Tage | [S6] |
| Nifty | – | 39,99–89,99 $/Monat, KI über "Smart Credits" | 7 Tage | [S7] |
| Hero | 5 Scans und 1 Inserat pro Monat | 9,99–49,99 $ (Starter, Semi Pro, Pro) | – | [Q5] |

**Lesart:** Wiederwert ist günstiger als jeder Crosslister und etwa gleich teuer wie die iPhone-Kopier-Apps. Zwei Abo-Fallen hat Wiederwert nicht: Wochenabos (Listed AI) und viele unübersichtliche Stufen (SellRaze 10, Vendly 6). Einmal-Pakete ohne Abo bieten Vendly und VintSnap. Wiederwert hat keines (offene Frage [KV §8]).

### 1.4 Bewertungen (Apple, 7.12.2026 [Q1], dazu Lob und Kritik)

| Anbieter | Sterne (Anzahl) | Hauptlob | Hauptkritik | Beleg |
|---|---|---|---|---|
| Wiederwert | – (nicht im Store) | – | – | – |
| clasify | keine Store-Bewertung gefunden; Android laut Zweitquelle "early beta" | – | – | [Q11] |
| Kleidio | keine unabhängigen | – | – | [R3] |
| Listed AI | DE 4,62 (42), US 4,0 (11) | schnell, viele Sprachen | Vinted-Übergabe kommt leer an; Werbung trotz Pro; Spam-Mails | [Q4] |
| FlipFast | DE 4,76 (41) | – | "lieber ChatGPT nutzen", "schlechte KI" (27. und 29.11.) | [Q2] |
| Vendly | DE 4,64 (11) | – | "Vinted-Sperre, Abzocke" (Einzelstimme) | [Q3] |
| VintSnap | DE 5,0 (3), US 4,28 (29) | geführtes Einfügen | – | [Q1][R3] |
| Kleinanzeigen | DE 4,74 (4,03 Mio.) | Inserieren leicht | KI-Kategorie oft falsch, KI-Knopf nicht abschaltbar | [Q1][KV] |
| eBay | DE 4,70 (1,09 Mio.) | Foto → Merkmale schnell | KI aufgezwungen, Füllwörter, Preis bei Seltenem viel zu niedrig [V8 03:28] | [Q1][V8][KV] |
| Vinted | DE 4,81 (1,41 Mio.) | gratis, Etikett automatisch | Sperren, Support | [Q1][KV] |
| SellRaze | US 4,81 (45.524), DE 4,70 (244) | "alles auf einmal einstellen" | Abo/Test 42 %, Abstürze 36 %, Verbinden 23 % der kritischen Bewertungen | [Q1][KV §4] |
| Vendoo | US 4,52 (2.965) | bestes Crosslisting, schneller Support | Fehler, Verkaufserkennung, teure Zusatzkäufe | [Q7] |
| Crosslist | US 4,70 (603) | spart Zeit (230 Teile) | Einfrieren, häufig neu anmelden, KI irrt bei Größe und Marke | [Q8] |
| Hero | US 4,72 (2.072) | spart Text | Erkennung und Preis ungenau, nur 1 Foto, keine Größe | [Q5] |
| Flyp | Chrome 4,4 (175) | gratis lange Testzeit, Support | Delisting unzuverlässig | [S6] |
| PrimeLister | US 4,88 (2.433) | (Poshmark-Bot, nur US) | – | [Q1] |
| willhaben / Ricardo / tutti | DE 4,77 (6.679) / 4,77 (1.057) / 4,57 (743) | – | – | [Q1] |

**Muster aus allen Kritiken:**
- Was beim Branchenführer am meisten ärgert, ist die **Übergabe an die Börse** (scheitert, kommt leer an, Konto getrennt).
- Gleich danach kommen **Abo-Ärger** und **falsche KI-Angaben oder Preise**.
- Kein einziger Anbieter wird für "Datenschutz" gelobt. Dieses Feld ist frei.

### 1.5 Design-Eindruck

| Anbieter | Eindruck | Beleg |
|---|---|---|
| Wiederwert | hell, Violett/Pink, ruhige Karten, Mittelknopf "Fotografieren", Bewegung ohne Nachfedern | [APP][KV §5] |
| clasify | Begrüßung mit Namen, Zähler oben (Artikel, inseriert, "Lebenszeit gespart"), großer Knopf "Magie starten", Spracheingabe | [N1] |
| Hero | dunkel, Neon-Pink/Grün, Konfetti beim Preis, 2 Tipper bis Facebook (Werbeclip) | [V1 00:08] |
| SellRaze | dunkel/blau, Kurzvideo-Feed (beklagt) | [KV][Q6] |
| Vendoo | hell, Pink, 5 Reiter unten mit Plus-Knopf in der Mitte | [V2 02:59] |
| Crosslist, Closo, Flyp, List Perfectly | helle Web-Dashboards (Lila/Blau), formularlastig, für den Computer gedacht | [V3][V4][V5][V6] |
| eBay | weiß/blau, Regenbogen-Stern für KI, Formular mit Unterseiten | [V8] |
| Kleinanzeigen | weiß/grün, Formular von oben nach unten | [V9] |

---

## 2. Detailübersicht: Teilprozesse, Schritte, Tipper

### 2.1 Erfassen (Kamera → Fotos → Hintergrund → Erkennung → Korrektur)

| Anbieter | Schritte am Handy | Tipper (grob) | Dauer | Hürden | Beleg |
|---|---|---|---|---|---|
| **Wiederwert** | Mittelknopf → Auslöser (Teil) → optional Etikett und Mängel → "Auswerten" → Formular mit Auswahlzeilen ("bitte wählen", wenn ein Beleg fehlt) | 2–4 | Auswertung ca. 4 s (älter gemessen) | höchstens 3 Fotos; Korrektur je Zeile | [SOLL §11][APP] |
| clasify | "Mit KI erstellen" → Titelbild + bis 10 Fotos (Kamera/Galerie) → Zauberstab, Drehen → "Noch was wichtig?" tippen oder sprechen → "Magie starten" → "Artikel erstellt!" mit Titel, Kategorie, Preis VB | ca. 4 + Fotos | ? | Konto nötig | [N1] |
| Listed AI | 2–4 Fotos hochladen → KI → Liste (bis 15 Teile gleichzeitig) | ca. 4 + Fotos | ? | Konto, Werbung | [Q4] |
| FlipFast | bis 4 Fotos → Vinted-Land und Preisstil wählen → KI → Titelbild wird aufgebessert (Vorher-nachher-Regler) | ca. 5 | Wartezeit gratis | Werbung, Konto | [Q2] |
| eBay-App | Verkaufen → Artikel einstellen → Fotos wählen (9) → Fertig, Fertig → Zustand → Weiter → "Entwurf bereit" | 15 bei 9 Fotos | ca. 10 s KI [V8 01:57–02:08] | KI für neue Konten erzwungen | [V8] |
| Kleinanzeigen-App | Anzeige aufgeben → Foto (+ Titel) → KI-Vorschlag (Titel, Text, Kategorie, seit 11/2026 Preis) | ca. 4–6 | ? | nur das 1. Foto zählt [W]; Kategorie oft falsch | [R3][KV] |
| Vendoo (iPhone) | Plus → Fotos hinzufügen → Hochladen → Foto aufnehmen → Auslöser → Foto verwenden (× 8) → Titel, Marke, Kategorie, Farbe, SKU, Preis, Einkauf **von Hand** → Hintergrund entfernen → Speichern | **ca. 50–60** | ca. 6 Min. [V2 07:47–13:32] | keine KI im gezeigten Ablauf | [V2] |
| Crosslist (Web) | Erstellen → Börsen anhaken → 4 Fotos → "Mit KI erzeugen" → Felder gefüllt (Ton und Länge einstellbar) | 8–12 | Sekunden | Computer | [V3 01:06–01:35] |
| Hero | Kamera → Auslöser → "Erkenne Teil" → "Hole Preis" → Inserat | 1 | ca. 7 s (Werbeclip) | nur 1 Foto (Kritik) | [V1][Q5] |

**Folgerung:** Beim Erfassen ist Wiederwert so schnell wie die Besten. Es fehlen mehr Fotos (Börsen erlauben 20–24), Spracheingabe als eigener Knopf (clasify, Hero) und das Erfassen mehrerer Teile auf einmal (Listed AI 15).

### 2.2 Text und Felder (Titel → Beschreibung → Marke/Größe/Zustand → Kategorie)

| Anbieter | Was gefüllt wird | Korrektur | Besonderheit | Beleg |
|---|---|---|---|---|
| **Wiederwert** | Titel (eBay 80, sonst 60 Zeichen), Text je Börse, Hashtags nur Vinted, "Privatverkauf"-Satz, Mängel bleiben | Auswahlzeilen mit "Ohne Marke/Größe", Zustand als feste Liste | **Belegregel**: kein Material, keine Marke, keine Größe ohne Beleg | [APP] |
| FlipFast | Titel, Beschreibung, Preis, Größe, Zustand, Farben, Hashtags | Feld antippen | **Textbausteine** (Versand, Bündelrabatt) | [Q2] |
| Vendly | 3 Fassungen je Börse | ? | Echtheitsprüfung, "Abendrunde" | [Q3] |
| Crosslist | Titel, Text, Kategorie, Marke, Zustand, Tags | Ton (neutral, freundlich, …), Länge, eigene Regeln | **Vorlagen** | [V3 01:41] |
| eBay | Titel, Merkmale, Beschreibung "auf Knopf" | Titel von Hand | Füllwörter, übersieht Wichtiges | [V8 02:16] |
| List Perfectly | von Hand plus Text-Kürzel | – | Felder kommen bei der Börse teils nicht an [V6 15:52] | [V6] |

### 2.3 Preis (Vorschlag → Wahl → Preisart → was bleibt)

| Anbieter | Darstellung | Quelle | Beleg |
|---|---|---|---|
| **Wiederwert** | "grobe Orientierung" (abschaltbar); Knopf "Verkaufte Artikel ansehen" (eBay-Suche); dann eintippen, "Orientierung nehmen", "Wie letzter Verkauf" oder "ohne Preis"; Preisart; "Dir bleiben" je Börse nach Gebühr und Porto | KI-Spanne + echte eBay-Verkäufe im Browser | [APP][PriceChoice.swift] |
| eBay | Zahl 20 $ mit Skala "schneller verkaufen 8 $ ↔ langsamer 34,99 $"; Warnung "sehr hoher Preis" | "geschätzt aus kürzlichen Verkäufen" | [V8 03:28–03:46] |
| FlipFast | drei Stile: Normal / Schneller Verkauf / Maximaler Gewinn | KI | [Q2] |
| VintSnap | "Quick / Fair / Max" | eBay-Verkäufe | [R3 A3] |
| Hero | große Zahl, springt mit Konfetti | eBay- und FB-Verkäufe | [V1 00:08][Q5] |
| Flyp | nur "Du bekommst: 4,05 $" | – | [V5 08:44] |
| Mercari (in der Börse) | Vorschlag 15 $, Spanne 4–28 $, Untergrenze | Börse | [V6 16:40] |

**Befund:** **Drei Preisknöpfe sind Branchenstandard.** eBay hat die Skala, FlipFast und VintSnap haben drei Stile. Wiederwert hat sie nicht. Die Klagen über **KI-Zahlen ohne Quelle** sind aber die häufigste Genauigkeitsklage überhaupt (SellRaze 26 Fälle, Hero, Crosslist, eBay) [KV S6][Q5][Q8][V8].

### 2.4 Übergabe (Börse wählen → Anmelden → Felder → Fotos → Veröffentlichen)

| Anbieter | Ablauf je Börse | Tipper je Börse | Einrichtung | Hürden | Beleg |
|---|---|---|---|---|---|
| **Wiederwert** | Börse wählen → Vorschau → Teilen-Blatt **oder** Titel kopieren / Text kopieren / Foto sichern / "Vinted öffnen" → in der Börsen-App Fotos wählen, einfügen, Auswahlfelder → veröffentlichen → zurück: "Ja, ist online" | Wiederwert 2–5; in der Börse geschätzt 13–24 + Fotos | **0** (keine Anmeldung) | Börsen-Auswahlfelder von Hand; am iPhone ungeprüft (W-12) | [APP][R3 C.1] |
| clasify | "Inserieren" → Börse (Kleinanzeigen/Flinkanzeigen verbunden) → wird eingestellt | wenige [unsicher] | Login der Börse im Fenster; Kleinanzeigen nur mit PRO-Konto und Impressum | Gewerbe-Pflicht; Sitzung beim Anbieter [unsicher] | [R4 A.2][N1] |
| Listed AI, FlipFast, Vendly, VintSnap | "Kopieren und öffnen" → Börsen-App → einfügen; FlipFast legt die Fotos in die Galerie | wie Wiederwert | 0 | "kommt leer an" (Listed AI) | [Q2][Q3][Q4] |
| Kleidio | Artikel in Kleidio → Erweiterung → Formular gefüllt → Mensch klickt "Anzeige aufgeben" | wenige | Erweiterung + Konto | nur am Computer | [R3 A6] |
| SellRaze, Hero | Schalter je Börse → "Veröffentlichen" (Hero: "Bei FB Marketplace verkaufen") | 1–2 | OAuth (eBay), Erweiterung | Verbinden scheitert (23 % der Klagen) | [KV][V1 00:10] |
| Vendoo (iPhone) | Börse antippen → Versand- und Rückgaberegel wählen → "List" | 4–6 je Börse | Konto verbinden | eBay-Meldung "Bedingungen annehmen" [V2 14:41] | [V2 13:52–17:00] |
| List Perfectly | Auswählen → Börsen anhaken → "Copy" → je Börse ein Tab → Pflichtfelder ergänzen → "List" | 5–15 je Börse | Erweiterung | Felder fehlen | [V6 14:54–20:14] |
| Crosslist | Haken → "Bulk post" → Börsen → Post (im Hintergrund) | 3 für alle | Login je Börse | Vinted für Neukunden gestoppt | [V3 01:58–02:10][R1] |
| Closo | Mehrfachauswahl → List → bestätigen | ca. 12 für 2 Teile | "Connect Stores" | Web | [V4 00:45–00:50] |

**Zahl für die Handbuch-Meldung:** Von Hand dauert ein Inserat 5–15 Minuten je Börse [R2 27]. Der "Assistent"-Weg liegt geschätzt bei 1–2 Minuten. Echte Automatik schafft wenige Sekunden, ist in DACH aber nur bei eBay regelkonform [R3].

### 2.5 Nach dem Verkauf (Verkauf eintragen → anderswo löschen → Versand → Einnahmen)

| Anbieter | Verkauf erkannt | Anderswo löschen | Versand | Einnahmen | Beleg |
|---|---|---|---|---|---|
| **Wiederwert** | von Hand ("Als verkauft") | Liste mit Häkchen, öffnet die Börse | Paketgröße, DHL-Porto | Zeitraum, Einkauf, Gewinn, Sparziel | [APP] |
| Vendoo | automatisch | automatisch | Regeln der Börse | Analysen | [V2 16:30, 17:40] |
| Flyp | automatisch ("Sold on eBay") | ja (laut Reddit unzuverlässig) | **Etikett drucken** | Umsatz und Gewinn | [V5 18:53–19:35][S6] |
| Kleidio | "erkennt Verkauf, nimmt überall raus" | ja [Herstellerangabe] | ? | ? | [Q12] |
| FlipFast, Vendly | von Hand | – | – | Gewinn, Ladenhüter-Erinnerung, Preissenkung | [Q2][Q3] |

---

## 3. Wiederwert-Stand daneben (ehrlich)

Quelle: [APP], [SOLL], Code auf `e4wcma`. Die "nahe Fassung" ist in TestFlight eingeschaltet und im App Store aus.

### 3.1 Vorne (kein anderer oder höchstens einer hat es)

| Punkt | Warum vorne | Wer kommt nah |
|---|---|---|
| **Kein Konto, Bestand nur auf dem iPhone**, Abfang-Test belegt jedes gesendete Feld | Alle 15 anderen brauchen ein Konto. Listed AI, FlipFast und Hero verfolgen Nutzer (Tracking) [Q2][Q4][Q5] | niemand |
| **Belegregel** (nichts erfinden, Mängel bleiben) | Klagen über erfundene oder falsche Angaben gibt es bei SellRaze, Hero, Crosslist und eBay | FlipFast nur als Satz ("nicht Gebrauchsspuren verstecken") |
| **Ehrliche Bezahlseite** (eine Stufe, Abbuchungstag, Grenze genannt, 3 Teile gratis ohne Ablauf) | Abo-Ärger ist die Klage Nr. 1 beim Branchenführer (42 %) | Vendly (Einmal-Paket) |
| **"Dir bleiben"** nach Gebühr und DHL-Porto je Börse | Flyp zeigt nur "You earn" für eine Börse | Flyp |
| **Fahrplan je Teil** und "In Wiederwert fertig, bei der Börse ergänzen" | einzigartig | – |
| **Preisart VB / Festpreis / verschenken im Text** | nur die Börsen selbst | Kleinanzeigen, clasify |
| **Angebot prüfen** (Kauf-Check mit eigenem Vergleichspreis) | Vendly hat eine Echtheitsprüfung, Hero "vor dem Kauf scannen" | Vendly, Hero |
| **Kein Risiko für das Börsen-Konto** (kein Login, keine Automatik) | clasify, "Crosslisting" und Nifty halten die Sitzung; Vinted sperrt seit 10/2026 [R1][R4] | Listed AI, FlipFast (auch nur Kopie) |

### 3.2 Gleichauf

Foto → Inserat in Sekunden · Text je Börse (wie Vendly) · Fotostudio (alle Apps) · Inventar mit Ständen, Suche, Filter, CSV · Einkaufspreis und Gewinn (wie FlipFast, Vendly, Vendoo) · Ladenhüter-Erinnerung (wie FlipFast, Vendly) · Antwort-Vorlagen für Käufer · Menge und Maße · helles, ruhiges Design (wie Vendoo, Crosslist).

### 3.3 Hinten

| Punkt | Wiederwert | Bester Konkurrent | Gewicht |
|---|---|---|---|
| **Abdeckung DACH** | nur DE, 3 Börsen, nur DHL-Porto, Euro | Kleidio 4 Börsen; clasify plant willhaben; Listed AI "alle" per Kopie | hoch: AT/CH sind Ziel, aber nicht gebaut |
| **Übergabe Feld für Feld** | Titel, Text, Foto, Öffnen; Auswahlfelder der Börse von Hand | Kleidio und List Perfectly füllen **alle** Felder (am Computer); VintSnap führt Schritt für Schritt | hoch: größte Klage im Feld |
| **Beweis der Übergabe** | W-12 leer, nicht im Store | alle anderen sind live | hoch |
| **Preisknöpfe** | Orientierung + eigener Preis | eBay-Skala, FlipFast und VintSnap mit 3 Stilen | mittel bis hoch |
| **Fotos** | 1–3 | 4–25 | mittel |
| **Mehrere Teile auf einmal** | nur nacheinander | Listed AI 15; Massen-Import bei allen Crosslistern | mittel |
| **Textbausteine / Vorlagen / "ähnliches Teil"** | ○ | FlipFast, Crosslist, Kleinanzeigen, eBay | mittel (Aufwand klein) |
| **Spracheingabe** | Hinweis "tippen oder diktieren" | clasify Mikrofon-Knopf, Hero Video/Stimme | klein bis mittel |
| **Strichcode / Eintippen ohne Foto** | ○ | SellRaze, eBay | klein bis mittel |
| **Verkauf automatisch erkennen** | ⊘ (braucht Konto) | Vendoo, Flyp, Kleidio | bewusst nicht; Liste "dort löschen" als Ersatz |
| **Sicherung / zweites Gerät** | nur CSV | alle per Konto | mittel |
| **Sprachen** | DE, EN | Listed AI 18, FlipFast und Vendly 8 | für DACH unkritisch |
| **Android** | ○ | clasify, Listed AI, SellRaze | später |

### 3.4 Preis im Vergleich

Wiederwert kostet 4,99 €/Monat bzw. 39,99 €/Jahr. Zum Vergleich:
- Listed AI: 6,99 €/Monat bzw. 59,99 €/Jahr.
- Vendly Pro: 9,99 €/Monat.
- FlipFast Pro: 7,99 € (Laufzeit nicht genannt).
- Kleidio Pro: 14,99 € [unsicher].

**Wiederwert ist der günstigste Bezahl-Anbieter mit Inventar.** Gegen die Börsen (gratis) muss Wiederwert über "einmal erfassen, mehrere Börsen, ehrlicher Text, Überblick über Geld" gewinnen, nicht über die KI allein.

---

## 4. Lücken- und Aufholliste, nach Wirkung sortiert

Wirkung = Zahl der Anbieter mit der Funktion × Lob oder Kritik dazu × Nähe zur Hauptaufgabe. "n/15" = so viele der 15 Fremdanbieter haben es.

| Rang | Lücke | n/15 | Lob/Kritik (Beleg) | Begründung |
|---|---|---|---|---|
| 1 | **Übergabe Feld für Feld in den Wörtern der Börse** (Zustand, Kategoriepfad, Paketgröße, Farbe, Größe als exakte Auswahlwerte; Reihenfolge wie im Börsenformular; Häkchen je Feld) | 9 füllen Felder (Erw/API); 0 auf dem iPhone ohne Login | Verbinden/Einstellen 55 Klagen (23 %) bei SellRaze [KV]; "kommt leer an" Listed AI [Q4]; List Perfectly: Felder fehlen [V6] | Kernversprechen "überall inserieren"; Lücke im ganzen Markt [R3 A.1] |
| 2 | **Gerätetest der Übergabe (W-12) und Start im Store** | – | – | Ohne Beweis ist jeder Vorsprung nur auf dem Papier |
| 3 | **AT/CH: willhaben, Ricardo, tutti, Shpock als Assistent; Porto AT/CH, CHF** | Kleidio und clasify planen willhaben; Listed AI "alle" | willhaben 4,77 (6.679), Ricardo 4,77 (1.057) [Q1] | Auftrag sagt DE/AT/CH; ohne Börsenverträge machbar |
| 4 | **Drei Preisknöpfe** aus dem eigenen Vergleich (schnell / fair / geduldig), mit sichtbarer Quelle | 5 (eBay, FlipFast, VintSnap, Hero, SellRaze) | Lob für Tempo; Kritik an KI-Zahlen ohne Quelle (S6, Hero, Crosslist) | Branchenstandard; mit Quelle besser als alle |
| 5 | **Monatszähler und "Abo verwalten" sichtbar**, Grenze nie senken | – | Abo 101, Grenzen 37 Klagen [KV] | häufigste Klage überhaupt; Aufwand klein |
| 6 | **Textbausteine ("Meine Sätze") und "ähnliches Teil"** | 4 (FlipFast, Crosslist, Kleinanzeigen, eBay) | 4 Videos [KV D3] | kleiner Aufwand, spürbar weniger Tippen |
| 7 | **Mehrere Teile hintereinander erfassen, Auswertung im Hintergrund** | 10 | Listed AI 15 auf einmal; FlipFast Pro parallel | Vielverkäufer sparen Wartezeit |
| 8 | **Mehr Fotos (bis 8–10) und "Fotos ins Album"** | 13 | clasify 10, Vendoo 25 | Börsen wollen mehr Bilder; Kern lässt 4 zu |
| 9 | **Sicherung als Datei** (ohne Server) | alle per Konto | Datenverlust-Angst [KV D4] | Ausgleich für "kein Konto" |
| 10 | **Spracheingabe-Knopf** | 2 (clasify, Hero) | – | nahe an der Kamera; iOS-Diktat genügt |
| 11 | **eBay direkt (offizielle API)** | 6 | "alles auf einmal" ist das Hauptlob bei SellRaze [KV] | einzige regelkonforme Automatik; Vertrag nötig → Stufe 2 |
| 12 | Strichcode, Eintippen ohne Foto | 2 | – | Bücher, Spiele, Technik |
| 13 | Verkauf automatisch erkennen | 6 | Doppelverkäufe 15 Klagen | braucht Konto und Server → bewusst nicht; Ersatz: Erinnerung beim Eintragen |

---

## 5. Soll-Konzept nach Stufen

**Randbedingungen:**
- keine Fernsteuerung, keine Bots, keine Passwörter;
- Verträge erst nach Gründung einer Firma;
- Nutzerdaten nur lokal;
- ehrliche, aber verkaufsfördernde Bezahlseite.

**Bewertung:** Nutzen und Aufwand jeweils H/M/N (hoch/mittel/niedrig). Recht nach Ampel: 🟢 grün, 🟡 gelb, 🔴 rot.

**Leitsatz:** "Einmal fotografieren, überall selbst einstellen: Feld für Feld in den Wörtern der Börse, ohne Konto, ohne Login, ohne erfundene Angaben."

### Stufe 1: sofort (ohne Verträge und ohne Firma)

| Nr | Was | Nutzen | Aufwand | Risiko | Recht | Begründung |
|---|---|---|---|---|---|---|
| 1.1 | **Gerätetest W-12** am iPhone: je Börse 2 Teile; Zeit je Börse messen (Ziel unter 2 Min. statt 5–15) | H | N | N | 🟢 | Beweis vor jeder Werbung; Messwert für die Handbuch-Meldung |
| 1.2 | **Einstell-Assistent Feld für Feld**: je Börse ein Spickzettel in Formular-Reihenfolge. Auswahlwerte wörtlich wie bei der Börse (z. B. Vinted "Sehr gut"), Titel auf die Grenze gekürzt, Fotos als Album "Wiederwert – Teil" in Reihenfolge. Ein Tipper heißt "kopieren und Börse öffnen"; beim Zurückkommen steht das nächste Feld bereit; Häkchen je Feld | H | M | N | 🟢 | Lücke Nr. 1. Kein iPhone-Anbieter bildet die Börsenwörter ab [R3 A.1]. Der Mensch stellt selbst ein |
| 1.3 | **AT und CH als Assistent**: willhaben, Shpock (AT); Ricardo, tutti, anibis (CH); Börsen nach iPhone-Land vorausgewählt; Gebühren, Porto (Post AT, Post CH) und CHF im Kern-Baustein `Marketplaces` | H | M | M (Gebühren und Porto pflegen) | 🟢 | Auftrag DACH; keiner der iPhone-Konkurrenten deckt Ricardo/tutti mit Börsenwörtern ab |
| 1.4 | **Drei Preisknöpfe** "schnell weg / fair / geduldig" aus **dem eigenen Vergleichspreis** (letzter Verkauf, eingetippter Vergleich); darunter die Quelle; Preisart bleibt | H | N | N | 🟢 | Branchenstandard, aber ohne KI-Zahl ohne Quelle (Hauptklage) |
| 1.5 | **Monatszähler** "noch 120 von 150" im Profil, **"Abo verwalten"** sichtbar, Erinnerung vor Testende mit Kündigungsweg | H | N | N | 🟢 | gegen die zwei häufigsten Abo-Klagen |
| 1.6 | **Bezahlseite verkaufsfördernd und ehrlich**: oben die gemessene Zeitersparnis ("im Test X Min. statt Y je Börse", erst nach 1.1); Vergleich "ohne Konto, ohne Login, ohne Tracking"; Einmal-Paket (z. B. 10 Teile) für Gelegenheitsverkäufer prüfen | H | N | N | 🟢 | Vendly und VintSnap haben Pakete; Datenschutz lobt bisher niemand |
| 1.7 | **"Meine Sätze"** (Textbausteine) und **"ähnliches Teil"** (Angaben ohne Fotos übernehmen) | M | N | N | 🟢 | 4 Konkurrenten; spart Tippen |
| 1.8 | **Serien-Erfassen**: nächstes Teil fotografieren, während das vorige ausgewertet wird; Stapel zeigt "wird ausgewertet" | M | M | N | 🟢 | Vielverkäufer; FlipFast Pro, Listed AI |
| 1.9 | **Sicherung als Datei** (Teile und Fotos in eine Datei, Dateien-App, Wiederherstellen) | M | M | N | 🟢 | Ersatz für Konto-Sync |
| 1.10 | **Mehr Fotos** (Kern: bis 8; zur Auswertung höchstens 4, die übrigen nur zur Übergabe) | M | M (Kern-Wunsch) | N | 🟢 | Börsen erlauben 20–24 |
| 1.11 | **Mikrofon-Knopf** "Noch was wichtig?" neben dem Feld | N–M | N | N | 🟢 | clasify, Hero; iOS-Diktat genügt |
| 1.12 | **Hinweis beim Verkauf**: "Noch online bei Kleinanzeigen und eBay – jetzt löschen?" mit Häkchen (gibt es schon); dazu eine Mitteilung am Abend, falls offen | M | N | N | 🟢 | Ersatz für automatisches Delisting |

**Nicht in Stufe 1:**
- Safari-Erweiterung, die das Formular vorausfüllt. Das ist 🟡, weil Vinted Drittsoftware verbietet [R4 C]. Sie wäre höchstens ein späterer Test für Kleinanzeigen und willhaben.
- Eigene Tastatur. Das ist 🟢, aber "Voller Zugriff" schreckt Nutzer ab [R1 §6].

### Stufe 2: nach Gründung einer Firma (Verträge möglich)

| Nr | Was | Nutzen | Aufwand | Risiko | Recht | Begründung |
|---|---|---|---|---|---|---|
| 2.1 | **eBay direkt** (eBay.de, .at, .ch) über die offizielle Schnittstelle: Entwicklerkonto, Lizenz, Worker tauscht nur den Code (speichert nichts), Schlüssel im Schlüsselbund, Kontolöschungs-Adresse; vorher fragen, bevor Versandregeln angelegt werden | H | M–H (3–5 Wochen) | M (Rahmenbedingungen privater Konten [R1], Pflege) | 🟢 (Vertrag mit eBay) | einzige regelkonforme Automatik; Lehre aus SellRaze [R2] |
| 2.2 | **Partner-Anfragen** schriftlich an Kleinanzeigen, willhaben und Ricardo (SMG): "Dürfen wir für Privatleute vorausfüllen (Link mit Parametern, Übergabe an die App oder OAuth)?" | H, falls ja | N | N | 🟢 | Ricardo hat eine Partner-API [R2 §3]; Antworten für Apple 5.2.2 ablegen [R4] |
| 2.3 | **Datenschutzerklärung und Datenblatt** für eBay erweitern; Verantwortlicher ist die Firma | Pflicht | N | N | 🟢 | – |
| 2.4 | **eBay "Verkauft"-Abgleich** nur für eBay (Bestellungen abrufen, auf dem Gerät) → Liste "dort löschen" füllt sich selbst | M | M | N | 🟢 | halber Ersatz für Crosslister-Delisting, ohne Server-Speicher |
| 2.5 | Antrag **eBay Listing API "Entwurf"** | M | N | ungewiss | 🟢 | eleganteste Übergabe, nur für ausgewählte Partner [R1] |

### Stufe 3: später

| Nr | Was | Nutzen | Aufwand | Risiko | Recht | Begründung |
|---|---|---|---|---|---|---|
| 3.1 | Android-Fassung | M | H | M | 🟢 | clasify, Listed AI und SellRaze sind auf Android |
| 3.2 | Ricardo direkt (mit Partnervertrag) | M (CH) | M | M | 🟢 mit Vertrag | – |
| 3.3 | Safari-Erweiterung "nur vorausfüllen" für Kleinanzeigen/willhaben, **nur mit schriftlicher Zustimmung** | M | H | M | 🟡 ohne Zustimmung | [R4 B.4] |
| 3.4 | Strichcode, Eintippen ohne Foto | N–M | M | N | 🟢 | – |
| 3.5 | Einstiegs-Seite mit Zählern ("X Teile bereit, Y Min. gespart") wie clasify, aus lokalen Messwerten | N–M | N | N | 🟢 | Motivation; nur ehrlich gemessene Zeit |

### Nie

| Was | Warum | Recht |
|---|---|---|
| Börsen-Login in der App, Passwörter oder Sitzungen speichern (Weg von clasify, "Crosslisting", Nifty) | Kontosperre (Vinted 10/2026), DSGVO, Apple 5.2.2, Datenregel | 🔴 |
| Automatisch absenden ohne Klick, Captchas oder Bot-Sperren umgehen | AGB, UWG, Power Ventures | 🔴 |
| KI-Tragebilder, Mängel wegretuschieren | Täuschung, Sperrgefahr | 🔴 |
| KI-Preiszahl ohne Quelle, Wochenabo, viele Stufen, Upgrade-Pop-ups | häufigste Klagen | 🟡 |

### Reihenfolge und Wirkung

1.1 → 1.5 → 1.4 → 1.2 → 1.7 → 1.3 → 1.6 → 1.8 bis 1.12. Erst danach kommt die Gründung (Stufe 2).

Begründung: 1.1 und 1.5 sind klein und machen den Start sicher. 1.4 und 1.2 schließen die zwei Lücken, die bei den Kritiken am meisten wiegen. 1.3 macht aus "DE" das versprochene "DACH".

**Meldung an den Strang "Branchenführer"** (Handbuch-Regel), sobald gemessen:
- Zeit je Börse mit Assistent gegenüber 5–15 Minuten von Hand;
- Befund "kein iPhone-Anbieter bildet die Börsenwörter ab";
- Befund "clasify stellt bei Kleinanzeigen nur mit gewerblichem PRO-Konto ein".

---

## 6. Korrektur früherer Aussagen zu clasify

- [R2], [R3] D.1 und [R4] A.1 nannten "Android belegt, iOS nur TestFlight". Das stimmt weiter. Die frühere Einordnung "eher Business-Web/Shopify" ist aber zu ergänzen: Laut Bildschirmfoto des Inhabers vom 7.12.2026 [N1] gibt es eine **neue Verbraucher-App** mit eigenem Erfassen. Sichtbar sind:
  - Startseite mit Zählern (72 Artikel, 8 inseriert, "40 Min. Lebenszeit gespart");
  - Liste der Artikel;
  - Bereich "Plattformen" mit Kleinanzeigen.de verbunden, Flinkanzeigen verbunden, eBay.de ausstehend;
  - "Mit KI erstellen" mit bis 10 Fotos, Bildverbesserung, Drehen, Feld "Noch was wichtig?" mit Spracheingabe und Knopf "Magie starten";
  - Ergebnis mit Titel, Kategorie, "Preis VB" und Knopf "Inserieren";
  - Slogan "Fotos aufnehmen. Überall inserieren."
- Eine Zweitquelle beschreibt die Android-App als "early beta", die Anzeigen aus Fotos erstellt und auf mehreren Plattformen gleichzeitig einstellt. Dort war sie zuletzt am 22.7.2026 aktualisiert [Q11]. Download-Zahl und Sterne waren nicht abrufbar (Play Store gesperrt) [unsicher].
- **Unverändert gilt:** Die Kleinanzeigen-Verbindung verlangt laut clasify-Hilfe ein gewerbliches PRO-Konto [R4 A.2]. Ob die neue App das für Privatleute ändert, ist **nicht belegt**. Das ist die wichtigste offene Prüffrage: am Android-Gerät oder im TestFlight testen.
- **clasify ist damit der direkteste DACH-Gegner in Funktion und Design.** Wiederwerts Abgrenzung: kein Konto, kein Login, keine Sitzung beim Anbieter, privat ohne PRO, Belegregel, Porto und "Dir bleiben".

## 7. Nachtrag 2: Kleinanzeigen-KI als eigener Gegner, clasify geklärt (belegt/vermutet)

### 7.1 Kleinanzeigen-KI (in der Kleinanzeigen-App, gratis)

| Punkt | Befund | Stärke | Quelle |
|---|---|---|---|
| Start | Test ab etwa August 2025, **zuerst nur iOS**, nur in den Kategorien Elektronik, Mode, Familie/Kind/Baby, Haus & Garten | belegt (Presse) | [K1][K2] |
| Funktion 2025 | Foto hochladen **und Produktname eingeben** → KI schreibt die Beschreibung. Stichworte lassen sich tippen oder (anfangs nur iOS) diktieren | belegt | [K1][K2][K3] |
| Ausbau | danach auch Android, schrittweise in den meisten Kategorien, ohne Fahrzeuge und "komplexe" Angebote | belegt (mobiflip), Datum für Android offen | [K4] |
| Seit 11/2026 | **ein Foto genügt**: Titel, Beschreibung und Kategorie, dazu eine **Preisermittlung** | belegt (mobiflip 17.11.2026); wie weit verteilt, ist vermutet | [K5] |
| Weitere KI | Antwortvorschläge für PRO-Händler, KI-Hilfe bei Immobilien | belegt | [K6] |
| Schritte (Vermutung aus Berichten und [V9]) | Anzeige aufgeben → Foto → (Produktname) → KI-Vorschlag prüfen → Kategorie prüfen → Preis und Preisart (Festpreis/VB/verschenken) → PLZ/Versand → Veröffentlichen: ca. 8–12 Tipper plus Tippen | vermutet | [V9][R3] |
| Grenzen | nur Kleinanzeigen; anfangs zählt nur das erste Foto [R3]; Kategorie oft falsch, KI-Knopf nicht abschaltbar [KV]; kein Bestand über Börsen hinweg, kein Gewinn, kein Porto-Vergleich | belegt (Einzelbelege) | [R3][KV] |

**Folge für Wiederwert:** Für jemanden, der nur bei Kleinanzeigen verkauft, ist die Kleinanzeigen-KI gratis und "gut genug". Wiederwert gewinnt nur mit:
- mehreren Börsen aus einem Foto,
- der Belegregel,
- "Dir bleiben" und Gewinn,
- dem Stapel über alle Börsen.

Für Kleinanzeigen soll der Assistent (1.2) **nur ergänzen**: Die Börsen-KI darf den Titel setzen, Wiederwert liefert die geprüfte Beschreibung mit Mängeln und Maßen [R3 C.1 Nr. 5].

### 7.2 clasify: Fragen des Inhabers

| Frage | Antwort | belegt/vermutet | Quelle |
|---|---|---|---|
| Wer steckt dahinter? | Clasify GmbH, Dresden (HRB 46204), früher Selvy GmbH, umbenannt wegen Namenskonflikt. Dieselbe Firma macht die Chrome-Erweiterung "Kleinanzeigen-Enhanced" | Firma und Ort belegt; Umbenennung nur laut Kommentar des Anbieters auf mydealz → **vermutet** | [R4 A4][C3] |
| Seit wann gibt es ein Angebot für Privatleute? | **Kleinanzeigen-Enhanced** (Browser-Erweiterung) gibt es mit "privaten Jahreslizenzen" spätestens seit 11/2025 (Black-Week-Aktion) | **belegt** für die Erweiterung | [C3] |
| Seit wann gibt es die Handy-App? | Android-App `com.clasify.app` "early beta", zuletzt aktualisiert am 22.7.2026 (Zweitquelle); iPhone als TestFlight-Beta laut Bildschirmfoto [N1]. Erstes Erscheinungsdatum nicht gefunden | Existenz **belegt**; Start "etwa Sommer 2026" **vermutet** | [Q11][N1] |
| Seit wann Shopify? | 27.5.2026, ab 69,90 $/Monat; Voraussetzung laut Eintrag: "Kleinanzeigen PRO- oder Immobilienpaket" | **belegt** | [Q11][C4] |
| Kleinanzeigen-PRO-Profil | "kleinanzeigen-enhanced", gewerblicher Anbieter seit 20.9.2024, wirbt für das "Clasify KI-Tool" mit über 13.000 Nutzern | Profil **belegt**; die Zahl 13.000 ist **Eigenangabe** | [C5] |
| Braucht man für die Kleinanzeigen-Verbindung ein gewerbliches PRO-Konto? | clasify-Hilfe: "Für Kleinanzeigen.de ist ein Kleinanzeigen PRO-Konto bzw. ein passendes PRO-Paket erforderlich." Für Flinkanzeigen genügt ein normales Konto. Kleinanzeigen: PRO ist ein bezahltes Paket nur für gewerbliche Konten; privat → gewerblich geht nicht, nötig ist ein neues Konto mit anderer E-Mail und Impressum | **belegt** für clasify Business und Shopify | [C1][C2][R4 A.3] |
| Gilt das auch für die neue Handy-App? | Das Bildschirmfoto zeigt "Kleinanzeigen.de verbunden" bei einem Nutzer ("Richard"), ob privat oder gewerblich, ist nicht erkennbar. Eine FAQ für die App fehlt. Eine Ausnahme für Privatkonten wurde **nirgends** gefunden | **vermutet: ja, PRO nötig** (gleiche Technik, gleiche Hilfe); offen bis zum Test in der App | [N1][C1] |
| Ist das mit Kleinanzeigen vereinbart? | Nur Eigenangabe "abgestimmt, in Kontakt". Auf mydealz fragen Nutzer, ob Kleinanzeigen das erlaubt. Eine offizielle Aussage von Kleinanzeigen fehlt | **vermutet: Duldung**, kein Vertrag belegt | [R4 A.2][C3] |

**Prüfschritt (ohne Kosten):** clasify-Android-App oder TestFlight installieren, mit einem **privaten** Kleinanzeigen-Testkonto "Verbinden" versuchen und die Meldung festhalten. Das entscheidet, ob clasify Privatleute bei Kleinanzeigen wirklich bedient.

Quellen zu Abschnitt 7:
- K1 https://www.techbook.de/shop-pay/shops-marktplaetze/kleinanzeigen-kuenstliche-intelligenz
- K2 https://ohn.haendlerbund.de/themen/marktplaetze/kleinanzeigen-leicht-inserieren-ki
- K3 https://t3n.de/news/?p=1701802
- K4 https://www.mobiflip.de/kleinanzeigen-startet-ki-revolution-so-einfach-war-inserieren-noch-nie/ ; https://www.mobiflip.de/?p=471571
- K5 https://www.mobiflip.de/?p=495467
- K6 https://t3n.de/news/ki-soll-auf-kleinanzeigen-antworten-formulieren-und-immobiliendetails-erklaeren-1752076/ ; https://onlinemarktplatz.de/268756/kleinanzeigen-ki/
- C1 https://clasify.com/business/help/kleinanzeigen-konto-verbinden ; https://clasify.com/business/help/flinkanzeigen-verbinden-und-nutzen
- C2 https://kleinanzeigen-ratgeber.de/accounts-erklaert/ ; https://themen.kleinanzeigen.de/gewerblich-handeln/
- C3 https://www.mydealz.de/deals/kleinanzeigen-enhanced-black-week-70-dauerhaft-auf-privaten-jahreslizenzen-17-21112025-2671887
- C4 https://apps.shopify.com/clasify?locale=de
- C5 https://www.kleinanzeigen.de/pro/kleinanzeigen-enhanced

Alle nur als Suchauszug gelesen; direkt abrufbar war keine dieser Seiten.

---

## Quellen

**Eigene Vorarbeiten:**
- R1 `plattformen/recherche.md`
- R2 `plattformen/recherche-teil2.md`
- R3 `plattformen/vertiefung.md`
- R4 `plattformen/clasify-recht.md`
- KV, APP, SOLL: `Apps/Wiederwert/docs/konkurrenz-vergleich.md`, `APP.md`, `SOLL.md`, `Sources/PriceChoice.swift`, `Sources/Selling.swift` (Zweig `claude/project-thread-e4wcma`, `1ccc77fe`)
- N1 Bildschirmfoto der clasify-App vom Inhaber, 7.12.2026 (über den Koordinator)

**App Store (Abruf 7.12.2026):**
- Q1 Apple Such- und Abfrage-Schnittstelle: https://itunes.apple.com/search , https://itunes.apple.com/lookup (Rohdaten: `plattformen/itunes/search.txt` und `*.json`)
- Q2 FlipFast: https://apps.apple.com/de/app/id6769902890
- Q3 Vendly: https://apps.apple.com/de/app/id6789630023
- Q4 Listed AI: https://apps.apple.com/de/app/id6746462486
- Q5 Hero: https://apps.apple.com/us/app/id6479718293
- Q6 SellRaze: https://apps.apple.com/us/app/id6455042085
- Q7 Vendoo: https://apps.apple.com/us/app/id1612168777
- Q8 Crosslist: https://apps.apple.com/us/app/id6756124351
- Q9 PrimeLister: https://apps.apple.com/us/app/id6478108527
- Q10 Vintly: https://apps.apple.com/de/app/id6803984030 ; VintSnap: https://apps.apple.com/app/id6761385561

**Weitere Quellen:**
- Q11 clasify: https://apps.shopify.com/clasify ; https://chrome-stats.com/d/com.clasify.app (nur Suchauszug) ; https://play.google.com/store/apps/details?id=com.clasify.app (nicht abrufbar)
- Q12 Kleidio (Suchauszüge): https://kleidio.com/ ; https://kleidio.com/crosslisting ; https://chromewebstore.google.com/detail/kleidio-publish/hkfanceghligfeboolafmhogdekdenpm ; https://www.vintagelab.org/blog/vinted-listing-erstellen-flipflow
- S1 Vinted ohne Foto-KI (Suche ohne Treffer): https://www.oekotest.de/freizeit-technik/ki-bilder-auf-vinted-co-ist-das-erlaubt_601462_1.html ; https://www.mobiflip.de/ki-auswertung-bei-vinted-nutzerinhalte-werden-trainingsmaterial/
- S2 Vendoo-Preise: https://vendoo.co/pricing ; https://techyorker.com/products/vendoo/ ; https://nifty.ai/post/vendoo-review
- S3 Crosslist-Preise: https://crosslist.com/pricing ; https://pricingsaas.com/companies/crosslist ; Crosslist Gebiete: https://crosslist.com/ai-info
- S5 Closo: https://help.closo.co/a/subscription-plans-comparison-2026 ; https://closo.co/pages/pricing ; https://flowlister.com/vs-closo/
- S6 Flyp: https://crosslist.com/blog/flyp-cost ; https://chromewebstore.google.com/detail/crosslister-by-flyp/kbflhgfmfbghhjafnjbgpiopcdjeajio/reviews ; https://nifty.ai/post/flyp-review
- S7 Nifty: https://docs.nifty.ai/getting-started/choosing-a-plan ; https://docs.nifty.ai/crosslisting/smart-credits
- S8 "Reeva" (nicht gefunden): Apple-Suche [Q1] und Websuche ohne Treffer
- eBay KI DE: https://www.techbook.de/shop-pay/shops-marktplaetze/ebay-angebot-ki-foto
- Kleinanzeigen KI: https://www.mobiflip.de/?p=495467

**Videos** (Gemini, ein Video je Aufruf; Minuten beziehen sich auf das jeweilige Video):

| Nr | Video | Inhalt |
|---|---|---|
| V1 | https://www.youtube.com/watch?v=4arm6Bl6KU0 | 0:19, Werbeclip "Sell stuff fast with AI", Zuordnung zu Hero über den Videotitel [unsicher] |
| V2 | https://www.youtube.com/watch?v=cYxoHpI2J08 | Vendoo-iPhone-App, 24:35, ausgewertet bis 20:00 |
| V3 | https://www.youtube.com/watch?v=LN2-tMALb3I | Crosslist-Vorführung, 5:30 |
| V4 | https://www.youtube.com/watch?v=uHhDvZ7v_20 | Closo, 1:00 |
| V5 | https://www.youtube.com/watch?v=6y6x-iZeM_A | Flyp, 20:48, bis 20:00 |
| V6 | https://www.youtube.com/watch?v=9-6USrefxJs | List Perfectly, 27:12, bis 20:00 |
| V7 | https://www.youtube.com/watch?v=xU4P7MOVJrc | Nifty, 3:51, kein Bildschirm zu sehen, wenig ergiebig |
| V8 | https://www.youtube.com/watch?v=mZh7d9yYMNk | eBay-App Magical Listing, 8:42 |
| V9 | https://www.youtube.com/watch?v=jstwRgqHxmA | Kleinanzeigen Anzeige aufgeben, Web, 2:25 |
| – | https://www.youtube.com/watch?v=3O1rD3a2srw | Nifty, abgelehnt (403) |

Frühere Videos stehen in [R2], [R3] und [KV].

**Verbrauch Gemini:** 517.920 Eingabe- und 11.012 Ausgabe-Tokens (9 Aufrufe). Bei angenommenen 1,50 USD je Million Eingabe-Tokens [unsicher] sind das etwa 0,80 USD. Drei lange Videos (V2, V5, V6) machten 397.203 Tokens aus (77 %).
