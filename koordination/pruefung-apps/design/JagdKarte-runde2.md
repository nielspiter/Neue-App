# JagdKarte – Gestaltungsprüfung Runde 2 (11 Bilder, alle vorhanden)
Hinweis: JagdKarte-3-karte-sitz.jpg zeigt beige Gitterfläche = Apple-Karte nicht geladen, nicht bewertet.

## Noten
| leicht/modern | menschlich statt KI | eigenständig | Klarheit | Handwerk |
|---|---|---|---|---|
| 7 | 6 | 7 | 7 | 6 |

Stark: 3-karte (Windkegel je Sitz, ✓/✗ am Namen, ein Statussatz „SW 3 · 2 Sitze passen heute“) und 6-ansitz (Kompass mit Sektor) sind eigenständig, besser als onX Hunt (Wind nur als Overlay) und Jagdgefährte/Waidly (Listen). Sitz-Karte in 3-karte-sitz: ein Hauptknopf, vorbildlich.
Schwach: Einstieg (1-begruessung, 2-plan) ist KI-Standard: Häkchenliste, Verlaufs-Symbol in Erdtönen (#3A2A10→#E0B020), 4 Karten mit gelbem Nummernkreis + Symbol + grauer Zeile. 7-ich ist im Dunkelmodus aufgenommen (Serie uneinheitlich), grau-auf-grau Knöpfe, Etiketten über jedem Kasten. 4-abschuss: dünner Titel passt nicht zum Rest, Inhalt läuft unter den Knopf. 8-bezahlseite: Zeitleiste „Aujourd'hui“ wird vom Fußblock überdeckt.

## Aufgaben nach Wirkung
**JagdKarte-D7 · JagdKarte-L-fr-8-bezahlseite.jpg** – Stört: Block „Aujourd'hui / Tout est débloqué…“ bei y≈510–550 halb vom weißen Fußblock verdeckt; drei Links (Restaurer/Conditions/Confidentialité) untereinander mit je ≈56 pt Abstand fressen 170 pt.
Lösung: Inhalt in ScrollView mit `safeAreaInset(edge:.bottom)` für den Fuß, damit nichts darunter liegt; Fuß = Knopf (56 pt, #111214) + Rechtstext 12 pt #6B6F76 in max. 3 Zeilen + die drei Links in EINER Zeile (13 pt, „ · “ getrennt), Fuß gesamt ≤ 190 pt. App-Symbol 64 pt statt 80 pt.
Abnahme: Zeitleiste vollständig lesbar oder sauber über dem Fuß endend, keine Zeile angeschnitten; Links stehen nebeneinander in einer Zeile.

**JagdKarte-D8 · JagdKarte-4-abschuss.jpg** – Stört: „Welches Wild?“ in dünner Schrift (Light), sonst überall Bold; Etikett „Wildart“ wiederholt die Frage; Karte bei y≈790 läuft unter den Knopf; Zeile „0:58 · 50.5056° N · 9.2408° O · Ansitz“ zeigt Uhrzeit 0:58 und rohe Koordinaten; Stepper ohne Zahl.
Lösung: Titel 28 pt Semibold wie 3-karte-sitz; Etikett „Wildart“ weg; Zeile ersetzen durch „Bachsitz · heute 16:42“ (17 pt Semibold) + darunter Koordinaten 13 pt #8A8F98; Gewicht als „— kg“ mit Zahl zwischen − und +; Liste endet 16 pt über dem Knopf (safeAreaInset), Knopf deaktiviert #C9CCD1 mit Text #FFFFFF bleibt, aktiv #111214.
Abnahme: keine Kante unter dem Knopf sichtbar; Titel gleiche Stärke wie übrige Titel; Ort als Sitzname lesbar.

**JagdKarte-D9 · JagdKarte-2-plan.jpg** – Stört: 4 weiße Karten mit gelbem Kreis #F5C400 + Symbol + Grauzeile = KI-Muster; 180 pt tote Fläche über dem Datenschutzsatz.
Lösung: Karten und Symbole weg. Stattdessen eine Miniatur der echten Revierkarte (Grenze + 3 Sitze mit Windkegeln, 343×220 pt, Ecken 20 pt) und darunter die 4 Schritte als nummerierte Zeilen ohne Kasten (Zahl 15 pt Semibold #111214, Text 17 pt, Unterzeile weg). Datenschutzsatz direkt über den Knopf, 13 pt #8A8F98.
Abnahme: kein runder Farbkreis und kein Symbol im Bild; Kartenvorschau zeigt Windkegel wie 3-karte.

**JagdKarte-D10 · JagdKarte-1-begruessung.jpg** – Stört: Verlaufs-Kartensymbol (Erdton-Verlauf), Häkchenliste, 230 pt Leere zwischen Liste und „Weiter“.
Lösung: Symbol und Häkchenliste weg; an deren Stelle die Windkegel-Szene aus 3-karte als Bild (bildschirmbreit −32 pt, 300 pt hoch, Ecken 24 pt), darunter ein Satz 17 pt #4A4F57 „Vor jedem Ansitz: welcher Sitz zum Wind passt.“ Fortschrittsbalken bleibt.
Abnahme: kein Verlauf, keine Häkchen; Bild füllt die frühere Leerfläche.

**JagdKarte-D11 · JagdKarte-1-fragebogen-region.jpg** – Stört: 16 Länder als 104 pt hohe Kacheln, nur 10 sichtbar, Trennstrich-Umbrüche „Baden-/Württemberg“, „Nordrhein-/Westfalen“.
Lösung: eine Liste in einem Kasten, Zeilen 48 pt, 17 pt Text links, Häkchen #111214 rechts bei Auswahl, Trennlinien 0,5 pt #E3E5E8; oben „Hessen“ vorgeschlagen, wenn Standort erlaubt.
Abnahme: alle 16 Länder ohne Umbruch, mindestens 13 ohne Scrollen sichtbar.

**JagdKarte-D12 · JagdKarte-7-ich.jpg** – Stört: einziges Bild im Dunkelmodus; „Sichern“/„Einlesen“ grau #3A3A3C auf grau #1C1C1E (schwacher Kontrast); Etiketten „Meine Reviere“, „Jagd“, „Abo“ über jedem Kasten; Erklärsatz 3 Zeilen grau.
Lösung: Bild im Hellmodus neu aufnehmen (Dunkelmodus zusätzlich prüfen); Etiketten weg, Kästen durch 24 pt Abstand trennen; Sichern/Einlesen als Textzeilen mit Pfeil rechts im Kasten statt Knöpfe; Erklärsatz auf 1 Zeile „Textdatei, ohne Fotos.“ 13 pt #8A8F98; „Premium ansehen“ ohne Sternsymbol, Schrift #111214.
Abnahme: heller Grund wie übrige Bilder; keine Überschrift über Kästen; kein Knopf-in-Kasten.

## Umsetzung (22.12., c0a63b34a)
D8 Abschuss, D9 Plan (gezeichnete Revierkarte mit Fahnen), D11 (Bundesland-Frage aus dem Fragebogen entfernt), D12 Ich: umgesetzt.
D7 (Bezahlseite: Fuß überdeckt Zeitleiste, Links untereinander) und D10 (Begrüßung: Verlaufs-Symbol, Häkchenliste) liegen im **Kern** (PaywallView, OnboardingFlow) → an Steuerung gemeldet, gilt für alle Apps.
