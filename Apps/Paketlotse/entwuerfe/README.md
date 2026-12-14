# Paketlotse: Entwürfe – Grunddesign und Varianten je Bildschirm

Stand 14.12.2026 · Seite `auswahl.html` (erzeugt von `gen_auswahl.py`, eine Datei, ohne externe Dateien). Neu nach den Regeln des Inhabers: oben 5 Grunddesigns zum Anklicken (färbt alle Handy-Ansichten sofort um, hell und dunkel), darunter 8 Bildschirme mit je 5 Varianten: (1) Nachzeichnung des Marktführers pkge zum Vergleich (wird nie gebaut, keine fremden Logos), (2–5) eigene Varianten mit eigenem Aufbau, aufgebaut aus den früheren Sätzen A (`gen_a.py`, `quellen/a/`) und B (`quellen/b/`). Beispieldaten erfunden. Gebaut wird mit den Empfehlungen, solange der Inhaber nichts anderes sagt.

pkge-Farben sind in `LEITBILD.md` nicht belegt (App Store gesperrt); angenommen wird Blau/Weiß, darum ist die Empfehlung nicht blau-weiß.

## Grunddesigns

### Kontrast-Violett · **Empfehlung**

kräftig · kühl-hell · weiche Ecken. Fast schwarze Schrift auf hellem Grau und ein sattes Violett bleiben draußen in der Sonne an der Packstation gut lesbar, und Violett benutzt kein Paketdienst (DHL gelb/rot, Hermes blau, DPD rot, Amazon orange, UPS braun) und nicht pkge (vermutlich Blau/Weiß): so wirkt Paketlotse neutral über allen Diensten.

**Warum Empfehlung:** Bester Kontrast bei Tageslicht, eindeutig eigene Farbe gegenüber allen Paketdiensten und pkge, freundlich durch runde Schrift und weiche Ecken, ohne verspielt zu sein; hell und dunkel gleich gut lesbar.

Schrift-Stil: **rounded** · Eckenradius: **18 pt** · Symbole: kräftige Linien mit leichter Füllung (Strichstärke 2.2)

| Rolle | bg | card | ink | sub | line | acc | acc2 | warn | ok | bad | onacc |
|---|---|---|---|---|---|---|---|---|---|---|---|
| hell | `#F4F4F8` | `#FFFFFF` | `#111118` | `#55566A` | `#DCDCE6` | `#5B2EE6` | `#E8462A` | `#A85800` | `#18804F` | `#C8283C` | `#FFFFFF` |
| dunkel | `#0F0E17` | `#1B1A26` | `#F3F2FA` | `#A6A4BC` | `#2E2C3F` | `#A58CFF` | `#FF8A6B` | `#FFB547` | `#4FD69A` | `#FF6B7D` | `#140B33` |

### Nachtlicht

dunkel · Neon-Limette · knappe Ecken. Dunkel zuerst, weil viele abends an der Packstation oder im Hausflur nachsehen: der leuchtende Limetten-Ton und Zahlen in Schreibmaschinenschrift machen Abholcodes und Sendungsnummern auf einen Blick lesbar.

Schrift-Stil: **monospaced** · Eckenradius: **8 pt** · Symbole: dünne, eckige Linien (Strichstärke 1.6)

| Rolle | bg | card | ink | sub | line | acc | acc2 | warn | ok | bad | onacc |
|---|---|---|---|---|---|---|---|---|---|---|---|
| hell | `#F2F3EE` | `#FFFFFF` | `#101410` | `#5A6058` | `#D9DCD2` | `#3D6600` | `#0A6E92` | `#9A5600` | `#2E7D32` | `#C62828` | `#FFFFFF` |
| dunkel | `#0B0D0C` | `#161A18` | `#EEF2EA` | `#9AA396` | `#29302B` | `#C6F432` | `#5ED3F3` | `#FFC24B` | `#7BE07F` | `#FF6B6B` | `#0B0D0C` |

### Sand und Petrol

warm · ruhig · Serifen-Titel. Die bisherige Farbwelt: warmes Papier, Petrol und Bernstein für Fristen wirken ruhig und vertrauenswürdig, wie ein ordentlicher Lieferschein; bei grellem Licht ist der Kontrast etwas schwächer als bei den kräftigen Welten.

Schrift-Stil: **serif** · Eckenradius: **14 pt** · Symbole: feine runde Linien (Strichstärke 1.8)

| Rolle | bg | card | ink | sub | line | acc | acc2 | warn | ok | bad | onacc |
|---|---|---|---|---|---|---|---|---|---|---|---|
| hell | `#F5F1EA` | `#FFFFFF` | `#1F2A30` | `#5E6B70` | `#E2DBD0` | `#0F6A6E` | `#9A5B00` | `#9A5B00` | `#2F7D4A` | `#B3261E` | `#FFFFFF` |
| dunkel | `#12181B` | `#1B2327` | `#EEF1F2` | `#A3AFB4` | `#2C3539` | `#5CC2C4` | `#E3A24A` | `#F0B35A` | `#6FCF8E` | `#FF8A80` | `#082426` |

### Bonbon

bunt · verspielt · sehr runde Formen. Für Viel-Besteller, die Mode und Geschenke verfolgen: jede Sendung bekommt eine eigene Bonbon-Farbe, so findet das Auge „die Jacke“ sofort; fröhlich, aber bei vielen Paketen schnell unruhig.

Schrift-Stil: **rounded** · Eckenradius: **26 pt** · Symbole: dicke, gefüllte Symbole (Strichstärke 2.4)

| Rolle | bg | card | ink | sub | line | acc | acc2 | warn | ok | bad | onacc |
|---|---|---|---|---|---|---|---|---|---|---|---|
| hell | `#FFF6F0` | `#FFFFFF` | `#2A1630` | `#6E5A72` | `#F1DCE3` | `#D62D73` | `#FFB000` | `#B45300` | `#0F8A66` | `#D7263D` | `#FFFFFF` |
| dunkel | `#1A0F1E` | `#291A2F` | `#FFF0F6` | `#C3A9C8` | `#3D2A44` | `#FF6FA8` | `#FFC94D` | `#FFB35C` | `#4CE0B3` | `#FF6B81` | `#2A0A18` |

### Polar

kühl · hell · eckig und leicht. Eisgrau, Cyan und ein orangefarbener Fristen-Ton mit dünner, großer Schrift und fast eckigen Karten: sachlich wie ein Fahrplan, viel Weißraum für lange Sendungsnummern; Cyan statt Blau und die eckige Form halten Abstand zu pkge.

Schrift-Stil: **default** · Eckenradius: **4 pt** · Symbole: haarfeine Linien (Strichstärke 1.3)

| Rolle | bg | card | ink | sub | line | acc | acc2 | warn | ok | bad | onacc |
|---|---|---|---|---|---|---|---|---|---|---|---|
| hell | `#EEF3F7` | `#FFFFFF` | `#0B1B2B` | `#4E6377` | `#D3DEE8` | `#007C91` | `#D9480F` | `#B45309` | `#15803D` | `#B91C1C` | `#FFFFFF` |
| dunkel | `#0A1520` | `#12212F` | `#E6F1F8` | `#93A9BC` | `#22374A` | `#3CC8DE` | `#FF8A4C` | `#F5B14C` | `#4ADE80` | `#F87171` | `#04121A` |

Rollen: bg Hintergrund, card Karten, ink Schrift, sub Nebenschrift, line Linien, acc Hauptfarbe, acc2 Zweitfarbe (Abholen, Zähler), warn Fristen, ok zugestellt/Geld zurück, bad Problem/Löschen, onacc Schrift auf der Hauptfarbe.

## Bildschirme (Variante 1 = Marktführer-Nachzeichnung)

### 1 · Startseite „Sendungen“

- **1 · So macht es der Marktführer (pkge)** (Nachzeichnung zum Vergleich, wird nie gebaut): Titel „Meine Sendungen“, Feld „Sendungsnummer eingeben“, flache Liste mit Dienst, letztem Stand und Tagen unterwegs, Werbebanner, ＋ oben rechts.
- **2 · Überblick oben** · **Empfehlung**: Statt einer flachen Liste zuerst drei Zahlen (heute, abholen, Geld offen), dann Filter und Gruppen „Heute erwartet“ / „Unterwegs“ mit „erwartet“-Datum. Warum: Beantwortet die drei Fragen des Soll (was kommt heute, was abholen, wo fehlt Geld) ohne Tippen und bleibt trotzdem eine gut lesbare Liste.
- **3 · Ruhige große Karten**: Eine große Karte je Sendung mit Name in groß und Datum rechts, keine Gruppen; schön ruhig, aber nur vier Sendungen pro Blick.
- **4 · Dichte Zeilen mit Reitern**: Reiter Aktiv · Abholen · Archiv und schmale Zeilen mit Farbstreifen je Stand: acht Sendungen auf einen Blick, wenig Luft.
- **5 · Wochen-Plan**: Kein Listenaufbau, sondern ein Wochenplan: Lieferungen, Abholfristen und Rücksendefristen nach Tag sortiert.

### 2 · Sendung hinzufügen (höchstens 3 Tipps)

- **1 · So macht es der Marktführer (pkge)** (Nachzeichnung zum Vergleich, wird nie gebaut): Formular: Nummer eintippen, Dienst „automatisch erkennen“, Name, Mitteilungen nur Premium, „Sendung verfolgen“; Tastatur offen.
- **2 · Alles auf einer Seite** · **Empfehlung**: Kamera, Einfügen, „DHL erkannt“ mit Ändern, Name und Speichern auf einer Seite mit Schritten 1–3 statt eines Formulars. Warum: Genau der Ablauf aus dem Soll in drei Tipps, Erkennung sichtbar und änderbar, nichts muss getippt werden.
- **3 · Drei nummerierte Karten**: Jeder Schritt eine eigene Karte, der Dienst wird als Auswahl mit „erkannt“ gezeigt; sehr klar, aber ohne Kamera-Sucher.
- **4 · Vollbild-Scanner**: Kamera bildschirmfüllend, Ergebnis im Blatt darunter: fühlt sich wie Scannen an der Kasse an, Einfügen ist nur ein Link.
- **5 · Einfügen zuerst**: Erkennt die Nummer aus der Zwischenablage (Versandmail kopiert) und speichert mit einem Tipp; Scannen ist zweitrangig.

### 3 · Menüleiste

- **1 · So macht es der Marktführer (pkge)** (Nachzeichnung zum Vergleich, wird nie gebaut): Feste Leiste mit drei Reitern (Sendungen, Archiv, Einstellungen), ＋ oben rechts; Abholen und Rücksendungen fehlen (Aufbau vermutet).
- **2 · Schwebend, fünf Ziele beschriftet** · **Empfehlung**: Schwebende Leiste mit Sendungen · Abholen · ＋ · Rücksendungen · Ich, ＋ erhöht in der Mitte statt oben rechts. Warum: Alle Ziele lesbar, ＋ im Daumenbereich, entspricht der Pflicht P1 und der gebauten App.
- **3 · Schwebend mit Zählern**: Gleiche Ziele, dazu Zähler an Abholen und Rücksendungen; ＋ bündig, dadurch flacher und unruhiger.
- **4 · Kapsel mit Schnell-Auswahl**: Dunkle Kapsel, nur das aktive Ziel beschriftet; ＋ öffnet eine Auswahl Scannen · Einfügen · Rücksendung.
- **5 · Reiter oben, ＋-Knopf unten rechts**: Kein Menü unten: drei Reiter oben, Profil als Kreis oben rechts, ein großer „＋ Sendung“-Knopf schwebt unten rechts.

### 4 · Sendungsdetail mit Zeitleiste

- **1 · So macht es der Marktführer (pkge)** (Nachzeichnung zum Vergleich, wird nie gebaut): Stand und Tage unterwegs oben, Kartenfeld (umstritten), Meldungen des Dienstes als Liste, Aktualisieren-Knopf, Werbung.
- **2 · Stand groß, Herkunft sichtbar** · **Empfehlung**: Stand groß mit „erwartet (laut DHL)“, jeder Eintrag zeigt „vom Dienst“ oder „von dir“, Stand per Fingertipp, „Bei DHL ansehen“; keine Karte, keine Tage-Zählung. Warum: Ehrlich (P4, keine erfundenen Zeiten), beantwortet „wann kommt es“ sofort und erlaubt Stand und offizielle Seite ohne Umweg.
- **3 · Statuskarte und großer Dienst-Knopf**: Große Statuskarte, darunter sofort „Beim Paketdienst ansehen“ zum Umleiten; Verlauf nur gekürzt.
- **4 · Protokoll mit Daumen-Leiste**: Meldungen als Tabelle mit Zeitspalte, Stand-Knöpfe fest unten im Daumenbereich; viel Inhalt, kleine Knöpfe.
- **5 · Reiter Verlauf · Angaben · Erinnern**: Detail in drei Reitern, gezeigt „Angaben“ mit Nummer, Händler, Betrag, Notiz und Schaltern; Verlauf ist einen Tipp entfernt.

### 5 · Abholen (Code zum Vorzeigen)

- **1 · So macht es der Marktführer (pkge)** (Nachzeichnung zum Vergleich, wird nie gebaut): Kein eigener Bereich: „Bereit zur Abholung“ ist nur eine Meldung in der Zeitleiste, ohne Code, Frist oder Erinnerung.
- **2 · Code riesig, alles in einer Ansicht** · **Empfehlung**: Eigener Bereich: Code groß zum Vorzeigen, Ort, Frist, Erinnerung und „Abgeholt“, weitere Abholungen darunter. Warum: An der Packstation zählt nur der Code: er ist das Größte auf dem Bildschirm, Frist und Ort stehen direkt darunter.
- **3 · Ziffern in Kästen, Reiter je Paket**: Jede Ziffer in einem Kasten, Pakete über Reiter, sehr großer „Abgeholt“-Knopf; Ort nur als Textzeile.
- **4 · Leuchtkarte für die Sonne**: Code auf vollflächiger Akzentfarbe, zweizeilig riesig – draußen bei Sonne am besten lesbar, Details klein darunter.
- **5 · Nach Ort sortiert**: Abholungen nach Packstation/Paketshop gruppiert mit Öffnungszeiten und Frist, Code erst auf Tippen; gut bei vielen Paketen.

### 6 · Rücksendungen (Rücksende-Wächter)

- **1 · So macht es der Marktführer (pkge)** (Nachzeichnung zum Vergleich, wird nie gebaut): Kein eigener Bereich: an dieser Stelle steht das Archiv zugestellter Sendungen; eine Rücksendung ist nur eine weitere Nummer.
- **2 · Summe und drei Felder je Rücksendung** · **Empfehlung**: Summe „Noch offen 84,90 €“ oben, je Rücksendung Frist · abgeschickt · Erstattung und ein nächster Schritt. Warum: Der Rücksende-Wächter vollständig (V1): man sieht Geld, Frist und nächsten Schritt ohne Rechnen.
- **3 · Vier Stufen bis „Geld da“**: Jede Rücksendung als Stufenleiste Frist → Abgeschickt → Angekommen → Geld da; sehr anschaulich, braucht viel Höhe.
- **4 · Riesige Summe, schmale Zeilen**: Summe als Blickfang, darunter schlanke Zeilen mit dem jeweils nächsten Datum; gut für viele Rücksendungen.
- **5 · Fristen der Reihe nach**: Nach Woche sortierte Aufgaben („Jeans zurückschicken bis Sa“) statt nach Händler; Erledigtes unten.

### 7 · Profil „Ich“

- **1 · So macht es der Marktführer (pkge)** (Nachzeichnung zum Vergleich, wird nie gebaut): „Einstellungen“ mit Premium-Werbung oben, Konto und Web-Abgleich, Mitteilungen, Sprache, Bewerten, Werbebanner.
- **2 · Plus ehrlich, Erinnerungen, Datenblatt** · **Empfehlung**: Kein Konto: Plus mit beiden Preisen und Kündigungsweg, Erinnerungs-Schalter, Datenblatt in zwei Spalten, Sichern und Löschen. Warum: Vollständig und ehrlich (P6, P7, V3): Preis, Kündigung und Datenweg stehen offen da, nichts ist versteckt.
- **3 · Plus-Angebot zuerst**: Großes Plus-Angebot mit Jahr/Monat oben, darunter knappe Liste; klar, wirkt aber werblich.
- **4 · Datenblatt zuerst**: Ganz oben, welche Daten wo bleiben; Plus rückt als kleine Zeile nach unten.
- **5 · Kachel-Raster**: Acht Kacheln statt einer Liste (Plus, Erinnerungen, Datenblatt, Sprache …); schnell, aber weniger Erklärung.

### 8 · Gesamtbild (Begrüßung)

- **1 · So macht es der Marktführer (pkge)** (Nachzeichnung zum Vergleich, wird nie gebaut): Begrüßung mündet in Premium-Angebot mit Probezeit (vermutet, laut Bewertungen Abo-Ärger); Hauptversprechen „600+ Dienste“.
- **2 · Symbol, drei Versprechen, Preis offen** · **Empfehlung**: Eigenes Symbol und drei Versprechen (Scannen, Abholcode, Rücksendung), Preis offen unter „Los geht’s“ statt Abo-Angebot. Warum: Zeigt in einem Blick den eigenen Nutzen und ist ehrlich zum Preis, ohne Druck und ohne Konto.
- **3 · Routen-Zeichnung und drei Karten**: Freundliche Zeichnung eines Weges, die drei Bereiche als Karten; einladend, die Zeichnung braucht Platz.
- **4 · Große Schrift, nummeriert**: „Hallo.“ in sehr großer Schrift und drei nummerierte Sätze; sehr ruhig, wenig Bild.
- **5 · Beispiel-Karten und gleich scannen**: Zeigt fertige Beispiel-Karten und führt direkt zur ersten Sendung statt zu einer Erklärung.
