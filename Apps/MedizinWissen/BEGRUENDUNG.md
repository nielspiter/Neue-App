# TintaTempo (Medizin-Wissen) – Begründung je Bildschirm

Stand 18.12.2026 · Zweig `claude/medizinwissen-leitbild` · Entscheidungsweg: `koordination/entscheidungen/medizinwissen.md` (Zweig `claude/project-thread-cznay1`).
Bilder der gewählten Fassung: echte App-Bildschirmfotos aus der Cloud (`docs/screenshots/MedizinWissen-*.jpg`, Lauf „Bildschirmfotos“).
Bilder der Alternativen: `Apps/MedizinWissen/entwuerfe/` (v1 = erste Runde mit 5 Varianten je Bildschirm, v2 = Design „leicht“, astra-leicht = Gegenentwurf).

Grundsatz der App: **Foto vom eigenen Skript → Karteikarten und Fallfragen mit Fundstelle → Lernen mit Wiederholung bis zum Prüfungstermin.**
Keine Diagnose, keine eigene Wissens-Bibliothek, keine Patientenfragen (Recht, Medizinprodukt, Apple 4.3).

---

## Die ganze App

| Punkt | Gewählt | Warum | Alternativen (wann besser) | Vorbereitet |
|---|---|---|---|---|
| **Nische** | Lernhilfe aus dem *eigenen* Skript | Marktführer AMBOSS (DE 47.949 Bewertungen Ø 4,74) lebt von seiner Bibliothek; häufigste Klage: Preis, Kontingente; häufigster Wunsch: eigene Inhalte lernen. Eine Bibliothek nachzubauen wäre teuer, rechtlich heikel und Apple-4.3-nah. | Eigene Fragenbank (besser nur mit lizenzierten Inhalten und Fachredaktion) · Medizin-Chat (scheidet aus: Diagnose-Nähe) | LEITBILD.md, SOLL.md |
| **Name** | **TintaTempo** | Claude + Astra Runde 1; international aussprechbar, keine Medizin-Silbe (kein Medizinprodukt-Anschein). „Recallo“ fiel aus (App „Recallio“ mit gleicher Funktion). | Notara (3,8), Recapo (3,7), Vignetta (3,6; in DE/AT „Autobahn-Vignette“) | `marke/namen.md`, `marke/ABSTIMMUNG.md` |
| **Logo** | Astra B in Klee auf Weiß | gewann die Abstimmung; ruhig, kein Kreuz/Herz (kein Medizin-Kitsch) | Claude C „R aus Antwortkästchen“, Himmelblau-Fassung | `marke/logo/` (alle Varianten als SVG/PNG, `vergleich-blind.png`) |
| **Grundstil** | „Leicht · Klee“: Weiß/#F6F7F9, Karten Radius 20 mit feiner Linie, SF Pro, große leichte Zahlen; Klee #12A150 nur für Richtig, Fortschritt, Lernpuls; **Hauptknöpfe in Tinte (Schwarz)** | DESIGN_STANDARD (Cal-AI-Leichtigkeit); Blindtest Runde 3 (18.12.): ruhigere Fassung X 7,5/10 vor Astra-Fundspur 7/10 vor grünlastiger v2.2 6/10 | Himmelblau (besser, wenn Murento nicht schon Himmelblau hätte – Doppelung verboten) · Orchidee (frischer, aber nah an Pakuno/Fonotinta) · Astra Petrol (kollidiert mit PlanDuo/Finmetra) · Grüne Hauptknöpfe (wenn mehr Farbigkeit gewünscht: ein Zeichen in `Palette.swift`, `.ink` → `.primary`) | `entwuerfe/v2/variante-a/b/c.png`, `astra-leicht/*.png`, `Palette.swift` (alle Farben zentral) |
| **Bezahlmodell** | Gratis: 3 Auswertungen insgesamt und 1 Prüfung auf Zeit, Lernen mit allen Karten und der Lernplan bleiben immer gratis. Premium: unbegrenzt Auswertungen und Prüfungen auf Zeit; 6,99 €/Monat oder 39,99 €/Jahr, 7 Tage gratis (Annahme, Niels bestätigt) | deutlich unter AMBOSS; ehrlich (Lernen nie gesperrt) – Bewertungen beklagen gesperrte Inhalte | Nur Jahresabo 29,99 € (besser bei Studierenden mit kleinem Budget) · Einmalkauf 24,99 € (besser, wenn Abo-Ablehnung groß) | `Recipe.swift` (Preise in App Store Connect änderbar ohne neue Fassung) |
| **Datenweg** | Fotos nur zur Auswertung über den Vermittler (speichert nichts) an die KI; Stapel, Lernstand, Fotos bleiben auf dem iPhone; Warnung „keine Patientendaten“ | Kernfunktion braucht die KI (Inhaber 14.12. 19:00: erlaubt, wenn Kernfunktion und im Datenblatt) | Auswertung auf dem Gerät (Apple-Modell; besser, sobald es Fallfragen in guter Qualität schafft) | `docs/medizinwissen/privacy.html`, Datenblatt in `marke/APPSTORE_TEXTE.md` |
| **Aufbau-Variante** | Menüleiste mit Foto-Knopf in der Mitte (`.dock`), Fragebogen „2 von 4“, Einstieg Fragen → Fahrplan → App, Bezahlseite **Vergleich Gratis/Premium**, Analyse-Moment **Ring**, Zustimmung als Karten, Fahrplan als Punkte-Leiste | eigene Kombination (vorher fast gleich wie Briefklar); Vergleichstabelle zeigt ehrlich, was gratis bleibt | Bezahlseite `.timeline`/`.calm`, Analyse `.checklist` | `Recipe.swift` → `LayoutVariants` (je Zeile umschaltbar) |

---

## 1. Fragebogen (Einstieg)
![Fragebogen](../../docs/screenshots/MedizinWissen-1-fragebogen.jpg)
- **Ziel:** In 4 Fragen (Ausbildung/Studium, Prüfung + Datum, Fächer, Minuten pro Tag) einen persönlichen Fahrplan bekommen.
- **Warum so:** AMBOSS fragt nach Studienabschnitt; Videos zeigen, dass Prüfungsdatum der wichtigste Antrieb ist. Zeilen statt Kacheln, weil Antworten lang sind (Fächernamen). Zähler „2 von 4“ statt Balken: ruhiger, zeigt die kurze Länge.
- **Annahmen:** 4 Fragen reichen; Prüfungsdatum darf leer bleiben.
- **Alternativen:** Kacheln in zwei Spalten (besser bei kurzen Antworten) · Balken-Fortschritt · Sofort zum ersten Foto (`.straightToScan`, besser für Ungeduldige, aber ohne Fahrplan). Bilder: `entwuerfe/bilder/Ablauf-1…5.jpg`.
- **Vorbereitet:** `LayoutVariants.onboardingOptions/.onboardingProgress/.entry` (je ein Wort).

## 2. Fahrplan
![Fahrplan](../../docs/screenshots/MedizinWissen-2-plan.jpg)
- **Ziel:** Sehen, wie viele Minuten pro Tag bis zur Prüfung reichen.
- **Warum so:** Punkte-Leiste mit großem aktuellen Schritt – eigener Aufbau, AMBOSS hat keinen Lernplan in der App (Bewertungen wünschen ihn).
- **Alternativen:** Zeitleiste (besser bei vielen Etappen) · nummerierte Karten. **Vorbereitet:** `roadmap: .timeline/.cards`.

## 3. Start „Lernen“
![Start](../../docs/screenshots/MedizinWissen-3-start.jpg)
- **Ziel:** Auf einen Blick: wie viel heute fällig ist, und mit einem Knopf anfangen.
- **Warum so:** Große leichte Zahl (Cal-AI-Prinzip „eine Zahl“), schwarzer Hauptknopf, darunter das Markenzeichen **Lernpuls** (Herzschlag-Linie der letzten 7 Tage bis zur Prüfungsfahne) und „Gezielt üben“ als schmaler Textlink mit **Fehlerspur** (Astra-Idee). Blindtest Runde 3: „Lernpuls gibt der App eine eigene Note“, zwei große grüne Knöpfe waren zu viel → jetzt nur ein Hauptknopf.
- **Abstand zum Marktführer:** AMBOSS startet mit Suche + Bibliothek; hier Zahl + Puls + eigene Skripte (6/6 sichtbare Punkte anders).
- **Alternativen:** Stapel-Kante + Prüfungs-Lineal (v1 Platz 1, `entwuerfe/bilder/Start-2.jpg`; besser, wenn man die Menge „körperlich“ sehen will) · Tagesliste (`Start-4.jpg`, besser für Planer) · Astra-Fundspur-Start (`astra-leicht/tintatempo-fundspur-full.png`, dichter, mit Suche). Nachzeichnung Marktführer: `Start-1.jpg`.
- **Vorbereitet:** `StartView` ist in Felder zerlegt (todayField, LearnPulse, focusField, deckList) – Reihenfolge/Weglassen in Minuten.

## 4. Zustimmung vor dem ersten Foto
![Zustimmung](../../docs/screenshots/MedizinWissen-3-zustimmung.jpg)
- **Ziel:** Ehrlich sagen, was das Foto verlässt – und dass keine Patientendaten fotografiert werden dürfen.
- **Warum so:** Pflicht (Apple 5.1.2, DSGVO), Karten statt Liste: jede Aussage einzeln lesbar.
- **Alternativen:** Liste (`.rows`, kürzer) · eine Karte mit Trennlinien (`.panel`). **Vorbereitet:** `consent:`.

## 5. Ergebnis nach dem Foto
![Ergebnis](../../docs/screenshots/MedizinWissen-4-ergebnis.jpg)
- **Ziel:** Vor dem Speichern prüfen, was aus der Seite geworden ist.
- **Warum so:** Umschalter „Karten · n / Fallfragen · n“ und je Eintrag die **Fundklammer** (Ausschnitt aus deinem Foto mit Markierung) – das ist der Kern gegen KI-Fehler: man sieht sofort, woher eine Karte stammt. Bearbeiten/Verwerfen je Eintrag, unsichere Karten mit „Bitte prüfen“. (Astra Runde 1 + Claude.)
- **Alternativen:** Karte für Karte durchwischen (`entwuerfe/bilder/Ablauf-3.jpg`, besser bei wenigen Karten) · lose Vorschau-Liste (v2.1, `entwuerfe/v2/bilder/ergebnis-v21.jpg`).
- **Vorbereitet:** Bilder; Umbau nur in `ResultView.swift`.

## 6. Lernen (Fallfrage und Karte)
![Lernen](../../docs/screenshots/MedizinWissen-5-lernen.jpg)
- **Ziel:** Konzentriert üben, Fehler verstehen.
- **Warum so:** aus 45 Videos übernommen, was Studierende an AMBOSS lieben: Fallfrage mit 5 Antworten, **zweite Chance** (Lösung bleibt nach dem ersten Fehler verdeckt), Antworten **durchstreichen**. Eigen: Antwortflächen weiß mit feiner Linie und Buchstaben-Kreis, **Quelle mit Textmarker** aus dem eigenen Skript, drei Bewertungsknöpfe (Nochmal / Unsicher / Gewusst).
- **Größtes Risiko:** Antwortliste A–E ähnelt jeder Prüfungs-App (Standard des Fachs) – ausgeglichen durch Quelle, Befund-Feld und Wiederholung.
- **Alternativen:** Karte umdrehen (`entwuerfe/bilder/Lernen-3.jpg`, besser für reine Fakten) · v2.1 graue Antwortflächen (`entwuerfe/v2/bilder/fallfrage-v21.jpg`) · Himmelblau/Orchidee (`fallfrage-himmelblau.jpg`, `fallfrage-orchidee.jpg`).

## 7. Skripte (Regal)
![Skripte](../../docs/screenshots/MedizinWissen-6-skripte.jpg)
- **Ziel:** Eigene Stapel nach Fach finden, ganz lernen, für Anki exportieren, Fachbegriffe ansehen.
- **Warum so:** Regal mit Füllstand (wie sicher ein Stapel sitzt) statt Prozent-Balken des Marktführers; Export, weil Videos zeigen: viele lernen parallel mit Anki.
- **Alternativen:** einfache Liste (besser bei sehr vielen Stapeln) · Fächer-Kacheln. Bilder `entwuerfe/bilder/Analyse-1…5.jpg`.

## 8. Ich (Profil)
![Ich](../../docs/screenshots/MedizinWissen-6-ich.jpg)
- **Ziel:** Prüfungsdatum, Tagesziel, Sprache (8 Sprachen + „wie das iPhone“), Fehlerspur je Fach, Abo, Daten löschen.
- **Warum so:** Prüfungskarte oben (wichtigste Einstellung), Rest wie iOS-Einstellungen – vertraut.
- **Alternativen:** Karteikarte „Ich“ mit Zahlen (`entwuerfe/bilder/Profil-2.jpg`) · Abo als Band oder Karte (`LayoutVariants.profile`). **Vorbereitet:** `profile: .list/.card/.banner`.

## 9. Bezahlseite
![Bezahlseite](../../docs/screenshots/MedizinWissen-7-bezahlseite.jpg)
- **Ziel:** Ehrlich zeigen, was gratis bleibt und was Premium bringt.
- **Warum so:** Vergleichstabelle Gratis/Premium (neu 18.12.): Lernen bleibt immer gratis – direkt sichtbar; Jahresabo vorausgewählt, 7 Tage gratis, Abbuchung klar genannt (Messlatte A-Punkte „ehrliche Bezahlseite“).
- **Alternativen:** Zeitleiste mit Test-Erinnerung (`.timeline`, besser, wenn der Gratis-Test im Vordergrund stehen soll) · ruhige Apple-Art (`.calm`) · farbiger Kopf (`.spotlight`). **Vorbereitet:** `paywall:` (ein Wort).

## 10. Dunkelmodus
![Start dunkel](../../docs/screenshots/MedizinWissen-8-start-dunkel.jpg)
- Echtes Dunkel (#0B0B0F/#16171C), Hauptknopf weiß, Klee heller (#34D27A). Alle Farben in `Palette.swift` je hell/dunkel.

---

## Offene Punkte, die bewusst mit Annahme gebaut sind
- Preise (Annahme oben), Markenprüfung „TintaTempo“, Anbieter-Angaben auf Datenschutz-/Hilfeseite, rechtliche Abgrenzung Medizinprodukt (gebaut als reine Lernhilfe mit deutlichen Hinweisen) → `koordination/FUER_NIELS_AM_ENDE.md`.
- Astra-Runde 2 entfiel (kein Guthaben); ersetzt durch blinden Claude-Prüfer (Runde 3, `entwuerfe/v2/BLINDTEST.md`).
