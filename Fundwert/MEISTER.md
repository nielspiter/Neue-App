# Estimaro (Fundwert): Meisterentwurf „Das Preisbrett“
Bilder `bilder/01…10`, `tafel.png`. Verworfene Skizzen `skizzen/`. Neu rechnen: `bash bau.sh` (Seiten `bild/seiten.js`, Brett und Skala `bild/lib.js`, Freisteller `bild/freistellen.py`). Inter steht für SF Pro.

## Die eine Sache
Estimaro nennt nie einen Preis, sondern einen Bereich. **Jedes Stück steht auf einem Glasbrett, das vom kleinsten bis zum größten geschätzten Preis reicht.** Linke Kante = kleinster, rechte Kante = größter Preis. Das Brett führt das „Vitrinenglas“ aus `WertVitrine` weiter, nur trägt es jetzt den Gegenstand.
- Gegen **Kartenwert**: dort ein genauer Marktpreis, Bildgröße = Wert. Hier Spanne, Ort und Länge des Bretts; die Größe des Stücks bedeutet nichts.
- Gegen **Wiederwert**: kein Verkaufsweg und kein Inserat auf den Hauptseiten, dafür Zustand, Nachbau, Standpreis, Erben.
- Verworfen (`skizzen/B1`, `B2`): Beweisfäden am großen Foto. Schön, aber das Foto trägt allein, auf Liste, Start und Bezahlseite bleibt nichts Eigenes; außerdem kennt die App keine Bildstellen für die Merkmale (nur für Schäden).

## Zeichen (überall gleich)
- **Blaues Brett = geschätzte Spanne EINES Stücks.** Blasses Brett = dieselbe Spanne in einem anderen Zustand, antippbar. Weißes Brett in der Kamera = noch kein Wert.
- **Eine Summe bekommt nie ein Brett.** Sie steht nur in der Sammlung, unter einem 2-pt-Strich, fett, mit „Alle drei zusammen“, untereinander mit den Einzelwerten wie auf dem Kassenzettel. Auf dem Start steht keine Summe mehr.
- **Schwarzes Schild auf Stange = verlangter Preis am Stand.** Gelber Punkt = noch zu klären. Akzentblau sonst nur Knopf, Wahl und antippbares Wort.
- Gutachten oder selbst nachgesehener Wert: kein Glas, sondern schwarzer Sockel (24 breit) mit dem einen Betrag, weil er nicht mehr geschätzt ist. Unklarer Wert: kein Brett, Stück steht auf der Skalenlinie, Text „Wert offen“.

## Skala
**Überholt durch den Bau (25.12.2026):** gleichmäßige Skala ab 0, Ende = nächste runde Zahl (1, 2, 3, 4, 5, 6, 8, 10), nur beim Vergleich von Zuständen und Standpreis; sonst volle Brettbreite. Der Absatz darunter beschreibt die erste Fassung.
Stufen wie Geldscheine: 1, 2, 5, 10, 20, 50, 100, 200, 500 … mit gleichem Abstand, dazwischen gerade verteilt. Dadurch passen Uhr (15–40 €) und Vase (150–400 €) auf eine Seite. Immer **fünf Felder**; das Fenster ist das kleinste, in das alle gezeigten Spannen passen. Passt es nicht in fünf: so viele Felder wie nötig, Beschriftung nur an jedem zweiten Strich. Gilt für jede Währung, das Zeichen steht am ersten Strich. Schätzungen, die unter 1 beginnen, setzen links an.

## Satz je Seite
| Seite | In drei Sekunden | Groß |
|---|---|---|
| 01 Einstieg | Ein Fund hat einen kleinsten und einen größten Preis. | Vase auf breitem Brett |
| 02 Start | Jeder deiner Funde steht auf seiner Preisspanne. | jüngster Fund mit Spanne 44 pt |
| 03 Kamera | Stell das Stück aufs Brett. | Foto |
| 04 Ergebnis | 150–400 €, je nach Zustand anders. | Spanne 62 pt |
| 05 Sammlung | Drei Stücke, darunter die Summe. | Treppe der Bretter |
| 06 Bezahlseite | Drei sind geschätzt, der Rest wartet. | die drei eigenen Funde |
| 07 Start, größte Schrift | wie 02, ein Stück | Spanne 66 pt |
| 08 Start dunkel | wie 02, von hinten beleuchtet | |
| 09 Profil | So liest du ein Brett. | Stuhl auf 60 bis 150 € |
| 10 Standpreis | 45 € liegt weit links vom Brett: lohnt sich, wenn echt. | Schild gegen Brett |

## Farben (hell / dunkel)
Akzent Porzellanblau 1466B8 / 5AA2EC, Schrift, Linien, Flächen wie `Inv`. Neu:
Brett Kante oben → unten 3E8FDD, 1466B8 (25 %), 0E559E / 8CC2F8, 5AA2EC, 3F87D2 · Fläche BBD9F5 50 % → 7FB6E8 78 % / 9CCBFA 28 % → 6FB0F2 60 % · Schein unter dem Brett 5E9FDD 42 %, Weichzeichner 6 · Glanz weiß 22 % bei 42 % der Breite · Skala D5DBE4 / 3A3E48 · Feldlinien F1F4F8 / 16181E.
Dunkel: Licht hinter dem Stück (Kreis 1,24 × Höhe, 7EA4CE 30 % → 0; bei dunklen Stücken, mittlere Helligkeit unter 25 %, 55 % und 0,6 pt heller Saum), sonst verschwindet schwarzes Holz.

## Maße (pt)
- Rand 20, Titel 30/35 Semibold bei y 64, Kopfkreis 44, Knopf 54, Skala: Feld 70,6, Strich 1,5 × 10.
- Brett: Kante 9 hoch, Fläche 26 tief, oben je Seite 0,42 × Tiefe eingerückt, Ecke 1,5. 01: 13/40, Breite 289. 05: 7/18 auf 170 breiter Skala. 04 blass: 8/12. Mindestbreite 16.
- Stück: Fuß auf 36 % der Tiefe, waagrecht in der Mitte des Bretts, Kontaktschatten 06283A 55 %. Dreht oder kippt nie. Höhe 02: 196 / 112 / 80 nach Platz in der Reihe (jüngstes groß), nicht nach Wert; breite Stücke höchstens 130 breit.
- 02 Reihen: jüngstes oben, höchstens drei. Text steht auf der freieren Seite des Bretts; ist keine Seite 120 breit, unter dem Brett. **Die Treppe ergibt sich nur aus den Beispieldaten**, beim Bau auch mit umgekehrter Folge und drei gleichen Spannen prüfen.
- 05: Reihe 102 hoch, Text ab x 206, alle Beträge linksbündig dort, auch die Summe. Bei mehr Stücken rollt die Treppe, Skala + Summe + Knopf bleiben unten stehen (dann feine Linie darüber).
- 07: Obergrenze 66/41/36, ein Stück je Abschnitt, Skala nur mit Enden. „Standpreis“ folgt darunter beim Rollen.

## Bewegung
Ergebnis: Brett wächst in 0,5 s von der Mitte zu beiden Kanten, dann setzt sich die Vase darauf (12 pt, 0,3 s, leichtes Klopfen). Anderer Zustand: das gewählte Brett gleitet waagrecht unter die Vase, das bisherige wird blass und nimmt seine Zeile. Aufnehmen: Stück samt Brett gleitet in die Sammlung. „Bewegung reduzieren“: nur überblenden.

## Bauauftrag
| Datei | Änderung |
|---|---|
| `Views/Inventar.swift` | neu `Preisbrett`, `Preisskala`, `Sockel`; `Vitrine` und `WertVitrine` ersetzen. `Slider` entfällt, drei Bretter als Knöpfe (mind. 44 hoch), VoiceOver als eine einstellbare Größe „Zustand“ |
| `Valuation.swift` | `scaleMax` durch Fenster auf der 1-2-5-Stufe ersetzen, Test für 0, sehr hohe Werte, gleiche Enden |
| `Views/DiscoverView.swift` | bis zu drei Funde auf Brettern, **ohne Summe** (behebt „Summe liest sich als Vasenpreis“). Knöpfe „Fotografieren“ und „Standpreis“; Möbel und Marke werden Wahl in der Kamera, Aufteilen steht in der Sammlung |
| `Views/FindResultView.swift` | Aufbau 04. „Woran erkannt“, „Ganze Einschätzung“, Frage, Angaben ergänzen über ··· wie bisher; „Nachbau möglich“ öffnet „Was fehlt zur Sicherheit“ mit Foto-Knopf. Flohmarkt wie 10 |
| `Views/CollectionView.swift` | Aufbau 05, Summe unten. Währungen, unklare Werte und Regale: Hinweiszeile unter der Summe, Regalwahl in ···; Suche beim Ziehen. „geschätzt“ nur, wenn mindestens ein Wert geschätzt ist |
| `Views/StueckFoto.swift` | `Freisteller` liefert zusätzlich Fußmitte und Fußbreite (unterste 4 % der Maske). Freistellen gelingt nicht: Foto mit Ecken 12 aufrecht auf dem Brett |
| `Views/RootView.swift`, `Recipe.swift` | Leiste mit vier Reitern ohne mittlere Kamera, dafür Knopf auf Start und Sammlung |
| Kern (Wunsch, nicht in der App lösbar) | Kamerarahmen „Brett“ neben `.corners`; Wahl Möbel/Fundstück/Marke unter dem Bild; Bezahlseite und Profil mit eigenem Kopfbild |

**Bezahlseite am Fuß angeschnitten** (note.md): 06 passt ganz auf 852, Verweise enden bei 786. Auf 667 hohen Geräten schrumpft zuerst das Bild auf 120, dann rollt der Text; Knopf und Verweise bleiben fest. Kopfzeile nur, wenn alle drei Gratis-Schätzungen verbraucht sind, sonst „Mehr Stücke einschätzen“. Gezeigt werden die eigenen letzten Funde, ohne Funde die drei Beispiele mit dem Wort „Beispiel“. Preis, Testzeit und Datum aus StoreKit; „monatlich“ gewählt: Knopf und Abbuchungssatz wechseln mit.

## Fotos
Genutzt: die drei CC0-Fotos der App, von Hand freigestellt. `demo-scan-frei.png` hat rechts am Fuß eine abgerissene Kante; `bild/vase.png` ersetzt sie. **Gebraucht werden:** (1) Unterseite einer Porzellanvase mit gemalter Marke, von oben, neutraler Grund, für „Boden zeigen“; (2) zwei weitere schlichte Funde (Silberleuchter, Teddybär) frei stehend auf Augenhöhe, damit Sammlung und Bezahlseite nicht immer dieselben drei zeigen; (3) schärfere, aufrecht stehende Taschenuhr, die jetzige ist nur 240 px groß.

## Offen
- STILREGISTER.md nennt noch Orange CC3F0B (15.12.) als gewählt. App, Steckbrief und Symbol stehen seit 22.12. auf Porzellanblau; danach ist gezeichnet. Register nachtragen und auf Doppelung mit anderen blauen Apps prüfen.
