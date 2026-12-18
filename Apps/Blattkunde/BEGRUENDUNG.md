# Sepalio (Ordner Blattkunde): Begründung je Bildschirm, mit Alternativen

Stand 18.12.2026 · Konto 1 (besitzer) · Zweig `claude/pflanzen-leitbild` · nach `koordination/ENTSCHEIDUNGSWEG.md` Punkt 8–11 (cznay1).
Bilder der gewählten Fassung: `docs/screenshots/Blattkunde-*.jpg` (gleicher Zweig, vom Foto-Ablauf der CI erzeugt).
Alternativen als Bilder: `entwuerfe/leicht/bilder/<stil>/` (drei helle Grundstile × 7 Bildschirme, Übersicht `entwuerfe/leicht/tafeln/`),
ältere Runden `entwuerfe/alt/v1` und `entwuerfe/alt/v2` (u. a. „So macht es PictureThis“). Entscheidungsweg: `koordination/entscheidungen/pflanzen.md` (cznay1).

## Ganze App

| Punkt | Gewählt | Warum (Belege) | Alternativen (wann besser) | Vorbereitet |
|---|---|---|---|---|
| Zweck | Pflanze fotografieren → Name mit **ehrlicher Sicherheit**, Gift-Einstufung für Kind/Hund/Katze ganz oben, Pflege, Doppelgänger; Pflanzen-Doktor; Garten mit Gieß-Erinnerungen; Lichtmesser | Klage Nr. 2 bei PictureThis: „gibt immer eine Antwort“, falsch v. a. nur nach Blatt; MSU-Vergleich: PictureThis Letzter (`LEITBILD.md` 5) | Reine Bestimm-App wie Pl@ntNet (besser für Spaziergänger, aber kein Grund zu bleiben) | – |
| Name | **Sepalio** | Blinde gemeinsame Bewertung Claude + Astra 4,15 (vor Folivo 4,10, Botanomi 4,05), in 8 Sprachen aussprechbar (`marke/abstimmung-name.md`) | Botanomi (Astra-Platz 1), Folivo | Name steht nur in `CFBundleDisplayName`, `AppRecipe.displayName` und Texten |
| Logo | Linien-Blatt auf Weiß in Veilchen-Violett | passt zum leichten Grundstil, keine Clipart | Symbole „Beleg“, „Lupe“, „Merkmal“ (`marke/symbol-claude-*.png`) | alle SVGs liegen bereit |
| Grundstil | **„Lichtblatt“**: kühles Hellgrau `#F6F7F9`, weiße Karten mit weichem Schatten, Systemschrift, Violett `#6A4BE0` nur für Markenzeichen, Knopf schwarz | Projektstandard Design (Cal-AI-Richtung); **Blindprüfung 18.12.** ohne Stilnamen: Lichtblatt 7,5 · Haarlinie 6,5 · Kühlbogen 6 von 10 („am nächsten an Cal AI“, „gut gegliedert“) | **Haarlinie** (reines Weiß, nur Linien – besser für sehr ruhige, puristische Wirkung, schwächer für ältere Nutzer) · **Kühlbogen** (graue Flächen – besser für große Schrift, wirkt aber wie iOS-Standard) | Beide als Schalter: `HerbStyle` in `Sources/Views/Herbar.swift`, Startargument `-grundstil haarlinie` / `kuehlbogen`; Bildschirmfotos `Blattkunde-9-*.jpg` |
| Akzent | Veilchen-Violett | Petrol war von Fangbuch reserviert; Violett im Stilregister frei | Kobaltblau, Koralle | ein Wert in `Herbar.swift` |
| Bezahlmodell | 3 KI-Auswertungen gratis, dann Abo (Jahr 24,99 € mit 7 Tagen gratis, Monat 3,99 €), kein Wochenabo; Gift, Pflege, Garten, Erinnerungen, Herbar immer frei | Klage Nr. 1 bei PictureThis: Abbuchung/Kündigung, Bezahlseite vor dem ersten Nutzen (`LEITBILD.md` 4–5); ehrliche Bezahlseite (Projektregel) | 5 Gratis-Bestimmungen (besser für Bewertungen, teurer) · 1 Bestimmung täglich gratis (bindet täglich) | Preise in App Store Connect änderbar ohne Code |
| Datenweg | Nur die Fotos (max. 4, verkleinert) + Sprache über den eigenen Vermittler an die KI, nichts gespeichert; Haushalt, Garten, Fälle nur auf dem iPhone | Datenregel des Inhabers 14.12.; Haushalt (Kinder/Tiere) ist privat | iCloud-Abgleich des Gartens (Soll P11, zweiter Schritt) | – |
| Sprachen | 8 Sprachen + Sprachwahl im Profil | Inhaber 14.12. | – | `texte/` → `Resources/*.lproj` |

## Start – `docs/screenshots/Blattkunde-3-start.jpg`
- **Ziel:** in einem Tipp zur Kamera; schon vor dem ersten Foto verstehen, dass mehr Fotos sicherer machen; sehen, was heute zu tun ist.
- **Warum so:** Bestimmen-Karte mit vier Foto-Plätzen (Blatt, Blüte, Stamm, ganze Pflanze) und einem schwarzen Hauptknopf – zeigt den eigenen Nutzen
  „ehrliche Sicherheit“ ohne Erklärtext. Darunter nur „Heute“ (fällige Pflanzen) statt Wochenraster, dann letzter Beleg mit Gift-Feldern, Doktor, Lichtmesser.
  PictureThis zeigt Fotokarten und Werbebanner (`LEITBILD.md` 2) – wir sind in Hauptelement, Anordnung und Gruppierung anders (Abstand-Regel 17:30).
  Annahme: Die meisten öffnen die App, um etwas zu bestimmen oder zu gießen.
- **Alternativen:** Haarlinie-Start (`entwuerfe/leicht/bilder/haarlinie/1-entdecken.png`, gebaut: `Blattkunde-9-start-haarlinie.jpg`; besser, wenn es noch ruhiger sein soll),
  Kühlbogen (`…/kuehlbogen/1-entdecken.png`, gebaut: `Blattkunde-9-start-kuehlbogen.jpg`), früherer Start mit Wochenstreifen (`entwuerfe/alt/v2/bilder/herbar/start-*.png`;
  besser für Vielgießer), PictureThis-Nachzeichnung (`entwuerfe/alt/v1`).
- **Vorbereitet:** Grundstil-Schalter; der Wochenstreifen ist im Garten-Reiter gebaut und kann zurück auf den Start (eine Zeile in `StartView.swift`).

## Kamera – Kern-Bildschirm (`ScanFlowView`)
- **Ziel:** 1–4 Fotos (Blatt, Blüte, ganze Pflanze, Rinde/Frucht), Zustimmung zur KI-Auswertung vor dem ersten Senden (`Blattkunde-3-zustimmung.jpg`).
- **Warum so:** geprüfter Kern-Ablauf; Teile-Tipps aus den PictureThis-Anleitungen (Blatt formatfüllend, Blüte macht sicherer).
- **Alternative:** Live-Erkennung im Sucher (besser bei schnellen Spaziergängen, braucht Kern-Änderung; vorgemerkt).

## Ergebnis – `docs/screenshots/Blattkunde-4-ergebnis.jpg`, dunkel `-8-ergebnis-dunkel.jpg`
- **Ziel:** Name sicher erkennen, sofort sehen, ob die Pflanze für Kind, Hund oder Katze giftig ist, Pflege und Verwechslungen.
- **Warum so:** Gift-Zeile **vor** dem Foto (Soll P4/V2, Haushalt aus dem Fragebogen wird hervorgehoben), Sicherheit als drei Striche in Worten,
  „Erkannt an“ mit nummerierten Merkmalen (V5), „Nicht verwechseln mit“ (V6), bei mittlerer/niedriger Sicherheit gezielte Foto-Bitte statt geratenem Namen (V1).
  Bewertung der Entwürfe v1: Platz 1 (`entwuerfe/alt/v1/bewertung.md`). Annahme: Giftigkeit ist für Eltern/Tierhalter die wichtigste Frage.
- **Alternativen:** Haarlinie (`entwuerfe/leicht/bilder/haarlinie/2-ergebnis.png`), Kühlbogen (`…/kuehlbogen/2-ergebnis.png`), große Foto-Fläche zuerst wie PictureThis
  (`entwuerfe/alt/v2/bilder/*/ergebnis-0.png`; besser für Spaziergänger ohne Kinder/Tiere).
- **Vorbereitet:** Grundstil-Schalter.

## Pflanzen-Doktor – `docs/screenshots/Blattkunde-5-doktor.jpg`, Ergebnis `-4-doktor-ergebnis.jpg`
- **Ziel:** Was hat meine Pflanze, was tue ich jetzt, wann prüfe ich nach?
- **Warum so:** Fallblatt (V7): „das eine, das jetzt hilft“ oben, Ursachen mit Wahrscheinlichkeit in Worten und Prüfhinweis, Nachkontrolle mit Datum und Erinnerung.
  PictureThis nennt eine Diagnose ohne Nachkontrolle (`LEITBILD.md` 3).
- **Alternativen:** `entwuerfe/leicht/bilder/<stil>/3-diagnose.png`, ältere Varianten `entwuerfe/alt/v2/bilder/*/doktor-*.png` (Liste statt Fallblatt; besser bei vielen Fällen).

## Garten – `docs/screenshots/Blattkunde-5-garten.jpg`
- **Ziel:** Pflanzen und Gießtermine im Blick, Herbar (alle Bestimmungen) wiederfinden, Filter „giftig für meinen Haushalt“.
- **Warum so:** Register Garten · Herbar, Gießstreifen der Woche (V8), Liste nach nächstem Gießtag; Lichtmesser oben rechts.
- **Alternativen:** Pflanzen-Kacheln wie PictureThis (`entwuerfe/alt/v2/bilder/*/garten-*.png`; besser bei vielen Fotos), Haarlinie/Kühlbogen (`…/4-garten.png`,
  gebaut: `Blattkunde-9-garten-haarlinie.jpg`, `-kuehlbogen.jpg`).

## Lichtmesser – (aus Start und Garten)
- **Ziel:** Ist der Platz hell genug? **Warum so:** große, leichte Zahl, fünf feine Stufen, Einordnung in Worten, ehrlich als Schätzwert (Soll P7).
- **Alternative:** Zeiger-Instrument wie PictureThis (verspielt, schwerer zu lesen).

## Profil – `docs/screenshots/Blattkunde-6-profil.jpg`
- **Ziel:** Haushalt (Kind, Hund, Katze), Sprache, Erinnerungszeit, Abo, Datenschutz. **Warum so:** Haushalt steuert die Gift-Hinweise, deshalb oben.
- **Alternative:** `entwuerfe/leicht/bilder/<stil>/7-profil.png`.

## Bezahlseite – `docs/screenshots/Blattkunde-7-bezahlseite.jpg` (Kern)
- **Warum so:** erst nach dem ersten Ergebnis, Preis und Kündigung sichtbar, kein Wochenabo, Gratis-Teile genannt (Klage Nr. 1 bei PictureThis).
- **Alternative:** gar keine Bezahlseite bis zur 4. Bestimmung (freundlicher, weniger Umsatz).

## Offen / nächste Runde
- iCloud-Abgleich des Gartens (Soll P11) – bewusst zweiter Schritt, da ohne eigene Server und ohne Mac nur in der CI prüfbar.
- KI-Test mit echten Pflanzenfotos (Trefferquote) sobald der Vermittler mit Guthaben läuft.
