# Aspekta – Begründung je Bildschirm (bevorzugte Fassung, Stand 18.12.2026)

So ist die App gebaut, warum, und welche Alternativen fertig bereitliegen. Regel: `koordination/ENTSCHEIDUNGSWEG.md` Nr. 8–11.
Kurzliste aller Entscheidungen: `koordination/entscheidungen/astrologie.md` (Zweig `claude/project-thread-cznay1`).
Bilder der gebauten App: `docs/screenshots/Astrologie-*.jpg` (Simulator, Beispiel-Person „Mara“, 16 Tagebuch-Tage). Entwürfe: `Apps/Astrologie/entwuerfe/`.

Belege, auf die sich alles stützt:
- **Markt** (`LEITBILD.md`, `LEITBILD_RECHERCHE.md`): Co–Star (Marktführer nach Reichweite und Marke), Nebula (Umsatzführer), CHANI, The Pattern.
- **Bewertungen der Großen**: ruppiger Ton (Co–Star), Bezahlschranke je Freund, Konto- und Kontakte-Zwang, teure Wochen-Abos (Nebula), Wiederholungen.
- **Blindprüfung** aller Entwürfe durch einen Claude-Unteragenten ohne Vorwissen (Astra fiel aus; Inhaber 17.12.: spielt keine Rolle) – `entwuerfe/abstimmung.md`.
- **Messlatte** (`docs/MESSLATTE.md`), **Design-Standard** (`koordination/DESIGN_STANDARD.md`: weiß, leicht, ein Akzent, kein KI-Look), **Apple 4.3** (Astrologie gilt als „volle“ Kategorie).

---

## Die ganze App

| Punkt | Gewählt | Warum | Alternativen (wann besser) | Vorbereitet |
|---|---|---|---|---|
| **Name** | Aspekta | Blind Platz 1 in Runde 2 bei Claude-Prüfer (24/30) und Astra (25/30); „Aspekt“ = Fachwort und „Facette von dir“; in 8 Sprachen gut sprechbar | **SkyTally** (wenn die Markenprüfung scheitert; stärker zur Himmel-Kamera, aber nur englisch verständlich), Orbit Ink, Solune | `marke/` (alle Kandidaten, `abstimmung.md`); Name steht nur in Texten, Wechsel ≈ 1 Stunde |
| **Logo** | „A“ aus zwei Aspekt-Linien mit Sonnenpunkt, Mitternachtsblau auf Weiß | eigenständig; kein Tierkreis-Klischee, kein Stern-Glitzer | Aspekt-Linie (zwei Punkte, eine Linie), Aspekt-Winkel | `marke/logo-v2/*.svg` |
| **Grundstil** | **Mitternacht**: Weiß/#F6F7F9, Akzent Mitternachtsblau #1B2550, Sonnenorange nur als Punkt „jetzt“, SF Pro / SF Pro Rounded | Blind Platz 1 (4,10/5); ruhig, erwachsen, passt zum Nachthimmel im Kamera-Bild; weit weg von Co–Stars Schwarz-Weiß-Schreibmaschine | **Dämmerung** (Magenta #B23A86; besser, wenn die App im App Store mehr auffallen soll; 4,00), **Sternkarte** (Kobalt #2747D9; besser, wenn Linien-Grafiken im Vordergrund stehen; 3,85), Mondlicht (zu nah an Co–Star), Zenit (wirkt wie Standardblau) | Bild `entwuerfe/bilder/stile.jpg`; **Dämmerung und Sternkarte fertig im Code** (`Sources/Style.swift`, `Stil`, Schalter `stil.variante`), Fotos `Astrologie-9-alt-*.jpg` |
| **Bezahlmodell** | Abo „Plus“: 34,99 €/Jahr mit 7 Tagen gratis oder 4,99 €/Monat; kein Wochenabo | Messlatte (kein Wochenabo); Co–Star Pro 9,99 €/Monat + 2,99 € je Freund, CHANI 13,49 €/Monat bzw. 109,99 €/Jahr, The Pattern 99,99 €/Jahr, Nebula Wochen-Abo (`LEITBILD_RECHERCHE.md`; häufigste Klage in 51 Nutzerstimmen: Preis und Abo-Fallen, 16 von 51) – Aspekta ist günstiger und ohne Einzelkauf je Person | Einmalkauf 24,99 € (besser, falls Abo-Unmut in Bewertungen), nur Jahresabo | Produkt-IDs `astrologie.premium.yearly/monthly` in `Recipe.swift`; Preise legt Niels bei Apple fest |
| **Gratis-Teil** | Horoskop komplett, Tagessatz mit Warum, Himmel per Kamera, Tagebuch schreiben, 3 Foto-Auswertungen, 2 Vergleiche | „Ehrliche Bezahlseite“: erst echter Nutzen, dann zahlen; Co–Star-Klage „Bezahlschranke je Freund“ | 1 Vergleich gratis (mehr Abschlüsse, weniger Wohlwollen) | `Recipe.swift` (`freeScans`), `CompareSection.freeCompanions` |
| **Datenweg** | Geburtsdaten, Horoskop, Himmel, Tagebuch-Sätze, Vergleiche: nur auf dem iPhone. Nur das Tagebuch-Foto geht – mit Zustimmung – verkleinert über den Proxy an die KI (Stichworte zurück) | Co–Star verlangt Konto und Kontakte; Geburtsdaten sind persönlich; eigene Rechnung (VSOP87/Brown, < 0,02° Abweichung) macht Server unnötig | Foto-Auswertung auch auf dem Gerät (Apple Vision, weniger genau); „Frag deinen Himmel“ über KI (später, nur mit Abo) | Datenblatt `SOLL.md` §8 und `APP.md`; Proxy-Rezept `proxy/src/recipes/astrologie.ts` |
| **Menü** | 5 Reiter: Heute · Horoskop · **Tagebuch (Mitte)** · Himmel · Profil | Tagebuch ist die tägliche Handlung (3 Tipps bis zum Eintrag); Mitte = Daumen | Reiter ohne Mitte-Knopf (Tagebuch als eigener Reiter) | Leiste aus dem Kern (`LayoutVariants`, `.dock`) |
| **Sprachen** | 8 (DE, EN, FR, ES, IT, PT, NL, PL) + „Wie das iPhone“, sofort umschaltbar | Projektregel | – | `texte/` → `Resources/*.lproj`, `scripts/check_strings.py` grün |
| **Ton** | warm, klug, leicht trocken; jede Empfehlung mit Grund; keine Aussagen zu Gesundheit, Geld, Tod, Trennung | Hauptklage über Co–Star: ruppig, ohne Grund; Apple-Regeln und Schutz der Nutzer | – | Sperrliste im Proxy-Rezept, Texte in `texte/de_en.py` |

---

## 1 Einstieg (Fragebogen, Plan, Geburtsdaten)

![Fragebogen](../../docs/screenshots/Astrologie-1-fragebogen.jpg) ![Plan](../../docs/screenshots/Astrologie-2-plan.jpg)

- **Nutzerziel:** in unter einer Minute verstehen „Spiegel, nicht Wahrsagerei“, dann Geburtsdaten eingeben – ohne Konto.
- **Warum so:** Co–Star fragt sofort nach Telefonnummer und Kontakten (Bewertungen klagen). Aspekta: 2 kurze Fragen, Plan, dann Geburtsdaten mit „Geburtszeit weiß ich nicht“.
- **Annahmen:** Die meisten kennen Geburtsdatum und -ort, aber nur gut die Hälfte die Uhrzeit.
- **Alternativen:** (a) Geburtsdaten zuerst, Fragebogen weg (schneller, aber ohne Erwartungs-Klärung); (b) Beispiel-Person zum Ausprobieren ohne eigene Daten (besser für Neugierige; vorbereitet als Demo-Person `BirthData.demo`).
- **Vorbereitet:** Fragen in `Recipe.swift` (`questions`); Einstiegs-Reihenfolge im Kern umschaltbar (`entry: .planThenMain` ↔ `.straightToScan`).

## 2 Heute (Start)

![Heute](../../docs/screenshots/Astrologie-3-heute.jpg) ![Heute dunkel](../../docs/screenshots/Astrologie-3-heute-dunkel.jpg) ![Heute Französisch](../../docs/screenshots/Astrologie-3-heute-franzoesisch.jpg)

- **Nutzerziel:** App öffnen und mit 0 Tipps wissen: Was ist heute los am Himmel, ein Satz für den Tag, was eher tun, was eher lassen – und warum.
- **Gewählt:** Platz 1 **s1-v3 „Himmelsuhr“**: oben ein Bogen = der heutige Tag von 0 bis 24 Uhr, dick markiert die Zeit, in der der Mond über dem Horizont steht, oranger Punkt = jetzt; darunter der Tagessatz groß mit „Weil heute: Mond Trigon Venus“; Tun/Lassen untereinander, jedes antippbar mit Grund; Knopf „Foto vom Tag“ + „Nur Text“; Tagebuch-Streifen klein (aus v2); „Tagessatz teilen“ (aus v5); „Tiefer schauen“ mit allen Transiten.
- **Warum:** Blind Platz 1 (4,25). Klarer Ablauf Himmel → Satz → Grund → Handlung; eigenes Markenzeichen (Himmelsuhr) statt Co–Stars Großbuchstaben-Satz; Mondzeiten sind echt gerechnet (auf dem Gerät, am letzten Ort der Himmel-Ansicht, sonst am Geburtsort).
- **Annahmen:** Ein echter Himmelsbezug („wann ist der Mond heute oben“) macht den Tagessatz glaubwürdiger als ein reiner Text.
- **Alternativen:** v2 Spalten + Punktstreifen (`entwuerfe/bilder/s1-v2.jpg`, bisheriger Bau; besser bei sehr kleinen iPhones, weil kompakter), v4 Zeitstrahl der Transite (besser für Kenner, setzt Aspekt-Zeichen voraus), v5 Wischkarte (besser zum Teilen in sozialen Netzen), v1 Co–Star-Nachzeichnung (nur Vergleich).
- **Vorbereitet:** alle Varianten als HTML/Bild (`entwuerfe/html/s1-v*.html`); Grundstile umschaltbar (`Astrologie-9-alt-*-heute.jpg`).

## 3 Horoskop

![Horoskop](../../docs/screenshots/Astrologie-4-horoskop.jpg) ![Horoskop dunkel](../../docs/screenshots/Astrologie-4-horoskop-dunkel.jpg)

- **Nutzerziel:** das eigene Geburtshoroskop verstehen: die drei wichtigsten Stellungen auf einen Blick, alle Planeten mit Grad und Haus, Deutung beim Antippen; Vergleiche mit Freunden.
- **Gewählt:** Platz 1 **s2-v3 „Tabelle zuerst“** mit den **drei Pfeilern** aus v4 (Sonne = Wesen, Mond = Gefühl, Aszendent = Auftreten) oben; darunter die Planeten-Tabelle (Antippen → Deutung); kleiner Messkreis mit Gradteilung öffnet groß; „Häuser nach Placidus“ offen genannt; Vergleiche darunter (2 gratis, mehr mit Plus).
- **Warum:** Blind Platz 1 (4,30): auf einen Blick lesbar, mit VoiceOver vollständig vorlesbar (ein Kreis ist das nicht). Co–Star stellt den Kreis groß in die Mitte – ohne Vorwissen unlesbar.
- **Annahmen:** Die Mehrheit sucht „mein Sonne/Mond/Aszendent“ – Kenner tippen auf den Kreis.
- **Alternativen:** v4 Pfeiler + großer Kreis (besser für Kenner, 4,20), v2 großer Messkreis zuerst (besser als Bildschirmfoto/„Wow“), v5 Himmelsband (Tierkreis als Linie; besser auf sehr schmalen Bildschirmen).
- **Vorbereitet:** `entwuerfe/html/s2-v*.html`; der große Kreis ist gebaut (`ChartWheel`) und nur eine Ebene tiefer – Tausch der Reihenfolge = wenige Zeilen in `ChartScreen.swift`.

## 4 Tagebuch (Mitte-Knopf, Eintrag, Muster-Bericht)

![Tagebuch-Foto](../../docs/screenshots/Astrologie-6-tagebuch-foto.jpg)

- **Nutzerziel:** abends in 3 Tipps den Tag festhalten (Foto, Satz, Stimmung) und nach 14 Tagen ehrlich sehen, ob Planeten-Stellungen und Stimmung zusammenpassen.
- **Gewählt:** Platz 1 **s4-v4 „Muster-Bericht“**: „An 5 Tagen mit Mond Quadrat Sonne lag deine Stimmung bei 2,4 (sonst 3,6)“ – oder „kein Zusammenhang, auch das ist ein ehrliches Ergebnis“; immer mit „Zusammenhang, kein Beweis“. Eintrag und Foto-Knopf aus v2 bleiben (auf „Heute“). Bericht gehört zu Plus; gratis sieht man, dass er fertig ist.
- **Warum:** Blind Platz 1 (4,65) – stärkster Ehrlichkeits-Moment der App und das Hauptargument gegen Apple 4.3 (gibt es bei keinem Marktführer). Die Rechnung läuft auf dem Gerät; nur das Foto geht (mit Zustimmung) zur KI.
- **Annahmen:** 14 Tage sind die kleinste Zahl, ab der ein Satz „x von y“ nicht beliebig wirkt.
- **Alternativen:** v2 Streifen + Eintrag + Muster-Karte (besser für die ersten 14 Tage), v3 Monatsraster nach Stimmung (besser für Rückblicke), v5 Foto-Raster (verworfen: wirkt wie Galerie, Verlauf nah an der verbotenen Liste).
- **Vorbereitet:** `entwuerfe/html/s4-v*.html`; Stimmungsstreifen (`MoodStrip`) ist gebaut und lässt sich zum Monatsraster umstellen.

## 5 Himmel

![Himmel](../../docs/screenshots/Astrologie-5-himmel.jpg)

- **Nutzerziel:** sehen, wo Sonne, Mond und Planeten gerade stehen – auch tagsüber und bei Wolken – und mit der Kamera am echten Himmel finden.
- **Gewählt:** Platz 1 **s3-v5 „Horizont + Liste“** als Start: Streifen N–O–S–W mit Horizontlinie, Liste „Mars · 32° hoch · SO“ nach Höhe sortiert, unter dem Horizont blass; Knopf „Himmel zeigen“ öffnet die Kamera mit dem **Blatt aus v3**: Planet wählen (Knöpfe ≥ 44 pt), Satz „Mars steht gerade 32° über dem Horizont, Richtung SO“ und „bei deiner Geburt: 27° Widder“; „Fertig“ oben rechts.
- **Warum:** Blind 4,40 (v5) / 4,35 (v3) – beides zusammen. Co–Star hat keinen Himmel; Sternkarten-Apps sind dunkel und überladen. Rechnung auf dem Gerät (Höhe ≤ 0,16° Abweichung gegen Referenz, `tools/sky_ref_test.py`); Kamerabild und Standort verlassen das iPhone nicht.
- **Annahmen:** Viele öffnen den Reiter tagsüber; die Liste muss allein nützlich sein.
- **Alternativen:** v2 Kamera mit Punkten direkt (besser für „Wow“ in der Vorschau, 3,80), v4 Radar von oben (besser zum Orientieren ohne Kamera), v1 dunkle Sternkarte (nur Vergleich).
- **Vorbereitet:** `entwuerfe/html/s3-v*.html`; Kamera-Einblendung (`SkyOverlay`) ist unabhängig vom Start-Bildschirm und kann direkt geöffnet werden.

## 6 Bezahlseite

![Bezahlseite](../../docs/screenshots/Astrologie-8-bezahlseite.jpg) ![Größte Schrift](../../docs/screenshots/Astrologie-bezahlseite-groesste-schrift.jpg)

- **Nutzerziel:** ohne Druck verstehen, was gratis bleibt, was Plus kostet, wie der Test läuft und wie man kündigt.
- **Gewählt:** Platz 1 **s5-v3 „Tabelle Gratis/Plus“** (Kern-Variante `.comparison`): Foto-Auswertung 3× / ∞, Muster-Bericht – / ✓, Horoskop ✓, Himmel ✓, Vergleiche 2 / ∞; Jahr 34,99 € mit 7 Tagen gratis, Monat 4,99 €; Schließen, Wiederherstellen, Bedingungen vom Kern. Die Tabelle ist **im Code durchgesetzt** (Muster-Bericht und 3. Vergleich öffnen die Bezahlseite).
- **Warum:** Blind 4,40 – ehrlichste Form; Apple-Prüfregeln (3.1.2) und Messlatte „ehrliche Bezahlseite“. Co–Star verkauft je Freund einzeln.
- **Alternativen:** v4 Test-Zeitleiste „Heute / Tag 5 Erinnerung / Tag 7“ (besser, wenn Test-Abbrüche aus Angst vor Abbuchung hoch sind; 4,30), v2 zwei Tarife (kürzer), v5 ein Preis groß (am einfachsten, aber versteckt den Monatspreis).
- **Vorbereitet:** v4 ist die Kern-Variante `.timeline` – Wechsel = 1 Zeile in `Recipe.swift` (`paywall:`); `.calm` als dritte Möglichkeit.

## 7 Profil

![Profil](../../docs/screenshots/Astrologie-7-profil.jpg)

- **Nutzerziel:** Geburtsdaten ändern, Sprache wählen, Mitteilung einstellen, Daten exportieren/löschen, Datenblatt lesen, Abo verwalten.
- **Gewählt:** Kern-Profil (`CoreSettingsView`) mit App-Teil zuerst: Geburtsdaten, Sprache (8 + „Wie das iPhone“), Datenblatt „Was die App von dir weiß“, Export, „Alle Daten löschen“, Hinweis „Unterhaltung und Selbstbeobachtung“.
- **Warum:** gleiche Ordnung wie in allen Apps der Familie (Bedienung bekannt), Datenschutz sichtbar statt versteckt (Gegenpol zu Co–Star).
- **Alternativen:** Datenblatt als eigener Reiter (besser für sehr datenschutzbewusste Nutzer, aber ein Reiter mehr).
- **Vorbereitet:** Abschnitte in `ProfileScreen.swift` einzeln verschiebbar.

---

## Apple 4.3 (volle Kategorie) – wie die App dagegen steht
1. Eigener Nutzen zuerst: Himmel per Kamera mit eigener Rechnung + Tagebuch mit ehrlichem Abgleich (gibt es bei Co–Star, Nebula, CHANI nicht).
2. Prüfnotiz für Apple in `STORE.md`; Store-Text beginnt mit Himmel und Tagebuch, nicht mit „Horoskop“.
3. Kein Konto, keine Kontakte, keine Vorhersagen zu Gesundheit/Geld/Dritten.
Risiko bleibt (Hürde in `koordination/HUERDEN.md`); Einreichen nur mit Niels' Ja (`FUER_NIELS_AM_ENDE.md`).

## Nachtrag 22.12.2026: Umbau nach der Design-Blindprüfung (D1–D6)
Die Himmelsuhr (0–24 Uhr) wurde zum Himmelsbogen mit echter Sonne und echtem Mond, das Geburtsrad steht vor der Tabelle, Tun/Lassen nebeneinander,
der runde Mittelknopf entfällt zugunsten des Bereichs „Tagebuch“. Grund: Laien verstanden weder den namenlosen Punkt noch Kürzel wie „H8“;
drei Wege führten zum selben Tagebuch. Frühere Fassungen oben bleiben als Entscheidungsweg stehen.
