# Murento (Wandklar): Meisterentwurf „Farbe hat nur, was im Kringel liegt“
Bilder `bilder/01…08`, `tafel.png`. Weitere Seiten `quelle/z1` Vergleich mit Schieber, `quelle/z2` Profil. Skizzen beider Aufbauten: `skizzen/tafel.png`. Neu rechnen und messen: `node quelle/shot.js`. Inter steht für SF Pro.

## Leitidee
Nur Murento lässt den Nutzer den Fleck selbst einkreisen und legt beim nächsten Foto den alten Kringel dazu. Deshalb: **Die Seite ist die Wand.** Das Foto läuft blass in den Seitengrund aus, volle Farbe hat nur das Innere des Kringels. In Listen bleibt vom Foto nur der ausgeschnittene Fleck in seiner eigenen Form, keine eckigen Vorschaubilder.
Verworfen: 14-Tage-Leiste, Flächenbalken, weiße Karten (stehen in jeder App). Verglichen wurden A „nur Ausschnitt auf Weiß“ und B „blasse Wand“. B für die großen Seiten, weil A ohne Umgebung nicht als Wand erkannt wird; A für Listen und Bezahlseite.

## Satz und große Stelle je Seite
| Seite | In drei Sekunden | Groß |
|---|---|---|
| 01 | Zieh einen Kringel um den Fleck. | der Finger zieht ihn gerade |
| 02 | Im Bad wirkt der Fleck größer, Foto ist fällig. | Kringel vom 11. und 18. auf der Wand |
| 03 | Einmal um den Fleck fahren. | das Foto in voller Farbe |
| 04 | Könnte Schimmel sein, nicht selbst entfernen. | Fleck; danach sofort die Warnung |
| 05 | So hat sich jede Stelle verändert. | die Flecken nebeneinander in gleichem Maßstab |
| 06 | Das bekommst du für jede neue Stelle. | ein Fleck mit drei Antworten |
| 07, 08 | wie 02 | wie 02 |

## Zeichen (überall gleich)
- **Blaue Linie = dein Kringel**, sonst ist nichts blau. Durchgezogen = neuestes Foto, gestrichelt = das Foto davor. Tönung dazwischen nur beim Einkreisen (03) und während der Schieber bewegt wird (z1).
- **Punkt mit dünnem Strich = Beschriftung am Kringel** (Datum, auf 06 die Antworten).
- **Rote Fläche = Warnung für empfindliche Menschen**, sonst nichts. **Orange Schrift = wird größer / bald handeln.** Schwarzer Knopf = die eine Handlung.

## Farben (hell / dunkel)
Grund FFFFFF / 0B0B0F · Tinte 0F1217 / F2F3F5 · Grau 5B6472 / A3AAB6 · Linie E3E9F0 / 26272E · Fläche EFF4F9 / 1B1C23 · Kringel 0EA5E9, gestrichelt 0284C7 auf weißem Saum · Orange C2410C / FB923C · Warnfläche FDEEEE / 331719. Neu gegenüber `Style`: `paper` wird weiß, `soft` heller, Warnfläche kommt dazu.

## Maße (pt)
- Rand 20, Titel 36/42 Semibold (04: 34, 06: 32/38), Text 17/22, Nebentext 15/20, Kleingedrucktes 13/18. Kopfknöpfe Kreis 44 oder Pille 44 bei y 58, Hauptknopf 54, 18 über der Leiste.
- **Blasse Wand:** Foto in voller Breite (393) auf dem Seitengrund, Deckung 34 % (dunkel 26 %), Maske oben 0–20 %, unten 62–100 % der Höhe auf null. Darüber dasselbe Foto mit 100 %, beschnitten auf den Kringel. Der Kringel wird nie mitverblasst.
- **Ausschnitt so wählen, dass der ganze Kringel mit 10 Rand hineinpasst** und oben erst unter den Kopfknöpfen beginnt (04, z1: Foto ab y 98 bzw. 104).
- **Strich:** 3,4 (01: 4,5, Liste 2,4 bis 3,2), Breite schwankt um etwa 15 %, Anfang und Ende laufen dünn aus. Das Ende fährt 4,5 % über den Anfang hinaus und liegt dort 2 daneben. Weißer Saum 0,8 je Seite, nur auf Fotos. Rechnung: `stroke()` in `quelle/lib.js`.
- **05:** je Stelle ein Maßstab für alle Fotos, Flecken stehen auf einer Haarlinie, Datum darunter, neuestes fett. Höchstens vier; mehr rollt seitlich, das neueste ist zuerst sichtbar.
- **07:** Titel 52/58, Text 40/47, Knopf 68, Schrift 28. Datumsangaben am Kringel entfallen, sie stehen in z1.

## Reihenfolge im Befund (04), Sicherheit
1. Foto, „Könnte Schimmel sein“, Dringlichkeit. 2. **Warnung für empfindliche Menschen**: `result.health.sensitive` fett, darunter `result.pro.sensitive`, beide wortgleich. 3. Heute tun. 4. `result.limits`. Danach beim Rollen: Vergleich, „Warum?“, „Gesundheit und Entfernen“, „Frag nach“, Regeln mit Stand.
- Die Warnung ist nie zugeklappt und nie unter dem Knopf. In größter Schrift steht sie direkt nach der Dringlichkeit und wird nicht gekürzt.
- Fachleute nötig aus anderem Grund (Fläche, Wasser, früheres Foto): gleicher Platz, gleiche Fläche, vorhandener Satz aus `proReason`. Trifft beides zu, stehen beide Sätze.
- Kein Hinweis fällt weg. `result.health.legal`, `result.tenant.legal`, `result.disclaimer` und `guide.safety.*` bleiben, wo sie heute stehen.
- „Heute tun“ kommt weiter aus der Auswertung (höchstens drei). Die drei gezeigten Sätze sind gekürzt aus `air.why.2`, `air.why.1`, `step.landlord`, weil das Beispiel in `DemoMold.json` von Möbeln im Schlafzimmer spricht.

## Bewegung
01: Der Kringel zieht sich in 1,6 s, dann verblasst die Wand außen (0,4 s), einmal. 02: beim Öffnen steht erst der alte Kringel, der neue wächst in 0,5 s aus ihm heraus (`Outline.blended`). 03: beim Loslassen glättet sich der Strich, `Haptics.success`. Speichern: der ausgeschnittene Fleck wandert in den Verlauf. „Bewegung reduzieren“: nur einblenden.

## Änderungen im Code (alles unter `Apps/Wandklar/Sources`)
| Datei | Änderung |
|---|---|
| `Style.swift` | Farben oben; Warnfläche |
| `Outline.swift` | `KringelLine` mit Druck und Überlauf; `KringelPhoto` bekommt `wall` (blass) und `cutout` (nur Fleck). Ohne Kringel: ganzes Foto in voller Farbe mit Auslauf unten, in Listen Radius 12 |
| `Outline.swift`, `OutlineSheet` | Seite 03. „Ohne Kringel weiter“ steht an der Stelle von „Neu ziehen“, solange nichts gezogen ist |
| `Views/HomeView.swift` | Seite 02. `checkBand` entfällt, der Termin steht je Stelle in Worten. Titel nennt den Raum. `ReminderHint`, Mediathek-Zeile und Datenschutzsatz (`home.privacy`) rollen darunter. Knopf fest über der Leiste |
| `Views/FindingResultView.swift` | Reihenfolge oben: `sensitiveNote` und `proCard` vor „Heute tun“, zusammen in einer Fläche. „Kringel ändern“ aus der Fotoecke in den Kopf |
| `Views/SpotsView.swift` | Seite 05 statt Auswahlmenü; der bisherige Vergleich wird Unterseite z1. Löschen bleibt im Kontextmenü |
| `Views/ProfileScreen.swift` | z2: Kringel als reine Linien über den Zeilen, Karten entfallen; `profile.limits.text` rollt darunter |
| `Recipe.swift`, `RootView.swift` | Beispiel für die Bezahlseite, falls `paywallHero` es erlaubt, sonst Wunsch an den Kern. Kamera in der Leiste ohne schwarzen Kreis, damit nur ein Hauptknopf da ist |
| `Views/AirView.swift` | Blau raus (`Style.kringel` → Tinte), sonst hätte Blau zwei Bedeutungen. Nicht gezeichnet |

**Neue Texte (8 Sprachen):** „%@ wirkt der Fleck größer.“ mit eigener Form je Raum („Im Bad“, „In der Küche“), „Das Kontrollfoto ist heute fällig.“ (überfällig: „ist fällig“), „dein Kringel vom %@“, „Übernehmen“, „Zieh einen Kringel darum. Beim nächsten Foto siehst du, ob er wächst.“, „Ein Beispiel aus einem Bad“, „Kringel, Fotoverlauf und Messwerte bleiben auf deinem iPhone. Zur Einschätzung wird das Foto übertragen.“ (nie ohne den zweiten Satz) Ruhezustand 02: „Alle Flecken wirken unverändert.“ nur bei `stable`, sonst wie bisher „%@ Stellen unter Beobachtung.“ Preise, Gratis-Tage und Datum kommen aus StoreKit; die Erinnerung (`reminderText`) steht unter dem Abbuchungssatz, wenn sie gilt.

## Fehler aus note.md
1. Warnung zuletzt und angeschnitten → Punkt 2 im Befund, ganz sichtbar, 191 über dem Knopf.
2. „Kringel ändern“ verdeckt den Kringel → im Kopf, das Foto beginnt darunter; auch Antippen des Kringels öffnet 03.
3. Kringel nur auf Fotos → trägt Einstieg, Prüfen, Verlauf, Bezahlseite und Profil.

## Gebrauchte Fotos (wichtigster offener Punkt)
- **Schlafzimmer:** gleiche Zimmerecke mit dunklen Punkten, scharf, hochkant 3:4, mindestens 1500 px breit, Tageslicht, ganzer Fleck mit Rand im Bild. Das vorhandene `demo-scan.jpg` ist unscharf; es ist nur klein gezeigt.
- **Bad:** dieselbe Fuge an zwei echten Tagen vom gleichen Platz. Das „frühere“ Bild ist bearbeitet (steht in `LIZENZEN.md`). Für den Entwurf ist zusätzlich der Belag links der Fliesenfuge entfernt (`quelle/foto.py`), damit der Kringel den ganzen Fleck umfasst. Vor Store-Bildern ersetzen oder als Beispiel kennzeichnen.
- **Flur:** ein Wasserfleck an der Decke, damit auch die erledigte Stelle ihre Form zeigt. Bis dahin steht dort nur Text.
- 03 und 04 zeigen den Stand vom 18. Dez., 02 und 05 den 25. Dez.

## Nachtrag 25.12.: nach beiden Prüfern geändert (geht vor)
- 04: Dringlichkeit zuerst (22 pt), dann „Könnte Schimmel sein“, Vergleich mit dem 18., rote Fläche mit höchstens drei Zeilen, „Heute tun“ mit Vermietung und Fachfirma, Knopf „Kontrollfoto speichern“.
- Datumsangaben stehen als Zeichenerklärung unter dem Foto statt an der Linie (auch in 07). Schließen steht immer rechts.
- Datenkette: Bad 11., 18., 25. Dezember; Schlafzimmer 4., 11., 18. Gerechnete Beispielreihe: `quelle/reihe.py`. 06 nennt Verlängerung und Kündigung.
- Riss: „Das ist keine Entwarnung.“ und wann eine Fachperson für Bauschäden kommen muss.
