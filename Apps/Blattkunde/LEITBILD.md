# Leitbild „Pflanzen bestimmen“ (Arbeitsname Blattkunde) – Branchenführer PictureThis

Stand 14.12.2026, Konto 1, Chat „1 App-Programmierung › Pflanzen bestimmen“. Eigene Worte, nichts übernommen (Bilder, Logos, Texte, Namen).
Einschränkung: App-Store-Seiten, Hilfe-Seiten und Bewertungsportale sind aus dieser Arbeitsumgebung gesperrt (Netz-Freigabe,
siehe koordination/HUERDEN.md). Alles unten stammt aus Websuche-Auszügen (Stand Dez. 2026) und ist dort mit Quelle belegt;
Abweichungen zwischen Quellen sind vermerkt. Videos sind beim Video-Chat beauftragt (docs/leitbild/videos/auftraege.md).

## 1. Branchenführer

| Punkt | PictureThis (Glority) | Quelle |
|---|---|---|
| Markt „Pflanzen & Natur bestimmen“ | US-Umsatz Markt 52,7 Mio $, DE 111.614 Bewertungen, Schnitt 4,58; DE-Führer PictureThis vor Planta und Plant Parent | rangliste-ohne-kapital.json (4.12.) |
| Bewertungen iOS | ca. 1,1–2 Mio, 4,7–4,8 ★ (Android 4,56 bei ~780 Tsd.) | Adapty, AppGoblin, Bitrise, AppBrain (Websuche) |
| Umsatz | Schätzungen 1–9 Mio $/Monat (stark streuend); Vorsprung u. a. durch viel Werbung (Apple Search Ads) | Adapty, ScreensDesign „$6M/mo“, Appfigures 2022 |
| Downloads | Android 81 Mio gesamt; iOS ~100–160 Tsd./Monat | AppBrain, Adapty, ScreensDesign |
| Zweiter | Planta (Pflege-Plan), Plant Parent; kostenlos: Pl@ntNet, Google Lens | Rangliste, MSU-Vergleich |

leitbild_info: Anmeldung mit Apple-ID: wahrscheinlich ja (Konto für „Me“/Sicherung), nicht belegt. Konto-Abgleich/Cloud: ja (Fotos/Sammlung im Konto, offline-Fotos landen in „Me“, FAQ). Webversion: picturethisai.com hat eine Pflanzen-Enzyklopädie im Netz, Bestimmen im Browser nicht belegt.
→ Soll 2. Schritt nach Regel: Abgleich über die iCloud des Nutzers (keine eigenen Server), Webversion nur prüfen.

## 2. Menüleiste und Startseite

- Reiter (TechRadar): „For You“, „Diagnose“, „Identify“ (Mitte, grüner Kamera-Knopf), „My Plants“/„My Garden“, „More“/„Me“. Namen wechseln je Fassung/Land (Quellen widersprüchlich).
- Start: Dashboard mit „Mein Garten“, Kacheln „Bestimmen“, „Diagnose“, Lichtmesser, Artikel/Videos zur Pflege (Websuche: FAQ, ScreensDesign).
- Kamera: Sucher mit grünem Auslöser, daneben „Fotos“ (aus der Mediathek). Ein Tipp Kamera + ein Tipp Auslöser = Ergebnis (PetaPixel, TapSmart).

## 3. Kernabläufe (Tipps geschätzt aus Anleitungen)

1. **Bestimmen:** Kamera-Knopf → Foto → Ergebnis mit Name, Bildern, Sicherheit/Alternativen, Steckbrief (Pflege: Wasser, Licht, Boden, Temperatur), Giftigkeit für Mensch/Haustier, „Zu meinem Garten hinzufügen“. 2–3 Tipps. Tipp: mehrere Ansichten (ganze Pflanze, Blatt oben/unten, Blüte, Frucht, Rinde) verbessern das Ergebnis.
2. **Diagnose:** „Diagnose“ → 3 Fotos der kranken Pflanze (danach automatisch weiter) → „Diagnose starten“ → Krankheit, Ursache, Behandlungsschritte. ~5 Tipps.
3. **Mein Garten / Pflege:** Pflanze speichern → Erinnerungen Gießen/Düngen (Zeitplan), Pflegeverlauf.
4. **Werkzeuge:** Lichtmesser (Sonnenstunden/Helligkeit am Standort), Artikel-/Video-Bibliothek, Expertenfrage (Bezahlstufe).

## 4. Einstieg und Bezahlseite

- Bezahlseite sofort beim ersten Start (vor der Kamera), schließen mit X oben rechts; zweite Bezahlseite nach einer ersten Pflicht-Bestimmung (Teardown; Lazyweb: 2 Schritte, Mai 2026; 17 Bezahlseiten-Experimente).
- 7 Tage gratis, dann Jahresabo; US 39,99 $/Jahr (auch 1,99 $ erster Monat), DE je Tarif 24,99–34,99 €/Jahr; Kauf-Liste: Pro 39,99/7,99/3,99 $.
- Kündigen nur über die Apple-ID; häufigste 1-Stern-Klage: Abbuchung trotz Kündigung im Test, „Abofalle“.

## 5. Bewertungen (Lob / Klage)

Lob: schnelles, meist richtiges Bestimmen (Tests: ~80 % unter schwierigem Licht), Pflegehinweise, Giftigkeit für Haustiere, Erinnerungen, Lichtmesser.
Klage: (1) Abo/Abbuchung/Kündigung (häufigste), (2) falsche oder wechselnde Bestimmung, v. a. nur nach Blatt, „gibt immer eine Antwort“ statt „weiß nicht“,
(3) aufdringliche Bezahlseite, (4) schwacher Kundendienst, (5) MSU-Vergleich: PictureThis Letzter hinter Gemini, Google Lens, ChatGPT.

## 6. Was wir daraus machen (für SOLL.md)

- Gleiche Kernfunktion und Menüführung: Kamera mittig, Ergebnis mit Steckbrief, Giftigkeit, Mein Garten mit Erinnerungen, Diagnose mit bis zu 4 Fotos (ScanFlowView kann 4).
- Eigener Nutzen gegen Apple 4.3: ehrliche Sicherheit (Spanne + „unsicher, mach noch ein Blatt-Foto“ statt erfundener Antwort, Trust-Bausteine),
  Gift-Ampel für Kinder/Hund/Katze auf der ersten Ergebnis-Zeile, Garten nur auf dem Gerät/iCloud, ehrliche Bezahlseite (kein Abo-Druck vor dem ersten Nutzen).
- Abgrenzung im eigenen Portfolio: Rasenrat (nur Rasen, ruht), Entdeckerfuchs (Kinder, zurückgestellt) – Blattkunde ist die Erwachsenen-App für Zimmer-/Gartenpflanzen.

## Quellen (Websuche 14.12.2026)

techradar.com/computing/websites-apps/picturethis · petapixel.com/picturethis-best-plant-identifier-app · tapsmart.com/tips-and-tricks/picturethis-guide ·
picturethisai.com/faq · screensdesign.com/apps/picturethis-plant-identifier · experiments.lazyweb.com/flow/picturethis/onboarding-paywall ·
tasu.ai/library/picturethis · identifythis.app/de/picture-this-kosten · identifythis.app/is-picture-this-app-free · adapty.io/paywall-library/picturethis-plant-identifier ·
appgoblin.info/apps/1252497129 · appbrain.com/app/cn.danatech.xingseus · appfigures.com/resources/insights/20220610 · canr.msu.edu (Vergleich) ·
complaintsboard.com/picturethis-plant-identifier-b149857 · justuseapp.com (Bewertungen) · commonsensemedia.org

## Ergänzung Konto 2 (14.12.2026 abends, Websuche über Unter-Agent)
- DE: PictureThis 4,6 bei ca. 92.000 Bewertungen; US 4,8 bei ca. 1,1 Mio. (Store-Suchtreffer apps.apple.com/DE/app/id1252497129). Sensor Tower US-iOS 2026: ca. 5 Mio. $ und 700.000 Downloads je Monat.
- Flora Incognita (TU Ilmenau/MPI Jena): DE 4,8 bei ca. 21.000, gratis, über 10 Mio. Downloads, ca. 32.000 Arten; beliebt im Biologieunterricht, aber kaum Zier-/Zimmerpflanzen, keine Pflege/Diagnose (mpg.de/26484618/flora-incognita, giga.de).
- MSU-Test Herbst 2025: PictureThis beste Pflanzen-App (76 %), Nachtest 2026 hinter Gemini/Google Lens/ChatGPT (canr.msu.edu).
- Diagnose: „Auto Diagnose“ bis 3 Fotos, „Ask Expert“; Erinnerungen mit Uhr-Taste und Widget, Fehler „erst nach Neustart“ (tapsmart.com). Gießmenge und Haustier-Gift laut Nutzern hinter der Bezahlschranke.
- Weitere Videos: https://www.youtube.com/watch?v=sZC7CZx_O3M · https://www.youtube.com/watch?v=Fh4R5HgdTSA · https://www.youtube.com/watch?v=zdl60HyyQ0o

## Stand der Umsetzung 25.12.2026
Der Start ist keine Liste mehr: Eine Pflanze steht groß, die übrigen klein darunter, die Farbe sinkt bis zum nächsten Gießtag, grau heißt gießen.
Eine Handlung am Tag („Gegossen“), Bestimmen in der Mitte der Menüleiste und, wenn heute nichts zu gießen ist, auch als Knopf. Das kennt der Marktführer nicht.
Doktor, Lichtmesser, Herbar, Etikett, Erinnerungen und Verlauf bleiben; der Lichtmesser liegt jetzt im Garten und auf der Pflanzenseite.
