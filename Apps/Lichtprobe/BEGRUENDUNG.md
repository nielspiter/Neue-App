# Gradino (Ordner Lichtprobe): Begründung je Bildschirm, mit Alternativen

Stand 18.12.2026 · Konto 1 · Zweig `claude/fotobearbeitung-leitbild` · nach `koordination/ENTSCHEIDUNGSWEG.md` Punkt 8–11 (cznay1).
Bilder der gewählten Fassung: `docs/screenshots/Lichtprobe-*.jpg` (gleicher Zweig, aus dem Lauf „Bildschirmfotos“).
Alternativen als Bilder: `entwuerfe/bilder/<Stil>-<Bildschirm>-<Variante>.jpg` (Stil A = Stufenlicht, B = Magentaprobe, C = Graukeil; Variante 1 = Nachzeichnung CapCut, 2 = gebaut, 3/4 = Alternativen),
umschaltbare Vorschau aller Stile: `entwuerfe/auswahl.html`. Bewertungen: `entwuerfe/bewertung.md`. Entscheidungsweg: `koordination/entscheidungen/fotobearbeitung.md` (cznay1).

## Ganze App

| Punkt | Gewählt | Warum (Belege) | Alternativen (wann besser) | Vorbereitet |
|---|---|---|---|---|
| Zweck | Foto rein → **Befund** (was ist falsch: Horizont, Licht, Gesicht im Schatten, Farbstich, Unschärfe) → Ein-Tipp-Richten, alles auf dem iPhone | Marktführer CapCut ist ein Schnittprogramm mit Reglern und Vorlagen; keine der großen Apps sagt, *was* falsch ist (`RECHERCHE.md` Kap. 5). Klagen über Konto/Cloud/Nutzungsrechte bei CapCut (`RECHERCHE.md` Kap. 2). Eigener Nutzen gegen Apple 4.3 | Voll-Editor mit Reglern (besser für Fortgeschrittene, aber Kopie des Marktes, 4.3-Gefahr); KI-Server für „zweite Meinung“ (später, nur mit Zustimmung) | Befund-Regeln zentral in `Sources/Befund.swift` (neue Befunde = neue Regel) |
| Name | **Gradino** („Stufe“, international aussprechbar) | Claude + Astra einig in Runde 1 (Astra 18/20, Claude 19/20), `marke/ENTSCHEIDUNG.md` | Aplomb, Lichtprobe (nur deutsch), weitere in `marke/namen-claude.md` | Name nur an einer Stelle: `AppRecipe.displayName` + `InfoPlist.strings` |
| Logo | Stufen-G (Astra), Gelb #FFC700 | Blind Platz 1; Gelb nur hier, damit das Symbol im Raster auffällt | `marke/astra/icon1–3.svg`, `marke/icon_probestreifen_verworfen.py` | `icon_motif.py` erzeugt das Symbol neu |
| Grundstil | **Stufenlicht/Peillinie v2.1**: Weiß, tiefes Laborcyan #006F91 als einziger Akzent, SF Pro, Radius 20, feine Linien | Projektstandard Design (Cal-AI-Richtung); Grundstile blind: Zweitprüfer Graukeil 3,95 / Stufenlicht 3,90, Astra Stufenlicht 3,95 (Platz 1); Cyan dunkler als CapCut-Blau (Einwand Zweitprüfer gelöst) | Graukeil (Schwarz + Gelb, `entwuerfe/bilder/C-*.jpg`; besser, wenn es noch „ruhiger/edler“ sein soll), Magentaprobe (`B-*.jpg`; auffälliger, aber Magenta beißt sich mit dem gelben Streifen) | Alle Farben/Schriften nur in `Sources/Farbmischkopf.swift` – Wechsel = eine Datei |
| Bezahlmodell | Gratis 5 Befunde/Woche ohne Wasserzeichen; Voll 3,99 €/Monat, 24,99 €/Jahr, 49,99 € einmal | Klage Nr. 1 bei CapCut: Pro-Sperren und Wasserzeichen beim Export (`RECHERCHE.md`); Dauerkauf, weil Fotobearbeitung selten ist | nur Jahresabo mit 7 Tagen gratis (mehr Umsatz je Nutzer, schlechter für Gelegenheitsnutzer); Gratis 3/Woche | Preise in App Store Connect änderbar ohne Code; Grenze `AppRecipe.gratisProWoche` |
| Datenweg | **Nichts verlässt das iPhone** (Vision/Core Image), Fotoauswahl ohne Mediathek-Recht, Sichern nur „hinzufügen“ | Inhaber 14.12.: „Bearbeitung möglichst auf dem Gerät“; Datenblatt „Keine Daten erfasst“ | Online-KI für stärkere Korrekturen (besser bei sehr schwierigen Fotos, aber Daten verlassen das Gerät) | – |
| Sprachen | 8 Sprachen + Sprachwahl in der App | Inhaber 14.12. | – | `Resources/*.lproj`, `Sources/L10n.swift` |

## 1 Start „Licht“ (leer) – `docs/screenshots/Lichtprobe-2-start-leer.jpg`
- **Ziel:** in einem Tipp zum Foto; sofort verstehen, was Gradino findet; erster Start ohne eigenes Foto ausprobierbar.
- **Warum so:** Befund-Karte (V2) gemeinsamer Platz 1 (Zweitprüfer 4,45, Astra 3,60, Mittel 4,03). Neu 18.12.: Knopf „Mit Beispielfoto ausprobieren“ (Astra-Wunsch „erster Start = Prüfauftrag + Beispiel“), zählt nicht gegen die Gratis-Grenze. Rest-Befunde der Woche stehen *vor* dem ersten Tipp (Lehre aus Bewertungen: Grenze vorher zeigen). Annahme: Nutzer kommen mit einem konkreten Problemfoto.
- **Alternativen:** V3 „Ein Knopf“ (`entwuerfe/bilder/A-1-3.jpg`; besser für ganz Eilige, erklärt aber nichts), V4 „Offene Fotos“ (`A-1-4.jpg`; besser, wenn man Fotos der letzten Tage vorschlagen will – braucht Mediathek-Recht), Marktführer zum Vergleich (`A-1-1.jpg`).
- **Vorbereitet:** Einstieg „sofort Fotoauswahl“ über Kern-Variante `entry: .straightToScan` (in `Recipe.swift` umschaltbar).

## 2 Befund – `docs/screenshots/Lichtprobe-3-befund.jpg`, dunkel `-11-befund-dunkel.jpg`, größte Schrift `-10-befund-groesste-schrift.jpg`
- **Ziel:** auf einen Blick: was ist falsch, wie stark, was lässt sich richten.
- **Warum so:** Foto mit Fettstift-Markierungen (gestrichelter Horizont, Kreis ums Gesicht), darunter nummerierte Liste mit Wert (Grad, Blendenstufen). Gleichstand V2 Liste 4,20 / V3 Nacheinander 4,23 → Liste bleibt (Astra Platz 1, alles auf einmal sichtbar). Unschärfe wird nie „repariert“, sondern ehrlich markiert (Bewertungen #33/#34: erfundene Details stören). „Alles richten“ lässt die Farbe in Ruhe (Geschmack; Runde 1 Astra).
- **Alternativen:** V3 „Nacheinander“ (`A-2-3.jpg`; besser für Einsteiger, ein Punkt je Bildschirm), V4 „Vorher/Nachher“ (`A-2-4.jpg`; besser, wenn das Ergebnis wichtiger ist als die Erklärung), Marktführer (`A-2-1.jpg`).
- **Vorbereitet:** Die geführte Reihenfolge existiert schon als „nächster Punkt“ nach dem Probestreifen (`Notification .naechsterPunkt`), V3 wäre ein Umbau nur der Darstellung.

## 3 Probestreifen – `docs/screenshots/Lichtprobe-4-probestreifen.jpg`
- **Ziel:** die richtige Stärke wählen, ohne Regler und ohne Fachwissen.
- **Warum so:** Markenzeichen der App. Einig Platz 1 (Mittel 4,58). Fünf gleiche Motivausschnitte (Gesicht oder Bildmitte) statt fünf Bildstreifen – echter Vergleich (Runde 1). Mitte = Vorschlag (Lehre: Auto ist oft zu stark, Nutzer wollen weniger wählen können, `RECHERCHE.md` Kap. 4).
- **Alternativen:** V3 „Fünf Abzüge“ untereinander (`A-3-3.jpg`; besser auf großen iPhones, mehr Scrollen), V4 „Streifen unter dem Bild“ (`A-3-4.jpg`; Foto größer, Vergleich schwächer), Marktführer-Regler (`A-3-1.jpg`).
- **Vorbereitet:** Stufen-Abstände zentral in `Korrektur.probestreifen` (`Befund.swift`).

## 4 Ergebnis – `docs/screenshots/Lichtprobe-5-ergebnis.jpg`
- **Ziel:** Vorher/Nachher prüfen, sichern, teilen.
- **Warum so:** Gedrückt halten zeigt das Original (kein extra Knopf); Liste sagt in einem Satz, was getan wurde, und ehrlich „gelassen“, wenn Farbe nicht gerichtet wurde. Sichern immer als Kopie (Vertrauen; Recht nur „hinzufügen“).
- **Alternativen:** Wischkante Vorher/Nachher (wie im Archiv; besser für feine Unterschiede), automatisch sichern (schneller, aber ungefragt).

## 5 Serie – `docs/screenshots/Lichtprobe-6-serie.jpg`, gesperrt `-6b-serie-gesperrt.jpg`, dunkel `-12-serie-dunkel.jpg`
- **Ziel:** eine ganze Reihe (Urlaub, Feier) richten, nur die Problemfälle selbst ansehen.
- **Warum so:** Kontaktbogen mit Randnummern (Mittel 4,13, einig). Neu 18.12.: „ansehen“-Fotos stehen zuerst, gelbes Ausrufezeichen statt Punkt, eigener Knopf „N ansehen“ (Zweitprüfer + Astra Runde 1). Bis 50 Fotos (CapCut-Web hat dieselbe Grenze).
- **Alternativen:** V3 „Rezept“ (`A-4-3.jpg`; besser, wenn alle Fotos *gleich* behandelt werden sollen), V4 „Liste“ (`A-4-4.jpg`; gleiche Punktzahl beim Zweitprüfer, nüchterner), Marktführer-Vorlagenstrom (`A-4-1.jpg`).
- **Vorbereitet:** Lage-Regeln (`SerienBild.lage`) getrennt von der Darstellung.

## 6 Archiv – `docs/screenshots/Lichtprobe-7-archiv.jpg`
- **Ziel:** frühere Befunde wiederfinden, Vorher/Nachher mit Wischkante. Bleibt nur in der App.
- **Alternative:** Kalender-Ansicht (besser bei vielen Einträgen; bei Fotobearbeitung selten nötig).

## 7 Profil – `docs/screenshots/Lichtprobe-8-profil.jpg`
- **Ziel:** Gratis-Rest, Voll, Sprache, Archiv löschen, Hilfe. Einfache Liste nach iOS-Gewohnheit.

## 8 Bezahlseite – `docs/screenshots/Lichtprobe-9-bezahlseite.jpg` (Kern, Variante `.calm`)
- **Warum so:** Preiszettel V2 war gemeinsamer Platz 1 (3,63); die Kern-Variante `.calm` kommt ihm am nächsten (Tarife als Zeilen, Gratis-Satz über den Preisen) und ist für alle Apps geprüft (Pflichtangaben, größte Schrift). Kein Wochenabo, kein Countdown, „Später“ immer sichtbar.
- **Alternativen:** Kern `.comparison` (Gratis/Voll-Tabelle; besser, wenn der Unterschied erklärt werden muss), V3 „Beweis“/V4 „Umschalter“ (`A-5-3.jpg`, `A-5-4.jpg`; ohne Pflichtangaben – nie).
- **Vorbereitet:** Wechsel = ein Wort in `Recipe.swift` (`paywall: .calm` → `.comparison`).

## Offen
- Video bis 60 s (SOLL 1.5) folgt in Version 1.1 (Annahme 14.12.).
- Übersetzungen der App und Store-Texte von Muttersprachlern gegenlesen (Empfehlung vor dem Einreichen).
