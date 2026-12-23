# Gegenlesen: frage-symbol-hausaufgaben-2

Stand: 2026-12-23 14:43 UTC · Modell: gpt-6.3-astra (Denkstufe high) · Dateien: docs/qualitaet/gegenlesen/eingabe/symbol-hausaufgaben-2-auftrag.md docs/qualitaet/gegenlesen/eingabe/symbol-hausaufgaben-2/symbol.png · geschätzte Kosten: 0.04 $

Kritik eines zweiten KI-Modells, noch nicht geprüft. Was übernommen und was verworfen wurde, steht in docs/RUNDEN.md.

### 1. Wirkung bei 60 px

**Sauber und hochwertig, aber noch zu generisch.** Ich erkenne zuerst eine Checklisten-App, erst danach eine Hausaufgabenkorrektur. Kein typischer KI-Look – das ist positiv.

- **Sicher (aus der Vorlage):** Das weiße Blatt belegt nur etwa 55 % der Symbolbreite. Die Randlinie schrumpft bei 60 px auf rund 0,5 px, der Haken auf etwa 6 × 6 px.
- **Einschätzung:** Ausgerechnet die markenbildende Randspalte verliert dadurch an Wirkung. Der gelbe Marker bleibt prägnant, ist aber allein kein unverwechselbares Markenzeichen.

An die visuelle Prägnanz von Cal AI (aus dem Gedächtnis) reicht es nicht heran.

### 2. Verwechslungsgefahr

**Einschätzung aus dem Gedächtnis, kein aktueller Store-Abgleich:**

| Vergleich | Gefahr | Grund |
|---|---|---|
| Apple Notizen | Mittel | Weißes Blatt, Gelb, horizontale Zeilen |
| Checklisten-Apps | Hoch | Haken und Textzeilen sind Standardmotive |
| Scanner-Apps | Gering | Keine Scanrahmen oder Kameraelemente |
| Gauth | Gering | Andere Form- und Farbsprache |

Das größere Problem ist nicht die Verwechslung mit einer bestimmten App, sondern die **falsche Produktkategorie im Kopf**.

### 3. Bewertung

**6,5/10** (subjektives Designurteil). Handwerklich 8, Eigenständigkeit 5.

### 4. EIN Änderungsvorschlag

**Den Haken als großformatiges Korrekturzeichen durch die Randlinie brechen lassen.**

Auf der 1024-px-Vorlage, Koordinaten ab links oben:

- Randlinie bei x = 392 auf 18 px verstärken, zwischen y = 325 und 435 unterbrechen.
- Haken als durchgehenden Strich von (270, 425) über (322, 480) nach (420, 340) zeichnen; 38 px Strichstärke, runde Enden und Verbindung.
- Beides in `#111317`. Gelb `#FFE45C`, Blatt, Textzeilen und Hintergrund unverändert lassen.

Damit wird aus einem gewöhnlichen Listenhaken ein eigenständiger Eingriff in die Randspalte. **Genau das sollte Margino visuell besitzen.**
