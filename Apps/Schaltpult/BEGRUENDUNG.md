# Zapuno – Begründung je Bildschirm (bevorzugte Fassung)

Stand 18.12.2026 · Projekt-id `fernbedienung` · Zweig `claude/fernbedienung-leitbild` · Entscheidungsweg: `koordination/entscheidungen/fernbedienung.md` (Zweig `claude/project-thread-cznay1`)

So ist dieses Dokument zu lesen: Für jeden Bildschirm stehen hier das Bildschirmfoto der gebauten Fassung, wofür der Bildschirm da ist, warum er so gebaut ist,
welche Annahmen darin stecken, welche Alternativen es gibt (mit Bild) und was schon vorbereitet ist, damit ein Wechsel schnell geht.
Bildschirmfotos aus dem Simulator: `docs/screenshots/Schaltpult-<Nr>-<name>.jpg` (Liste `Apps/Schaltpult/screenshots.txt`).
Entwurfsbilder der Alternativen: `Apps/Schaltpult/entwuerfe/bilder/`. **Hinweis:** Diese Bilder zeigen die Aufbau-Varianten noch im ersten Stil
„Stellwerk“ (dunkel/gelb, 14.12.). Seit dem Projektstandard Design gilt für alle Varianten der helle Stil. Bei einem Wechsel bleibt also der Aufbau
der Variante, die Farben und Schriften kommen aus dem aktuellen Stil (eine Stelle: `Sources/Recipe.swift`, `Palette`/`StyleFont`).

Belege, auf die sich die Begründungen stützen:
- **Markt:** Branchenführer „Smart Fernbedienung Universal“ (DE ca. 5.600 Bewertungen, Ø 4,05), meistbewertet „TV Remote - Universal Control“ (ca. 546.000 Bewertungen,
  Wochenabo 4,99–6,99 $), Herstellerapps (SmartThings, LG ThinQ, Roku) – `LEITBILD.md`, `RECHERCHE_KONTO1.md`.
- **Videos:** 32 ausgewertete Videos (`docs/leitbild/videos/Schaltpult/` auf cznay1). Häufigste Klagen: „findet den Fernseher nicht“, Bezahlseite vor der ersten Taste, Werbung.
- **Bewertung der Entwürfe:** Punkte A–F mit zwei Bewertern (`entwuerfe/bewertung.md`), Mindestabstand zum Marktführer 6/6, Graustufen-Gegenprobe „klar andere App“.
- **Blindtest des hellen Stils** (Claude-Prüfer ohne Vorwissen, 15.12.): „eher menschlich“, keine Ähnlichkeit zum Marktführer; 7 Befunde (a–g) alle eingebaut.
- **Apple-Regeln:** 4.3 (Kategorie voll → eigener Nutzen: Typenschild-Foto, Prüfung im Klartext, Großtasten-Tafel, ehrlicher Einmalkauf), 3.1.2 (ehrliche Bezahlseite),
  5.1.1 (Daten: nur das Typenschild-Foto verlässt das Handy, mit Zustimmung).

---

## 0. Die ganze App

| Punkt | Gewählt | Warum | Alternativen (wann besser) | Vorbereitet |
|---|---|---|---|---|
| **Name** | **Zapuno** (Zappen + uno), Untertitel „Fernbedienung für deinen TV“ | Claude + Astra beide Platz 1 (Astra 18/20); in 8 Sprachen gleich aussprechbar; keine gleichnamige App gefunden | **Telemano** (klarer „Fernbedienung“, aber länger), **Dialto** (kurz, aber eher Telefon), Kanalo (fällt aus: bestehende IPTV-App), Lampio (klingt nach Lichtsteuerung) | Name an einer Stelle (`Recipe.displayName`, `CFBundleDisplayName`, `q.*`-Texte); Begründung `marke/NAME.md` |
| **Logo** | **„Meldelicht“**: vier Richtungstasten um eine Lampe, in Schwarz/Signalgrün auf Weiß (`marke/logo/logo-K-bereitschaft-*.svg`) | Astra Platz 1 (24/25), bei 29 und 60 px klar erkennbar; zeigt sofort „Fernbedienung“, ohne Hersteller-Logo | Logo G (Z aus Gleislinien – eigenständiger, aber weniger klar „Fernbedienung“), Logo J in Gelb (wärmer, aber Gelb ist im Stilregister vergeben) | alle Entwürfe A–K als SVG in `marke/logo/`; Tausch = PNG neu rendern |
| **Grundstil** | **„Bereitschaftslicht“**: Weiß/#F6F7F9, weiße Karten mit Hauch-Schatten, SF Pro (Ziffern SF Pro Rounded), schwarzer Pillenknopf, hell + dunkel | Projektstandard Design (leicht wie Cal AI, kein Beige/Serifen); Idee: die grüne Bereitschafts-LED am Fernseher = „verbunden, hier geht es weiter“ | „Stellwerk“ (dunkel/gelb, eigenständiger, aber schwer – vom Inhaber als Richtung abgelehnt), helles Monochrom (noch ruhiger, aber ohne Markenzeichen), Kobaltblau-Akzent (vertrauter, aber Nähe zum Marktführer Schwarz/Blau) | Alle Farben/Schriften nur in `Recipe.swift` (`Palette`, `StyleFont`); Vorschau `entwuerfe/v2-1-leicht.html` + `bilder/v2-1-leicht.png`; alte Stile `bilder/stil-1…5.jpg` |
| **Farbe** | **Signalgrün** #087F55 (dunkel #34D399), nur für Lampe, OK, „verbunden“, aktiven Reiter | Eine Akzentfarbe je App (Stilregister, frei); Grün = „läuft“ ist bei TV-Geräten gelernt; als Akzent erlaubt, nie als Fläche | Petrol-Türkis (kühler, gleich gut lesbar), Orange (auffälliger, aber wirkt wie Warnung) | eine Zeile `Palette.accent` |
| **Bezahlmodell** | Grundtasten + 1 Fernseher **gratis, ohne Werbung**; „Zapuno Voll“ **einmalig 9,99 €** oder 4,99 €/Jahr; kein Wochenabo; 3 Typenschild-Fotos gratis | Hauptklage der Kategorie ist das Wochenabo (6,99 $/Woche); Einmalkauf ist hier der ehrliche Vorsprung (Apple 4.3 + 3.1.2) | Zwei Abos nach Messlatte Nr. 23 (mehr Umsatz je Kunde, aber genau das Muster, das Bewertungen beklagen); nur Einmalkauf (einfacher, aber ohne Jahres-Einstieg) | Kauf-IDs `schaltpult.voll.lifetime` / `.yearly` in `Recipe.swift`; Preise legt Niels in App Store Connect fest |
| **Datenweg** | Tasten gehen **nur im eigenen WLAN** direkt an den Fernseher; Geräteliste und Schlüssel bleiben auf dem iPhone (Schlüsselbund); nur das Typenschild-Foto geht zur Auswertung (Proxy, speichert nichts, Zustimmung vorher) | Inhaber-Regel: Daten verlassen das Handy nur, wenn Kernfunktion und im Datenblatt | Typenschild ohne KI (Hand-Auswahl der Marke – geht immer als Ausweg, aber ohne Modell/Anleitung) | Hand-Auswahl und „IP von Hand“ sind gebaut |
| **Aufbau-Variante** | Kern: `shell .quiet`, Fragebogen `counter/tiles`, Einstieg `planThenMain`, Bezahlseite `comparison`, Aufnahme `corners`; eigene Menüleiste mit 5 Bereichen | Fernbedienung braucht sofort die Tasten, keinen Plan; Vergleich gratis/Voll macht die Bezahlseite ehrlich | Bezahlseite `classic`/Einzelpreis (siehe Abschnitt 9) | Umschalten in `AppRecipe.theme.layout` |

---

## 1. Begrüßung und eine Frage (Fragebogen)
Bild: `docs/screenshots/Schaltpult-1-begruessung.jpg`, `docs/screenshots/Schaltpult-2-frage.jpg`

- **Ziel:** In zwei Schritten zur ersten Taste. Nur eine Frage: Welche Marke hat dein Fernseher?
- **Warum so:** Marktführer fragen nichts und zeigen sofort die Bezahlseite (Video-Klage Nr. 2). Wir fragen nur die Marke, weil die Suche sie dann zuerst prüft
  (schneller gefunden). „Weiß ich nicht“ führt zum Typenschild-Foto. Keine Bezahlseite im Fragebogen.
- **Annahme:** Die meisten Nutzer kennen die Marke ihres Fernsehers (Logo vorne am Gerät).
- **Alternativen:** (a) gar keine Frage, direkt Gerätesuche – besser, wenn die Suche alle Marken gleich schnell findet; (b) drei Fragen (Marke, Zweck: für mich/Eltern/Gäste, Anzahl Fernseher) –
  besser, wenn die Tafel für Eltern der Hauptgrund zum Kauf wird (dann Tafel als Start).
- **Vorbereitet:** Fragen sind eine Liste in `AppRecipe.questions`; die Zweck-Frage ist eine Zeile mehr.

## 2. Pult (Start)
Bild: `docs/screenshots/Schaltpult-4-pult.jpg` (dunkel: `Schaltpult-14-pult-dunkel.jpg`), Entwurf `entwuerfe/bilder/v2-1-leicht.png`

- **Ziel:** Fernseher sofort bedienen, mit einer Hand, ohne hinzusehen.
- **Warum so:** Rundes Steuerkreuz (220 pt) mit grüner OK-Lampe wie im Logo; **Lautstärke-Rad am rechten Rand** für den Daumen (Vorsprung V4: drehen statt 20× tippen);
  Verbindung als Klartext-Satz („hört dich – antwortet in 12 ms“) statt Symbol. Bewertung 92 (Bewerter 1) / 88 (Blindprüfer), Mittel 90,0 – Platz 1.
  Mindestabstand zum Marktführer 6/6 (Marktführer: Kreis mittig, Pillen, Schwarz/Blau). Blindtest-Befunde a, b, c eingebaut.
- **Annahme:** Rechtshänder sind die Mehrheit; Linkshänder bekommen das Rad trotzdem gut, weil es die ganze Höhe einnimmt.
- **Alternativen:** **Daumenzone** (alle Tasten im unteren Drittel, Mittel 81,5 – besser für große iPhones/Einhand) `entwuerfe/bilder/pult-4.jpg`;
  **Tastenfeld** (klassisches Raster, 78 – besser für Nutzer, die eine echte Fernbedienung nachgebildet wollen) `pult-5.jpg`; Senderskala (76) `pult-3.jpg`;
  Marktführer zum Vergleich `pult-1.jpg`.
- **Vorbereitet:** Rad (`VolumeWheel`) und Steuerkreuz (`DpadArrow`) sind eigene Bausteine; die Daumenzone ist eine andere Anordnung derselben Bausteine.

## 3. Tafel (Großtasten mit Sperre)
Bild: `docs/screenshots/Schaltpult-5-tafel.jpg`

- **Ziel:** Für Eltern, Großeltern, Kinder, Gäste: wenige riesige Tasten (Ein/Aus, Lauter/Leiser, drei Lieblingssender), nichts zum Verstellen.
- **Warum so:** Eigener Nutzen gegen Apple 4.3 (V3). **Haltesperre:** Ändern nur nach 2 s Festhalten – Kinder verstellen nichts aus Versehen. Höchste Bewertung aller Bildschirme (Mittel 95,0).
- **Annahme:** Drei Lieblingssender reichen; mehr macht die Tafel wieder unübersichtlich.
- **Alternativen:** **Drei Riesentasten** (nur Ein/Aus, Lauter, Leiser – 86,5; besser für sehr eingeschränkte Nutzer) `tafel-3.jpg`; **Senderliste für Gäste** (85; besser für Ferienwohnungen) `tafel-4.jpg`.
- **Vorbereitet:** Anzahl Lieblingssender ist ein Wert (`Prefs.favouritesKey`, Standard „1,2,3“).

## 4. Apps
Bild: `docs/screenshots/Schaltpult-6-apps.jpg`

- **Ziel:** Netflix, YouTube & Co. am Fernseher direkt starten.
- **Warum so:** Roku liefert seine App-Liste selbst; Google TV per Start-Link mit fester Liste; **bei anderen Marken sagen wir ehrlich, dass es nicht geht**, und bieten Home + Tastatur
  (Freigabetest: nichts versprechen, was nicht geht).
- **Alternativen:** App-Liste für alle Marken mit „Versuch“ (wirkt voller, enttäuscht aber bei Samsung/LG ohne Freigabe); Reiter ganz weglassen (ruhiger, aber Roku-/Google-Nutzer verlieren eine Stärke).
- **Vorbereitet:** Start-Liste in `AppsView`/`AndroidTV.swift`; weitere Marken = neue Fälle im Client.

## 5. Geräte / Verbinden
Bild: `docs/screenshots/Schaltpult-7-geraete.jpg`, leer: `Schaltpult-3-geraete-leer.jpg`, dunkel: `Schaltpult-15-geraete-dunkel.jpg`

- **Ziel:** Fernseher in höchstens 3 Tipps finden und koppeln; mehrere Fernseher mit 1 Tipp wechseln.
- **Warum so:** Größte Klage der Kategorie: „findet den Fernseher nicht“. Darum drei Wege übereinander: **Typenschild-Foto** (oben, Hauptknopf), **WLAN-Suche**, **IP von Hand**;
  Geräte als feine Zeitleiste mit grünem Punkt für „in Gebrauch“; Aktionen (umbenennen, entfernen) im „…“-Menü (Blindtest g). Suche ohne Multicast-Berechtigung (Bonjour + Abfrage im eigenen Netz).
  Mittel 86,5 – Platz 1.
- **Annahme:** Apple erteilt die Multicast-Berechtigung später (Hürde H2); bis dahin reicht die Abfrage im eigenen Netz.
- **Alternativen:** **Haus-Tabelle** (Räume als Tabelle, 78 – besser ab 4+ Fernsehern) `geraete-4.jpg`; **Suchlauf-Protokoll** (zeigt jede geprüfte Adresse, 77 – besser für Technik-Interessierte) `geraete-5.jpg`.
- **Vorbereitet:** Liste und Suche sind getrennt (`DevicesView.track` / `search` / `manual`); Reihenfolge der Blöcke ist eine Zeile.

## 6. Verbindungs-Prüfung
Bild: `docs/screenshots/Schaltpult-8-pruefung.jpg`

- **Ziel:** Wenn etwas nicht geht: in 4 Zeilen sagen, woran es liegt, und genau einen nächsten Schritt nennen.
- **Warum so:** Vorsprung V2 und Apple-4.3-Begründung. Vier Prüfpunkte (gleiches WLAN? Fernseher erreichbar? Zugriff erlaubt? Antwortzeit) als Strecke mit Lampe; jede Zeile im Klartext.
- **Entscheidung mit Abwägung:** Blindprüfer lag bei „Signalreihe“ knapp vorn (87,0 gegen 84,5). Gebaut ist die Prüfstrecke, weil sie im hellen Stil dieselbe Lampen-Sprache wie Pult und Logo
  spricht und den nächsten Schritt direkt unter die fehlerhafte Zeile setzt. Astra-Runde dazu fiel aus (Guthaben leer, Inhaber 17.12.: egal).
- **Alternativen:** **Signalreihe** (vier Lampen nebeneinander, Text darunter – besser, wenn alles grün ist: schneller zu erfassen) `pruefung-3.jpg`; **Eine Frage** (fragt nur den wahrscheinlichsten Fehler, 82 – besser für Ältere) `pruefung-4.jpg`.
- **Vorbereitet:** Ergebnis ist ein Datenmodell (`ConnectionCheck.lines`), die Darstellung ist allein in `CheckView.row` – Wechsel auf Signalreihe ändert nur diese Funktion.

## 7. Tastatur / Touchpad
Bild: `docs/screenshots/Schaltpult-9-tastatur.jpg`

- **Ziel:** Suchbegriffe an den Fernseher schreiben und mit dem Daumen wischen statt Pfeile tippen.
- **Warum so:** Ein Blatt: Schreibzeile oben, Wischfläche darunter (Wischen = Pfeil, Tippen = OK). Keine zweite Seite, kein Moduswechsel. Bei Google TV Hinweis „erst Suchfeld am Fernseher öffnen“.
  Gleichstand 80,5 mit „Schreiben mit Verlauf“, Platz 1 wegen schnellerer Hauptaufgabe (A).
- **Alternativen:** **Schreiben mit Verlauf** (letzte Suchbegriffe als Knöpfe – besser für Vielnutzer) `tastatur-4.jpg`; **Randzonen-Pad** (82; besser für Einhand) `tastatur-3.jpg`.
- **Vorbereitet:** Verlauf wäre eine lokale Liste (UserDefaults) über der Schreibzeile; kein Umbau der Fläche nötig.

## 8. Typenschild-Foto und Ergebnis
Bild: `docs/screenshots/Schaltpult-10-typenschild.jpg`, `docs/screenshots/Schaltpult-11-typenschild-ergebnis.jpg`

- **Ziel:** Wer nicht weiß, welches Modell er hat: Foto vom Typenschild (Rückseite) oder der alten Fernbedienung → Marke, Modell, Baujahr, „geht / geht nicht“ und die Anleitung für genau dieses Modell.
- **Warum so:** Kern der App-Familie (Foto rein, Auswertung raus) und stärkster Punkt gegen Apple 4.3. Ergebnis-Kopf **„Urteil zuerst“**: Foto-Vorschau, großer Haken bzw. Zeichen, ein Satz
  (Blindprüfer: 90,0, vor „Prüfschein“ 85,5 – darum gewechselt). Darunter Sicherheitsstufe, Begründung, Schritte, „Gerät suchen“ (Suche startet mit dieser Marke zuerst).
  Bei Modellen ohne WLAN-Steuerung ehrlich: „Geht nicht – darum“, kein Kaufknopf.
- **Annahme:** Ein Typenschild-Foto reicht für Marke und Baujahr in den meisten Fällen; sonst „näher ran / weniger Spiegelung“ als Hinweis.
- **Alternativen:** **Prüfschein** (alle Angaben als Tabelle zuerst – besser für Technik-Interessierte) `typenschild-2.jpg`; **Gelesen | Bedeutet** (zwei Spalten, 81) `typenschild-5.jpg`;
  der Fall **„Geht nicht – ehrlich“** ist gebaut (`typenschild-4.jpg`).
- **Zum Bild:** Die Seite heißt „Prüfschein“, zeigt aber das Urteil („Geht“) ganz oben, darunter die Angaben – also die Fassung „Urteil zuerst“. Im Bild steht „Beispiel-Ergebnis“, weil in den Bildschirmfotos keine echte Auswertung läuft.
- **Vorbereitet:** Kopf und Faktenblock sind getrennte Teile in `LabelResultView`; Reihenfolge tauschen = Prüfschein.

## 9. Bezahlseite
Bild: `docs/screenshots/Schaltpult-13-bezahlseite.jpg` (dunkel: `Schaltpult-16-bezahlseite-dunkel.jpg`, größte Schrift: `Schaltpult-bezahlseite-groesste-schrift.jpg`)

- **Ziel:** Ehrlich zeigen, was gratis bleibt und was „Voll“ dazugibt; Einmalkauf zuerst.
- **Warum so:** Erscheint **nie beim Start**, nur wenn man eine Zusatzfunktion antippt (2. Fernseher, 4. Typenschild-Foto). Vergleich gratis/Voll als Tabelle (Kern `comparison`),
  Einmalkauf oben, kein Wochenabo, keine Testphase, die still in ein Abo läuft. Apple 3.1.2 und Messlatte „ehrliche Bezahlseite“.
- **Entscheidung mit Abwägung:** Blindprüfer lag bei „Ein Satz“ vorn (86,5 gegen 84,5). Gebaut ist die Vergleichs-Fassung des Kerns, weil sie geprüft ist (Kern-Tests, größte Schrift)
  und die Gratis-Grenzen (1 Fernseher, 3 Fotos) zeigt, die sonst unklar blieben.
- **Alternativen:** **Ein Satz** („Einmal 9,99 €, alles für immer“ – besser, wenn Einmalkauf allein bleibt) `bezahlseite-5.jpg`; **Beleg** (wie ein Kassenzettel, 85) `bezahlseite-4.jpg`.
- **Hinweis zum Bild:** Das Bildschirmfoto zeigt beim Einmalkauf **19,99 €**. Das ist ein fester Beispielpreis des gemeinsamen Kerns (nur ohne Verbindung zum App Store, Hinweis „Beispielpreise“ unten auf der Seite).
  Geplant bleiben **9,99 € einmalig**; der echte Preis kommt aus App Store Connect und erscheint in der fertigen App automatisch.
- **Vorbereitet:** Bezahlseiten-Variante des Kerns ist ein Wert (`LayoutVariants.paywall`); Inhalte in `AppRecipe.paywall`.

## 10. Ich (Profil)
Bild: `docs/screenshots/Schaltpult-12-profil.jpg`

- **Ziel:** Sprache (8 Sprachen + „wie das iPhone“), Kauf wiederherstellen, Datenblatt, Hilfe, Rechtliches.
- **Warum so:** Kern-Profil (`CoreSettingsView`) mit App-Teil oben; Datenblatt in Klartext („Tasten gehen nur in dein WLAN“). Keine Anmeldung, kein Konto (Leitbild hat keins).
- **Alternativen:** Profil in den Geräte-Bereich legen (vier statt fünf Reiter – ruhiger, aber Sprache/Kauf schwerer zu finden).
- **Vorbereitet:** Reihenfolge der Abschnitte ist eine Liste (`CoreSettingsLayout.order`).

---

## Offen und bewusst so gelassen
- Astra (zweites Modell) konnte den hellen Stil nicht mehr bewerten (Guthaben leer, Inhaber 17.12.: spielt keine Rolle) → Blindtest durch Claude-Prüfer.
- Echte Fernseher konnten nicht geprüft werden (keine Geräte in der Cloud). Alle Abläufe laufen mit dem Beispiel-Fernseher; echte Tests am Gerät stehen in `VORSTELLUNG.md` als Bitte an Niels.
- Entwurfsbilder der Alternativen sind im alten Stil; beim Wechsel einer Variante wird sie im aktuellen Stil gebaut.
- Der Hinweis vor dem ersten Foto (Zustimmung zur Auswertung, `Schaltpult-10-typenschild.jpg`) kommt aus dem gemeinsamen Kern und sagt „du“, die App sonst „Sie“. Den Kern ändert diese App nicht; als Vorschlag an die Steuerung gemeldet.
- Alle 16 Bildschirmfotos sind am 18.12. erzeugt und angesehen (Lauf 50254222466): jede Seite zeigt das Richtige, hell und dunkel.
