# Belego – Begründung je Bildschirm (bevorzugte Fassung, Stand 18.12.2026)

So ist die App gebaut, warum, und welche Alternativen fertig bereitliegen. Regel: `koordination/ENTSCHEIDUNGSWEG.md` Nr. 8–11.
Kurzliste aller Entscheidungen: `koordination/entscheidungen/boerse.md` (Zweig `claude/project-thread-cznay1`).
Bilder der gebauten App: `docs/screenshots/Boerse-*.jpg` (Simulator, Beispiel-Depot). Stand 18.12.: 8 Fotos liegen vor (Depot, Depot Österreich/dunkel, Fragebogen, Ausschüttungen, Ich, Grafit-Alternative); die übrigen 8 legt der Foto-Lauf 50307630528 automatisch ab, sobald ein Mac frei ist. Die Fotos zeigen noch die alte Reiter-Beschriftung „Ausschüttungen“ (jetzt kurz „Erträge“, siehe Menü). Entwürfe: `Apps/Boerse/entwuerfe/`.

Belege, auf die sich alles stützt:
- **Markt** (`LEITBILD.md`): TradingView (Branchenführer, DE 4,8 bei 38.734 Bewertungen, US 4,8 bei ~382.000), getquin (DACH-Depot-Tracker, DE 4,5 / 7.688), Parqet (DE 4,6 / 6.733).
- **45 Videos** zu getquin/Parqet/TradingView (`docs/leitbild/videos/Depotlupe/` auf cznay1) → `SOLL.md` §11 (9 Punkte, alle eingebaut).
- **Bewertungen**: häufigste Klagen bei den Großen: Bank-Anbindung bricht ab, zu viel Gemeinschaft/Werbung, zu kompliziert für Einsteiger, Daten in der Cloud.
- **Abstimmung** in 3 Runden: Claude-Unteragent blind + Astra (zweites Modell) blind (`entwuerfe/abstimmung.md`, `bewertung*.md`, `runde2/`).
- **Messlatte** (`docs/MESSLATTE.md`), **Design-Standard** (`koordination/DESIGN_STANDARD.md`: weiß, leicht, ein frischer Akzent, kein KI-Look).

---

## Die ganze App

| Punkt | Gewählt | Warum | Alternativen (wann besser) | Vorbereitet |
|---|---|---|---|---|
| **Name** | Belego | Blind Platz 1 bei Claude-Unteragent (3,90) und Astra (4,40) aus 12 Namen; „Beleg“ steckt drin = Kern der App; in 8 Sprachen gut sprechbar | **Notavo** (wenn die Markenprüfung „Belego“ wegen „LEGO“ scheitert), **Listelo**, Folivo, Kapira | `marke/` (alle Kandidaten mit Prüfung); Name steht nur in Texten, Wechsel ≈ 1 Stunde |
| **Logo** | weißes „b“ auf Petrol, der Bauch ist ein Beleg mit zwei Zeilen | eigenständig, kein Chart-Pfeil, kein Bullen-/Münzsymbol wie bei der Konkurrenz | Beleg-Ecke ohne Buchstabe; Lupe über Beleg (alter Arbeitsname Depotlupe) | `marke/icon_belego.py`, `icon_motif.py` (Bild per Skript neu erzeugbar) |
| **Grundstil** | **Lagune**: reines Weiß, Karten zart wassergrün #F1F7F8, Akzent Petrol #005C6F, Magenta nur für „bitte prüfen“, Sora (Zahlen/Titel) + Figtree (Text) | Blind Platz 1 bei beiden Bewertern; ruhig, leicht, modern (Cal-AI-Richtung); weit weg von getquin (dunkel, Blau-Lila, Kurven) | **Weißraum** (Tannengrün; besser, wenn es noch nüchterner wirken soll – aber nahe am getquin-Grün), **Grafit** (Schwarz/Kobalt auf Hellgrau; besser für eine sehr sachliche, „Bank-artige“ Wirkung), Gletscher (Beere), Astra „Lichtmaß“ (Himbeere) | Bild `entwuerfe/bilder/stile.jpg`; **Weißraum und Grafit fertig im Code** (`Sources/Stil.swift`, Schalter `stil.variante`), Fotos `Boerse-9-alt-*.jpg` |
| **Bezahlmodell** | Abo „Plus“: 19,99 €/Jahr mit 7 Tagen gratis oder 2,99 €/Monat; kein Wochenabo | Messlatte Nr. 23 (kein Wochenabo); getquin Premium 89,99 €/Jahr, Parqet Plus ~100 €/Jahr (`LEITBILD.md`) – Belego ist bewusst viel günstiger, weil schmaler; gratis bleibt echt nutzbar | Einmalkauf 29,99 € (besser, falls Bewertungen Abo-Unmut zeigen); nur Jahresabo | Produkt-IDs `depotlupe.plus.yearly/monthly` in `Recipe.swift`; Preise legt Niels bei Apple fest |
| **Gratis-Teil** | Handeingabe, Wörterbuch, 10 Positionen, 3 gelesene Dokumente | „Ehrliche Bezahlseite“: erst ausprobieren, dann zahlen | 5 Dokumente gratis (mehr Probe, weniger Abschlüsse) | Zahlen in `Recipe.swift` (`gratisDokumente`, `gratisPositionen`) |
| **Datenweg** | Alles auf dem iPhone: Texterkennung mit Apple Vision, Speicher SwiftData; kein Konto, keine Bank-Anbindung, nichts wird übertragen | Bankdokumente sind heikel; Bewertungen der Großen klagen über abbrechende Bank-Anbindung und Cloud-Zwang; Apple 4.3: klar eigene Nische | KI-Auslesen über den Proxy (genauer bei schlechten Fotos), nur mit Zustimmung und geschwärzt | Proxy-Rezept-ID `depot` reserviert, Fassung 1 nutzt ihn nicht |
| **Kurse** | Keine laufenden Kurse; Werte laut letztem Auszug, Datum immer sichtbar | Keine Lizenzkosten, keine Verträge; passt zur Nische „eigene Belege verstehen“ | Kursdienst mit Lizenz (später, Geld = Niels) | Hürde in `koordination/HUERDEN.md` |
| **Menü** | 5 Reiter unten: Depot · Erträge · **Erfassen (Mitte)** · Wissen · Ich (Reiter „Erträge“, weil „Ausschüttungen“ in der Leiste umbrach; der Bildschirm heißt weiter „Ausschüttungen“) | Erfassen ist die häufigste Handlung (Video-Auswertung); Mitte = mit dem Daumen erreichbar | Reiter mit Pille (s3-v2), schwebende Leiste (s3-v3), Reiter oben (s3-v5) | Bilder `entwuerfe/bilder/s3-v*.jpg`; Leiste kommt aus dem Kern (`LayoutVariants`, Variante „dock“) |
| **Sprachen** | 8 (DE, EN, FR, ES, IT, NL, PL, PT) + „Wie das iPhone“ | Projektregel; Astra hat 322 Textstellen gegengelesen (307 übernommen) | – | `Resources/*.lproj`, `scripts/check_strings.py` grün |

---

## 1 Einstieg und Fragebogen

![Begrüßung](../../docs/screenshots/Boerse-1-begruessung.jpg) ![Fragebogen Land](../../docs/screenshots/Boerse-1-fragebogen-land.jpg)

- **Nutzerziel:** in unter einer Minute verstehen, was die App tut (und was nicht: keine Beratung), Land wählen (DE/AT/CH bestimmt das Steuer-Zählwerk).
- **Warum so:** kurzer Fragebogen statt Konto-Anlage (getquin verlangt Konto, Bewertungen klagen darüber). Land zuerst, weil Freibetrag (DE), KESt (AT) und Verrechnungssteuer (CH) völlig verschieden sind.
- **Annahmen:** Zielgruppe DACH; wer kein Depot hat, kann trotzdem das Wörterbuch nutzen.
- **Alternativen:** (a) gar kein Fragebogen, Land aus der Region des iPhones – besser, wenn Abbrüche im Fragebogen hoch sind; (b) längerer Fragebogen mit Depotbank – besser für genauere Erkennung, aber langsamer.
- **Vorbereitet:** Fragen in `Recipe.swift`; Land lässt sich jederzeit unter „Ich“ ändern.

## 2 Startplan

![Startplan](../../docs/screenshots/Boerse-2-startplan.jpg)

- **Nutzerziel:** wissen, welche drei Schritte zum ersten vollständigen Bild führen (erstes Dokument, Freistellungsauftrag, Ausschüttung).
- **Warum so:** Videos zeigen, dass Einsteiger bei leeren Startseiten aufgeben; ein Plan mit Häkchen führt.
- **Alternativen:** Beispiel-Depot zum Anschauen statt Plan (besser zum Zeigen, schlechter für echte Nutzung).
- **Vorbereitet:** Beispiel-Depot existiert (`DemoDaten.swift`, für Bildschirmfotos).

## 3 Depot (Start)

![Depot](../../docs/screenshots/Boerse-3-depot.jpg) ![Depot Österreich](../../docs/screenshots/Boerse-3-depot-oesterreich.jpg) ![Depot dunkel](../../docs/screenshots/Boerse-3-depot-dunkel.jpg)

- **Nutzerziel:** auf einen Blick: Was ist mein Depot laut Auszug wert, was habe ich bezahlt, wie viel steuerfrei ist noch übrig, was kostet es mich im Jahr.
- **Gewählt:** Platz 1 **astra-y** – Kopf als ausgeschriebener Satz („Ihr Depot ist … wert. Bezahlt haben Sie …“), Freibetrag und Kosten in einer Karte, Positionen als ruhige Liste mit Summenzeile, keine Gewinn-Grün/Verlust-Rot-Farben auf dem Start, „laut Auszug vom …“.
- **Warum:** Claude blind Runde 2 Platz 1 (4,15), Astra Runde 3 Platz 1. Getquin/TradingView stellen Kurve und Zeitraum-Chips in die Mitte – das verleitet zum Handeln und täuscht Aktualität vor, die ohne Kursdaten nicht ehrlich wäre. Kopie-Gegenprobe zu getquin bestanden (Sperrkriterien in `entwuerfe/abstimmung.md`).
- **Annahmen:** Einsteiger lesen einen Satz leichter als eine Kennzahlen-Kachel.
- **Alternativen:** claude-v4 „Waage statt Kurve“ (`entwuerfe/bilder/s1-v4.jpg`) – besser, wenn Streuung wichtiger ist als Kosten; astra-x (`entwuerfe/astra/bilder/`) – besser bei sehr vielen Positionen; v3 „Zählwerk zuerst“ – besser für reine Steuer-Nutzer; Marktführer-Nachzeichnung v1 (nur zum Vergleich, wird nie gebaut).
- **Vorbereitet:** alle Varianten als Bild und HTML (`entwuerfe/html/s1-v*.html`, `runde2/s1.jpg`); Grundstile Weißraum/Grafit umschaltbar (`Boerse-9-alt-*-depot.jpg`).

## 4 Erfassen (Beleg lesen und prüfen)

![Erfassen](../../docs/screenshots/Boerse-4-erfassen.jpg)

- **Nutzerziel:** Abrechnung fotografieren oder PDF teilen, gelesene Werte schnell und sicher bestätigen.
- **Gewählt:** **claude-v2 „Gelesene Zeilen“ mit Element aus v4**: jede Zeile mit Haken oder „bitte prüfen“ (Magenta), unsichere Felder einzeln groß bestätigen, Speichern erst danach, Rechenprobe Stück × Kurs, Bildausschnitt der Originalzeile (nur im Speicher), mehrere Dokumente nacheinander („Dokument 2 von 5“), Handeingabe mit eingeklappten Gebühren und „Speichern und nächste“. Der Leser kennt klassische deutsche Bank-Abrechnungen, Neobroker-Sparpläne (Tabellenzeile „0,5873 Stk. 102,16 EUR 60,00 EUR“), österreichische Belege (KESt, eigene/fremde Spesen, „Zu Ihren Lasten“) und Schweizer Belege (Verrechnungssteuer, Valor, 1'234.50) – 6 Musterbelege als Freigabetest in `Tests/BoerseTests.swift`.
- **Warum:** beide Bewerter einig (Runde 2). Getquin startet mit einem leeren Formular – genau das wollen Einsteiger nicht. Bewertungen: falsch erkannte Werte sind der größte Ärger bei Beleg-Apps → deshalb Einzelbestätigung und Rechenprobe.
- **Alternativen:** v3 „Markiertes Foto“ (besser bei sehr unübersichtlichen Belegen), v4 „Eine Zeile zur Zeit“ (besser für sehr Unsichere, aber langsamer), v5 „Stapel und Felder“ (gesperrt: zu nah an getquin).
- **Vorbereitet:** Bilder `entwuerfe/bilder/s2-v*.jpg`, `runde2/s2.jpg`; Grundstile umschaltbar (`Boerse-9-alt-*-erfassen.jpg`).

## 5 Position (ein Wertpapier)

- **Nutzerziel:** „Was habe ich?“ und „Was habe ich bezahlt?“ für ein Wertpapier.
- **Gewählt:** **astra-y**: Bestand entsteht sichtbar aus den Käufen (mit Gebühr je Kauf), „Wert laut Depotauszug vom …“, Differenz nachrangig und „ohne Ausschüttungen“, keine Renditeprozente, ausschüttend/thesaurierend erklärt, bereits ausgezahlte Beträge.
- **Warum:** Rangsumme beider Bewerter (Patt mit claude-v5 aufgelöst). Renditeprozente ohne laufende Kurse wären irreführend.
- **Alternativen:** claude-v5 (Zeitleiste; besser bei langen Kaufhistorien), claude-v2 (kompakte Karte).
- **Vorbereitet:** `entwuerfe/bilder/s4-v*.jpg`, `runde2/s4.jpg`.

## 6 Auswertung (zweite Ebene im Depot)

- **Nutzerziel:** Wo liegt zu viel Gewicht, was kostet das Depot je 100 €?
- **Gewählt:** **claude-v4 „Von je 100 €“**: 100 Punkte nach Land/Branche/Anbieter, Anteil ohne Angabe hellgrau „offen“, „Und je 100 € kosten Sie im Jahr …“, Quelle und Stand.
- **Warum:** beide einig (Astra Platz 1, Claude Platz 2; Claude-Platz-1 v3 hatte Kassenbon-Anklang = Sperre). „Von je 100 €“ versteht jeder ohne Prozentrechnung; Feststellung statt Rat (keine Anlageberatung).
- **Alternativen:** v3 Kosten im Mittelpunkt (besser für reine Kostensparer), v2 Balken.
- **Vorbereitet:** `entwuerfe/bilder/s5-v*.jpg`, `runde2/s5.jpg`.

## 7 Ausschüttungen

![Ausschüttungen](../../docs/screenshots/Boerse-5-ausschuettungen.jpg)

- **Nutzerziel:** Wann kam wie viel netto, wie viel Steuer wurde einbehalten?
- **Gewählt:** **astra-y**: Monatsliste (Wertpapier, Datum, netto, Steuer), „Netto gutgeschrieben · Stand …“, „Aus n erfassten Gutschriften“, Jahreswechsel mit Pfeilen, keine Prognose in dieser Ansicht.
- **Warum:** beide Platz 1. Prognosen ohne Datenquelle wirken wie Versprechen; Astra und der Unteragent haben das als Risiko markiert.
- **Alternativen:** claude-v2 Monatsstreifen mit Schätzung nach Vorjahr (besser für Planer – Schätzung bleibt als Rechenbaustein im Code: `Rechner.erwartetProMonat`), astra-x Kalender-Raster.
- **Vorbereitet:** `entwuerfe/bilder/s6-v*.jpg`, `runde2/s6.jpg`.

## 8 Wissen

![Wissen](../../docs/screenshots/Boerse-6-wissen.jpg)

- **Nutzerziel:** Begriffe aus den eigenen Unterlagen verstehen (TER, Vorabpauschale, thesaurierend …).
- **Gewählt:** **astra-x „Wörter am eigenen Beleg“**: oben ein Begriff aus der eigenen neuesten Abrechnung mit den eigenen Zahlen („Betrag + Gebühr = Summe“), darunter Suche und alle Begriffe.
- **Warum:** beide einig. Getquin zeigt hier Gemeinschafts-Beiträge – Bewertungen nennen das Ablenkung; das eigene Beispiel erklärt besser als jeder Text.
- **Alternativen:** claude-v2 Liste mit Pille (besser offline-schlicht), claude-v4.
- **Vorbereitet:** `entwuerfe/bilder/s3-v*.jpg`, `runde2/s3.jpg`.

## 9 Ich (Profil)

![Ich](../../docs/screenshots/Boerse-7-ich.jpg) ![Ich französisch](../../docs/screenshots/Boerse-7-ich-franzoesisch.jpg)

- **Nutzerziel:** Land, Freistellungsauftrag, Sprache, Export, App-Sperre, Daten löschen, Abo – und sehen, was die App über einen weiß.
- **Gewählt:** **claude-v4 „Was die App von Ihnen weiß“** (3 Zähler: Dokumente, Positionen, Buchungen – alles nur auf diesem iPhone).
- **Warum:** beide einig; macht den Datenweg sichtbar (Vertrauen bei Bankdaten).
- **Alternativen:** claude-v2 klassische Einstellungsliste (besser, wenn Nutzer nur schnell etwas umstellen wollen).
- **Vorbereitet:** `entwuerfe/bilder/s7-v*.jpg`, `runde2/s7.jpg`.

## 10 Bezahlseite

![Bezahlseite](../../docs/screenshots/Boerse-8-bezahlseite.jpg)

- **Nutzerziel:** ehrlich sehen, was gratis bleibt und was Plus bringt.
- **Gewählt:** Kern-Bezahlseite in der ruhigen Ausführung („calm“), Tabelle gratis/Plus, Jahresabo vorausgewählt, 7 Tage gratis klar mit Datum, kein „monatlich kündbar“ beim Jahresabo, Wiederherstellen sichtbar.
- **Warum:** Messlatte „ehrliche Bezahlseite“; Astra hatte einen irreführenden Satz in einem Entwurf gefunden – entfernt.
- **Alternativen:** Kern-Ausführungen der Bezahlseite (`LayoutVariants.paywall`), z. B. mit großem Nutzenbild – besser für höhere Abschlüsse, aber lauter.
- **Vorbereitet:** Ausführung ist eine Zeile in `Recipe.swift` (`paywall: .calm`).

---

## Was bewusst fehlt (und warum)
- Kurven/Charts, Kursalarme, Gemeinschaft, Kauf/Verkauf: das wäre eine weitere Chart-App (Apple 4.3) und Richtung Anlageberatung.
- Bank-Anbindung: Hauptquelle schlechter Bewertungen bei den Großen; Datenschutz.
- Prognosen: ohne Datenquelle nicht ehrlich.
