# Markenidee (vorläufig, Name „Klarilo“) – Claude, 14.12.2026

**In einem Satz:** Klarilo macht Unklares klar – wie das gelb markierte Lösungsfeld im Rätselheft: ruhig, geprüft, in großen Buchstaben, ohne Fachwörter.

- Wofür der Name steht: „klar“ in allen acht Sprachen; die freundliche Endung -ilo macht daraus einen kleinen Helfer, kein Werkzeug für Technik-Kenner.
- Gefühl: Gelassenheit und Sicherheit („Jetzt weiß ich Bescheid“, „Das wurde geprüft“), höflich, Sie-Form.
- Bildwelt: Rätselheft vom Küchentisch – Kästchen mit 3-px-Linien, Rätselblau #1F44D6 für Handlungen, Lösungsgelb #FFD23F für die Antwort,
  Weiß, 0-px-Ecken, Zettel mit Lochrand, gedrehter Rechteck-Stempel (Betrugs-Check). Titelschrift Arvo (Slab), Grundschrift Inclusive Sans.

## Passt der gewählte Grundstil „Rätselheft“ zum Namen?
Ja, ohne Umbau: „klar“ ↔ sehr hoher Kontrast und das gelbe Lösungsfeld; der Stempel trägt den Betrugs-Check.
Kleine Anpassungen, sobald der Name nach der Abstimmung feststeht (nur in `Sources/Style.swift`/Texten, Abläufe bleiben):
1. Wortmarke „Klarilo“ in Arvo Bold, das „K“ wie im App-Symbol (Slab-K mit Serifen) – oben links im Start statt des bisherigen Titels.
2. Der Stempel bekommt eine feste Form als Markenzeichen (Doppelrahmen, −9° gedreht), dieselbe wie im App-Symbol D; im Betrugs-Check bleiben
   die Stempelfarben Rot/Bernstein/Grün für die Urteile, das Marken-Blau nur für den Stempel im Symbol.
3. Tonfall-Zeile für die Bezahlseite und den App-Store-Untertitel je Sprache (Name bleibt gleich), z. B. DE „Einfach fragen. Klar verstehen.“

## App-Symbol-Entwürfe (Claude, blind als A–D für die Abstimmung)
Dateien in `logo/`: `claude-<X>-hell.svg|png`, `claude-<X>-dunkel.svg|png` (1024×1024, flach, kein Verlauf, kein Glanz, kein Funkel-/KI-Zeichen,
keine Sprechblase), `uebersicht.png` (groß, 60 px, 29 px, hell/dunkel), `start-<X>-<hell|dunkel>.png` (iPhone-Startbildschirm zwischen neutralen Platzhaltern).
Erzeugt mit `logos.py` (Buchstaben als Formen, keine Schriftdatei nötig).

| Entwurf | Idee | 60 px | Bewertung Claude |
|---|---|---|---|
| A Lösungskästchen | Ausschnitt eines Kreuzworträtsels, gelbes Lösungsfeld mit K, zwei blaue Sperrfelder | Gitter klar, K klein aber lesbar | 3,8 – sehr eigen, aber auf 29 px nur noch Gitter |
| B Zettel mit Lochrand | Antwort-Zettel auf Rätselblau, gelb markierte Lösungszeile | klar | 3,5 – erinnert an Notiz-Apps |
| C Fragekästchen | Rätselfeld mit eckigem Fragezeichen, gelbe Lösungsecke | sehr klar | 3,4 – Fragezeichen ist das übliche „Hilfe“-Zeichen |
| **D Stempel** | gedrehter Doppelrahmen-Stempel mit Slab-K auf Lösungsgelb (dunkel: gelber Stempel auf Nachtblau-Schwarz) | sehr klar, auch 29 px | **4,4 – vorläufige Wahl**: Name (K), Markenzeichen Betrugs-Check (Stempel) und Rätselheft-Farben in einem; hebt sich auf dem Startbildschirm ab |

Probebild der vorläufigen Wahl: `../startbildschirm-probe.png` (links hell, rechts dunkel).
Gilt nur, wenn „Klarilo“ die Abstimmung mit Astra übersteht; sonst Symbole auf den neuen Namen neu zeichnen (A–C funktionieren auch ohne K).
