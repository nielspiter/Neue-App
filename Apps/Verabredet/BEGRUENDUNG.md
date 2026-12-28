# PlanDuo (Ordner Verabredet): Begründung je Bildschirm, mit Alternativen

Stand 18.12.2026 · Konto 1 · Zweig `claude/partnersuche-leitbild` · nach `koordination/ENTSCHEIDUNGSWEG.md` Punkt 8–11 (Zweig `claude/project-thread-cznay1`).
Bilder der gewählten Fassung: `docs/screenshots/Verabredet-*.jpg` (gleicher Zweig, aus dem Simulator der CI). Alternativen als Bilder:
`entwuerfe/v2/astra/screens/astra-1A…6B.png` (je Bildschirm zwei Varianten), Grundstile `entwuerfe/v2/stil-A…D.png` und `entwuerfe/v2/astra/stil-E/F/G.png`,
ältere Runde (Marktführer-Nachzeichnung + 4 eigene je Bildschirm) `entwuerfe/alt/bilder/` und `entwuerfe/alt/auswahl.html`.
Entscheidungsweg: `koordination/entscheidungen/partnersuche.md` (cznay1).

## Ganze App

| Punkt | Gewählt | Warum (Belege) | Alternativen (wann besser) | Vorbereitet |
|---|---|---|---|---|
| Zweck | **Erst der Plan, dann die Person**: man hängt ein echtes Treffen aus (was, wann, Stadtteil), andere bewerben sich mit einem Satz | Marktführer Tinder: Wisch-Müdigkeit, Fakes, Chats ohne Treffen sind die Hauptklagen (`LEITBILD.md`, 32 Videos); Apple 4.3(b) verlangt bei Dating ein deutlich anderes Erlebnis (`SOLL.md` 3) | Profil-zuerst mit Fragen wie Hinge (vertrauter, aber kaum Abstand zu Apple 4.3) | – |
| Name | **PlanDuo** – „Erst der Plan. Dann die Person.“ | Einigung Claude 21 + Astra 23 (Runde 1), in Runde 2 von Astra trotz Einwänden bestätigt (`marke/namen-abstimmung.md`); keine App gleichen Namens gefunden | **Randevo** (Ersatz, falls die Markenprüfung scheitert), Venio, Plado, Okazio (`marke/namen-claude.md`) | Name steht nur in `app.name` und `CFBundleDisplayName` → Wechsel = 16 Textzeilen; Bundle-ID bleibt `com.nielspiter.verabredet` |
| Logo | **P-Monogramm mit zwei Punkten** (Jade + Minze) | Summe 45 vor Astras „Gegenüber“ 44; Kleinformat-Probe: „Gegenüber“ wirkt bei 29 px wie ein Schild (`marke/logo-abstimmung.md`) | „Gegenüber“ (`marke/logo/astra/`), „pd“, Doppelpunkt, Bogen, Ringe-Uhr (`marke/logo/p1…p5`) | alle SVG/PNG hell + dunkel liegen bereit |
| Grundstil | **„Doppelpunkt“**: Weiß, feine Linien #E3EBE8, Jade #007565 als Akzent, Minze #65DEB2 als Leuchtmarker, Schrift Inter, Ecken 14, keine Schatten | Blind Platz 1 bei Claude (23) und Astra (23) unter 7 Stilen (`entwuerfe/v2/abstimmung-stil.md`); erfüllt DESIGN_STANDARD (hell, leicht, ein frischer Akzent, kein Beige/Serif) | „Stadtlinie“ (43, kühler, mehr Linien – besser für ältere Zielgruppe), „Zusammenlauf“ (41, emotionaler), Minze/Lagune/Himbeere/Kobalt (KI-Schablone, verworfen) | Farben und Schrift nur in `Sources/Recipe.swift` (`Palette`) und `Sources/Views/Brand.swift` – ein Wechsel sind zwei Dateien |
| Bezahlmodell | **Gratis**: 1 eigener Plan, 2 Bewerbungen/Woche, Echtheits-Prüfung immer. **Plus** 9,99 €/Monat oder 59,99 €/Jahr: 3 Pläne, 5 Bewerbungen, Foto-Rat immer. Kein Wochenabo, kein Boost, gleicher Preis für jedes Alter | Tinder-Bewertungen: Preise nach Alter und „Boost“ werden am häufigsten beklagt; Messlatte Nr. 23 (kein Wochenabo); ehrliche Bezahlseite (Projektregel) | Nur Jahresabo mit 7 Tagen gratis (mehr Umsatz, aber Probezeit passt schlecht zu Wochen-Kontingent); Einmalkauf (planbar für Nutzer, kein laufendes Geld für Moderation) | Preise in App Store Connect änderbar ohne Code; Kontingente zentral in `Sources/Rules.swift` (`Quota`) |
| Datenweg | Profil, Pläne, Bewerbungen, Nachrichten müssen zu anderen Nutzern (Kernfunktion, Inhaber 14.12. 19:00); Fotos nur zur Echtheits-Prüfung über den eigenen Vermittler an den KI-Dienst; Stadtteil statt genauer Ort | Datenblatt `SOLL.md` 10, `PrivacyInfo.xcprivacy`; Treffpunkt erst nach Zusage | Alles nur auf dem Gerät (geht für Partnersuche nicht) | Die Testversion läuft mit **Beispiel-Dienst auf dem Gerät** (`SampleDatingService`); der Server ist eine zweite Umsetzung derselben Schnittstelle `DatingService` (Hürde: Geld/Vertrag) |
| Sprachen | 8 Sprachen + Sprachwahl im Profil | Inhaber 14.12. | – | `Resources/*.lproj` |

## 1 Begrüßung / Fragebogen – `docs/screenshots/Verabredet-1-begruessung.jpg`
- **Ziel:** in 3 Fragen Alter (ab 18) bestätigen, Stadt und „wen“ wählen. Die Absicht (ernst/offen) wählt man im Steckbrief, spätestens vor dem ersten Plan oder der ersten Anfrage; bis dahin steht dort nichts dazu.
- **Warum so:** Kern-Fragebogen (`OnboardingFlow`), Altersgrenze ist Pflicht (P9, Jugendschutz); Tinder fragt erst Konto, dann Fotos – bei uns zuerst der Unterschied, damit niemand einen Kartenstapel erwartet. Annahme: Wien und Berlin reichen für den Start.
- **Alternativen:** Sofort in die Woche mit Beispiel-Plänen und Fragen erst beim ersten Bewerben (schneller, aber Alter muss vorher geprüft sein); Video-Einstieg wie Hinge.
- **Vorbereitet:** Fragen in `Recipe.questions` – Reihenfolge und Texte ohne Bildschirm-Code änderbar.

## 2 Wochenblatt (Start) – `Verabredet-2-wochenblatt.jpg`, dunkel `-9-wochenblatt-dunkel.jpg`, englisch `-10-en-wochenblatt.jpg`
- **Ziel:** die Pläne dieser Woche in meiner Stadt sehen, nach Tag und Uhrzeit, und wie viele Bewerbungen ich noch habe.
- **Warum so:** Hauptobjekt ist der Plan, nicht die Person (Abstand zu Tinder in allen 6 Aufbau-Punkten: kein Stapel, kein Foto groß, Liste nach Uhrzeit). Kopf mit Logo-Zeile, großer eigener Wochenzähler ohne Ring (Blindprüfung Stil E: Ring = KI-Muster), Tagesname mit Haarlinie, Uhrzeit leicht in eigener Spalte. Annahme: in einer Stadt gibt es 5–30 Pläne pro Woche – bei mehr braucht es Filter.
- **Alternativen:** Astra-Vorlage „Doppelpunkt“ mit Uhrzeit links groß (`entwuerfe/v2/astra/stil-E-doppelpunkt.png`), „Stadtlinie“ als Zeitstrahl (`stil-F-stadtlinie.png`; besser bei vielen Plänen am selben Tag), alte Runde Aushang/Kalender/Karte/Tinder-Nachzeichnung (`entwuerfe/alt/bilder/`).
- **Vorbereitet:** Hinweis-Streifen „Pausiert“ mit „Fortsetzen“; Tages-Kürzel beim Scrollen (Prüfer-Vorschlag) offen.

## 3 Plan ansehen + Bewerben – Entwurf 1B (`astra-1B.png`; kein eigenes Bildschirmfoto, der Bildschirm öffnet sich per Tipp aus dem Wochenblatt)
- **Ziel:** den Plan verstehen (was, wann, wo ungefähr, wer) und sich mit genau einem Satz bewerben.
- **Warum so:** Blindprüfung 23 zu 20 für **1B**: der Plan als Titel in einer getönten Fläche, Uhrzeit · Stadtteil · Dauer in einer Zeile; „Erst wenn Lena zusagt, könnt ihr euch absprechen“ nimmt Druck. Bei 1A wirkte die große Restzahl wie Druck. Astra stimmte für 1A; da Astra seit 17.12. ausfällt, entscheidet Claude (ENTSCHEIDUNGSWEG 7) für 1B. Satz-Anfänge als Wort-Chips (Hinge-Prompts als Vorbild, aber nur ein Satz, P3). Melden oben rechts, 2 Tipps (Apple 1.2).
- **Alternativen:** 1A große Uhrzeit + große Restzahl (`astra-1A.png`; besser, wenn Nutzer nach Zeit statt nach Aktivität wählen), Aushang mit Faktentabelle (bisherige Fassung, `entwuerfe/alt/`).
- **Vorbereitet:** die frühere Faktentabelle (`FactRow`) ist weiter im Code, ein Rückbau betrifft nur `header(_:)` in `PlanDetailView.swift`.

## 4 Vorschlagen – Entwurf 2B (`astra-2B.png`), Bild `Verabredet-6-vorschlagen.jpg`
- **Ziel:** in höchstens 4 Tipps ein Treffen aushängen (P2).
- **Warum so:** Blindprüfung 23 zu 20 für **2B**: alles auf einer Seite und **vorausgewählt** (Flohmarkt · Samstag 15:00 · erster Stadtteil) – im besten Fall ein Tipp; oben der fertige Satz, den andere lesen. Drei schnelle Zeiten zeitlich sortiert (Verbesserung aus der Prüfung), „Andere Zeit“ klappt Tag und Uhrzeit auf, „Eigenes“ öffnet ein Textfeld. 2A („Schritt 1 von 3“) passte nicht zu vier Feldern. Annahme: die meisten Pläne fallen aufs Wochenende.
- **Alternativen:** 2A Schritt für Schritt (`astra-2A.png`; besser für Erstnutzer, die geführt werden wollen), Lückensatz in vier Schritten (bisherige Fassung bis 18.12., Commit `4589033e`).
- **Vorbereitet:** Schritt-Fassung liegt im Verlauf des Zweigs (Commit `4589033e`, `ProposeView.swift`) und kann zurückgeholt werden.

## 5 Meine Pläne – Entwurf 3B (`astra-3B.png`), Bild `Verabredet-3-meine-plaene.jpg`
- **Ziel:** eingegangene Bewerbungen lesen und eine annehmen; sehen, was aus den eigenen Bewerbungen wurde.
- **Warum so:** Blindprüfung 21 zu 20 (knapp) für **3B**: eine Person nach der anderen als Reiter, ihr Satz groß als Zitat, „Annehmen“ als volle Fläche, „Ablehnen“ leise. Verbesserungen aus der Prüfung eingebaut: Hinweis „die anderen Bewerbungen sind dann abgelehnt“, „Mehr“ → Steckbrief-Sätze · Melden/Blockieren. Unten „Meine Bewerbungen“ mit Status (Offen/angenommen/abgelehnt). Annahme: selten mehr als 5 Bewerbungen je Plan (Kontingent).
- **Alternativen:** 3A Karten untereinander (`astra-3A.png`; besser zum Vergleichen vieler Bewerbungen auf einen Blick), Tinder-artige Liste mit Fotos (verworfen: Profil-zuerst).
- **Vorbereitet:** Kartenliste = Fassung bis 18.12. (Commit `4589033e`, `MyPlansView.swift`).

## 6 Treffen + Gespräch – Entwurf 4A, Bild `Verabredet-4-treffen.jpg`
- **Ziel:** das vereinbarte Treffen im Blick, Ort mit einer Vertrauensperson teilen, kurz absprechen; Gespräch schließt 48 Std. nach dem Termin.
- **Warum so:** einig Claude 25 + Astra für **4A**; Melden/Blockieren kräftiger und auch oben, Rückmelde-Erinnerung erklärt („Wir fragen um 17:00, ob alles gut war“). Chat nur mit Zusage (P4) ist der Kern gegen endlose Chats ohne Treffen (Tinder-Hauptklage). Nur Text, keine Bilder im Gespräch (Schutz vor ungefragten Bildern, Videos).
- **Alternativen:** 4B „Die Absprache“: Gespräch im Mittelpunkt, Treffen als getönte Kopfzeile, Begleiter darunter (`astra-4B.png`; besser, wenn viel abgesprochen werden muss).
- **Vorbereitet:** –

## 7 Ich / Steckbrief – Entwurf 5B, Bild `Verabredet-5-ich.jpg`
- **Ziel:** sehen, wie mich andere sehen; 3 Sätze „So bin ich“, Absicht, Fotos, Echtheit, Plus, Pausieren, Sprache.
- **Warum so:** einig für **5B** („So sehen dich andere“ zuerst, Bearbeiten nicht doppelt, Plus und Pausieren getrennte Zeilen). Fehlende Punkte als Liste statt Prozent-Ring (kein KI-Muster).
- **Alternativen:** 5A „Mein Steckbrief“ mit großen Fotos und Einstellungsliste (`astra-5A.png`; besser beim ersten Ausfüllen, weil Lücken sofort sichtbar sind), Profil-Fortschritt in Prozent wie Tinder (Video-Hinweis, bewusst nicht).
- **Vorbereitet:** `ProfilePreview` und `ProfileEditView` sind getrennte Bausteine – Reihenfolge tauschbar.

## 8 Echtheits-Prüfung + Foto-Rat – Bild `Verabredet-7b-echtheit-beispiel.jpg` (Kern-Ablauf `ScanFlowView`)
- **Ziel:** mit einem Selfie „Echt geprüft“ mit Datum bekommen; ehrlicher Rat zu den eigenen Profilfotos.
- **Warum so:** Fakes und Bots sind Klage Nr. 1 bei Tinder; nie „Fake“ als Urteil, sondern „nicht bestätigt, bitte neues Selfie“ mit Sicherheitsstufe (Trust-Bausteine); Foto-Rat bewertet nie Attraktivität oder Körper (Kern-Schutz). Zustimmung vor dem ersten Senden (Kern).
- **Alternativen:** Video-Selfie mit Kopfbewegung wie Tinder (sicherer, braucht aber Anbieter-Vertrag), Ausweis-Prüfung (Kosten, Daten).
- **Vorbereitet:** Rezept `proxy/src/recipes/verabredet.ts` mit Tests; ohne Vermittler-Adresse Beispiel-Ergebnis (`DemoCheck` in `VerabredetApp.swift`).

## 9 Bezahlseite – Entwurf 6A, Bild `Verabredet-8-bezahlseite.jpg` (Kern `PaywallView`)
- **Ziel:** ehrlich sehen, was Plus mehr bringt und was es kostet; jederzeit kündbar.
- **Warum so:** einig für **6A**; Vergleichstabelle Gratis/Plus, Zeile „Weiter oben im Wochenblatt: nein / nein“ zeigt, dass sich niemand nach oben kaufen kann. Kein Wochenabo, keine Probezeit-Falle.
- **Alternativen:** 6B „Mehr Platz für deine Woche“: erscheint, wenn die Gratis-Bewerbungen aufgebraucht sind, zeigt „+3 Bewerbungen, +2 Pläne“ groß (`astra-6B.png`; besser als Hinweis im Moment des Bedarfs, wirkt aber eher wie Verkauf), Einmalkauf-Seite.
- **Vorbereitet:** Kern-Varianten der Bezahlseite (`LayoutVariants`), Inhalte in `Recipe.paywall`.

## Hausregeln, Melden, Pausieren (kleine Bildschirme)
- Hausregeln einmal vor dem ersten Plan/der ersten Bewerbung (Tinder-Video 34), Melden/Blockieren/Absagen je höchstens 2 Tipps (P7, Apple 1.2), Pausieren statt Löschen (Video 24).

## Offen (in `UEBERGABE.md` geführt)
- Server, Moderation, Altersprüfung, Impressum/AGB, Markenprüfung PlanDuo → `koordination/FUER_NIELS_AM_ENDE.md`.
- Nachbesserung bei 45/75 Videos (heute 32) und Tages-Kürzel beim Scrollen im Wochenblatt.
