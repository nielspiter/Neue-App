# Ist-Stand Valtago, Fassung 3 (Nachbau, 16.12.2026)

HTML-Nachbauten der App **wie sie heute im Code steht** (hell, Deutsch), für einen Blindvergleich. Nichts verbessert.
Stand: nach Commit `92ee1eb1` (Verbesserungen aus Claude-Blindtest Runde 2) und `54e2bdf7` (Akzent Kobaltblau `#2F5BEA` statt Rot,
Tönung `#EEF2FE`, Zweitfarbe `#111317`). Die Fassungen davor liegen in `../ist2/` und `../ist/`.
Je Bildschirm: `N-name.html` (390×844, Statusleiste, kein Gerät drumherum) und `N-name.jpg` (Faktor 1, Qualität 85).
`uebersicht.jpg` zeigt alle acht klein nebeneinander. Erzeugt mit Node + Playwright; die Skripte liegen nicht im Repo.
Beispieldaten wie in `../ist2/`.

Gemeinsam: Farben und Bausteine aus `Sources/Style.swift`: Karten (`kwCard` Z. 166) jetzt **ohne Linie**, Radius 20, Schatten
0/1/3 mit 4 %; `KWPageTitle` Z. 254: 34 pt fett; `KWSectionTitle` Z. 222: 17 pt halbfett schwarz, 12 pt mehr Abstand oben;
`ValueBand` Z. 450: Spur `#ECEEF1` 6 pt, Spanne blau 6 pt, **keine Beschriftung „… bis …“ mehr**; große Zahlen 44 pt leicht
(`KWStyle.head` Z. 80); `KWConfidenceDots` Z. 514: drei 6-pt-Punkte dunkel/grau statt roter Punkte des Kerns;
`KWSoftButtonStyle` Z. 358 (Ja/Nein); `VerdictChip` Z. 551 unverändert grau. Schrift: SF-Stapel, auf Linux greift Inter
(auch für „SF Pro Rounded“); Inter läuft etwas breiter als SF.
Menüleiste: `KWShell` in `Views/RootView.swift` Z. 120–217: blauer Knopf `kwScan` (`Style.swift` Z. 343: 50 pt, Pille, 17 pt
halbfett, seitlich 20 pt) über vier Reitern; Leiste **ohne weiße Fläche und ohne Linie**, im Bildschirmgrund `#F6F7F9` mit
24 pt Verlauf nach oben (Z. 176–186), Inhalt läuft darunter weich aus; im Profil ohne Knopf. Texte aus
`Resources/de.lproj/Localizable.strings` und dem Kern (`Packages/PhotoCore/.../de.lproj`).

| Datei | Folgt | Zustand |
|---|---|---|
| 1-start | `Views/StartView.swift` (Titel 34 pt, Wert 44 pt ohne Band-Beschriftung, `freeCounter` Z. 107 mit blauen Strichen, `recent` Z. 175), `ViewfinderField` (`Style.swift` Z. 571: Titel 22 pt, Kamera 48 pt im grauen Kreis `#F1F2F4`, Symbol blau) | Karte gewählt, 3 von 5 gratis, oben gescrollt |
| 2-ausgabe | `CardResultView.swift` `content` Z. 87 + `header` Z. 155 (Name 22 pt, `KWConfidenceDots`), `IdentityConfirmCard` (`PriceParts.swift` Z. 266, Frage 22 pt), `StepBar`, `EditionPicker` `question` Z. 252 (Frage 20 pt, Ja/Nein `kwSoft`, Abstand 12) und `quietLinks` Z. 205 (blau, je 44 pt hoch), `PriceBlock` Fall `.open` („Noch offen“ 17 pt halbfett) mit `ConditionCells` | unsicher erkannt, Frage 1 von 3; **um 230 pt gescrollt** |
| 3-menue | `BinderView.swift` Ansicht „Seiten“: `header` Z. 127, `searchField` Z. 142, `valueHero` Z. 174, `filters` Z. 335 (gewählt blau 10 % mit blauer Schrift, sonst weiß mit 0,5-pt-Linie, rechts 24 pt ausgeblendet), `BinderSlot` Z. 443 (Preis 15 pt halbfett bis zwei Zeilen, Name bis zwei Zeilen, ×-Marke und Stern hell), `GradeBadge` (`CardParts.swift` Z. 101: `#F1F2F4`, Schrift `#5B5F66`, Ecken 6) | **um 420 pt gescrollt** (wie ist2 in Punkten) |
| 4-sammlung | `BinderView.swift` `header`, eigenes Suchfeld unter dem Titel, `valueHero`, `nextStep`, `FolderGrid` Z. 495, `FolderRow` Z. 572, `FillStrip` (`Style.swift` Z. 648: blau auf `#E9EBEF`) | Ansicht „Liste“, oben |
| 5-ergebnis | `CardResultView.swift` (`content` Z. 87 mit 8 pt oben, `header` Z. 155, `VerdictBand`, `PriceBlock` Fall `.estimate` 44 pt, `ConditionCells`, „Korrigieren“, `ConditionCard` mit hellem `GradeBadge`, `actionBar` Z. 286) | oben gescrollt |
| 6-profil | `ProfileScreen` + `SubscriptionReceipt` (`ValueView.swift` Z. 189/272) in `CoreSettingsView` (Kern, Liste „insetGrouped“) mit **Grund `#F6F7F9`** statt Systemgrau; Abo-Beleg ohne Linie mit leichtem Schatten, „Gratis“ 22 pt, „Premium ansehen“ als blauer Textknopf; „35 €“ schwarz | ohne Abo |
| 7-wert | `ValueView.swift` (`totals` Z. 46: 44 pt, `byGame` Z. 94: 6-pt-Balken in Blau-Stufen 100/55/30 %), `ValueHistoryCard` (`PriceParts.swift` Z. 339: Säulen 28 pt breit, blau 18 %, letzte voll blau, Ecken 6, Achse ab 90 % des kleinsten Werts, drei Hilfslinien 0,5 pt, Achsentext 11 pt `#9AA0A6`) | mit Kaufpreisen und 5 Monaten Marktpreis |
| 8-muenze | `CoinResultView.swift` (`content` Z. 64 mit 8 pt oben, `header` Z. 101: Name 22 pt, `KWConfidenceDots`; `valueCard` Z. 184: 44 pt, „deine“ auf `#F1F2F4`; `conditionCard` Z. 223; `actionBar` Z. 263) | bestätigt, oben gescrollt |

## Was sich gegenüber `../ist2/` geändert hat

- **Überall:** Akzent blau statt rot (Knopf, aktiver Reiter, „Schließen“, „ändern“, Teilen-Symbol, Fortschritt); Karten ohne
  Rahmenlinie; Menüleiste ohne weiße Fläche und Linie, mit weichem Übergang; Scan-Knopf 50 statt 52 pt, 17 pt, seitlich 20.
- **1-start:** Titel 34 pt fett; Zahl 44 pt; Wertband dünn (6 pt) ohne Beschriftung darunter; „Bestimmen“ 22 statt 28 pt,
  Kamera-Kreis 48 pt grau statt 56 pt rosa; Gratis-Striche blau mit 3 pt Lücke; „Zuletzt bestimmt“ 17 pt schwarz.
- **2-ausgabe:** Name 22 pt; Sicherheits-Punkte klein und dunkel; Seltenheit in Blau; Frage-Überschrift 22, Frage 20 pt;
  Ja/Nein graue Flächen ohne Linie; „alle Ausgaben zeigen“ und „Selbst eintragen“ blau; „Noch offen“ klein (17 pt).
- **3-menue:** Titel 34 pt (steht jetzt allein, Umschalter Liste/Seiten darunter über volle Breite); Suchfeld im Inhalt;
  Filter blau getönt statt schwarz; Preise in den Fächern 15 pt, Spannen über zwei Zeilen; Zustands-Marken heller, eckiger.
- **4-sammlung:** wie 3 oben; Abschnitt „4 Ordner“ 17 pt schwarz, Legende 13 pt; Füllstand blau.
- **5-ergebnis:** Name 22 pt; Punkte dunkel; Wert 44 pt ohne Band-Beschriftung; „NM“ im Zustand auf hellgrauer Fläche.
- **6-profil:** Grund wie die anderen Bildschirme; Abo-Beleg ohne Linie; „Gratis“ 22 pt; „Premium ansehen“ blauer Text statt Pille;
  Grading-Kosten schwarz statt grau.
- **7-wert:** Rand 16 statt 20; Zahl 44 pt (schrumpft); Säulen hellblau, aktuelle blau, Achse 900–1.100 € statt ab 0;
  „Gleiche Karten …“ mittel statt halbfett; „Wert nach Art“ in Blau-Stufen, Balken 6 pt.
- **8-muenze:** Name 22 pt (jetzt einzeilig); „Prägezeichen A“ bricht nicht mehr auseinander (geschütztes Leerzeichen);
  Punkte dunkel; Wertband ohne Beschriftung; Zustandskarte mit Foto-Hinweis.

## Wo geraten wurde

- **Beispieldaten erfunden** (keine echten Namen/Logos), Fotos als graue Flächen. Ergebnis-Wert 10–16 € wie in ist2 (Grund dort).
- **Kopf „Mein Ordner“:** `ViewThatFits` misst Titel + 2 × 12 pt Abstand + 8 pt Spacer + Umschalter. Mit 34 pt fett braucht das
  rund 370 pt (Inter) bzw. etwa 355–365 pt (SF geschätzt) bei 358 pt Platz; nachgebaut ist daher die zweite Fassung
  (Titel allein, Umschalter volle Breite darunter). Passt es mit SF knapp doch, stünde der Umschalter rechts neben dem Titel.
- **Scroll-Stellungen** von 2 und 3 in Punkten wie in ist2 (230 bzw. 420 pt); weil sich Höhen geändert haben, steht etwas anderer
  Inhalt oben im Bild. In 3 ist das Suchfeld jetzt Teil des Inhalts (vorher Leiste), die Rechnung beginnt unter der Navigationsleiste.
- **Schrumpfen nach `minimumScaleFactor`:** „etwa 1.680–1.800 €“ (Wert) passt mit 44 pt nicht und ist auf 33,5 pt verkleinert;
  mit SF Pro Rounded leicht bleibt es vermutlich etwas größer. Die anderen großen Zahlen bleiben 44 pt.
- **Zeilenumbrüche mit Inter:** „etwa 10–16 €“ und „kein Beleg“ brechen in den schmalen Fächern um (nach dem Gedankenstrich bzw.
  dem Leerzeichen); „Torjäger 1996, Rookie“ und „Weißer Himmelsdrache“ zweizeilig; „Deutschland · 2006 ·“ / „Prägezeichen A“
  (Münze) und „Name, Ausgabe und Wert in Sekunden.“ (Start) brechen um; mit SF können Umbrüche anders fallen.
- **Diagramm:** Swift Charts nachgezeichnet. Achse 882–1.142 € (90 % von 980, 102 % von 1.120), Hilfslinien bei 900 / 1.000 /
  1.100 € (Annahme für `desiredCount: 3`), Werte rechts, Monate linksbündig am Monatsanfang, Säulen mittig im Monat.
- **Systemteile nachgezeichnet:** SF Symbols als einfache SVGs, iOS-Stepper, Suchfeld-Platzhalter in Systemgrau, Listen-Abstände
  (Rand 16, Zeile 44), `DisclosureGroup` „Wie gerechnet?“ zugeklappt, Auswahl „Wie das iPhone“ grau mit Pfeilen. `.ultraThinMaterial`
  unter den hellen Marken (×4, Stern) ist als 90 % Weiß gezeichnet.
- **Unter der Knopfleiste verdeckt:** In 2, 5 und 8 liegt der Rest des Inhalts (z. B. Zustands-Karte, Hinweise) unter der Leiste;
  eingezeichnet ist er nur so weit, wie er oben sichtbar wird.
