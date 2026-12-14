# Wandklar – Design-Abstimmung (SOLL.md Nachträge 17:45 und 18:15)

## Runde 0: App-Chat (Claude, Konto 2), 14.12.2026 ca. 19:30 Wien
Platz 1 je Bildschirm nach Bewertung A–F (bewertung.md): überall Variante 2 (Start „Wandliste mit Kreidekreis“, Prüfen „Prüfprotokoll“,
Menüleiste „Wörter mit Markier-Block“, Verlauf „Wachstumsmaß je Stelle“, Befund „Protokollblatt“, Profil „Wohnungs-Steckbrief“,
Lüften „Lüft-Band des Tages“); Grundstil „Kreidekreis“.

## Prüfer 2: Claude-Unter-Agent, blind (nur Bilder, keine Dateien), 14.12.2026
- Platz 1 je Bildschirm: **auf allen 7 Bildschirmen Variante 2** – gleiche Wahl wie der App-Chat. Summen (von 100): Start 82, Prüfen 87,
  Menüleiste 81, Verlauf 86, Befund 92, Profil 85, Lüften 89. Knapp: Prüfen V5 „Fragen beim Warten“ 86.
- Grundstil: **Kreidekreis** am passendsten; Taupunkt wirkt am generischsten; Feuchtemesser (Grüngrau erinnert an Schimmel) und Fliesenfuge (Rot nah am Alarm) ungünstig.
- Graustufen-Gegenprobe Marktführer ↔ Platz 1: 6 × „klar andere App“; Menüleiste „dieselbe App“, weil das Testbild oben denselben Platzhalter
  zeigte (Prüfbild-Fehler, die Leiste selbst unterscheidet sich). Wird in Runde 2 mit echtem Inhalt neu geprüft.
- KI-Look: **„eher Agentur“**, Rest-Muster: Großbuchstaben-Kleinüberschrift überall, große Zahl als Aufmacher zweimal, Kreidekreis immer gleich (Deko),
  schräge Stempel bei „Fachleute nötig“ verspielt, erhöhte Mitteltaste.
- Verbesserungen (übernommen für Runde 2, alle):
  1. Kleinüberschriften ≥ 12 pt, normale Schreibweise, dunkleres Grau; Stempel bei großer Schrift/langen Sprachen gerade und umbrechend.
  2. Menüleiste mit Symbol + Wort; „Markieren“ → „Neue Stelle“ (Kamera klar).
  3. Stufe nicht nur über Farbe: „Stufe 2 von 3“ mit kleiner Dreier-Treppe in Befund und Liste; bei „Fachleute nötig“ Fachbetrieb + PDF sofort sichtbar; „Sicherheit: mittel“ in einem Satz erklärt.
  4. Start: Knopf „Kontrollfoto Bad jetzt“ im Aufmacher; erster Start mit Raumwahl (aus V4) statt leerer Liste; Kreidekreis nur an der echten Fundstelle.
  5. Prüfprotokoll-Haken nur an echte Zwischenstände koppeln; Maßbalken im Verlauf beschriften.

## Runde 1: Astra (gpt-6.3-astra), blind
Lauf über Konzept-Gegenlesen gestartet 14.12.2026 (anfrage.txt Lauf 39, `frage-design-wandklar-1`, 12 Bilder). Ergebnis: `docs/qualitaet/gegenlesen/frage-design-wandklar-1.md` auf cznay1.

## Runde 2: Entwurf überarbeitet (App-Chat), 14.12.2026
Alle fünf Verbesserungen des blinden Prüfers eingebaut (gen_stile.py, Bilder neu): Kleinüberschriften 12,5 pt in normaler Schreibweise,
Stempel gerade; Leiste mit Symbol + Wort, Mitte „Neue Stelle“; Stufen-Treppe „Stufe n/3“ neben jedem Stempel (lesbar ohne Farbe);
Sicherheit mit Begründungssatz; Start mit Knopf „Kontrollfoto Bad jetzt“; Kreidekreis nur um die Fundstelle; Maßbalken beschriftet
(„Balken = Größe der Stelle, voll = 50 cm“), Datum unter der Größe; Menüleiste-Gegenprobe mit echtem Start-Inhalt.
Offen für den Bau: erster Start mit Raumwahl (V4) statt leerer Liste; Protokoll-Haken nur an echte Zwischenstände (Kern-Ablauf, Kern-Aufgabe).
Astra Runde 1 bewertet noch die Fassung aus Runde 0; Runde 2 an Astra mit den neuen Bildern und den Graustufen-Paaren.
