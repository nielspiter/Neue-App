# Etapio (Einrichten mit KI): Begründung je Bildschirm

Stand 18.12.2026, Konto 1 (Besitzer-Chat „einrichten“). Regel: `koordination/ENTSCHEIDUNGSWEG.md` Nr. 8–11 auf `cznay1`.
Der Entscheidungsweg mit Datum steht in `koordination/entscheidungen/einrichten.md` (cznay1), die Blindtests in `entwuerfe/abstimmung.md`.
Bildpfade sind relativ zu diesem Ordner. „L“ bedeutet: so macht es der Marktführer (nachgezeichnet, keine fremden Bilder).

---

## A. Die ganze App

| Punkt | Gewählt | Warum | Alternativen (wann besser) |
|---|---|---|---|
| **Marktführer / Leitbild** | Home AI (HUBX), US 4,5 bei ca. 160.550 Bewertungen | meiste Bewertungen der Gattung (Leitbild-Verfahren Schritt 1), siehe `LEITBILD.md` | AI Decor, DecAI: jünger und weniger Bewertungen, dienen nur zum Abgleich |
| **Kernidee** | Foto des echten Raums → **Plan für genau diesen Raum**: was bleibt, was sich ändert, Farben, Preise, Schritte, Fahrplan | Die häufigsten Beschwerden beim Marktführer sind verzerrte Räume, nicht kaufbare Möbel und teure Wochenabos (LEITBILD 5a, 15 Videos). Ein umsetzbarer Plan hebt sich klar ab und ist eigener Nutzen nach Apple-Regel 4.3. | **Bild-Umgestaltung** wie beim Marktführer: besser für „Wow“ im Store, braucht aber laufende Bildkosten und einen Bild-Ausgang im Proxy (Geld, also Inhaber). Vorgemerkt als Fassung 2 (`fragen/einrichten-bildki.json`). |
| **Name** | „Etapio“ (Untertitel DE „Vom Foto zum Einrichtungsplan“) | international aussprechbar, „Etappe“ passt zum Fahrplan. Verworfen wurden Tracea (klingt wie „trachea“), Planido (PLANIO) und Plotta (PLOTA). Claude und Astra waren einig (`marke/namen.md`). | Arbeitsname „Wohnidee“: nur DE. Markenprüfung steht noch aus (`FUER_NIELS_AM_ENDE.md`). |
| **Logo** | E „Stufenregal“ | Blindwertung über 7 Entwürfe: E 22, D 21, F 21, G 20, A 19, C 18, B 17. Claude und Astra einig (`marke/logo.md`). | D (21 P., ruhiger), F „Nächster Raum“ (21 P., Bogen und Stufen). Alle liegen als SVG in `marke/logo/`, eine Übersicht in `marke/logo/logo-etapio-r2-entwuerfe.png`. |
| **Grundstil** | „Etapio leicht“: weiß, kühles Grau, SF Pro, **ein** Akzent Ultramarin #2B3BE8, Radius 20, Kapsel-Knöpfe, halbfett | DESIGN_STANDARD 23:25 verlangt hell, SF Pro, einen Akzent, Radius 16–24, keine Serifen und kein Beige. Grundlage ist der frühere Stil „Grundriss“, auf den sich Claude und Astra in 2 Runden geeinigt hatten. | „Grundriss“ mit Maßketten und Monospace-Ziffern (`entwuerfe/astra/bilder/grundriss-*`): eigenständiger, aber verstößt gegen den Standard. „Webkante“ (`entwuerfe/astra/bilder/webkante-*`): textiler und wärmer. „Delfter Fliese“ (`entwuerfe/v4/bilder/delft-*`): kräftig blau-weiß, im Claude-Blindtest auf Platz 1 der Stile, für eine Massen-App aber zu eigen. „Pflaume & Rosé“ (Fassung 3): mit Serifen, nicht standardkonform. |
| **Bezahlmodell** | 3 Vorschläge gratis, dann Abo **29,99 €/Jahr** (7 Tage gratis) oder **5,99 €/Monat**, kein Wochenabo | Teure Wochenabos sind der Hauptärger in den Bewertungen des Marktführers. Ehrliche Bezahlseite nach der Messlatte (A4). | 24-Stunden-Pass (aus den Videos): nur Vorschlag, Geld entscheidet der Inhaber. |
| **Datenweg** | Fotos bleiben auf dem iPhone. Zur Auswertung geht nur das Foto kurz über unseren Proxy (Rezept `interior`) an die KI, gespeichert wird nichts. Im Profil steht das Datenblatt „Was wird übertragen?“. | Kein Video der Konkurrenz zeigt Datenschutz, das ist eine Lücke, die wir füllen (Abgleich 15 Videos). | Nur auf dem Gerät (Apple-KI): keine Kosten, aber heute nicht gut genug für Raumpläne. |
| **Sprachen** | DE, EN, FR, ES, IT, PT, NL, PL, umschaltbar im Profil → Sprache | Auftrag des Inhabers vom 14.12. | n/a |
| **Menüleiste** | schwebende Leiste mit 4 Reitern und rundem Kamera-Knopf (kommt aus dem gemeinsamen Kern) | geringste Tipp-Zahl zur Kamera; neue Apps dürfen den Kern nicht ändern | Leiste-B1 / Menüleiste-L (Werkzeuge · Erstellen · Entdecken · Profil wie beim Marktführer). Offen: Blindtests 2–5 nennen die gemeinsame Leiste als Hauptgrund für „ähnelt anderen Apps“, das ist an die Steuerung gemeldet (16.12.). |

---

## B. Je Bildschirm

### 1. Begrüßung / Fragebogen
![gewählt](../../docs/screenshots/Wohnidee-1-begruessung.jpg)
- **Ziel:** in Sekunden verstehen, was die App tut, und mit dem ersten Foto beginnen.
- **Warum so:** Bausteine aus dem Kern (Fragebogen, Zustimmung zur KI-Auswertung), nur so viele Fragen wie für den Vorschlag nötig: Raumart, Stil und Budget kommen später im Ablauf. Beim Marktführer kommt die Bezahlseite vor dem ersten Ergebnis. Bei uns gibt es zuerst einen Gratis-Vorschlag (Messlatte, ehrliche Bezahlseite).
- **Annahmen:** 3 Gratis-Vorschläge reichen, um den Nutzen zu zeigen.
- **Alternativen:** Bezahlseite direkt nach dem Fragebogen wie beim Marktführer: bringt mehr Umsatz am ersten Tag, ist aber unehrlich gegenüber der Messlatte.
- **Vorbereitet:** Varianten des Fragebogens über `LayoutVariants` im Kern (Recipe-Einstellung).

### 2. Start („Ideen“)
![gewählt](../../docs/screenshots/Wohnidee-2-start.jpg)
- **Ziel:** Wer angefangen hat, sieht seinen Raum und den nächsten Schritt. Wer neu ist, findet den Weg zur Kamera.
- **Warum so:** Zusammenführung „M“ aus eigener P1 und Astra V3: aktiver Raum oben mit großem Bild, darunter weitere Räume und die Werkzeuge. Der Blindtest der Entwürfe (Claude) setzte Astras „offenes Musterbuch“ auf Platz 1 (4,15). Blindtests 4 und 5 führten zu: zweiter Kamera-Knopf nur ohne Räume, „Werkzeuge“ statt „Verzeichnis“.
- **Annahmen:** Die meisten Nutzer arbeiten an 1–3 Räumen gleichzeitig.
- **Alternativen:**
  - `entwuerfe/v4/bilder/Startseite-L.jpg`: Werkzeug-Raster wie beim Marktführer. Besser, wenn die App vor allem Bilder erzeugen soll (Fassung 2).
  - `entwuerfe/astra/bilder/grundriss-Startseite-Astra-A1.jpg`: offenes Musterbuch, eher Inspiration als Plan.
  - `entwuerfe/bilder/Start-A1.jpg`: eine große Hauptaufgabe, besser für Neulinge ohne Räume.
  - `entwuerfe/v5/bilder/leicht-Startseite-M.jpg`: Entwurf im neuen Stil.
- **Vorbereitet:** Die Entwürfe liegen als Bilder vor. Im Code gibt es zwei Zustände: ohne Räume mit großem Kamera-Knopf, mit Räumen mit Hauptkarte.

### 3. Stil und Budget
![gewählt](../../docs/screenshots/Wohnidee-3-stil-budget.jpg)
- **Ziel:** Stil und Budget mit möglichst wenigen Tipps festlegen.
- **Warum so:** Der Marktführer braucht einen Assistenten mit 4 Schritten. Wir zeigen 16 Stile und das Budget auf **einem** Bildschirm, danach Foto, danach Vorschlag. Claude, Zweitbewerter und Astra hatten das auf Platz 1. Der Claude-Blindtest der Entwürfe sah „Stoffregister“ (Astra A1) mit 4,60 vorn, umgesetzt als Bildkacheln im 2er-Raster. Mit „Stil aus Foto“ kann ein zweites Foto als Vorlage dienen (Wunsch aus den Videos).
- **Annahmen:** Budget in Euro-Stufen reicht, ein Schieberegler ist nicht nötig.
- **Alternativen:**
  - `entwuerfe/v4/bilder/StilundBudget-L.jpg`: 4-Schritte-Assistent. Besser für sehr unsichere Nutzer.
  - `entwuerfe/bilder/Kernablauf-A2.jpg`: eigenes Foto bleibt groß sichtbar, Stile als Band zum Wischen.
  - `entwuerfe/bilder/Kernablauf-B2.jpg`: große Kacheln mit festem Blatt unten.
- **Aus Blindtest 5 umgesetzt (18.12., Bau am 19.12.):** Die Kachel „Passend“ ist jetzt eine Akzentfläche mit Funken, alle Kacheln sind gleich hoch, und das Budget steht über den Stilen, damit es ohne Scrollen sichtbar ist.

### 4. Ergebnis
![gewählt](../../docs/screenshots/Wohnidee-4-ergebnis.jpg)
- **Ziel:** ein umsetzbarer Vorschlag für genau diesen Raum.
- **Warum so:** Stil, Farbkarte (5 benannte Farben mit Zweck, teilbar oder kopierbar mit Farbcodes), „Bleibt, wie es ist“ und nummerierte Schritte mit Preisspanne, Dauer und Hinweis „selbst machen oder Fachbetrieb“. Das fehlt dem Marktführer (Ergebnis-A2 auf Platz 1, Blindtest der Entwürfe: „Einrichtungszettel“ 4,25).
- **Annahmen:** Preisspannen aus dem KI-Rezept sind als „geschätzt“ ehrlich gekennzeichnet (Vertrauens-Bausteine aus dem Kern).
- **Alternativen:**
  - `entwuerfe/v4/bilder/Ergebnis-L.jpg`: großes neues Bild mit Vorher-Knopf. Besser mit Bild-KI (Fassung 2).
  - `entwuerfe/bilder/Ergebnis-B1.jpg`: Foto mit Stilname als Titelbild.
  - `entwuerfe/bilder/Ergebnis-B2.jpg`: Nummern im Foto zeigen, wo jeder Schritt hingehört (braucht Positionsangaben der KI).
- **Vorbereitet:** Farbkarte teilen und kopieren. Bei echten Fotos erscheint das eigene Foto, in den Bildschirmfotos ein gezeichneter Beispielraum (Blindtest 5: wirkt wie Clipart, mit Bild-KI lösbar).

### 5. Meine Räume
![gewählt](../../docs/screenshots/Wohnidee-5-raeume.jpg)
- **Ziel:** Überblick über alle Räume, Fortschritt und Kosten.
- **Warum so:** eigene P1, im Blindtest der Entwürfe Platz 1 (3,95). Hervorgehobene Karte für den Raum in Arbeit, Fortschritt als Balken mit Prozent.
- **Alternativen:**
  - `entwuerfe/v4/bilder/MeineRäume-L.jpg`: Galerie der erzeugten Bilder.
  - `entwuerfe/astra/bilder/grundriss-MeineRäume-Astra-A1.jpg`: Musterbuch-Seiten.
  - `entwuerfe/bilder/Raeume-A2.jpg`: alle Räume als gleich große Kacheln.
- **Aus Blindtest 5:** Die Beispielräume für die Bildschirmfotos haben jetzt eigene Preisspannen passend zum Budget (Bau am 19.12.). Noch offen: Die Zeilen der weiteren Räume sind dicht.

### 6. Fahrplan
![gewählt](../../docs/screenshots/Wohnidee-6-fahrplan.jpg)
- **Ziel:** Schritt für Schritt umsetzen und abhaken. Das ist der Grund, die App länger zu behalten.
- **Warum so:** Zusammenführung „M“: „Als Nächstes“ groß, darunter eine Abhakliste (Astra A2 „Ein Handgriff nach dem anderen“, 4,50). Seit Blindtest 5 ist das Abhaken eine ruhige Zeile mit Kreis statt eines großen Knopfs.
- **Alternativen:**
  - `entwuerfe/v4/bilder/Fahrplan-L.jpg`: gibt es beim Marktführer nicht (Lücke).
  - `entwuerfe/bilder/Fahrplan-A1.jpg`: Zeitleiste.
  - `entwuerfe/bilder/Fahrplan-B2.jpg`: nur der nächste Schritt je Raum.

### 7. Profil
![gewählt](../../docs/screenshots/Wohnidee-7-profil.jpg)
- **Ziel:** Gratis-Kontingent, Sprache und Datenschutz auf einen Blick.
- **Warum so:** Profil V2 (Blindtest der Entwürfe Platz 1, 4,25) mit Datenblatt „Was wird übertragen?“. Die Gratis-Vorschläge erscheinen als Kästchen, gefüllt bedeutet noch übrig (Blindtest 5).
- **Alternativen:** `entwuerfe/v4/bilder/Profil-L.jpg` (Konto und Abo, schlicht) und `entwuerfe/bilder/Profil-B1.jpg`.

### 8. Bezahlseite
![gewählt](../../docs/screenshots/Wohnidee-8-bezahlseite.jpg)
- **Ziel:** ehrlich zeigen, was das Abo bringt und kostet.
- **Warum so:** Bezahlseite aus dem Kern mit Jahr und Monat, 7 Tagen gratis und klarer Kündigung. Es gibt kein Wochenabo und keinen versteckten Schließen-Knopf. Auch bei größter Schrift geprüft (`docs/screenshots/Wohnidee-bezahlseite-groesste-schrift.jpg`).
- **Alternativen:** andere Ausführungen der Bezahlseite über `LayoutVariants` im Kern.

---

## C. Blindtests (Claude-Unteragent, ohne Vorwissen)
| Nr. | Datum | Gegenstand | Leicht/modern | Mensch/KI | ähnelt andere Apps |
|---|---|---|---|---|---|
| 1 | 16.12. | Entwurf v5 (HTML) | nein | KI | nein |
| 2 | 16.12. | echte Fotos | nein | KI | ja |
| 3 | 16.12. | echte Fotos | ja (knapp) | KI | ja |
| 4 | 17.12. | echte Fotos | nein | KI | ja |
| 5 | 18.12. | echte Fotos | nein | KI | ja (Start ähnelt Briefklar) |
| 6 | 19.12. | echte Fotos | nein | KI | ja (Briefklar) |

Die wiederkehrenden Gründe sind das gemeinsame Kern-Gerüst (Leiste, Karten) und gezeichnete Platzhalter-Räume statt Fotos.
Beides lässt sich nur mit einer Änderung am Kern bzw. mit Bild-KI lösen. Es ist an die Steuerung gemeldet, und bis dahin gilt die bestehende Fassung.
