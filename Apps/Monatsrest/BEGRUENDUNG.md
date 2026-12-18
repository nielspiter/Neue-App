# Quedo – Begründung je Bildschirm (Abschlussbericht, Stand 18.12.2026)

Projekt „haushaltsbuch“, Ordner `Apps/Monatsrest`, Zweig `claude/haushaltsbuch-leitbild`. Entscheidungsweg mit Datum: `koordination/entscheidungen/haushaltsbuch.md` (Zweig `claude/project-thread-cznay1`).
Bildschirmfotos der gebauten App: `docs/screenshots/Monatsrest-*.jpg` (Simulator, Demo-Daten). Entwürfe und Alternativen: `entwuerfe/` (Claude-Varianten `bilder/<bildschirm>-1…5.jpg`, Astra-Varianten `astra/<bildschirm>-a/b.jpg`; Variante 1 ist immer die Nachzeichnung des Marktführers und wird nie gebaut).
Bewertung: feste Punkte A–F (Gewichte 25/20/15/10/20/10), Claude-Blindbewerter und Astra (OpenAI) blind, zwei Runden (`entwuerfe/abstimmung.md`, `bewertung.md`).

Belege, die überall gelten:
- **Marktführer** Finanzguru (DE, 4,7 ★ bei ca. 115–127 Tsd. Bewertungen, Umsatz 2025 ca. 40 Mio €), **Nr. 2** YNAB (US-Maßstab für Budget-Methode), **Nr. 3** Money Manager (Realbyte, Maßstab für Hand-Eingabe) – `LEITBILD.md`.
- **23 Videos** ausgewertet (`docs/leitbild/videos/Monatsrest/`, cznay1): Stärke des Marktführers ist die „taggenaue Prognose des frei verfügbaren Gehaltsrests“; Klagen: Bankverbindung bricht ab, Bargeld kaum erfassbar, Makler-Falle, kein Bargeld-Kassenbon.
- **Bewertungen im Store** (LEITBILD.md Abschnitt Bewertungen): Abbrüche der Bankverbindung, vieles nur im Abo, Datenschutz-Sorge → unser Platz: Haushaltsbuch **ohne Bank**, Kassenbon-Foto statt Kontozugriff.
- **Apple 4.3 (eigener Nutzen):** Bon-Foto mit KI, Kernzahl „Monatsrest / pro Tag noch“ statt Kontostand, Fixkosten vorab abgezogen, alles lokal ohne Konto.

---

## 0. Die ganze App

| Punkt | Gewählt | Warum | Alternativen (wann besser) | Vorbereitet |
| --- | --- | --- | --- | --- |
| **Name** | **Quedo** („Quedo: Haushaltsbuch“ / „Budget Planner“ …) | international (8 Sprachen gleich sprechbar), Bedeutung „was bleibt“ (span. *quedar*), Websuche 18.12. ohne Treffer in App Store/Marken | **Monatsrest** (bisheriger Arbeitsname; besser, wenn nur DACH-Markt), **Restino** (klingt nach Restaurant), Restavo (verworfen: Nähe zu „restavek“) | Name nur in `werkzeuge/texte.py` (Anzeigename, 3 Texte) + `STORE.md`; Wechsel = 1 Lauf des Skripts. Begründung: `marke/NAME.md` |
| **Logo** | **C3 „Tagesbalken“** (weiß–hellviolett, heute violett; Blindprüfung C2 7/10 Platz 1, danach verfeinert) | wiederholt das Markenzeichen des Start-Bildschirms, bei 60 px klar, kein Euro/Geldbörse/Kreisdiagramm wie bei der Konkurrenz | A/A2 Tagspur-Linie (besser, wenn die Linie Hauptelement wäre; klein wie Schieberegler), B „Q“-Ring (wirkt wie Lupe), C Balken auf Tönung | alle als SVG/PNG in `marke/`, Vergleich `marke/logos-vergleich.png` |
| **Grundstil** | **Tagspur**: Weiß #FFFFFF / Kühlgrau #F6F7FB, Irisviolett #6542CE, Manrope (Zahlen, Titel) + DM Sans (Text), keine schwarzen Knöpfe | einstimmig Platz 1 bei Claude-Blindbewerter und Astra (Runde 2); erfüllt DESIGN_STANDARD (leicht wie Cal AI, kein Beige, kein Grün-Grundton); Violett im Stilregister frei | **Frühlicht** (Weiß + Mohn-Koralle, schwarzer Hauptknopf; besser für eine „wärmere“ Marke), **Kobaltluft** (Blau; besser, wenn Banknähe gewünscht), **Glashaus/Himbeerluft** | im Code umschaltbar: `MRStil` (Profil → Aussehen): tagspur, fruehlicht, glashaus, himbeere, kobaltluft; Bilder `entwuerfe/astra/stil-*.jpg`, `bilder/stil-*.jpg` |
| **Farbe** | Violett #6542CE nur für Handlung/Auswahl; Rot #AD3956 nur für „über Plan“ | eine Akzentfarbe (DESIGN_STANDARD 2), Rot nur als Warnung | Koralle (Frühlicht), Kobalt | Farbwerte zentral in `MRStyle.make(_:)` |
| **Bezahlmodell** | Gratis: Eingabe von Hand ohne Grenze, 3 Töpfe, 10 Bon-Fotos/Monat. Premium 3,99 €/Monat oder 29,99 €/Jahr, 7 Tage gratis, bis 150 Bon-Fotos/Monat (faire Grenze, offen genannt) | Bewertungen klagen über „alles im Abo“ → Grundfunktion bleibt gratis; KI-Kosten fallen nur beim Bon an; ehrliche Bezahlseite (Zahl statt „∞“) | Einmalkauf (besser, wenn Bon-KI wegfiele), Wochenabo (nicht empfohlen, unfair), keine Grenze (nur bei sehr günstiger KI) | `AppRecipe.freeReceiptsPerMonth`, `premiumReceiptsPerMonth`, Produkt-IDs in `Recipe.swift`; Preise entscheidet Niels (`FUER_NIELS_AM_ENDE.md`) |
| **Datenweg** | Buchungen, Töpfe, Fixkosten nur auf dem iPhone (Datei mit Dateischutz); nur das Bon-Foto geht zur Auswertung an unseren Proxy, wird dort nicht gespeichert | Kernversprechen „ohne Bank, ohne Konto“; Datenblatt nennt genau das | iCloud-Abgleich (besser für Paare; Konto nötig – nicht gebaut), Bankanbindung (nur mit Ja des Inhabers, Lizenz/Geld) | CSV-Export im Profil; Proxy-Rezept `proxy/src/recipes/receipt.ts` |
| **Sicherheit** (neu 18.12.) | App-Sperre (Face ID/Code, aus) und „Beträge verbergen“ (Auge oben auf Monat, im Profil) | Leitbild zeigt App-Sperre beim Einrichten und Sichtschutz (Video-Auswertung, Empfehlung 7); Finanzdaten in der Bahn | App-Sperre immer an (zu streng für den Start) | Schalter `MRPrivacy` (`Sources/Views/PrivacyLock.swift`) |

---

## 1. Monat (Start)
Bild: `docs/screenshots/Monatsrest-3-monat.jpg` · Entwurf: `entwuerfe/astra/monat-a.jpg`

- **Nutzerziel:** in 0 Tipps sehen, was vom Monat noch bleibt und wie viel pro Tag – und was als Nächstes abgebucht wird.
- **Warum diese Lösung (Astra 1-a „Tageslinie“):** gemeinsamer Wert 90 vor Claude-V2 79. Große, leichte Zahl „Monatsrest“ (Manrope Light) + „pro Tag noch“ mit Tagesmarke, darunter Monatsstreifen (Tagessäulen, heute markiert), „Als Nächstes fällig“, „Zuletzt gebucht“. Video-Beleg: die Stärke des Marktführers ist genau diese Prognose (V1, V5, V12, V15–17) – wir zeigen sie ohne Bank. Unterschied zum Marktführer in Aufbau (Hauptelement Zahl statt Kontokarten, Diagrammart Streifen statt Ring, keine Kartenstapel) und Aussehen (Violett statt Petrol, keine Logos).
- **Annahmen:** Gehaltstag als Monatsbeginn ist für die meisten wichtiger als der Kalendermonat; Fixkosten werden vorab abgezogen.
- **Alternativen:** V2 „Leichte Zahl + Tagesstreifen“ (`bilder/monat-2.jpg`, fast gleich, mehr Weißraum – besser bei sehr kleinem Bildschirm); V4 „Monats-Lineal“ (`bilder/monat-4.jpg`, Claude-blind 85 – besser, wenn Nutzer die Aufteilung fix/ausgegeben/Rest sehen wollen); V3 „Pro Tag zuerst + Gläser“ (`bilder/monat-3.jpg`, besser für reine Tagesbudget-Nutzer); Astra 1-b (`astra/monat-b.jpg`).
- **Vorbereitet:** Antippen der Zahl zeigt die Restrechnung (Elemente aus V5 „Rechnung“). V2/V4 nur als Bild.

## 2. Ausgabe tippen (＋ → Ausgabe)
Bild: `docs/screenshots/Monatsrest-3-monat.jpg` (Plus-Menü) · Entwurf: `entwuerfe/astra/tippen-a.jpg`

- **Nutzerziel:** eine Barzahlung in 3 Tipps buchen.
- **Warum (Astra 2-a „Betrag zuerst“):** gemeinsam 87 ≈ V2 86,5 (knapp). Oben der Betrag, darunter Notiz und Topf-Reihe, Vorschau „danach … pro Tag“ (aus V2 übernommen). Money Manager braucht 5–6 Tipps (Videos V6–V8), wir 3. Bargeld ist die Hauptklage beim Marktführer (V11, V15).
- **Annahmen:** Datum = heute, letzter Topf oben; Tausenderpunkt wird erkannt („2.400“ = 2.400 €, Test vorhanden).
- **Alternativen:** V2 „Topf-Tipp speichert“ (`bilder/tippen-2.jpg`, 1 Tipp weniger – besser für Vielbucher), V3 „Topf-Liste“ (`bilder/tippen-3.jpg`, Claude 88), V5 „Ein Satz“ (`bilder/tippen-5.jpg`, besser mit Spracheingabe), Astra 2-b.
- **Vorbereitet:** Vorschau „pro Tag danach“ aus V2 ist eingebaut; V2-Verhalten als Bild.

## 3. Kassenbon prüfen (＋ → Bon fotografieren)
Bild: `docs/screenshots/Monatsrest-7-bon.jpg` · Entwurf: `entwuerfe/astra/bon-a.jpg`

- **Nutzerziel:** Foto machen, kurz prüfen, buchen – ohne zu tippen.
- **Warum (Astra 3-a „Prüfzeilen“):** gemeinsam 87,5 vor V5 74. Jedes Feld mit „gut lesbar/bitte prüfen“, Posten-Summe gegen Bon-Summe geprüft, Teilen in zwei Töpfe auf einen Tipp. Keiner der drei Marktführer liest Bons – das ist der eigene Nutzen (Apple 4.3).
- **Annahmen:** KI darf sich irren → Prüfzeilen statt Automatik; Foto wird nicht gespeichert.
- **Alternativen:** V5 „Eine Frage“ (`bilder/bon-5.jpg`, Claude 84 – besser bei sehr sicheren Bons), V2 „Bon neben Ergebnis“ (`bilder/bon-2.jpg`), V4 „Foto mit Nummern“ (`bilder/bon-4.jpg`, Astra Runde 1 vorn – besser bei langen Bons), V3 „Posten abhaken“.
- **Vorbereitet:** Teilen in zwei Buchungen (aus V3) eingebaut; Rest als Bild.

## 4. Buchungen
Bild: `docs/screenshots/Monatsrest-4-buchungen.jpg` · Entwurf: `entwuerfe/astra/buchungen-a.jpg`

- **Nutzerziel:** finden, was wann wofür ausgegeben wurde; korrigieren.
- **Warum (Astra 4-a „Tagesjournal“):** gemeinsam 90,5 vor V2 81. Suche, Monat mit Summe, Tage als offene Abschnitte mit Tagessumme (über Plan farbig), Bon/getippt erkennbar. Marktführer: Karten mit Bank-Logos – entfällt bei uns.
- **Alternativen:** V2 „Tage mit Tagesbalken“ (`bilder/buchungen-2.jpg`, Claude 88), V3 „Wochenleiste“ (besser für Wochenbudget), V4 „Nach Topf“ (besser für Auswertung), V5 „Zeitstrahl“, Astra 4-b.
- **Vorbereitet:** als Bilder; Gruppierung nach Topf steckt in `Töpfe`.

## 5. Töpfe
Bild: `docs/screenshots/Monatsrest-5-toepfe.jpg` · Entwurf: `entwuerfe/bilder/toepfe-3.jpg`

- **Nutzerziel:** sehen, ob ein Topf (z. B. Essen) für den Rest des Monats reicht.
- **Warum (Claude V3 „feine Balken mit Heute-Strich“):** einziger Bildschirm, bei dem eine Claude-Variante gewann (Claude 91, Astra Runde 1 Platz 1). Balken = **Rest**, Strich = wo man heute sein sollte; „pro Tag noch“ je Topf. Marktführer: Ring + Liste (nur mit Plus).
- **Alternativen:** V2 „Gläser mit Heute-Strich“ (`bilder/toepfe-2.jpg`, verspielter – besser für jüngere Zielgruppe), V4 „Ein Glas groß“, V5 „Gegen November“ (besser für Vergleich), Astra 5-a/5-b.
- **Vorbereitet:** Glas-Zeichnung (`JarGlass`) ist im Code und wird im Bearbeiten-Blatt genutzt → Wechsel auf V2 ist klein.

## 6. Fix (Fixkosten und Verträge)
Bild: `docs/screenshots/Monatsrest-6-fix.jpg` · Entwurf: `entwuerfe/astra/fix-b.jpg`

- **Nutzerziel:** alle festen Abbuchungen kennen, nächste Kündigungsfrist nicht verpassen, als bezahlt abhaken.
- **Warum (Astra 6-b „Terminspur“):** gemeinsam 86,5 vor V2 80,5. Summe des Monats, nächste Kündigungsfrist, Liste nach Termin; „als bezahlt buchen“ zählt nicht doppelt (Test). Marktführer liest Verträge aus der Bank (bei uns von Hand, mit Vorschlägen Miete/Strom/Handy/Streaming).
- **Alternativen:** V2 „Monats-Linie + kommt noch/bezahlt“ (`bilder/fix-2.jpg`, Claude 88), V3 „Kalender“ (besser für visuelle Planer), V4 „Jahressumme“, V5 „Kündigungsfristen“ (besser für Vertrags-Sparer).
- **Vorbereitet:** als Bilder; Jahressumme und Frist sind als Zahlen im gewählten Bildschirm enthalten.

## 7. Profil
Bild: (über „Profil“ oben rechts auf Monat) · Entwurf: `entwuerfe/astra/profil-a.jpg`

- **Nutzerziel:** Monatsbeginn, Geld im Monat, Währung, Sprache, Aussehen, Datenschutz, Export, Abo.
- **Warum (Astra 7-a „Mein Monat“):** gemeinsam 90,5. Oben ein Satz über den eigenen Monat (Unterstrichenes antippen), darunter Daten (Export, App-Sperre, Beträge verbergen, ehrlicher Datenschutz-Satz), Abo, dann die Kern-Blöcke. Marktführer: Nutzerkonto mit E-Mail – entfällt.
- **Alternativen:** V2 „Graue Gruppen“ (wie iPhone-Einstellungen; besser für ältere Nutzer), V4 „Abo oben“ (mehr Umsatz, weniger ehrlich), V5 „Aufklappbar“, Astra 7-b.
- **Vorbereitet:** Sprachwahl (8 Sprachen + „wie das iPhone“), Stilwahl (5 Grundstile).

## 8. Einstieg (Fragebogen und Fixkosten)
Bilder: `docs/screenshots/Monatsrest-1-fragebogen.jpg`, `Monatsrest-1-fragebogen-start.jpg`, `Monatsrest-2-fixkosten.jpg`

- **Nutzerziel:** in unter einer Minute startklar (Gehaltstag, Geld im Monat, grobe Fixkosten).
- **Warum:** Kern-Fragebogen (`OnboardingFlow`) mit wenigen Fragen; Fixkosten grob, „leer lassen geht auch“. Marktführer verlangt Konto + Bank (B5–B7 im Bildschirm-Katalog) – die meisten Abbrüche laut Bewertungen.
- **Alternativen:** Start ohne Fragen mit Demo-Monat (besser für Neugierige; Demo-Daten liegen in `DemoData.swift`), Fixkosten erst später (schnellerer Start, aber falscher erster Monatsrest).

## 9. Bezahlseite
Bild: `docs/screenshots/Monatsrest-8-bezahlseite.jpg`

- **Nutzerziel:** klar sehen, was gratis bleibt und was Premium bringt.
- **Warum:** Kern-`PaywallView` (ehrliche Bezahlseite, Messlatte): Gratis-Umfang genannt, Grenze 150 Bons statt „∞“, 7 Tage gratis, Kündigungshinweis. Erscheint erst, wenn die 10 Gratis-Bons des Monats verbraucht sind oder ein 4. Topf angelegt wird – nie vor dem ersten Nutzen.
- **Alternativen:** andere Aufbau-Varianten der Bezahlseite aus `LayoutVariants` (Kern) – besser, wenn Tests andere Umwandlung zeigen.
- **Vorbereitet:** Variante über `AppRecipe.paywall` umstellbar.
